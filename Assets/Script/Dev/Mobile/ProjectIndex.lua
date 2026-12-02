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
local function ellipsize(text, limit) -- 21
	local length = (utf8.len(text)) or 0 -- 22
	if length <= limit then -- 22
		return text -- 23
	end -- 23
	local stop = utf8.offset( -- 24
		text, -- 24
		math.max(2, limit) -- 24
	) or #text -- 24
	return string.sub(text, 1, stop - 1) .. "…" -- 25
end -- 21
local function addLabel(parent, text, size, color, x, y, anchor) -- 28
	if anchor == nil then -- 28
		anchor = Vec2(0, 0.5) -- 28
	end -- 28
	local label = Label(fontName, size, true) -- 29
	label.text = text -- 30
	label.color3 = Color3(color) -- 30
	label.position = Vec2(x, y) -- 30
	label.anchor = anchor -- 30
	label.renderOrder = 15002 -- 31
	label:addTo(parent) -- 32
	return label -- 33
end -- 28
local function roundedVerts(x, y, width, height, radius) -- 36
	local verts = {} -- 37
	local r = math.max( -- 38
		0, -- 38
		math.min(radius, width / 2, height / 2) -- 38
	) -- 38
	local corners = {{x = x + width - r, y = y + r, start = -math.pi / 2}, {x = x + width - r, y = y + height - r, start = 0}, {x = x + r, y = y + height - r, start = math.pi / 2}, {x = x + r, y = y + r, start = math.pi}} -- 39
	for ____, corner in ipairs(corners) do -- 45
		do -- 45
			local step = 0 -- 46
			while step <= 6 do -- 46
				local angle = corner.start + step * math.pi / 12 -- 47
				verts[#verts + 1] = Vec2( -- 48
					corner.x + math.cos(angle) * r, -- 48
					corner.y + math.sin(angle) * r -- 48
				) -- 48
				step = step + 1 -- 46
			end -- 46
		end -- 46
	end -- 46
	return verts -- 51
end -- 36
function ____exports.ProjectIndex(props) -- 54
	local function onCreate() -- 71
		local root = Node() -- 72
		root.tag = "mobile-project-index" -- 73
		root.anchor = Vec2.zero -- 74
		root.size = Size(props.width, props.height) -- 75
		root.renderGroup = true -- 76
		root.renderOrder = 15000 -- 77
		root.touchEnabled = true -- 78
		root.swallowTouches = true -- 79
		local discover = props.kind == "discover" -- 80
		local canRefresh = discover and props.onRefresh ~= nil -- 81
		local footerHeight = canRefresh and 64 or 36 -- 82
		addLabel( -- 83
			root, -- 83
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 83
			18, -- 83
			goTheme.text, -- 83
			16, -- 84
			props.height - 34 -- 84
		) -- 84
		local back = Node() -- 85
		back.tag = "mobile-project-index-back" -- 85
		back.anchor = Vec2.zero -- 85
		back.position = Vec2(props.width - 96, props.height - 62) -- 86
		back.size = Size(80, 44) -- 86
		back.touchEnabled = true -- 86
		back.swallowTouches = true -- 86
		local backIcon = toNode(GoIcon({name = "next", x = 68, y = 13, size = 18})) -- 87
		if backIcon then -- 87
			back:addChild(backIcon) -- 88
		end -- 88
		pressFeedback(back) -- 89
		back:onTapped(props.onClose) -- 90
		back:addTo(root) -- 90
		addLabel( -- 91
			back, -- 91
			props.zh and "返回" or "Back", -- 91
			14, -- 91
			goTheme.brand, -- 91
			60, -- 91
			22, -- 91
			Vec2(1, 0.5) -- 91
		) -- 91
		local groups = groupFeedProjects(props.entries) -- 93
		local listX = railWidth + 8 -- 94
		local listWidth = math.max(40, props.width - listX - 14) -- 95
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 96
		local scroll = ScrollArea({ -- 97
			width = listWidth, -- 97
			height = listHeight, -- 97
			paddingX = 0, -- 97
			paddingY = 28, -- 97
			scrollBar = false -- 97
		}) -- 97
		scroll.tag = "mobile-project-index-scroll" -- 98
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 98
		scroll:addTo(root) -- 98
		local flat = {} -- 99
		local groupOffsets = {} -- 100
		local total = 0 -- 101
		do -- 101
			local groupIndex = 0 -- 102
			while groupIndex < #groups do -- 102
				local group = groups[groupIndex + 1] -- 103
				groupOffsets[#groupOffsets + 1] = total -- 104
				local heading = Node() -- 105
				heading.tag = "mobile-project-index-group-" .. group.key -- 105
				heading.anchor = Vec2(0, 1) -- 106
				heading.position = Vec2(0, listHeight - total) -- 106
				heading.size = Size(listWidth, groupHeight) -- 107
				heading:addTo(scroll.view) -- 107
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 108
				local headingBg = DrawNode() -- 109
				headingBg:drawSegment( -- 110
					Vec2(38, 18), -- 110
					Vec2(listWidth - 4, 18), -- 110
					0.5, -- 110
					Color(goTheme.border) -- 110
				) -- 110
				headingBg:addTo(heading) -- 111
				addLabel( -- 112
					heading, -- 112
					groupTitle, -- 112
					12, -- 112
					goTheme.brand, -- 112
					8, -- 112
					18 -- 112
				) -- 112
				total = total + groupHeight -- 113
				for ____, entry in ipairs(group.entries) do -- 114
					local row = Node() -- 115
					row.tag = "mobile-project-index-entry-" .. tostring(#flat) -- 115
					row.anchor = Vec2(0, 1) -- 115
					row.position = Vec2(0, listHeight - total) -- 116
					row.size = Size(listWidth, rowHeight) -- 116
					pressFeedback(row) -- 117
					row.touchEnabled = true -- 117
					row.swallowTouches = true -- 117
					row:onTapped(function() return props:onSelect(entry) end) -- 117
					row:addTo(scroll.view) -- 117
					local ____temp_4 = entry == props.current -- 118
					if not ____temp_4 then -- 118
						local ____temp_3 = entry.fileName ~= nil -- 118
						if ____temp_3 then -- 118
							local ____entry_fileName_2 = entry.fileName -- 118
							local ____opt_0 = props.current -- 118
							____temp_3 = ____entry_fileName_2 == (____opt_0 and ____opt_0.fileName) -- 118
						end -- 118
						____temp_4 = ____temp_3 -- 118
					end -- 118
					local ____temp_4_9 = ____temp_4 -- 118
					if not ____temp_4_9 then -- 118
						local ____temp_8 = entry.workDir ~= nil -- 119
						if ____temp_8 then -- 119
							local ____entry_workDir_7 = entry.workDir -- 119
							local ____opt_5 = props.current -- 119
							____temp_8 = ____entry_workDir_7 == (____opt_5 and ____opt_5.workDir) -- 119
						end -- 119
						____temp_4_9 = ____temp_8 -- 118
					end -- 118
					local selected = ____temp_4_9 -- 118
					local rowBg = DrawNode() -- 120
					rowBg:drawSegment( -- 121
						Vec2(8, 1), -- 121
						Vec2(listWidth - 8, 1), -- 121
						0.5, -- 121
						Color(goTheme.border) -- 121
					) -- 121
					if selected then -- 121
						rowBg:drawSegment( -- 122
							Vec2(5, 13), -- 122
							Vec2(5, rowHeight - 13), -- 122
							1.5, -- 122
							Color(goTheme.brand) -- 122
						) -- 122
					end -- 122
					rowBg:addTo(row) -- 123
					addLabel( -- 124
						row, -- 124
						ellipsize( -- 124
							entry.title, -- 124
							math.max( -- 124
								8, -- 124
								math.floor((listWidth - 54) / 9) -- 124
							) -- 124
						), -- 124
						14, -- 124
						selected and goTheme.brand or goTheme.text, -- 125
						16, -- 125
						rowHeight / 2 -- 125
					) -- 125
					flat[#flat + 1] = {entry = entry, node = row, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 126
					total = total + rowHeight -- 127
				end -- 127
				groupIndex = groupIndex + 1 -- 102
			end -- 102
		end -- 102
		if #groups == 0 then -- 102
			addLabel( -- 131
				scroll.view, -- 131
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 131
				14, -- 131
				goTheme.muted, -- 131
				listWidth / 2, -- 132
				listHeight / 2, -- 132
				Vec2(0.5, 0.5) -- 132
			) -- 132
		end -- 132
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 134
		local function maxOffset() -- 135
			return math.max(0, total - listHeight) -- 135
		end -- 135
		local function scrollTo(centerFromTop) -- 136
			scroll:unschedule() -- 137
			scroll.offset = Vec2( -- 137
				0, -- 137
				math.max( -- 137
					0, -- 137
					math.min( -- 137
						maxOffset(), -- 137
						centerFromTop - listHeight / 2 -- 137
					) -- 137
				) -- 137
			) -- 137
			scroll.view:moveAndCullItems(Vec2.zero) -- 138
		end -- 136
		local selectedIndex = math.max( -- 140
			0, -- 140
			__TS__ArrayFindIndex( -- 140
				flat, -- 140
				function(____, item) -- 140
					local ____temp_14 = item.entry == props.current -- 140
					if not ____temp_14 then -- 140
						local ____temp_13 = item.entry.fileName ~= nil -- 141
						if ____temp_13 then -- 141
							local ____item_entry_fileName_12 = item.entry.fileName -- 141
							local ____opt_10 = props.current -- 141
							____temp_13 = ____item_entry_fileName_12 == (____opt_10 and ____opt_10.fileName) -- 141
						end -- 141
						____temp_14 = ____temp_13 -- 140
					end -- 140
					local ____temp_14_19 = ____temp_14 -- 140
					if not ____temp_14_19 then -- 140
						local ____temp_18 = item.entry.workDir ~= nil -- 142
						if ____temp_18 then -- 142
							local ____item_entry_workDir_17 = item.entry.workDir -- 142
							local ____opt_15 = props.current -- 142
							____temp_18 = ____item_entry_workDir_17 == (____opt_15 and ____opt_15.workDir) -- 142
						end -- 142
						____temp_14_19 = ____temp_18 -- 140
					end -- 140
					return ____temp_14_19 -- 140
				end -- 140
			) -- 140
		) -- 140
		if flat[selectedIndex + 1] ~= nil then -- 140
			scrollTo(flat[selectedIndex + 1].centerFromTop) -- 143
		end -- 143
		local popup = Node() -- 145
		popup.visible = false -- 145
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 145
		popup:addTo(root) -- 145
		local popupShape = DrawNode() -- 146
		popupShape:drawPolygon( -- 147
			roundedVerts( -- 147
				-28, -- 147
				-28, -- 147
				56, -- 147
				56, -- 147
				16 -- 147
			), -- 147
			Color(goTheme.panel), -- 147
			goTheme.borderWidth / 2, -- 147
			Color(goTheme.border) -- 147
		) -- 147
		popupShape:addTo(popup) -- 147
		local popupLabel = addLabel( -- 148
			popup, -- 148
			"", -- 148
			18, -- 148
			goTheme.brand, -- 148
			0, -- 148
			0, -- 148
			Vec2(0.5, 0.5) -- 148
		) -- 148
		popupLabel.tag = "mobile-project-index-popup-label" -- 149
		local rail = Node() -- 150
		rail.tag = "mobile-project-index-rail" -- 150
		rail.anchor = Vec2.zero -- 150
		rail.position = Vec2(0, footerHeight) -- 151
		rail.size = Size(railWidth, listHeight) -- 151
		rail.touchEnabled = #groups > 0 -- 152
		rail.swallowTouches = true -- 152
		rail:addTo(root) -- 152
		local railLabels = {} -- 153
		do -- 153
			local i = 0 -- 154
			while i < #groups do -- 154
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 155
				railLabels[#railLabels + 1] = addLabel( -- 156
					rail, -- 156
					groups[i + 1].key, -- 156
					#groups > 20 and 9 or 11, -- 156
					goTheme.muted, -- 156
					railWidth / 2, -- 156
					y, -- 156
					Vec2(0.5, 0.5) -- 156
				) -- 156
				i = i + 1 -- 154
			end -- 154
		end -- 154
		local ____opt_20 = flat[selectedIndex + 1] -- 154
		local activeGroup = ____opt_20 and ____opt_20.groupIndex or 0 -- 158
		local function selectGroup(groupIndex, showPopup, jump) -- 159
			if jump == nil then -- 159
				jump = true -- 159
			end -- 159
			if #groups == 0 then -- 159
				return -- 160
			end -- 160
			activeGroup = math.max( -- 161
				0, -- 161
				math.min(#groups - 1, groupIndex) -- 161
			) -- 161
			if jump then -- 161
				scroll:unschedule() -- 163
				scroll.offset = Vec2( -- 163
					0, -- 163
					math.max( -- 163
						0, -- 163
						math.min( -- 163
							maxOffset(), -- 163
							groupOffsets[activeGroup + 1] -- 163
						) -- 163
					) -- 163
				) -- 163
				scroll.view:moveAndCullItems(Vec2.zero) -- 164
			end -- 164
			do -- 164
				local i = 0 -- 166
				while i < #railLabels do -- 166
					railLabels[i + 1].color3 = Color3(i == activeGroup and goTheme.brand or goTheme.muted) -- 166
					i = i + 1 -- 166
				end -- 166
			end -- 166
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 167
			popup.visible = showPopup -- 168
		end -- 159
		selectGroup(activeGroup, false, false) -- 170
		local function groupAt(worldLocation) -- 171
			if #groups == 0 then -- 171
				return 0 -- 172
			end -- 172
			local point = rail:convertToNodeSpace(worldLocation) -- 173
			popup.y = footerHeight + math.max( -- 174
				32, -- 174
				math.min(listHeight - 32, point.y) -- 174
			) -- 174
			return math.max( -- 175
				0, -- 175
				math.min( -- 175
					#groups - 1, -- 175
					math.floor((listHeight - point.y) / listHeight * #groups) -- 175
				) -- 175
			) -- 175
		end -- 171
		rail:onTapBegan(function(touch) return selectGroup( -- 177
			groupAt(touch.worldLocation), -- 177
			true -- 177
		) end) -- 177
		rail:onTapMoved(function(touch) return selectGroup( -- 178
			groupAt(touch.worldLocation), -- 178
			true -- 178
		) end) -- 178
		rail:onTapEnded(function() -- 179
			popup.visible = false -- 179
		end) -- 179
		local hint = props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 181
		if canRefresh then -- 181
			local refresh = Node() -- 183
			refresh.tag = "mobile-project-index-refresh" -- 183
			refresh.anchor = Vec2.zero -- 184
			refresh.position = Vec2(16, 10) -- 184
			refresh.size = Size(76, 44) -- 184
			refresh.touchEnabled = not props.refreshing -- 185
			refresh.swallowTouches = true -- 185
			pressFeedback(refresh) -- 186
			refresh:onTapped(function() -- 186
				if not props.refreshing then -- 186
					local ____this_23 -- 186
					____this_23 = props -- 186
					local ____opt_22 = ____this_23.onRefresh -- 186
					if ____opt_22 ~= nil then -- 186
						____opt_22(____this_23) -- 186
					end -- 186
				end -- 186
			end) -- 186
			refresh:addTo(root) -- 186
			local border = DrawNode() -- 187
			border.renderOrder = 15001 -- 187
			border:drawPolygon( -- 188
				roundedVerts( -- 188
					0, -- 188
					6, -- 188
					76, -- 188
					32, -- 188
					16 -- 188
				), -- 188
				Color(0), -- 188
				goTheme.borderWidth / 2, -- 188
				Color(goTheme.border) -- 188
			) -- 188
			border:addTo(refresh) -- 188
			addLabel( -- 189
				refresh, -- 189
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 189
				12, -- 189
				props.refreshing and goTheme.muted or goTheme.brand, -- 190
				38, -- 190
				22, -- 190
				Vec2(0.5, 0.5) -- 190
			) -- 190
			local status = addLabel( -- 191
				root, -- 191
				"", -- 191
				11, -- 191
				goTheme.muted, -- 191
				104, -- 191
				32 -- 191
			) -- 191
			status.tag = "mobile-project-index-refresh-status" -- 192
			local function update(message) -- 193
				status.text = ellipsize( -- 193
					(string.gsub(message ~= "" and message or hint, "[\r\n]+", " ")), -- 193
					math.max( -- 193
						4, -- 193
						math.floor((props.width - 120) / 11) -- 193
					) -- 193
				) -- 193
			end -- 193
			update(props.refreshStatus or "") -- 194
			local ____this_25 -- 194
			____this_25 = props -- 194
			local ____opt_24 = ____this_25.onStatusReady -- 194
			if ____opt_24 ~= nil then -- 194
				____opt_24(____this_25, update) -- 194
			end -- 194
		else -- 194
			addLabel( -- 195
				root, -- 195
				hint, -- 195
				9, -- 195
				goTheme.muted, -- 195
				props.width / 2, -- 195
				footerHeight / 2, -- 195
				Vec2(0.5, 0.5) -- 195
			) -- 195
		end -- 195
		local function moveSelection(delta) -- 196
			if #flat == 0 then -- 196
				return -- 197
			end -- 197
			selectedIndex = math.max( -- 198
				0, -- 198
				math.min(#flat - 1, selectedIndex + delta) -- 198
			) -- 198
			activeGroup = flat[selectedIndex + 1].groupIndex -- 199
			scrollTo(flat[selectedIndex + 1].centerFromTop) -- 199
			selectGroup(activeGroup, false, false) -- 200
			selectGamepadNode(root, flat[selectedIndex + 1].node.tag) -- 200
		end -- 196
		local ____opt_26 = flat[selectedIndex + 1] -- 196
		local gamepadOptions = { -- 202
			initialTag = ____opt_26 and ____opt_26.node.tag or "mobile-project-index-back", -- 203
			onBack = function() return props:onClose() end, -- 204
			onScroll = function(amount) -- 205
				scroll:unschedule() -- 205
				scroll.offset = Vec2( -- 205
					0, -- 205
					math.max( -- 205
						0, -- 205
						math.min( -- 205
							maxOffset(), -- 205
							scroll.offset.y + amount -- 205
						) -- 205
					) -- 205
				) -- 205
				scroll.view:moveAndCullItems(Vec2.zero) -- 205
			end, -- 205
			onButton = function(button) -- 206
				if button == "x" and canRefresh then -- 206
					if not props.refreshing then -- 206
						local ____this_29 -- 206
						____this_29 = props -- 207
						local ____opt_28 = ____this_29.onRefresh -- 207
						if ____opt_28 ~= nil then -- 207
							____opt_28(____this_29) -- 207
						end -- 207
					end -- 207
					return true -- 207
				end -- 207
				if button == "dpup" then -- 207
					moveSelection(-1) -- 208
					return true -- 208
				end -- 208
				if button == "dpdown" then -- 208
					moveSelection(1) -- 209
					return true -- 209
				end -- 209
				if button == "dpleft" or button == "dpright" then -- 209
					local nextGroup = math.max( -- 211
						0, -- 211
						math.min(#groups - 1, activeGroup + (button == "dpright" and 1 or -1)) -- 211
					) -- 211
					local next = __TS__ArrayFindIndex( -- 212
						flat, -- 212
						function(____, item) return item.groupIndex == nextGroup end -- 212
					) -- 212
					if next >= 0 then -- 212
						selectedIndex = next -- 213
						moveSelection(0) -- 213
					end -- 213
					return true -- 214
				end -- 214
				if button == "a" and flat[selectedIndex + 1] then -- 214
					props:onSelect(flat[selectedIndex + 1].entry) -- 216
					return true -- 216
				end -- 216
				return false -- 217
			end -- 206
		} -- 206
		root:schedule(function() -- 222
			attachGamepad(root, gamepadOptions) -- 222
			return true -- 222
		end) -- 222
		return root -- 223
	end -- 71
	return React.createElement("custom-node", { -- 225
		tag = "mobile-project-index-container", -- 225
		x = props.x, -- 225
		y = props.y, -- 225
		width = props.width, -- 225
		height = props.height, -- 225
		order = 15000, -- 225
		renderOrder = 15000, -- 225
		onCreate = onCreate -- 225
	}) -- 225
end -- 54
return ____exports -- 54