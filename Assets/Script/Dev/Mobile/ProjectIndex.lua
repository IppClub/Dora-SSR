-- [tsx]: ProjectIndex.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____Visual = require("Dev.Mobile.Visual") -- 2
local GoIcon = ____Visual.GoIcon -- 2
local ____Motion = require("Dev.Mobile.Motion") -- 3
local pressFeedback = ____Motion.pressFeedback -- 3
local ____DoraX = require("DoraX") -- 4
local React = ____DoraX.React -- 4
local toNode = ____DoraX.toNode -- 4
local ____Dora = require("Dora") -- 5
local Color = ____Dora.Color -- 5
local Color3 = ____Dora.Color3 -- 5
local DrawNode = ____Dora.DrawNode -- 5
local Label = ____Dora.Label -- 5
local Node = ____Dora.Node -- 5
local Size = ____Dora.Size -- 5
local Vec2 = ____Dora.Vec2 -- 5
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 6
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 7
local attachGamepad = ____Gamepad.attachGamepad -- 7
local selectGamepadNode = ____Gamepad.selectGamepadNode -- 7
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 8
local groupFeedProjects = ____FeedModel.groupFeedProjects -- 8
local fontName = goTheme.font -- 10
local railWidth = 48 -- 12
local groupHeight = 36 -- 13
local rowHeight = 48 -- 14
local rowBuffer = rowHeight * 3 -- 15
local function ellipsize(text, limit) -- 23
	local length = (utf8.len(text)) or 0 -- 24
	if length <= limit then -- 24
		return text -- 25
	end -- 25
	local stop = utf8.offset( -- 26
		text, -- 26
		math.max(2, limit) -- 26
	) or #text -- 26
	return string.sub(text, 1, stop - 1) .. "…" -- 27
end -- 23
local function addLabel(parent, text, size, color, x, y, anchor) -- 30
	if anchor == nil then -- 30
		anchor = Vec2(0, 0.5) -- 30
	end -- 30
	local label = Label(fontName, size, true) -- 31
	label.text = text -- 32
	label.color3 = Color3(color) -- 32
	label.position = Vec2(x, y) -- 32
	label.anchor = anchor -- 32
	label.renderOrder = 15002 -- 33
	label:addTo(parent) -- 34
	return label -- 35
end -- 30
local function roundedVerts(x, y, width, height, radius) -- 38
	local verts = {} -- 39
	local r = math.max( -- 40
		0, -- 40
		math.min(radius, width / 2, height / 2) -- 40
	) -- 40
	local corners = {{x = x + width - r, y = y + r, start = -math.pi / 2}, {x = x + width - r, y = y + height - r, start = 0}, {x = x + r, y = y + height - r, start = math.pi / 2}, {x = x + r, y = y + r, start = math.pi}} -- 41
	for ____, corner in ipairs(corners) do -- 47
		do -- 47
			local step = 0 -- 48
			while step <= 6 do -- 48
				local angle = corner.start + step * math.pi / 12 -- 49
				verts[#verts + 1] = Vec2( -- 50
					corner.x + math.cos(angle) * r, -- 50
					corner.y + math.sin(angle) * r -- 50
				) -- 50
				step = step + 1 -- 48
			end -- 48
		end -- 48
	end -- 48
	return verts -- 53
end -- 38
function ____exports.ProjectIndex(props) -- 56
	local function onCreate() -- 82
		local root = Node() -- 83
		root.tag = "mobile-project-index" -- 84
		root.anchor = Vec2.zero -- 85
		root.size = Size(props.width, props.height) -- 86
		root.renderGroup = true -- 87
		root.renderOrder = 15000 -- 88
		root.touchEnabled = true -- 89
		root.swallowTouches = true -- 90
		local discover = props.kind == "discover" -- 91
		local canRefresh = discover and props.onRefresh ~= nil -- 92
		local tags = props.tags or ({}) -- 93
		local showTags = #tags > 1 -- 94
		local headerHeight = showTags and props.width < 390 and 110 or 72 -- 95
		local function openFilter() -- 96
			return props:onEdit( -- 96
				__TS__ArraySlice(props.selected), -- 96
				0, -- 96
				"mobile-filter-0" -- 96
			) -- 96
		end -- 96
		local function chip(id, title, x, y, width, active, tap) -- 97
			local button = Node() -- 98
			button.tag = id -- 99
			button.anchor = Vec2.zero -- 100
			button.position = Vec2(x, y - 21) -- 101
			button.size = Size(width, 42) -- 102
			button.touchEnabled = true -- 103
			button.swallowTouches = true -- 104
			pressFeedback(button) -- 105
			button:onTapped(tap) -- 106
			button:addTo(root) -- 107
			local border = DrawNode() -- 108
			border.renderOrder = 15001 -- 109
			border:drawPolygon( -- 110
				roundedVerts( -- 110
					1, -- 110
					2, -- 110
					width - 2, -- 110
					38, -- 110
					12 -- 110
				), -- 110
				Color(0), -- 110
				active and 2 or 1, -- 110
				Color(active and goTheme.brand or goTheme.border) -- 110
			) -- 110
			border:addTo(button) -- 111
			local label = addLabel( -- 112
				button, -- 112
				title, -- 112
				13, -- 112
				active and goTheme.brand or goTheme.text, -- 112
				width / 2, -- 112
				21, -- 112
				Vec2(0.5, 0.5) -- 112
			) -- 112
			local length = (utf8.len(title)) or 0 -- 113
			do -- 113
				local limit = length -- 114
				while limit > 3 and label.width > width - 14 do -- 114
					label.text = ellipsize(title, limit - 1) -- 114
					limit = limit - 1 -- 114
				end -- 114
			end -- 114
		end -- 97
		local draft = props.draft -- 116
		if showTags and draft then -- 116
			local zh = props.zh -- 118
			local cols = math.max( -- 119
				1, -- 119
				math.floor((props.width - 24) / 145) -- 119
			) -- 119
			local rows = math.max( -- 120
				1, -- 120
				math.floor((props.height - 164) / 48) -- 120
			) -- 120
			local perPage = cols * rows -- 121
			local selectedOnly = props.page < 0 -- 123
			local visible = selectedOnly and draft or tags -- 124
			local last = math.ceil(#visible / perPage) - 1 -- 125
			local page = math.min(selectedOnly and -props.page - 1 or props.page, last) -- 126
			local function pageKey(value) -- 127
				return selectedOnly and -value - 1 or value -- 127
			end -- 127
			local pageTags = __TS__ArraySlice(visible, page * perPage, (page + 1) * perPage) -- 128
			local width = (props.width - 24) / cols -- 129
			local function change(step) -- 130
				return props:onEdit( -- 130
					draft, -- 130
					pageKey((page + last + 1 + step) % (last + 1)), -- 130
					"mobile-filter-0" -- 130
				) -- 130
			end -- 130
			local function cancel() -- 131
				return props:onEdit(nil, 0, "") -- 131
			end -- 131
			local function apply() -- 132
				return props:onApply(draft) -- 132
			end -- 132
			local function reset() -- 133
				return props:onEdit({tags[1]}, 0, "mobile-filter-0") -- 133
			end -- 133
			local labels = { -- 134
				["mobile-feed"] = zh and "全部发现作品" or "All games", -- 135
				["ktr-2026"] = zh and "KTR 掌机赛道" or "KTR 2026", -- 136
				["minigame-2026"] = zh and "2026 社区小游戏" or "Minigames 2026", -- 137
				gamepad = zh and "手柄" or "Gamepad", -- 138
				touch = zh and "触屏" or "Touch" -- 139
			} -- 139
			addLabel( -- 141
				root, -- 141
				zh and ((("已选 " .. tostring(#draft)) .. " · 匹配 ") .. tostring(props.matches)) .. " 款" or ((tostring(#draft) .. " selected · ") .. tostring(props.matches)) .. " games", -- 141
				17, -- 141
				goTheme.text, -- 141
				16, -- 141
				props.height - 24 -- 141
			) -- 141
			addLabel( -- 142
				root, -- 142
				zh and "至少选一项，作品须符合全部所选标签" or "Pick at least one. All must match.", -- 142
				12, -- 142
				goTheme.muted, -- 142
				16, -- 142
				props.height - 50 -- 142
			) -- 142
			if #tags > perPage then -- 142
				chip( -- 143
					"mobile-filter-selected", -- 143
					selectedOnly and (zh and "看全部" or "All tags") or (zh and "看已选" or "Selected"), -- 143
					props.width - 110, -- 144
					props.height - 23, -- 144
					98, -- 144
					selectedOnly, -- 144
					function() return props:onEdit(draft, selectedOnly and 0 or -1, "mobile-filter-0") end -- 144
				) -- 144
			end -- 144
			__TS__ArrayForEach( -- 145
				pageTags, -- 145
				function(____, tag, i) -- 145
					local active = __TS__ArrayIndexOf(draft, tag) >= 0 -- 146
					local id = "mobile-filter-" .. tostring(i) -- 147
					chip( -- 148
						id, -- 148
						(active and "✓ " or "") .. (labels[tag] or tag), -- 148
						12 + i % cols * width, -- 148
						props.height - 86 - math.floor(i / cols) * 48, -- 149
						width - 6, -- 149
						active, -- 149
						function() -- 149
							if active and #draft == 1 then -- 149
								return -- 150
							end -- 150
							local ____temp_2 -- 151
							if tag == "mobile-feed" then -- 151
								____temp_2 = {tag} -- 151
							else -- 151
								local ____active_1 -- 151
								if active then -- 151
									____active_1 = __TS__ArrayFilter( -- 151
										draft, -- 151
										function(____, value) return value ~= tag end -- 151
									) -- 151
								else -- 151
									local ____array_0 = __TS__SparseArrayNew(table.unpack(__TS__ArrayFilter( -- 151
										draft, -- 152
										function(____, value) return value ~= "mobile-feed" end -- 152
									))) -- 152
									__TS__SparseArrayPush(____array_0, tag) -- 152
									____active_1 = {__TS__SparseArraySpread(____array_0)} -- 152
								end -- 152
								____temp_2 = ____active_1 -- 151
							end -- 151
							local next = ____temp_2 -- 151
							props:onEdit( -- 153
								next, -- 153
								pageKey(page), -- 153
								selectedOnly and "mobile-filter-0" or id -- 153
							) -- 153
						end -- 149
					) -- 149
				end -- 145
			) -- 145
			if last > 0 then -- 145
				chip( -- 157
					"mobile-filter-prev", -- 157
					"‹ LB", -- 157
					12, -- 157
					78, -- 157
					72, -- 157
					false, -- 157
					function() return change(-1) end -- 157
				) -- 157
				addLabel( -- 158
					root, -- 158
					(tostring(page + 1) .. " / ") .. tostring(last + 1), -- 158
					14, -- 158
					goTheme.text, -- 158
					props.width / 2, -- 158
					78, -- 158
					Vec2(0.5, 0.5) -- 158
				) -- 158
				chip( -- 159
					"mobile-filter-next", -- 159
					"RB ›", -- 159
					props.width - 84, -- 159
					78, -- 159
					72, -- 159
					false, -- 159
					function() return change(1) end -- 159
				) -- 159
			end -- 159
			local w = (props.width - 24) / 3 -- 161
			chip( -- 162
				"mobile-filter-cancel", -- 162
				zh and "取消" or "Cancel", -- 162
				12, -- 162
				30, -- 162
				w - 5, -- 162
				false, -- 162
				cancel -- 162
			) -- 162
			chip( -- 163
				"mobile-filter-reset", -- 163
				zh and "重置" or "Reset", -- 163
				12 + w, -- 163
				30, -- 163
				w - 5, -- 163
				false, -- 163
				reset -- 163
			) -- 163
			chip( -- 164
				"mobile-filter-apply", -- 164
				zh and "应用" or "Apply", -- 164
				12 + 2 * w, -- 164
				30, -- 164
				w - 5, -- 164
				true, -- 164
				apply -- 164
			) -- 164
			root:schedule(function() -- 165
				attachGamepad( -- 166
					root, -- 166
					{ -- 166
						initialTag = props.focus, -- 166
						onBack = cancel, -- 166
						onButton = function(button) -- 166
							if button == "start" then -- 166
								apply() -- 167
							elseif button == "leftshoulder" or button == "rightshoulder" then -- 167
								change(button == "leftshoulder" and -1 or 1) -- 168
							else -- 168
								return false -- 169
							end -- 169
							return true -- 170
						end -- 166
					} -- 166
				) -- 166
				return true -- 172
			end) -- 165
			return root -- 174
		end -- 174
		if showTags then -- 174
			chip( -- 176
				"mobile-filter", -- 176
				(props.zh and "筛选" or "Filter") .. (" · " .. tostring(#props.selected)) .. "  Y", -- 176
				headerHeight > 72 and 14 or props.width - 220, -- 177
				props.height - (headerHeight > 72 and 80 or 36), -- 177
				120, -- 177
				true, -- 177
				openFilter -- 177
			) -- 177
		end -- 177
		local footerHeight = canRefresh and 64 or 36 -- 178
		addLabel( -- 179
			root, -- 179
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 179
			18, -- 179
			goTheme.text, -- 179
			16, -- 180
			props.height - 34 -- 180
		) -- 180
		local back = Node() -- 181
		back.tag = "mobile-project-index-back" -- 181
		back.anchor = Vec2.zero -- 181
		back.position = Vec2(props.width - 96, props.height - 62) -- 182
		back.size = Size(80, 44) -- 182
		back.touchEnabled = true -- 182
		back.swallowTouches = true -- 182
		local backIcon = toNode(GoIcon({name = "next", x = 68, y = 13, size = 18})) -- 183
		if backIcon then -- 183
			back:addChild(backIcon) -- 184
		end -- 184
		pressFeedback(back) -- 185
		back:onTapped(props.onClose) -- 186
		back:addTo(root) -- 186
		addLabel( -- 187
			back, -- 187
			props.zh and "返回" or "Back", -- 187
			14, -- 187
			goTheme.brand, -- 187
			60, -- 187
			22, -- 187
			Vec2(1, 0.5) -- 187
		) -- 187
		local groups = groupFeedProjects(props.entries, props.sortCache) -- 189
		local listX = railWidth + 8 -- 190
		local listWidth = math.max(40, props.width - listX - 14) -- 191
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 192
		local scroll = ScrollArea({ -- 193
			width = listWidth, -- 193
			height = listHeight, -- 193
			paddingX = 0, -- 193
			paddingY = 28, -- 193
			scrollBar = false -- 193
		}) -- 193
		scroll.tag = "mobile-project-index-scroll" -- 194
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 194
		scroll:addTo(root) -- 194
		local flat = {} -- 195
		local groupOffsets = {} -- 196
		local groupFirstRows = {} -- 197
		local function isCurrent(entry) -- 198
			local ____temp_7 = entry == props.current -- 198
			if not ____temp_7 then -- 198
				local ____temp_6 = entry.fileName ~= nil -- 199
				if ____temp_6 then -- 199
					local ____entry_fileName_5 = entry.fileName -- 199
					local ____opt_3 = props.current -- 199
					____temp_6 = ____entry_fileName_5 == (____opt_3 and ____opt_3.fileName) -- 199
				end -- 199
				____temp_7 = ____temp_6 -- 198
			end -- 198
			local ____temp_7_12 = ____temp_7 -- 198
			if not ____temp_7_12 then -- 198
				local ____temp_11 = entry.workDir ~= nil -- 200
				if ____temp_11 then -- 200
					local ____entry_workDir_10 = entry.workDir -- 200
					local ____opt_8 = props.current -- 200
					____temp_11 = ____entry_workDir_10 == (____opt_8 and ____opt_8.workDir) -- 200
				end -- 200
				____temp_7_12 = ____temp_11 -- 198
			end -- 198
			return ____temp_7_12 -- 198
		end -- 198
		local total = 0 -- 201
		do -- 201
			local groupIndex = 0 -- 202
			while groupIndex < #groups do -- 202
				local group = groups[groupIndex + 1] -- 203
				groupOffsets[#groupOffsets + 1] = total -- 204
				groupFirstRows[#groupFirstRows + 1] = #flat -- 205
				local heading = Node() -- 206
				heading.tag = "mobile-project-index-group-" .. group.key -- 206
				heading.anchor = Vec2(0, 1) -- 207
				heading.position = Vec2(0, listHeight - total) -- 207
				heading.size = Size(listWidth, groupHeight) -- 208
				heading:addTo(scroll.view) -- 208
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 209
				local headingBg = DrawNode() -- 210
				headingBg:drawSegment( -- 211
					Vec2(38, 18), -- 211
					Vec2(listWidth - 4, 18), -- 211
					0.5, -- 211
					Color(goTheme.border) -- 211
				) -- 211
				headingBg:addTo(heading) -- 212
				addLabel( -- 213
					heading, -- 213
					groupTitle, -- 213
					12, -- 213
					goTheme.brand, -- 213
					8, -- 213
					18 -- 213
				) -- 213
				total = total + groupHeight -- 214
				for ____, entry in ipairs(group.entries) do -- 215
					flat[#flat + 1] = {entry = entry, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 216
					total = total + rowHeight -- 217
				end -- 217
				groupIndex = groupIndex + 1 -- 202
			end -- 202
		end -- 202
		local function rowTag(index) -- 220
			return "mobile-project-index-entry-" .. tostring(index) -- 220
		end -- 220
		local titleLimit = math.max( -- 221
			6, -- 221
			math.floor((listWidth - (discover and 108 or 54)) / 10) -- 221
		) -- 221
		local function mountRow(index, offset) -- 222
			local ____flat_index_13 = flat[index + 1] -- 223
			local entry = ____flat_index_13.entry -- 223
			local centerFromTop = ____flat_index_13.centerFromTop -- 223
			local top = listHeight + offset - centerFromTop + rowHeight / 2 -- 224
			local row = Node() -- 225
			row.tag = rowTag(index) -- 225
			row.anchor = Vec2(0, 1) -- 225
			row.position = Vec2(0, top) -- 226
			row.size = Size(listWidth, rowHeight) -- 226
			row.visible = top >= 0 and top - rowHeight <= listHeight -- 227
			pressFeedback(row) -- 228
			row.touchEnabled = true -- 228
			row.swallowTouches = true -- 228
			row:onTapped(function() return props:onSelect(entry) end) -- 229
			row:addTo(scroll.view) -- 229
			local selected = isCurrent(entry) -- 230
			local rowBg = DrawNode() -- 231
			rowBg:drawSegment( -- 232
				Vec2(8, 1), -- 232
				Vec2(listWidth - 8, 1), -- 232
				0.5, -- 232
				Color(goTheme.border) -- 232
			) -- 232
			if selected then -- 232
				rowBg:drawSegment( -- 233
					Vec2(5, 13), -- 233
					Vec2(5, rowHeight - 13), -- 233
					1.5, -- 233
					Color(goTheme.brand) -- 233
				) -- 233
			end -- 233
			rowBg:addTo(row) -- 234
			addLabel( -- 235
				row, -- 235
				ellipsize(entry.title, titleLimit), -- 235
				14, -- 235
				selected and goTheme.brand or goTheme.text, -- 236
				16, -- 236
				rowHeight / 2 -- 236
			) -- 236
			if discover and entry.installed then -- 236
				addLabel( -- 237
					row, -- 237
					props.zh and "已下载" or "Ready", -- 237
					11, -- 237
					goTheme.brand, -- 237
					listWidth - 8, -- 237
					rowHeight / 2, -- 237
					Vec2(1, 0.5) -- 237
				) -- 237
			end -- 237
			return row -- 238
		end -- 222
		local function firstRowAtOrAfter(y) -- 240
			local first = 0 -- 241
			local last = #flat -- 242
			while first < last do -- 242
				local middle = math.floor((first + last) / 2) -- 244
				if flat[middle + 1].centerFromTop < y then -- 244
					first = middle + 1 -- 245
				else -- 245
					last = middle -- 246
				end -- 246
			end -- 246
			return first -- 248
		end -- 240
		local mountedRows = {} -- 250
		local mountedFirst = 0 -- 251
		local mountedEnd = 0 -- 252
		local function updateRows(offset) -- 253
			local first = firstRowAtOrAfter(offset - rowBuffer) -- 254
			local ____end = firstRowAtOrAfter(offset + listHeight + rowBuffer) -- 255
			if first == mountedFirst and ____end == mountedEnd then -- 255
				return -- 256
			end -- 256
			do -- 256
				local i = mountedFirst -- 257
				while i < mountedEnd do -- 257
					do -- 257
						if i >= first and i < ____end then -- 257
							goto __continue56 -- 258
						end -- 258
						local ____opt_14 = mountedRows[i] -- 258
						if ____opt_14 ~= nil then -- 258
							____opt_14:removeFromParent(true) -- 259
						end -- 259
						mountedRows[i] = nil -- 260
					end -- 260
					::__continue56:: -- 260
					i = i + 1 -- 257
				end -- 257
			end -- 257
			do -- 257
				local i = first -- 262
				while i < ____end do -- 262
					if i < mountedFirst or i >= mountedEnd then -- 262
						mountedRows[i] = mountRow(i, offset) -- 263
					end -- 263
					i = i + 1 -- 262
				end -- 262
			end -- 262
			mountedFirst = first -- 265
			mountedEnd = ____end -- 266
		end -- 253
		if #groups == 0 then -- 253
			addLabel( -- 269
				scroll.view, -- 269
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 269
				14, -- 269
				goTheme.muted, -- 269
				listWidth / 2, -- 270
				listHeight / 2, -- 270
				Vec2(0.5, 0.5) -- 270
			) -- 270
		end -- 270
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 272
		local function maxOffset() -- 273
			return math.max(0, total - listHeight) -- 273
		end -- 273
		local function scrollToOffset(offset) -- 274
			scroll:unschedule() -- 275
			scroll:scrollTo(Vec2( -- 276
				0, -- 276
				math.max( -- 276
					0, -- 276
					math.min( -- 276
						maxOffset(), -- 276
						offset -- 276
					) -- 276
				) -- 276
			)) -- 276
		end -- 274
		local selectedIndex = math.max( -- 278
			0, -- 278
			__TS__ArrayFindIndex( -- 278
				flat, -- 278
				function(____, item) return isCurrent(item.entry) end -- 278
			) -- 278
		) -- 278
		local popup = Node() -- 280
		popup.visible = false -- 280
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 280
		popup:addTo(root) -- 280
		local popupShape = DrawNode() -- 281
		popupShape:drawPolygon( -- 282
			roundedVerts( -- 282
				-28, -- 282
				-28, -- 282
				56, -- 282
				56, -- 282
				16 -- 282
			), -- 282
			Color(goTheme.panel), -- 282
			goTheme.borderWidth / 2, -- 282
			Color(goTheme.border) -- 282
		) -- 282
		popupShape:addTo(popup) -- 282
		local popupLabel = addLabel( -- 283
			popup, -- 283
			"", -- 283
			18, -- 283
			goTheme.brand, -- 283
			0, -- 283
			0, -- 283
			Vec2(0.5, 0.5) -- 283
		) -- 283
		popupLabel.tag = "mobile-project-index-popup-label" -- 284
		local rail = Node() -- 285
		rail.tag = "mobile-project-index-rail" -- 285
		rail.anchor = Vec2.zero -- 285
		rail.position = Vec2(0, footerHeight) -- 286
		rail.size = Size(railWidth, listHeight) -- 286
		rail.touchEnabled = #groups > 0 -- 287
		rail.swallowTouches = true -- 287
		rail:addTo(root) -- 287
		local railLabels = {} -- 288
		do -- 288
			local i = 0 -- 289
			while i < #groups do -- 289
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 290
				railLabels[#railLabels + 1] = addLabel( -- 291
					rail, -- 291
					groups[i + 1].key, -- 291
					#groups > 20 and 9 or 11, -- 291
					goTheme.muted, -- 291
					railWidth / 2, -- 291
					y, -- 291
					Vec2(0.5, 0.5) -- 291
				) -- 291
				i = i + 1 -- 289
			end -- 289
		end -- 289
		local ____opt_16 = flat[selectedIndex + 1] -- 289
		local activeGroup = ____opt_16 and ____opt_16.groupIndex or 0 -- 293
		local function selectGroup(groupIndex, showPopup) -- 294
			if #groups == 0 then -- 294
				return -- 295
			end -- 295
			activeGroup = math.max( -- 296
				0, -- 296
				math.min(#groups - 1, groupIndex) -- 296
			) -- 296
			do -- 296
				local i = 0 -- 297
				while i < #railLabels do -- 297
					railLabels[i + 1].color3 = Color3(i == activeGroup and goTheme.brand or goTheme.muted) -- 297
					i = i + 1 -- 297
				end -- 297
			end -- 297
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 298
			popup.visible = showPopup -- 299
		end -- 294
		selectGroup(activeGroup, false) -- 301
		scroll:slot( -- 302
			"Scrolled", -- 302
			function() -- 302
				local offset = scroll.offset.y -- 303
				updateRows(offset) -- 304
				local selected = flat[selectedIndex + 1] -- 305
				if selected == nil or selected.centerFromTop >= offset and selected.centerFromTop <= offset + listHeight then -- 305
					return -- 306
				end -- 306
				local nearest = selected.centerFromTop < offset and firstRowAtOrAfter(offset) or firstRowAtOrAfter(offset + listHeight) - 1 -- 307
				selectedIndex = math.max( -- 310
					0, -- 310
					math.min(#flat - 1, nearest) -- 310
				) -- 310
				selectGroup(flat[selectedIndex + 1].groupIndex, popup.visible) -- 311
				selectGamepadNode( -- 312
					root, -- 312
					rowTag(selectedIndex) -- 312
				) -- 312
			end -- 302
		) -- 302
		if flat[selectedIndex + 1] ~= nil then -- 302
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 314
		end -- 314
		local function jumpToGroup(worldLocation) -- 315
			if #groups == 0 then -- 315
				return -- 316
			end -- 316
			local point = rail:convertToNodeSpace(worldLocation) -- 317
			if point.x < 0 or point.x > railWidth or point.y < 0 or point.y > listHeight then -- 317
				popup.visible = false -- 319
				return -- 320
			end -- 320
			popup.y = footerHeight + math.max( -- 322
				32, -- 322
				math.min(listHeight - 32, point.y) -- 322
			) -- 322
			local groupIndex = math.min( -- 323
				#groups - 1, -- 323
				math.floor((listHeight - point.y) / listHeight * #groups) -- 323
			) -- 323
			selectedIndex = groupFirstRows[groupIndex + 1] -- 324
			selectGroup(groupIndex, true) -- 325
			scrollToOffset(groupOffsets[groupIndex + 1]) -- 326
			selectGamepadNode( -- 327
				root, -- 327
				rowTag(selectedIndex) -- 327
			) -- 327
		end -- 315
		rail:onTapBegan(function(touch) return jumpToGroup(touch.worldLocation) end) -- 329
		rail:onTapMoved(function(touch) -- 331
			if popup.visible then -- 331
				jumpToGroup(touch.worldLocation) -- 331
			end -- 331
		end) -- 331
		rail:onTapEnded(function() -- 332
			popup.visible = false -- 332
		end) -- 332
		root:onAppEvent(function(event) -- 333
			if event == "WindowFocusLost" or event == "WindowHidden" or event == "WillEnterBackground" or event == "DidEnterBackground" then -- 333
				popup.visible = false -- 335
			end -- 335
		end) -- 333
		local hint = props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 338
		if canRefresh then -- 338
			local refresh = Node() -- 340
			refresh.tag = "mobile-project-index-refresh" -- 340
			refresh.anchor = Vec2.zero -- 341
			refresh.position = Vec2(16, 10) -- 341
			refresh.size = Size(76, 44) -- 341
			refresh.touchEnabled = not props.refreshing -- 342
			refresh.swallowTouches = true -- 342
			pressFeedback(refresh) -- 343
			refresh:onTapped(function() -- 343
				if not props.refreshing then -- 343
					local ____this_19 -- 343
					____this_19 = props -- 343
					local ____opt_18 = ____this_19.onRefresh -- 343
					if ____opt_18 ~= nil then -- 343
						____opt_18(____this_19) -- 343
					end -- 343
				end -- 343
			end) -- 343
			refresh:addTo(root) -- 343
			local border = DrawNode() -- 344
			border.renderOrder = 15001 -- 344
			border:drawPolygon( -- 345
				roundedVerts( -- 345
					0, -- 345
					6, -- 345
					76, -- 345
					32, -- 345
					16 -- 345
				), -- 345
				Color(0), -- 345
				goTheme.borderWidth / 2, -- 345
				Color(goTheme.border) -- 345
			) -- 345
			border:addTo(refresh) -- 345
			addLabel( -- 346
				refresh, -- 346
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 346
				12, -- 346
				props.refreshing and goTheme.muted or goTheme.brand, -- 347
				38, -- 347
				22, -- 347
				Vec2(0.5, 0.5) -- 347
			) -- 347
			local status = addLabel( -- 348
				root, -- 348
				"", -- 348
				11, -- 348
				goTheme.muted, -- 348
				104, -- 348
				32 -- 348
			) -- 348
			status.tag = "mobile-project-index-refresh-status" -- 349
			local function update(message) -- 350
				status.text = ellipsize( -- 350
					(string.gsub(message ~= "" and message or hint, "[\r\n]+", " ")), -- 350
					math.max( -- 350
						4, -- 350
						math.floor((props.width - 120) / 11) -- 350
					) -- 350
				) -- 350
			end -- 350
			update(props.refreshStatus or "") -- 351
			local ____this_21 -- 351
			____this_21 = props -- 351
			local ____opt_20 = ____this_21.onStatusReady -- 351
			if ____opt_20 ~= nil then -- 351
				____opt_20(____this_21, update) -- 351
			end -- 351
		else -- 351
			addLabel( -- 352
				root, -- 352
				hint, -- 352
				9, -- 352
				goTheme.muted, -- 352
				props.width / 2, -- 352
				footerHeight / 2, -- 352
				Vec2(0.5, 0.5) -- 352
			) -- 352
		end -- 352
		local function moveSelection(delta) -- 353
			if #flat == 0 then -- 353
				return -- 354
			end -- 354
			selectedIndex = math.max( -- 355
				0, -- 355
				math.min(#flat - 1, selectedIndex + delta) -- 355
			) -- 355
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 356
			selectGroup(flat[selectedIndex + 1].groupIndex, false) -- 357
			selectGamepadNode( -- 358
				root, -- 358
				rowTag(selectedIndex) -- 358
			) -- 358
		end -- 353
		local gamepadOptions = { -- 360
			initialTag = #flat > 0 and rowTag(selectedIndex) or "mobile-project-index-back", -- 361
			onBack = function() return props:onClose() end, -- 362
			onScroll = function(amount) return scrollToOffset(scroll.offset.y + amount) end, -- 363
			onButton = function(button) -- 364
				if showTags and button == "y" then -- 364
					openFilter() -- 365
					return true -- 365
				end -- 365
				if button == "x" and canRefresh then -- 365
					if not props.refreshing then -- 365
						local ____this_23 -- 365
						____this_23 = props -- 366
						local ____opt_22 = ____this_23.onRefresh -- 366
						if ____opt_22 ~= nil then -- 366
							____opt_22(____this_23) -- 366
						end -- 366
					end -- 366
					return true -- 366
				end -- 366
				if button == "dpup" then -- 366
					moveSelection(-1) -- 367
					return true -- 367
				end -- 367
				if button == "dpdown" then -- 367
					moveSelection(1) -- 368
					return true -- 368
				end -- 368
				if button == "dpleft" or button == "dpright" then -- 368
					local nextGroup = math.max( -- 370
						0, -- 370
						math.min(#groups - 1, activeGroup + (button == "dpright" and 1 or -1)) -- 370
					) -- 370
					if #groups > 0 then -- 370
						selectedIndex = groupFirstRows[nextGroup + 1] -- 371
						moveSelection(0) -- 371
					end -- 371
					return true -- 372
				end -- 372
				if button == "a" and flat[selectedIndex + 1] then -- 372
					props:onSelect(flat[selectedIndex + 1].entry) -- 374
					return true -- 374
				end -- 374
				return false -- 375
			end -- 364
		} -- 364
		root:schedule(function() -- 380
			attachGamepad(root, gamepadOptions) -- 380
			return true -- 380
		end) -- 380
		return root -- 381
	end -- 82
	return React.createElement("custom-node", { -- 383
		tag = "mobile-project-index-container", -- 383
		x = props.x, -- 383
		y = props.y, -- 383
		width = props.width, -- 383
		height = props.height, -- 383
		order = 15000, -- 383
		renderOrder = 15000, -- 383
		onCreate = onCreate -- 383
	}) -- 383
end -- 56
return ____exports -- 56