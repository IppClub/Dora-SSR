-- [tsx]: ProjectIndex.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local ____Dora = require("Dora") -- 2
local Color = ____Dora.Color -- 2
local Color3 = ____Dora.Color3 -- 2
local DrawNode = ____Dora.DrawNode -- 2
local Label = ____Dora.Label -- 2
local Node = ____Dora.Node -- 2
local Size = ____Dora.Size -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 3
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 4
local attachGamepad = ____Gamepad.attachGamepad -- 4
local selectGamepadNode = ____Gamepad.selectGamepadNode -- 4
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 5
local groupFeedProjects = ____FeedModel.groupFeedProjects -- 5
local fontName = "sarasa-mono-sc-regular" -- 7
local headerHeight = 72 -- 8
local railWidth = 48 -- 9
local groupHeight = 36 -- 10
local rowHeight = 48 -- 11
local function ellipsize(text, limit) -- 18
	local length = (utf8.len(text)) or 0 -- 19
	if length <= limit then -- 19
		return text -- 20
	end -- 20
	local stop = utf8.offset( -- 21
		text, -- 21
		math.max(2, limit) -- 21
	) or #text -- 21
	return string.sub(text, 1, stop - 1) .. "…" -- 22
end -- 18
local function addLabel(parent, text, size, color, x, y, anchor) -- 25
	if anchor == nil then -- 25
		anchor = Vec2(0, 0.5) -- 25
	end -- 25
	local label = Label(fontName, size, true) -- 26
	label.text = text -- 27
	label.color3 = Color3(color) -- 27
	label.position = Vec2(x, y) -- 27
	label.anchor = anchor -- 27
	label.renderOrder = 15002 -- 28
	label:addTo(parent) -- 29
	return label -- 30
end -- 25
local function roundedVerts(x, y, width, height, radius) -- 33
	local verts = {} -- 34
	local r = math.max( -- 35
		0, -- 35
		math.min(radius, width / 2, height / 2) -- 35
	) -- 35
	local corners = {{x = x + width - r, y = y + r, start = -math.pi / 2}, {x = x + width - r, y = y + height - r, start = 0}, {x = x + r, y = y + height - r, start = math.pi / 2}, {x = x + r, y = y + r, start = math.pi}} -- 36
	for ____, corner in ipairs(corners) do -- 42
		do -- 42
			local step = 0 -- 43
			while step <= 6 do -- 43
				local angle = corner.start + step * math.pi / 12 -- 44
				verts[#verts + 1] = Vec2( -- 45
					corner.x + math.cos(angle) * r, -- 45
					corner.y + math.sin(angle) * r -- 45
				) -- 45
				step = step + 1 -- 43
			end -- 43
		end -- 43
	end -- 43
	return verts -- 48
end -- 33
function ____exports.ProjectIndex(props) -- 51
	local function onCreate() -- 68
		local root = Node() -- 69
		root.tag = "mobile-project-index" -- 70
		root.anchor = Vec2.zero -- 71
		root.size = Size(props.width, props.height) -- 72
		root.renderGroup = true -- 73
		root.renderOrder = 15000 -- 74
		root.touchEnabled = true -- 75
		root.swallowTouches = true -- 76
		local discover = props.kind == "discover" -- 77
		local canRefresh = discover and props.onRefresh ~= nil -- 78
		local footerHeight = canRefresh and 64 or 36 -- 79
		addLabel( -- 80
			root, -- 80
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 80
			18, -- 80
			4294242792, -- 80
			16, -- 81
			props.height - 34 -- 81
		) -- 81
		local back = Node() -- 82
		back.tag = "mobile-project-index-back" -- 82
		back.anchor = Vec2.zero -- 82
		back.position = Vec2(props.width - 96, props.height - 62) -- 83
		back.size = Size(80, 44) -- 83
		back.touchEnabled = true -- 83
		back.swallowTouches = true -- 83
		back:onTapped(props.onClose) -- 84
		back:addTo(root) -- 84
		addLabel( -- 85
			back, -- 85
			props.zh and "返回 ›" or "Back ›", -- 85
			18, -- 85
			4294954035, -- 85
			80, -- 85
			22, -- 85
			Vec2(1, 0.5) -- 85
		) -- 85
		local groups = groupFeedProjects(props.entries) -- 87
		local listX = railWidth + 8 -- 88
		local listWidth = math.max(40, props.width - listX - 14) -- 89
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 90
		local scroll = ScrollArea({ -- 91
			width = listWidth, -- 91
			height = listHeight, -- 91
			paddingX = 0, -- 91
			paddingY = 28, -- 91
			scrollBar = false -- 91
		}) -- 91
		scroll.tag = "mobile-project-index-scroll" -- 92
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 92
		scroll:addTo(root) -- 92
		local flat = {} -- 93
		local groupOffsets = {} -- 94
		local total = 0 -- 95
		do -- 95
			local groupIndex = 0 -- 96
			while groupIndex < #groups do -- 96
				local group = groups[groupIndex + 1] -- 97
				groupOffsets[#groupOffsets + 1] = total -- 98
				local heading = Node() -- 99
				heading.tag = "mobile-project-index-group-" .. group.key -- 99
				heading.anchor = Vec2(0, 1) -- 100
				heading.position = Vec2(0, listHeight - total) -- 100
				heading.size = Size(listWidth, groupHeight) -- 101
				heading:addTo(scroll.view) -- 101
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 102
				local headingBg = DrawNode() -- 103
				headingBg:drawSegment( -- 104
					Vec2(38, 18), -- 104
					Vec2(listWidth - 4, 18), -- 104
					0.5, -- 104
					Color(4281940797) -- 104
				) -- 104
				headingBg:addTo(heading) -- 105
				addLabel( -- 106
					heading, -- 106
					groupTitle, -- 106
					12, -- 106
					4294954035, -- 106
					8, -- 106
					18 -- 106
				) -- 106
				total = total + groupHeight -- 107
				for ____, entry in ipairs(group.entries) do -- 108
					local row = Node() -- 109
					row.tag = "mobile-project-index-entry-" .. tostring(#flat) -- 109
					row.anchor = Vec2(0, 1) -- 109
					row.position = Vec2(0, listHeight - total) -- 110
					row.size = Size(listWidth, rowHeight) -- 110
					row.touchEnabled = true -- 111
					row.swallowTouches = true -- 111
					row:onTapped(function() return props:onSelect(entry) end) -- 111
					row:addTo(scroll.view) -- 111
					local ____temp_4 = entry == props.current -- 112
					if not ____temp_4 then -- 112
						local ____temp_3 = entry.fileName ~= nil -- 112
						if ____temp_3 then -- 112
							local ____entry_fileName_2 = entry.fileName -- 112
							local ____opt_0 = props.current -- 112
							____temp_3 = ____entry_fileName_2 == (____opt_0 and ____opt_0.fileName) -- 112
						end -- 112
						____temp_4 = ____temp_3 -- 112
					end -- 112
					local ____temp_4_9 = ____temp_4 -- 112
					if not ____temp_4_9 then -- 112
						local ____temp_8 = entry.workDir ~= nil -- 113
						if ____temp_8 then -- 113
							local ____entry_workDir_7 = entry.workDir -- 113
							local ____opt_5 = props.current -- 113
							____temp_8 = ____entry_workDir_7 == (____opt_5 and ____opt_5.workDir) -- 113
						end -- 113
						____temp_4_9 = ____temp_8 -- 112
					end -- 112
					local selected = ____temp_4_9 -- 112
					local rowBg = DrawNode() -- 114
					rowBg:drawSegment( -- 115
						Vec2(8, 1), -- 115
						Vec2(listWidth - 8, 1), -- 115
						0.5, -- 115
						Color(4280888109) -- 115
					) -- 115
					if selected then -- 115
						rowBg:drawSegment( -- 116
							Vec2(5, 13), -- 116
							Vec2(5, rowHeight - 13), -- 116
							1.5, -- 116
							Color(4294954035) -- 116
						) -- 116
					end -- 116
					rowBg:addTo(row) -- 117
					addLabel( -- 118
						row, -- 118
						ellipsize( -- 118
							entry.title, -- 118
							math.max( -- 118
								8, -- 118
								math.floor((listWidth - 54) / 9) -- 118
							) -- 118
						), -- 118
						14, -- 118
						selected and 4294954035 or 4294242792, -- 119
						16, -- 119
						rowHeight / 2 -- 119
					) -- 119
					flat[#flat + 1] = {entry = entry, node = row, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 120
					total = total + rowHeight -- 121
				end -- 121
				groupIndex = groupIndex + 1 -- 96
			end -- 96
		end -- 96
		if #groups == 0 then -- 96
			addLabel( -- 125
				scroll.view, -- 125
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 125
				14, -- 125
				4286021260, -- 125
				listWidth / 2, -- 126
				listHeight / 2, -- 126
				Vec2(0.5, 0.5) -- 126
			) -- 126
		end -- 126
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 128
		local function maxOffset() -- 129
			return math.max(0, total - listHeight) -- 129
		end -- 129
		local function scrollTo(centerFromTop) -- 130
			scroll:unschedule() -- 131
			scroll.offset = Vec2( -- 131
				0, -- 131
				math.max( -- 131
					0, -- 131
					math.min( -- 131
						maxOffset(), -- 131
						centerFromTop - listHeight / 2 -- 131
					) -- 131
				) -- 131
			) -- 131
			scroll.view:moveAndCullItems(Vec2.zero) -- 132
		end -- 130
		local selectedIndex = math.max( -- 134
			0, -- 134
			__TS__ArrayFindIndex( -- 134
				flat, -- 134
				function(____, item) -- 134
					local ____temp_14 = item.entry == props.current -- 134
					if not ____temp_14 then -- 134
						local ____temp_13 = item.entry.fileName ~= nil -- 135
						if ____temp_13 then -- 135
							local ____item_entry_fileName_12 = item.entry.fileName -- 135
							local ____opt_10 = props.current -- 135
							____temp_13 = ____item_entry_fileName_12 == (____opt_10 and ____opt_10.fileName) -- 135
						end -- 135
						____temp_14 = ____temp_13 -- 134
					end -- 134
					local ____temp_14_19 = ____temp_14 -- 134
					if not ____temp_14_19 then -- 134
						local ____temp_18 = item.entry.workDir ~= nil -- 136
						if ____temp_18 then -- 136
							local ____item_entry_workDir_17 = item.entry.workDir -- 136
							local ____opt_15 = props.current -- 136
							____temp_18 = ____item_entry_workDir_17 == (____opt_15 and ____opt_15.workDir) -- 136
						end -- 136
						____temp_14_19 = ____temp_18 -- 134
					end -- 134
					return ____temp_14_19 -- 134
				end -- 134
			) -- 134
		) -- 134
		if flat[selectedIndex + 1] ~= nil then -- 134
			scrollTo(flat[selectedIndex + 1].centerFromTop) -- 137
		end -- 137
		local popup = Node() -- 139
		popup.visible = false -- 139
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 139
		popup:addTo(root) -- 139
		local popupShape = DrawNode() -- 140
		popupShape:drawPolygon( -- 141
			roundedVerts( -- 141
				-28, -- 141
				-28, -- 141
				56, -- 141
				56, -- 141
				16 -- 141
			), -- 141
			Color(4279966750), -- 141
			1, -- 141
			Color(4286606108) -- 141
		) -- 141
		popupShape:addTo(popup) -- 141
		local popupLabel = addLabel( -- 142
			popup, -- 142
			"", -- 142
			18, -- 142
			4294954035, -- 142
			0, -- 142
			0, -- 142
			Vec2(0.5, 0.5) -- 142
		) -- 142
		popupLabel.tag = "mobile-project-index-popup-label" -- 143
		local rail = Node() -- 144
		rail.tag = "mobile-project-index-rail" -- 144
		rail.anchor = Vec2.zero -- 144
		rail.position = Vec2(0, footerHeight) -- 145
		rail.size = Size(railWidth, listHeight) -- 145
		rail.touchEnabled = #groups > 0 -- 146
		rail.swallowTouches = true -- 146
		rail:addTo(root) -- 146
		local railLabels = {} -- 147
		do -- 147
			local i = 0 -- 148
			while i < #groups do -- 148
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 149
				railLabels[#railLabels + 1] = addLabel( -- 150
					rail, -- 150
					groups[i + 1].key, -- 150
					#groups > 20 and 9 or 11, -- 150
					4286021260, -- 150
					railWidth / 2, -- 150
					y, -- 150
					Vec2(0.5, 0.5) -- 150
				) -- 150
				i = i + 1 -- 148
			end -- 148
		end -- 148
		local ____opt_20 = flat[selectedIndex + 1] -- 148
		local activeGroup = ____opt_20 and ____opt_20.groupIndex or 0 -- 152
		local function selectGroup(groupIndex, showPopup, jump) -- 153
			if jump == nil then -- 153
				jump = true -- 153
			end -- 153
			if #groups == 0 then -- 153
				return -- 154
			end -- 154
			activeGroup = math.max( -- 155
				0, -- 155
				math.min(#groups - 1, groupIndex) -- 155
			) -- 155
			if jump then -- 155
				scroll:unschedule() -- 157
				scroll.offset = Vec2( -- 157
					0, -- 157
					math.max( -- 157
						0, -- 157
						math.min( -- 157
							maxOffset(), -- 157
							groupOffsets[activeGroup + 1] -- 157
						) -- 157
					) -- 157
				) -- 157
				scroll.view:moveAndCullItems(Vec2.zero) -- 158
			end -- 158
			do -- 158
				local i = 0 -- 160
				while i < #railLabels do -- 160
					railLabels[i + 1].color3 = Color3(i == activeGroup and 4294954035 or 7831180) -- 160
					i = i + 1 -- 160
				end -- 160
			end -- 160
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 161
			popup.visible = showPopup -- 162
		end -- 153
		selectGroup(activeGroup, false, false) -- 164
		local function groupAt(worldLocation) -- 165
			if #groups == 0 then -- 165
				return 0 -- 166
			end -- 166
			local point = rail:convertToNodeSpace(worldLocation) -- 167
			popup.y = footerHeight + math.max( -- 168
				32, -- 168
				math.min(listHeight - 32, point.y) -- 168
			) -- 168
			return math.max( -- 169
				0, -- 169
				math.min( -- 169
					#groups - 1, -- 169
					math.floor((listHeight - point.y) / listHeight * #groups) -- 169
				) -- 169
			) -- 169
		end -- 165
		rail:onTapBegan(function(touch) return selectGroup( -- 171
			groupAt(touch.worldLocation), -- 171
			true -- 171
		) end) -- 171
		rail:onTapMoved(function(touch) return selectGroup( -- 172
			groupAt(touch.worldLocation), -- 172
			true -- 172
		) end) -- 172
		rail:onTapEnded(function() -- 173
			popup.visible = false -- 173
		end) -- 173
		local hint = props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 175
		if canRefresh then -- 175
			local refresh = Node() -- 177
			refresh.tag = "mobile-project-index-refresh" -- 177
			refresh.anchor = Vec2.zero -- 178
			refresh.position = Vec2(16, 10) -- 178
			refresh.size = Size(76, 44) -- 178
			refresh.touchEnabled = not props.refreshing -- 179
			refresh.swallowTouches = true -- 179
			refresh:onTapped(function() -- 180
				if not props.refreshing then -- 180
					local ____this_23 -- 180
					____this_23 = props -- 180
					local ____opt_22 = ____this_23.onRefresh -- 180
					if ____opt_22 ~= nil then -- 180
						____opt_22(____this_23) -- 180
					end -- 180
				end -- 180
			end) -- 180
			refresh:addTo(root) -- 180
			local border = DrawNode() -- 181
			border.renderOrder = 15001 -- 181
			border:drawPolygon( -- 182
				roundedVerts( -- 182
					0, -- 182
					6, -- 182
					76, -- 182
					32, -- 182
					16 -- 182
				), -- 182
				Color(0), -- 182
				0.5, -- 182
				Color(props.refreshing and 4281940797 or 4286606108) -- 182
			) -- 182
			border:addTo(refresh) -- 182
			addLabel( -- 183
				refresh, -- 183
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 183
				12, -- 183
				props.refreshing and 4289245117 or 4294954035, -- 184
				38, -- 184
				22, -- 184
				Vec2(0.5, 0.5) -- 184
			) -- 184
			local status = addLabel( -- 185
				root, -- 185
				"", -- 185
				11, -- 185
				4289245117, -- 185
				104, -- 185
				32 -- 185
			) -- 185
			status.tag = "mobile-project-index-refresh-status" -- 186
			local function update(message) -- 187
				status.text = ellipsize( -- 187
					(string.gsub(message ~= "" and message or hint, "[\r\n]+", " ")), -- 187
					math.max( -- 187
						4, -- 187
						math.floor((props.width - 120) / 11) -- 187
					) -- 187
				) -- 187
			end -- 187
			update(props.refreshStatus or "") -- 188
			local ____this_25 -- 188
			____this_25 = props -- 188
			local ____opt_24 = ____this_25.onStatusReady -- 188
			if ____opt_24 ~= nil then -- 188
				____opt_24(____this_25, update) -- 188
			end -- 188
		else -- 188
			addLabel( -- 189
				root, -- 189
				hint, -- 189
				9, -- 189
				4286021260, -- 189
				props.width / 2, -- 189
				footerHeight / 2, -- 189
				Vec2(0.5, 0.5) -- 189
			) -- 189
		end -- 189
		local function moveSelection(delta) -- 190
			if #flat == 0 then -- 190
				return -- 191
			end -- 191
			selectedIndex = math.max( -- 192
				0, -- 192
				math.min(#flat - 1, selectedIndex + delta) -- 192
			) -- 192
			activeGroup = flat[selectedIndex + 1].groupIndex -- 193
			scrollTo(flat[selectedIndex + 1].centerFromTop) -- 193
			selectGroup(activeGroup, false, false) -- 194
			selectGamepadNode(root, flat[selectedIndex + 1].node.tag) -- 194
		end -- 190
		local ____opt_26 = flat[selectedIndex + 1] -- 190
		local gamepadOptions = { -- 196
			initialTag = ____opt_26 and ____opt_26.node.tag or "mobile-project-index-back", -- 197
			onBack = function() return props:onClose() end, -- 198
			onScroll = function(amount) -- 199
				scroll:unschedule() -- 199
				scroll.offset = Vec2( -- 199
					0, -- 199
					math.max( -- 199
						0, -- 199
						math.min( -- 199
							maxOffset(), -- 199
							scroll.offset.y + amount -- 199
						) -- 199
					) -- 199
				) -- 199
				scroll.view:moveAndCullItems(Vec2.zero) -- 199
			end, -- 199
			onButton = function(button) -- 200
				if button == "x" and canRefresh then -- 200
					if not props.refreshing then -- 200
						local ____this_29 -- 200
						____this_29 = props -- 201
						local ____opt_28 = ____this_29.onRefresh -- 201
						if ____opt_28 ~= nil then -- 201
							____opt_28(____this_29) -- 201
						end -- 201
					end -- 201
					return true -- 201
				end -- 201
				if button == "dpup" then -- 201
					moveSelection(-1) -- 202
					return true -- 202
				end -- 202
				if button == "dpdown" then -- 202
					moveSelection(1) -- 203
					return true -- 203
				end -- 203
				if button == "dpleft" or button == "dpright" then -- 203
					local nextGroup = math.max( -- 205
						0, -- 205
						math.min(#groups - 1, activeGroup + (button == "dpright" and 1 or -1)) -- 205
					) -- 205
					local next = __TS__ArrayFindIndex( -- 206
						flat, -- 206
						function(____, item) return item.groupIndex == nextGroup end -- 206
					) -- 206
					if next >= 0 then -- 206
						selectedIndex = next -- 207
						moveSelection(0) -- 207
					end -- 207
					return true -- 208
				end -- 208
				if button == "a" and flat[selectedIndex + 1] then -- 208
					props:onSelect(flat[selectedIndex + 1].entry) -- 210
					return true -- 210
				end -- 210
				return false -- 211
			end -- 200
		} -- 200
		root:schedule(function() -- 216
			attachGamepad(root, gamepadOptions) -- 216
			return true -- 216
		end) -- 216
		return root -- 217
	end -- 68
	return React.createElement("custom-node", { -- 219
		tag = "mobile-project-index-container", -- 219
		x = props.x, -- 219
		y = props.y, -- 219
		width = props.width, -- 219
		height = props.height, -- 219
		order = 15000, -- 219
		renderOrder = 15000, -- 219
		onCreate = onCreate -- 219
	}) -- 219
end -- 51
return ____exports -- 51