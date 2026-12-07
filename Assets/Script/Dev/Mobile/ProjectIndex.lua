-- [tsx]: ProjectIndex.tsx
local ____lualib = require("lualib_bundle") -- 1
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
local headerHeight = 72 -- 11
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
	local function onCreate() -- 74
		local root = Node() -- 75
		root.tag = "mobile-project-index" -- 76
		root.anchor = Vec2.zero -- 77
		root.size = Size(props.width, props.height) -- 78
		root.renderGroup = true -- 79
		root.renderOrder = 15000 -- 80
		root.touchEnabled = true -- 81
		root.swallowTouches = true -- 82
		local discover = props.kind == "discover" -- 83
		local canRefresh = discover and props.onRefresh ~= nil -- 84
		local footerHeight = canRefresh and 64 or 36 -- 85
		addLabel( -- 86
			root, -- 86
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 86
			18, -- 86
			goTheme.text, -- 86
			16, -- 87
			props.height - 34 -- 87
		) -- 87
		local back = Node() -- 88
		back.tag = "mobile-project-index-back" -- 88
		back.anchor = Vec2.zero -- 88
		back.position = Vec2(props.width - 96, props.height - 62) -- 89
		back.size = Size(80, 44) -- 89
		back.touchEnabled = true -- 89
		back.swallowTouches = true -- 89
		local backIcon = toNode(GoIcon({name = "next", x = 68, y = 13, size = 18})) -- 90
		if backIcon then -- 90
			back:addChild(backIcon) -- 91
		end -- 91
		pressFeedback(back) -- 92
		back:onTapped(props.onClose) -- 93
		back:addTo(root) -- 93
		addLabel( -- 94
			back, -- 94
			props.zh and "返回" or "Back", -- 94
			14, -- 94
			goTheme.brand, -- 94
			60, -- 94
			22, -- 94
			Vec2(1, 0.5) -- 94
		) -- 94
		local groups = groupFeedProjects(props.entries, props.sortCache) -- 96
		local listX = railWidth + 8 -- 97
		local listWidth = math.max(40, props.width - listX - 14) -- 98
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 99
		local scroll = ScrollArea({ -- 100
			width = listWidth, -- 100
			height = listHeight, -- 100
			paddingX = 0, -- 100
			paddingY = 28, -- 100
			scrollBar = false -- 100
		}) -- 100
		scroll.tag = "mobile-project-index-scroll" -- 101
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 101
		scroll:addTo(root) -- 101
		local flat = {} -- 102
		local groupOffsets = {} -- 103
		local groupFirstRows = {} -- 104
		local function isCurrent(entry) -- 105
			local ____temp_4 = entry == props.current -- 105
			if not ____temp_4 then -- 105
				local ____temp_3 = entry.fileName ~= nil -- 106
				if ____temp_3 then -- 106
					local ____entry_fileName_2 = entry.fileName -- 106
					local ____opt_0 = props.current -- 106
					____temp_3 = ____entry_fileName_2 == (____opt_0 and ____opt_0.fileName) -- 106
				end -- 106
				____temp_4 = ____temp_3 -- 105
			end -- 105
			local ____temp_4_9 = ____temp_4 -- 105
			if not ____temp_4_9 then -- 105
				local ____temp_8 = entry.workDir ~= nil -- 107
				if ____temp_8 then -- 107
					local ____entry_workDir_7 = entry.workDir -- 107
					local ____opt_5 = props.current -- 107
					____temp_8 = ____entry_workDir_7 == (____opt_5 and ____opt_5.workDir) -- 107
				end -- 107
				____temp_4_9 = ____temp_8 -- 105
			end -- 105
			return ____temp_4_9 -- 105
		end -- 105
		local total = 0 -- 108
		do -- 108
			local groupIndex = 0 -- 109
			while groupIndex < #groups do -- 109
				local group = groups[groupIndex + 1] -- 110
				groupOffsets[#groupOffsets + 1] = total -- 111
				groupFirstRows[#groupFirstRows + 1] = #flat -- 112
				local heading = Node() -- 113
				heading.tag = "mobile-project-index-group-" .. group.key -- 113
				heading.anchor = Vec2(0, 1) -- 114
				heading.position = Vec2(0, listHeight - total) -- 114
				heading.size = Size(listWidth, groupHeight) -- 115
				heading:addTo(scroll.view) -- 115
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 116
				local headingBg = DrawNode() -- 117
				headingBg:drawSegment( -- 118
					Vec2(38, 18), -- 118
					Vec2(listWidth - 4, 18), -- 118
					0.5, -- 118
					Color(goTheme.border) -- 118
				) -- 118
				headingBg:addTo(heading) -- 119
				addLabel( -- 120
					heading, -- 120
					groupTitle, -- 120
					12, -- 120
					goTheme.brand, -- 120
					8, -- 120
					18 -- 120
				) -- 120
				total = total + groupHeight -- 121
				for ____, entry in ipairs(group.entries) do -- 122
					flat[#flat + 1] = {entry = entry, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 123
					total = total + rowHeight -- 124
				end -- 124
				groupIndex = groupIndex + 1 -- 109
			end -- 109
		end -- 109
		local function rowTag(index) -- 127
			return "mobile-project-index-entry-" .. tostring(index) -- 127
		end -- 127
		local titleLimit = math.max( -- 128
			8, -- 128
			math.floor((listWidth - 54) / 9) -- 128
		) -- 128
		local function mountRow(index, offset) -- 129
			local ____flat_index_10 = flat[index + 1] -- 130
			local entry = ____flat_index_10.entry -- 130
			local centerFromTop = ____flat_index_10.centerFromTop -- 130
			local top = listHeight + offset - centerFromTop + rowHeight / 2 -- 131
			local row = Node() -- 132
			row.tag = rowTag(index) -- 132
			row.anchor = Vec2(0, 1) -- 132
			row.position = Vec2(0, top) -- 133
			row.size = Size(listWidth, rowHeight) -- 133
			row.visible = top >= 0 and top - rowHeight <= listHeight -- 134
			pressFeedback(row) -- 135
			row.touchEnabled = true -- 135
			row.swallowTouches = true -- 135
			row:onTapped(function() return props:onSelect(entry) end) -- 136
			row:addTo(scroll.view) -- 136
			local selected = isCurrent(entry) -- 137
			local rowBg = DrawNode() -- 138
			rowBg:drawSegment( -- 139
				Vec2(8, 1), -- 139
				Vec2(listWidth - 8, 1), -- 139
				0.5, -- 139
				Color(goTheme.border) -- 139
			) -- 139
			if selected then -- 139
				rowBg:drawSegment( -- 140
					Vec2(5, 13), -- 140
					Vec2(5, rowHeight - 13), -- 140
					1.5, -- 140
					Color(goTheme.brand) -- 140
				) -- 140
			end -- 140
			rowBg:addTo(row) -- 141
			addLabel( -- 142
				row, -- 142
				ellipsize(entry.title, titleLimit), -- 142
				14, -- 142
				selected and goTheme.brand or goTheme.text, -- 143
				16, -- 143
				rowHeight / 2 -- 143
			) -- 143
			return row -- 144
		end -- 129
		local function firstRowAtOrAfter(y) -- 146
			local first = 0 -- 147
			local last = #flat -- 148
			while first < last do -- 148
				local middle = math.floor((first + last) / 2) -- 150
				if flat[middle + 1].centerFromTop < y then -- 150
					first = middle + 1 -- 151
				else -- 151
					last = middle -- 152
				end -- 152
			end -- 152
			return first -- 154
		end -- 146
		local mountedRows = {} -- 156
		local mountedFirst = 0 -- 157
		local mountedEnd = 0 -- 158
		local function updateRows(offset) -- 159
			local first = firstRowAtOrAfter(offset - rowBuffer) -- 160
			local ____end = firstRowAtOrAfter(offset + listHeight + rowBuffer) -- 161
			if first == mountedFirst and ____end == mountedEnd then -- 161
				return -- 162
			end -- 162
			do -- 162
				local i = mountedFirst -- 163
				while i < mountedEnd do -- 163
					do -- 163
						if i >= first and i < ____end then -- 163
							goto __continue29 -- 164
						end -- 164
						local ____opt_11 = mountedRows[i] -- 164
						if ____opt_11 ~= nil then -- 164
							____opt_11:removeFromParent(true) -- 165
						end -- 165
						mountedRows[i] = nil -- 166
					end -- 166
					::__continue29:: -- 166
					i = i + 1 -- 163
				end -- 163
			end -- 163
			do -- 163
				local i = first -- 168
				while i < ____end do -- 168
					if i < mountedFirst or i >= mountedEnd then -- 168
						mountedRows[i] = mountRow(i, offset) -- 169
					end -- 169
					i = i + 1 -- 168
				end -- 168
			end -- 168
			mountedFirst = first -- 171
			mountedEnd = ____end -- 172
		end -- 159
		if #groups == 0 then -- 159
			addLabel( -- 175
				scroll.view, -- 175
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 175
				14, -- 175
				goTheme.muted, -- 175
				listWidth / 2, -- 176
				listHeight / 2, -- 176
				Vec2(0.5, 0.5) -- 176
			) -- 176
		end -- 176
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 178
		local function maxOffset() -- 179
			return math.max(0, total - listHeight) -- 179
		end -- 179
		local function scrollToOffset(offset) -- 180
			scroll:unschedule() -- 181
			scroll:scrollTo(Vec2( -- 182
				0, -- 182
				math.max( -- 182
					0, -- 182
					math.min( -- 182
						maxOffset(), -- 182
						offset -- 182
					) -- 182
				) -- 182
			)) -- 182
		end -- 180
		local selectedIndex = math.max( -- 184
			0, -- 184
			__TS__ArrayFindIndex( -- 184
				flat, -- 184
				function(____, item) return isCurrent(item.entry) end -- 184
			) -- 184
		) -- 184
		local popup = Node() -- 186
		popup.visible = false -- 186
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 186
		popup:addTo(root) -- 186
		local popupShape = DrawNode() -- 187
		popupShape:drawPolygon( -- 188
			roundedVerts( -- 188
				-28, -- 188
				-28, -- 188
				56, -- 188
				56, -- 188
				16 -- 188
			), -- 188
			Color(goTheme.panel), -- 188
			goTheme.borderWidth / 2, -- 188
			Color(goTheme.border) -- 188
		) -- 188
		popupShape:addTo(popup) -- 188
		local popupLabel = addLabel( -- 189
			popup, -- 189
			"", -- 189
			18, -- 189
			goTheme.brand, -- 189
			0, -- 189
			0, -- 189
			Vec2(0.5, 0.5) -- 189
		) -- 189
		popupLabel.tag = "mobile-project-index-popup-label" -- 190
		local rail = Node() -- 191
		rail.tag = "mobile-project-index-rail" -- 191
		rail.anchor = Vec2.zero -- 191
		rail.position = Vec2(0, footerHeight) -- 192
		rail.size = Size(railWidth, listHeight) -- 192
		rail.touchEnabled = #groups > 0 -- 193
		rail.swallowTouches = true -- 193
		rail:addTo(root) -- 193
		local railLabels = {} -- 194
		do -- 194
			local i = 0 -- 195
			while i < #groups do -- 195
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 196
				railLabels[#railLabels + 1] = addLabel( -- 197
					rail, -- 197
					groups[i + 1].key, -- 197
					#groups > 20 and 9 or 11, -- 197
					goTheme.muted, -- 197
					railWidth / 2, -- 197
					y, -- 197
					Vec2(0.5, 0.5) -- 197
				) -- 197
				i = i + 1 -- 195
			end -- 195
		end -- 195
		local ____opt_13 = flat[selectedIndex + 1] -- 195
		local activeGroup = ____opt_13 and ____opt_13.groupIndex or 0 -- 199
		local function selectGroup(groupIndex, showPopup) -- 200
			if #groups == 0 then -- 200
				return -- 201
			end -- 201
			activeGroup = math.max( -- 202
				0, -- 202
				math.min(#groups - 1, groupIndex) -- 202
			) -- 202
			do -- 202
				local i = 0 -- 203
				while i < #railLabels do -- 203
					railLabels[i + 1].color3 = Color3(i == activeGroup and goTheme.brand or goTheme.muted) -- 203
					i = i + 1 -- 203
				end -- 203
			end -- 203
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 204
			popup.visible = showPopup -- 205
		end -- 200
		selectGroup(activeGroup, false) -- 207
		scroll:slot( -- 208
			"Scrolled", -- 208
			function() -- 208
				local offset = scroll.offset.y -- 209
				updateRows(offset) -- 210
				local selected = flat[selectedIndex + 1] -- 211
				if selected == nil or selected.centerFromTop >= offset and selected.centerFromTop <= offset + listHeight then -- 211
					return -- 212
				end -- 212
				local nearest = selected.centerFromTop < offset and firstRowAtOrAfter(offset) or firstRowAtOrAfter(offset + listHeight) - 1 -- 213
				selectedIndex = math.max( -- 216
					0, -- 216
					math.min(#flat - 1, nearest) -- 216
				) -- 216
				selectGroup(flat[selectedIndex + 1].groupIndex, popup.visible) -- 217
				selectGamepadNode( -- 218
					root, -- 218
					rowTag(selectedIndex) -- 218
				) -- 218
			end -- 208
		) -- 208
		if flat[selectedIndex + 1] ~= nil then -- 208
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 220
		end -- 220
		local function jumpToGroup(worldLocation) -- 221
			if #groups == 0 then -- 221
				return -- 222
			end -- 222
			local point = rail:convertToNodeSpace(worldLocation) -- 223
			if point.x < 0 or point.x > railWidth or point.y < 0 or point.y > listHeight then -- 223
				popup.visible = false -- 225
				return -- 226
			end -- 226
			popup.y = footerHeight + math.max( -- 228
				32, -- 228
				math.min(listHeight - 32, point.y) -- 228
			) -- 228
			local groupIndex = math.min( -- 229
				#groups - 1, -- 229
				math.floor((listHeight - point.y) / listHeight * #groups) -- 229
			) -- 229
			selectedIndex = groupFirstRows[groupIndex + 1] -- 230
			selectGroup(groupIndex, true) -- 231
			scrollToOffset(groupOffsets[groupIndex + 1]) -- 232
			selectGamepadNode( -- 233
				root, -- 233
				rowTag(selectedIndex) -- 233
			) -- 233
		end -- 221
		rail:onTapBegan(function(touch) return jumpToGroup(touch.worldLocation) end) -- 235
		rail:onTapMoved(function(touch) -- 237
			if popup.visible then -- 237
				jumpToGroup(touch.worldLocation) -- 237
			end -- 237
		end) -- 237
		rail:onTapEnded(function() -- 238
			popup.visible = false -- 238
		end) -- 238
		root:onAppEvent(function(event) -- 239
			if event == "WindowFocusLost" or event == "WindowHidden" or event == "WillEnterBackground" or event == "DidEnterBackground" then -- 239
				popup.visible = false -- 241
			end -- 241
		end) -- 239
		local hint = props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 244
		if canRefresh then -- 244
			local refresh = Node() -- 246
			refresh.tag = "mobile-project-index-refresh" -- 246
			refresh.anchor = Vec2.zero -- 247
			refresh.position = Vec2(16, 10) -- 247
			refresh.size = Size(76, 44) -- 247
			refresh.touchEnabled = not props.refreshing -- 248
			refresh.swallowTouches = true -- 248
			pressFeedback(refresh) -- 249
			refresh:onTapped(function() -- 249
				if not props.refreshing then -- 249
					local ____this_16 -- 249
					____this_16 = props -- 249
					local ____opt_15 = ____this_16.onRefresh -- 249
					if ____opt_15 ~= nil then -- 249
						____opt_15(____this_16) -- 249
					end -- 249
				end -- 249
			end) -- 249
			refresh:addTo(root) -- 249
			local border = DrawNode() -- 250
			border.renderOrder = 15001 -- 250
			border:drawPolygon( -- 251
				roundedVerts( -- 251
					0, -- 251
					6, -- 251
					76, -- 251
					32, -- 251
					16 -- 251
				), -- 251
				Color(0), -- 251
				goTheme.borderWidth / 2, -- 251
				Color(goTheme.border) -- 251
			) -- 251
			border:addTo(refresh) -- 251
			addLabel( -- 252
				refresh, -- 252
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 252
				12, -- 252
				props.refreshing and goTheme.muted or goTheme.brand, -- 253
				38, -- 253
				22, -- 253
				Vec2(0.5, 0.5) -- 253
			) -- 253
			local status = addLabel( -- 254
				root, -- 254
				"", -- 254
				11, -- 254
				goTheme.muted, -- 254
				104, -- 254
				32 -- 254
			) -- 254
			status.tag = "mobile-project-index-refresh-status" -- 255
			local function update(message) -- 256
				status.text = ellipsize( -- 256
					(string.gsub(message ~= "" and message or hint, "[\r\n]+", " ")), -- 256
					math.max( -- 256
						4, -- 256
						math.floor((props.width - 120) / 11) -- 256
					) -- 256
				) -- 256
			end -- 256
			update(props.refreshStatus or "") -- 257
			local ____this_18 -- 257
			____this_18 = props -- 257
			local ____opt_17 = ____this_18.onStatusReady -- 257
			if ____opt_17 ~= nil then -- 257
				____opt_17(____this_18, update) -- 257
			end -- 257
		else -- 257
			addLabel( -- 258
				root, -- 258
				hint, -- 258
				9, -- 258
				goTheme.muted, -- 258
				props.width / 2, -- 258
				footerHeight / 2, -- 258
				Vec2(0.5, 0.5) -- 258
			) -- 258
		end -- 258
		local function moveSelection(delta) -- 259
			if #flat == 0 then -- 259
				return -- 260
			end -- 260
			selectedIndex = math.max( -- 261
				0, -- 261
				math.min(#flat - 1, selectedIndex + delta) -- 261
			) -- 261
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 262
			selectGroup(flat[selectedIndex + 1].groupIndex, false) -- 263
			selectGamepadNode( -- 264
				root, -- 264
				rowTag(selectedIndex) -- 264
			) -- 264
		end -- 259
		local gamepadOptions = { -- 266
			initialTag = #flat > 0 and rowTag(selectedIndex) or "mobile-project-index-back", -- 267
			onBack = function() return props:onClose() end, -- 268
			onScroll = function(amount) return scrollToOffset(scroll.offset.y + amount) end, -- 269
			onButton = function(button) -- 270
				if button == "x" and canRefresh then -- 270
					if not props.refreshing then -- 270
						local ____this_20 -- 270
						____this_20 = props -- 271
						local ____opt_19 = ____this_20.onRefresh -- 271
						if ____opt_19 ~= nil then -- 271
							____opt_19(____this_20) -- 271
						end -- 271
					end -- 271
					return true -- 271
				end -- 271
				if button == "dpup" then -- 271
					moveSelection(-1) -- 272
					return true -- 272
				end -- 272
				if button == "dpdown" then -- 272
					moveSelection(1) -- 273
					return true -- 273
				end -- 273
				if button == "dpleft" or button == "dpright" then -- 273
					local nextGroup = math.max( -- 275
						0, -- 275
						math.min(#groups - 1, activeGroup + (button == "dpright" and 1 or -1)) -- 275
					) -- 275
					if #groups > 0 then -- 275
						selectedIndex = groupFirstRows[nextGroup + 1] -- 276
						moveSelection(0) -- 276
					end -- 276
					return true -- 277
				end -- 277
				if button == "a" and flat[selectedIndex + 1] then -- 277
					props:onSelect(flat[selectedIndex + 1].entry) -- 279
					return true -- 279
				end -- 279
				return false -- 280
			end -- 270
		} -- 270
		root:schedule(function() -- 285
			attachGamepad(root, gamepadOptions) -- 285
			return true -- 285
		end) -- 285
		return root -- 286
	end -- 74
	return React.createElement("custom-node", { -- 288
		tag = "mobile-project-index-container", -- 288
		x = props.x, -- 288
		y = props.y, -- 288
		width = props.width, -- 288
		height = props.height, -- 288
		order = 15000, -- 288
		renderOrder = 15000, -- 288
		onCreate = onCreate -- 288
	}) -- 288
end -- 56
return ____exports -- 56