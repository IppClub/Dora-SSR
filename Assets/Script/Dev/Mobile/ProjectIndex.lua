-- [tsx]: ProjectIndex.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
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
	label.renderOrder = math.max(15000, parent.renderOrder) + 2 -- 33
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
function ____exports.createFilterButton(tag, selected, zh, compact, tap) -- 57
	local count = #__TS__ArrayFilter( -- 58
		selected, -- 58
		function(____, value) return value ~= "mobile-feed" end -- 58
	) -- 58
	local active = count > 0 -- 59
	local width = compact and 48 or 100 -- 60
	local node = Node() -- 61
	node.tag = tag -- 62
	node.size = Size(width, 42) -- 63
	node.anchor = Vec2.zero -- 64
	node.touchEnabled = true -- 65
	node.swallowTouches = true -- 66
	node.renderGroup = true -- 67
	pressFeedback(node) -- 68
	node:onTapped(tap) -- 69
	local ink = active and goTheme.brand or goTheme.buttonText -- 70
	local bg = DrawNode() -- 71
	bg:drawPolygon( -- 72
		roundedVerts( -- 72
			0, -- 72
			4, -- 72
			width, -- 72
			34, -- 72
			goTheme.radius -- 72
		), -- 72
		Color(active and goTheme.selected or goTheme.button), -- 72
		goTheme.borderWidth / 2, -- 73
		Color(active and goTheme.selected or goTheme.buttonBorder) -- 73
	) -- 73
	local x = compact and 14 or 17 -- 74
	for ____, ____value in ipairs({{5, 8}, {0, 5}, {-5, 2}}) do -- 75
		local offset = ____value[1] -- 75
		local half = ____value[2] -- 75
		bg:drawSegment( -- 76
			Vec2(x - half, 21 + offset), -- 76
			Vec2(x + half, 21 + offset), -- 76
			0.9, -- 76
			Color(ink) -- 76
		) -- 76
	end -- 76
	bg:addTo(node) -- 78
	if not compact then -- 78
		addLabel( -- 79
			node, -- 79
			zh and "筛选" or "Filter", -- 79
			12, -- 79
			ink, -- 79
			49, -- 79
			21, -- 79
			Vec2(0.5, 0.5) -- 79
		) -- 79
	end -- 79
	local badgeX = width - (compact and 13 or 16) -- 80
	bg:drawDot( -- 81
		Vec2(badgeX, 21), -- 81
		10, -- 81
		Color(active and goTheme.brand or goTheme.border) -- 81
	) -- 81
	addLabel( -- 82
		node, -- 82
		active and tostring(count) or (zh and "全" or "All"), -- 82
		count > 99 and 9 or 11, -- 82
		active and goTheme.onAccent or goTheme.buttonText, -- 83
		badgeX, -- 83
		21, -- 83
		Vec2(0.5, 0.5) -- 83
	) -- 83
	return node -- 84
end -- 57
function ____exports.ProjectIndex(props) -- 87
	local function onCreate() -- 115
		local root = Node() -- 116
		root.tag = "mobile-project-index" -- 117
		root.anchor = Vec2.zero -- 118
		root.size = Size(props.width, props.height) -- 119
		root.renderGroup = true -- 120
		root.renderOrder = 15000 -- 121
		root.touchEnabled = true -- 122
		root.swallowTouches = true -- 123
		local discover = props.kind == "discover" -- 124
		local canRefresh = discover and props.onRefresh ~= nil -- 125
		local tags = props.tags or ({}) -- 126
		local showTags = #tags > 1 -- 127
		local headerHeight = showTags and props.width < 390 and 110 or 72 -- 128
		local function openFilter(gamepad) -- 129
			if gamepad == nil then -- 129
				gamepad = false -- 129
			end -- 129
			return props:onEdit( -- 129
				__TS__ArraySlice(props.selected), -- 129
				0, -- 129
				"mobile-filter-0", -- 129
				gamepad -- 129
			) -- 129
		end -- 129
		local function button(parent, id, title, x, y, width, tap, style, height) -- 130
			if style == nil then -- 130
				style = "normal" -- 131
			end -- 131
			if height == nil then -- 131
				height = 40 -- 131
			end -- 131
			local node = Node() -- 132
			node.tag = id -- 133
			node.anchor = Vec2.zero -- 134
			node.position = Vec2(x, y - height / 2) -- 135
			node.size = Size(width, height) -- 136
			node.touchEnabled = true -- 137
			node.swallowTouches = true -- 138
			pressFeedback(node) -- 139
			node:onTapped(tap) -- 140
			node.renderOrder = parent.renderOrder -- 141
			node:addTo(parent) -- 142
			local primary = style == "primary" -- 143
			local checked = style == "selected" -- 144
			local highlighted = checked or style == "toggle" -- 145
			local bg = DrawNode() -- 146
			bg.renderOrder = parent.renderOrder + 1 -- 147
			bg:drawPolygon( -- 148
				roundedVerts( -- 148
					0, -- 148
					0, -- 148
					width, -- 148
					height, -- 148
					goTheme.radius -- 148
				), -- 148
				Color(primary and goTheme.brand or (highlighted and goTheme.selected or goTheme.button)), -- 149
				goTheme.borderWidth / 2, -- 150
				Color(primary and goTheme.brand or (highlighted and goTheme.selected or goTheme.buttonBorder)) -- 150
			) -- 150
			if checked then -- 150
				local mid = height / 2 -- 152
				bg:drawSegment( -- 153
					Vec2(12, mid), -- 153
					Vec2(16, mid - 4), -- 153
					1, -- 153
					Color(goTheme.brand) -- 153
				) -- 153
				bg:drawSegment( -- 154
					Vec2(16, mid - 4), -- 154
					Vec2(23, mid + 4), -- 154
					1, -- 154
					Color(goTheme.brand) -- 154
				) -- 154
			end -- 154
			bg:addTo(node) -- 156
			local label = addLabel( -- 157
				node, -- 157
				title, -- 157
				13, -- 157
				primary and goTheme.onAccent or (highlighted and goTheme.brand or goTheme.buttonText), -- 157
				width / 2 + (checked and 8 or 0), -- 158
				height / 2, -- 158
				Vec2(0.5, 0.5) -- 158
			) -- 158
			local length = (utf8.len(title)) or 0 -- 159
			do -- 159
				local limit = length -- 160
				while limit > 3 and label.width > width - (checked and 40 or 14) do -- 160
					label.text = ellipsize(title, limit - 1) -- 160
					limit = limit - 1 -- 160
				end -- 160
			end -- 160
			return label -- 161
		end -- 130
		local function showFilter(draft) -- 163
			local zh = props.zh -- 164
			local overlay = Node() -- 165
			overlay.tag = "mobile-tag-dialog" -- 166
			overlay.size = root.size -- 167
			overlay.anchor = Vec2.zero -- 168
			overlay.order = 16000 -- 169
			overlay.renderOrder = 16000 -- 170
			overlay.touchEnabled = true -- 171
			overlay.swallowTouches = true -- 172
			overlay:addTo(root) -- 173
			local width = math.min(560, props.width - 24) -- 174
			local padding = width < 360 and 12 or 20 -- 175
			local inner = width - padding * 2 -- 176
			local gap = 10 -- 177
			local cols = math.max( -- 178
				1, -- 178
				math.floor((inner + gap) / 138) -- 178
			) -- 178
			local cell = (inner + gap) / cols -- 179
			local selectedOnly = props.page < 0 -- 180
			local visible = selectedOnly and draft or tags -- 181
			local compact = props.height < 380 -- 182
			local top = compact and 62 or 82 -- 183
			local bottom = compact and 60 or 76 -- 184
			local step = compact and 46 or 50 -- 185
			local available = props.height - 20 - top - bottom -- 186
			local pages = #tags > cols * math.max( -- 187
				1, -- 187
				math.floor(available / step) -- 187
			) -- 187
			local pager = pages and 44 or 0 -- 188
			local rows = math.min( -- 189
				math.ceil(#tags / cols), -- 189
				math.max( -- 189
					1, -- 189
					math.floor((available - pager) / step) -- 189
				) -- 189
			) -- 189
			local height = top + rows * step + pager + bottom -- 190
			local perPage = cols * rows -- 191
			local last = math.ceil(#visible / perPage) - 1 -- 192
			local page = math.min(selectedOnly and -props.page - 1 or props.page, last) -- 193
			local function pageKey(value) -- 194
				return selectedOnly and -value - 1 or value -- 194
			end -- 194
			local pageTags = __TS__ArraySlice(visible, page * perPage, (page + 1) * perPage) -- 195
			local panel = Node() -- 196
			panel.anchor = Vec2.zero -- 197
			panel.position = Vec2((props.width - width) / 2, (props.height - height) / 2) -- 198
			panel.size = Size(width, height) -- 199
			panel.renderOrder = overlay.renderOrder -- 200
			panel:addTo(overlay) -- 201
			local surface = DrawNode() -- 202
			surface.renderOrder = panel.renderOrder -- 203
			surface:drawPolygon( -- 204
				roundedVerts( -- 204
					-panel.x, -- 204
					-panel.y, -- 204
					props.width, -- 204
					props.height, -- 204
					0 -- 204
				), -- 204
				Color(goTheme.scrim), -- 204
				0, -- 204
				Color(0) -- 204
			) -- 204
			surface:drawPolygon( -- 205
				roundedVerts( -- 205
					0, -- 205
					0, -- 205
					width, -- 205
					height, -- 205
					16 -- 205
				), -- 205
				Color(goTheme.panel), -- 205
				goTheme.borderWidth / 2, -- 205
				Color(goTheme.border) -- 205
			) -- 205
			surface:addTo(panel) -- 206
			local usingPad = false -- 207
			local function edit(values, nextPage, focus) -- 208
				return props:onEdit(values, nextPage, focus, usingPad) -- 208
			end -- 208
			local function change(delta) -- 209
				if last > 0 then -- 209
					edit( -- 210
						draft, -- 210
						pageKey((page + last + 1 + delta) % (last + 1)), -- 210
						"mobile-filter-0" -- 210
					) -- 210
				end -- 210
			end -- 209
			local function cancel() -- 212
				return props:onEdit(nil, 0, "") -- 212
			end -- 212
			local function apply() -- 213
				return props:onApply(draft) -- 213
			end -- 213
			local function reset() -- 214
				return edit({tags[1]}, 0, "mobile-filter-0") -- 214
			end -- 214
			local labels = { -- 215
				["mobile-feed"] = zh and "全部作品" or "All games", -- 216
				["ktr-2026"] = zh and "KTR 掌机赛道" or "KTR 2026", -- 217
				["minigame-2026"] = zh and "2026 社区小游戏" or "Minigames 2026", -- 218
				gamepad = zh and "手柄" or "Gamepad", -- 219
				touch = zh and "触屏" or "Touch", -- 220
				dora = "Dora", -- 221
				godot = "Godot", -- 221
				love2d = "LÖVE" -- 221
			} -- 221
			local titleY = height - (compact and 20 or 28) -- 223
			addLabel( -- 224
				panel, -- 224
				zh and "筛选作品" or "Filter games", -- 224
				18, -- 224
				goTheme.text, -- 224
				padding, -- 224
				titleY -- 224
			) -- 224
			local count = zh and ((("已选 " .. tostring(#draft)) .. " · 匹配 ") .. tostring(props.matches)) .. " 款" or ((tostring(#draft) .. " selected · ") .. tostring(props.matches)) .. " games" -- 225
			local summary = inner >= 400 and count .. (zh and "  ·  同时满足所选标签" or "  ·  Match all tags") or count -- 226
			local status = addLabel( -- 227
				panel, -- 227
				summary, -- 227
				12, -- 227
				props.matches == 0 and goTheme.brand or goTheme.muted, -- 227
				padding, -- 227
				height - top + 17 -- 227
			) -- 227
			if pages then -- 227
				button( -- 228
					panel, -- 228
					"mobile-filter-selected", -- 228
					selectedOnly and (zh and "看全部" or "All tags") or (zh and "看已选" or "Selected"), -- 228
					width - padding - 86, -- 229
					titleY, -- 229
					86, -- 229
					function() return edit(draft, selectedOnly and 0 or -1, "mobile-filter-0") end, -- 229
					selectedOnly and "toggle" or "normal", -- 229
					32 -- 229
				) -- 229
			end -- 229
			__TS__ArrayForEach( -- 230
				pageTags, -- 230
				function(____, tag, i) -- 230
					local active = __TS__ArrayIndexOf(draft, tag) >= 0 -- 231
					local id = "mobile-filter-" .. tostring(i) -- 232
					button( -- 233
						panel, -- 233
						id, -- 233
						labels[tag] or tag, -- 233
						padding + i % cols * cell, -- 233
						height - top - (math.floor(i / cols) + 0.5) * step, -- 234
						cell - gap, -- 234
						function() -- 234
							if active and #draft == 1 then -- 234
								status.text = zh and "请至少保留一个标签" or "Keep at least one tag" -- 236
								status.color3 = Color3(goTheme.brand) -- 237
								local remaining = 1.4 -- 238
								status:schedule(function(dt) -- 239
									remaining = remaining - dt -- 240
									if remaining > 0 then -- 240
										return false -- 241
									end -- 241
									status.text = summary -- 242
									status.color3 = Color3(props.matches == 0 and goTheme.brand or goTheme.muted) -- 243
									return true -- 244
								end) -- 239
								return -- 246
							end -- 246
							local ____temp_2 -- 248
							if tag == "mobile-feed" then -- 248
								____temp_2 = {tag} -- 248
							else -- 248
								local ____active_1 -- 248
								if active then -- 248
									____active_1 = __TS__ArrayFilter( -- 248
										draft, -- 248
										function(____, value) return value ~= tag end -- 248
									) -- 248
								else -- 248
									local ____array_0 = __TS__SparseArrayNew(table.unpack(__TS__ArrayFilter( -- 248
										draft, -- 249
										function(____, value) return value ~= "mobile-feed" end -- 249
									))) -- 249
									__TS__SparseArrayPush(____array_0, tag) -- 249
									____active_1 = {__TS__SparseArraySpread(____array_0)} -- 249
								end -- 249
								____temp_2 = ____active_1 -- 248
							end -- 248
							local next = ____temp_2 -- 248
							edit( -- 250
								next, -- 250
								pageKey(page), -- 250
								selectedOnly and "mobile-filter-0" or id -- 250
							) -- 250
						end, -- 234
						active and "selected" or "normal", -- 251
						compact and 36 or 40 -- 251
					) -- 251
				end -- 230
			) -- 230
			if last > 0 then -- 230
				button( -- 254
					panel, -- 254
					"mobile-filter-prev", -- 254
					"‹ LB", -- 254
					padding, -- 254
					bottom + 20, -- 254
					68, -- 254
					function() return change(-1) end, -- 254
					"normal", -- 254
					32 -- 254
				) -- 254
				addLabel( -- 255
					panel, -- 255
					(tostring(page + 1) .. " / ") .. tostring(last + 1), -- 255
					13, -- 255
					goTheme.muted, -- 255
					width / 2, -- 255
					bottom + 20, -- 255
					Vec2(0.5, 0.5) -- 255
				) -- 255
				button( -- 256
					panel, -- 256
					"mobile-filter-next", -- 256
					"RB ›", -- 256
					width - padding - 68, -- 256
					bottom + 20, -- 256
					68, -- 256
					function() return change(1) end, -- 256
					"normal", -- 256
					32 -- 256
				) -- 256
			end -- 256
			local w = (inner + gap) / 3 -- 258
			local footerY = bottom / 2 -- 259
			local cancelLabel = button( -- 260
				panel, -- 260
				"mobile-filter-cancel", -- 260
				zh and "取消" or "Cancel", -- 260
				padding, -- 260
				footerY, -- 260
				w - gap, -- 260
				cancel -- 260
			) -- 260
			local resetLabel = button( -- 261
				panel, -- 261
				"mobile-filter-reset", -- 261
				zh and "重置" or "Reset", -- 261
				padding + w, -- 261
				footerY, -- 261
				w - gap, -- 261
				reset -- 261
			) -- 261
			local applyLabel = button( -- 262
				panel, -- 262
				"mobile-filter-apply", -- 262
				zh and "应用" or "Apply", -- 262
				padding + 2 * w, -- 262
				footerY, -- 262
				w - gap, -- 262
				apply, -- 262
				"primary" -- 262
			) -- 262
			local function hints() -- 263
				cancelLabel.text = zh and "B  取消" or "B Cancel" -- 264
				resetLabel.text = zh and "X  重置" or "X Reset" -- 265
				applyLabel.text = zh and "Start 应用" or "Start Apply" -- 266
			end -- 263
			if props.gamepad then -- 263
				hints() -- 268
			end -- 268
			overlay:schedule(function() -- 269
				attachGamepad( -- 270
					overlay, -- 270
					{ -- 270
						initialTag = props.focus, -- 270
						initiallyActive = props.gamepad, -- 270
						compactFocus = true, -- 270
						onActive = hints, -- 271
						onBack = cancel, -- 271
						onActivate = function(target) -- 272
							usingPad = true -- 272
							target:emit("Tapped") -- 272
							usingPad = false -- 272
						end, -- 272
						onButton = function(key) -- 273
							usingPad = true -- 274
							if key == "start" then -- 274
								apply() -- 275
							elseif key == "x" then -- 275
								reset() -- 276
							elseif key == "leftshoulder" or key == "rightshoulder" then -- 276
								change(key == "leftshoulder" and -1 or 1) -- 277
							else -- 277
								usingPad = false -- 278
								return false -- 278
							end -- 278
							usingPad = false -- 279
							return true -- 280
						end -- 273
					} -- 273
				) -- 273
				return true -- 283
			end) -- 269
		end -- 163
		if props.dialogOnly and props.draft then -- 163
			showFilter(props.draft) -- 287
			return root -- 288
		end -- 288
		if showTags then -- 288
			local filter = ____exports.createFilterButton( -- 291
				"mobile-filter", -- 291
				props.selected, -- 291
				props.zh, -- 291
				false, -- 291
				function() return openFilter() end -- 291
			) -- 291
			filter.position = Vec2(headerHeight > 72 and 14 or props.width - 202, props.height - (headerHeight > 72 and 101 or 57)) -- 292
			filter:addTo(root) -- 293
		end -- 293
		local footerHeight = canRefresh and 64 or 36 -- 295
		addLabel( -- 296
			root, -- 296
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 296
			18, -- 296
			goTheme.text, -- 296
			16, -- 297
			props.height - 34 -- 297
		) -- 297
		local back = Node() -- 298
		back.tag = "mobile-project-index-back" -- 298
		back.anchor = Vec2.zero -- 298
		back.position = Vec2(props.width - 96, props.height - 62) -- 299
		back.size = Size(80, 44) -- 299
		back.touchEnabled = true -- 299
		back.swallowTouches = true -- 299
		local backIcon = toNode(GoIcon({name = "next", x = 68, y = 13, size = 18})) -- 300
		if backIcon then -- 300
			back:addChild(backIcon) -- 301
		end -- 301
		pressFeedback(back) -- 302
		back:onTapped(props.onClose) -- 303
		back:addTo(root) -- 303
		addLabel( -- 304
			back, -- 304
			props.zh and "返回" or "Back", -- 304
			14, -- 304
			goTheme.brand, -- 304
			60, -- 304
			22, -- 304
			Vec2(1, 0.5) -- 304
		) -- 304
		local groups = groupFeedProjects(props.entries, props.sortCache) -- 306
		local listX = railWidth + 8 -- 307
		local listWidth = math.max(40, props.width - listX - 14) -- 308
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 309
		local scroll = ScrollArea({ -- 310
			width = listWidth, -- 310
			height = listHeight, -- 310
			paddingX = 0, -- 310
			paddingY = 28, -- 310
			scrollBar = false -- 310
		}) -- 310
		scroll.tag = "mobile-project-index-scroll" -- 311
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 311
		scroll:addTo(root) -- 311
		local flat = {} -- 312
		local groupOffsets = {} -- 313
		local groupFirstRows = {} -- 314
		local function isCurrent(entry) -- 315
			local ____temp_7 = entry == props.current -- 315
			if not ____temp_7 then -- 315
				local ____temp_6 = entry.fileName ~= nil -- 316
				if ____temp_6 then -- 316
					local ____entry_fileName_5 = entry.fileName -- 316
					local ____opt_3 = props.current -- 316
					____temp_6 = ____entry_fileName_5 == (____opt_3 and ____opt_3.fileName) -- 316
				end -- 316
				____temp_7 = ____temp_6 -- 315
			end -- 315
			local ____temp_7_12 = ____temp_7 -- 315
			if not ____temp_7_12 then -- 315
				local ____temp_11 = entry.workDir ~= nil -- 317
				if ____temp_11 then -- 317
					local ____entry_workDir_10 = entry.workDir -- 317
					local ____opt_8 = props.current -- 317
					____temp_11 = ____entry_workDir_10 == (____opt_8 and ____opt_8.workDir) -- 317
				end -- 317
				____temp_7_12 = ____temp_11 -- 315
			end -- 315
			return ____temp_7_12 -- 315
		end -- 315
		local total = 0 -- 318
		do -- 318
			local groupIndex = 0 -- 319
			while groupIndex < #groups do -- 319
				local group = groups[groupIndex + 1] -- 320
				groupOffsets[#groupOffsets + 1] = total -- 321
				groupFirstRows[#groupFirstRows + 1] = #flat -- 322
				local heading = Node() -- 323
				heading.tag = "mobile-project-index-group-" .. group.key -- 323
				heading.anchor = Vec2(0, 1) -- 324
				heading.position = Vec2(0, listHeight - total) -- 324
				heading.size = Size(listWidth, groupHeight) -- 325
				heading:addTo(scroll.view) -- 325
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 326
				local headingBg = DrawNode() -- 327
				headingBg:drawSegment( -- 328
					Vec2(38, 18), -- 328
					Vec2(listWidth - 4, 18), -- 328
					0.5, -- 328
					Color(goTheme.border) -- 328
				) -- 328
				headingBg:addTo(heading) -- 329
				addLabel( -- 330
					heading, -- 330
					groupTitle, -- 330
					12, -- 330
					goTheme.brand, -- 330
					8, -- 330
					18 -- 330
				) -- 330
				total = total + groupHeight -- 331
				for ____, entry in ipairs(group.entries) do -- 332
					flat[#flat + 1] = {entry = entry, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 333
					total = total + rowHeight -- 334
				end -- 334
				groupIndex = groupIndex + 1 -- 319
			end -- 319
		end -- 319
		local function rowTag(index) -- 337
			return "mobile-project-index-entry-" .. tostring(index) -- 337
		end -- 337
		local titleLimit = math.max( -- 338
			6, -- 338
			math.floor((listWidth - (discover and 108 or 54)) / 10) -- 338
		) -- 338
		local function mountRow(index, offset) -- 339
			local ____flat_index_13 = flat[index + 1] -- 340
			local entry = ____flat_index_13.entry -- 340
			local centerFromTop = ____flat_index_13.centerFromTop -- 340
			local top = listHeight + offset - centerFromTop + rowHeight / 2 -- 341
			local row = Node() -- 342
			row.tag = rowTag(index) -- 342
			row.anchor = Vec2(0, 1) -- 342
			row.position = Vec2(0, top) -- 343
			row.size = Size(listWidth, rowHeight) -- 343
			row.visible = top >= 0 and top - rowHeight <= listHeight -- 344
			pressFeedback(row) -- 345
			row.touchEnabled = true -- 345
			row.swallowTouches = true -- 345
			row:onTapped(function() return props:onSelect(entry) end) -- 346
			row:addTo(scroll.view) -- 346
			local selected = isCurrent(entry) -- 347
			local rowBg = DrawNode() -- 348
			rowBg:drawSegment( -- 349
				Vec2(8, 1), -- 349
				Vec2(listWidth - 8, 1), -- 349
				0.5, -- 349
				Color(goTheme.border) -- 349
			) -- 349
			if selected then -- 349
				rowBg:drawSegment( -- 350
					Vec2(5, 13), -- 350
					Vec2(5, rowHeight - 13), -- 350
					1.5, -- 350
					Color(goTheme.brand) -- 350
				) -- 350
			end -- 350
			rowBg:addTo(row) -- 351
			addLabel( -- 352
				row, -- 352
				ellipsize(entry.title, titleLimit), -- 352
				14, -- 352
				selected and goTheme.brand or goTheme.text, -- 353
				16, -- 353
				rowHeight / 2 -- 353
			) -- 353
			if discover and entry.installed then -- 353
				addLabel( -- 354
					row, -- 354
					props.zh and "已下载" or "Ready", -- 354
					11, -- 354
					goTheme.brand, -- 354
					listWidth - 8, -- 354
					rowHeight / 2, -- 354
					Vec2(1, 0.5) -- 354
				) -- 354
			end -- 354
			return row -- 355
		end -- 339
		local function firstRowAtOrAfter(y) -- 357
			local first = 0 -- 358
			local last = #flat -- 359
			while first < last do -- 359
				local middle = math.floor((first + last) / 2) -- 361
				if flat[middle + 1].centerFromTop < y then -- 361
					first = middle + 1 -- 362
				else -- 362
					last = middle -- 363
				end -- 363
			end -- 363
			return first -- 365
		end -- 357
		local mountedRows = {} -- 367
		local mountedFirst = 0 -- 368
		local mountedEnd = 0 -- 369
		local function updateRows(offset) -- 370
			local first = firstRowAtOrAfter(offset - rowBuffer) -- 371
			local ____end = firstRowAtOrAfter(offset + listHeight + rowBuffer) -- 372
			if first == mountedFirst and ____end == mountedEnd then -- 372
				return -- 373
			end -- 373
			do -- 373
				local i = mountedFirst -- 374
				while i < mountedEnd do -- 374
					do -- 374
						if i >= first and i < ____end then -- 374
							goto __continue72 -- 375
						end -- 375
						local ____opt_14 = mountedRows[i] -- 375
						if ____opt_14 ~= nil then -- 375
							____opt_14:removeFromParent(true) -- 376
						end -- 376
						mountedRows[i] = nil -- 377
					end -- 377
					::__continue72:: -- 377
					i = i + 1 -- 374
				end -- 374
			end -- 374
			do -- 374
				local i = first -- 379
				while i < ____end do -- 379
					if i < mountedFirst or i >= mountedEnd then -- 379
						mountedRows[i] = mountRow(i, offset) -- 380
					end -- 380
					i = i + 1 -- 379
				end -- 379
			end -- 379
			mountedFirst = first -- 382
			mountedEnd = ____end -- 383
		end -- 370
		if #groups == 0 then -- 370
			addLabel( -- 386
				scroll.view, -- 386
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 386
				14, -- 386
				goTheme.muted, -- 386
				listWidth / 2, -- 387
				listHeight / 2, -- 387
				Vec2(0.5, 0.5) -- 387
			) -- 387
		end -- 387
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 389
		local function maxOffset() -- 390
			return math.max(0, total - listHeight) -- 390
		end -- 390
		local function scrollToOffset(offset) -- 391
			scroll:unschedule() -- 392
			scroll:scrollTo(Vec2( -- 393
				0, -- 393
				math.max( -- 393
					0, -- 393
					math.min( -- 393
						maxOffset(), -- 393
						offset -- 393
					) -- 393
				) -- 393
			)) -- 393
		end -- 391
		local selectedIndex = math.max( -- 395
			0, -- 395
			__TS__ArrayFindIndex( -- 395
				flat, -- 395
				function(____, item) return isCurrent(item.entry) end -- 395
			) -- 395
		) -- 395
		local popup = Node() -- 397
		popup.visible = false -- 397
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 397
		popup:addTo(root) -- 397
		local popupShape = DrawNode() -- 398
		popupShape:drawPolygon( -- 399
			roundedVerts( -- 399
				-28, -- 399
				-28, -- 399
				56, -- 399
				56, -- 399
				16 -- 399
			), -- 399
			Color(goTheme.panel), -- 399
			goTheme.borderWidth / 2, -- 399
			Color(goTheme.border) -- 399
		) -- 399
		popupShape:addTo(popup) -- 399
		local popupLabel = addLabel( -- 400
			popup, -- 400
			"", -- 400
			18, -- 400
			goTheme.brand, -- 400
			0, -- 400
			0, -- 400
			Vec2(0.5, 0.5) -- 400
		) -- 400
		popupLabel.tag = "mobile-project-index-popup-label" -- 401
		local rail = Node() -- 402
		rail.tag = "mobile-project-index-rail" -- 402
		rail.anchor = Vec2.zero -- 402
		rail.position = Vec2(0, footerHeight) -- 403
		rail.size = Size(railWidth, listHeight) -- 403
		rail.touchEnabled = #groups > 0 -- 404
		rail.swallowTouches = true -- 404
		rail:addTo(root) -- 404
		local railLabels = {} -- 405
		do -- 405
			local i = 0 -- 406
			while i < #groups do -- 406
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 407
				railLabels[#railLabels + 1] = addLabel( -- 408
					rail, -- 408
					groups[i + 1].key, -- 408
					#groups > 20 and 9 or 11, -- 408
					goTheme.muted, -- 408
					railWidth / 2, -- 408
					y, -- 408
					Vec2(0.5, 0.5) -- 408
				) -- 408
				i = i + 1 -- 406
			end -- 406
		end -- 406
		local ____opt_16 = flat[selectedIndex + 1] -- 406
		local activeGroup = ____opt_16 and ____opt_16.groupIndex or 0 -- 410
		local function selectGroup(groupIndex, showPopup) -- 411
			if #groups == 0 then -- 411
				return -- 412
			end -- 412
			activeGroup = math.max( -- 413
				0, -- 413
				math.min(#groups - 1, groupIndex) -- 413
			) -- 413
			do -- 413
				local i = 0 -- 414
				while i < #railLabels do -- 414
					railLabels[i + 1].color3 = Color3(i == activeGroup and goTheme.brand or goTheme.muted) -- 414
					i = i + 1 -- 414
				end -- 414
			end -- 414
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 415
			popup.visible = showPopup -- 416
		end -- 411
		selectGroup(activeGroup, false) -- 418
		scroll:slot( -- 419
			"Scrolled", -- 419
			function() -- 419
				local offset = scroll.offset.y -- 420
				updateRows(offset) -- 421
				local selected = flat[selectedIndex + 1] -- 422
				if selected == nil or selected.centerFromTop >= offset and selected.centerFromTop <= offset + listHeight then -- 422
					return -- 423
				end -- 423
				local nearest = selected.centerFromTop < offset and firstRowAtOrAfter(offset) or firstRowAtOrAfter(offset + listHeight) - 1 -- 424
				selectedIndex = math.max( -- 427
					0, -- 427
					math.min(#flat - 1, nearest) -- 427
				) -- 427
				selectGroup(flat[selectedIndex + 1].groupIndex, popup.visible) -- 428
				selectGamepadNode( -- 429
					root, -- 429
					rowTag(selectedIndex) -- 429
				) -- 429
			end -- 419
		) -- 419
		if flat[selectedIndex + 1] ~= nil then -- 419
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 431
		end -- 431
		local function jumpToGroup(worldLocation) -- 432
			if #groups == 0 then -- 432
				return -- 433
			end -- 433
			local point = rail:convertToNodeSpace(worldLocation) -- 434
			if point.x < 0 or point.x > railWidth or point.y < 0 or point.y > listHeight then -- 434
				popup.visible = false -- 436
				return -- 437
			end -- 437
			popup.y = footerHeight + math.max( -- 439
				32, -- 439
				math.min(listHeight - 32, point.y) -- 439
			) -- 439
			local groupIndex = math.min( -- 440
				#groups - 1, -- 440
				math.floor((listHeight - point.y) / listHeight * #groups) -- 440
			) -- 440
			selectedIndex = groupFirstRows[groupIndex + 1] -- 441
			selectGroup(groupIndex, true) -- 442
			scrollToOffset(groupOffsets[groupIndex + 1]) -- 443
			selectGamepadNode( -- 444
				root, -- 444
				rowTag(selectedIndex) -- 444
			) -- 444
		end -- 432
		rail:onTapBegan(function(touch) return jumpToGroup(touch.worldLocation) end) -- 446
		rail:onTapMoved(function(touch) -- 448
			if popup.visible then -- 448
				jumpToGroup(touch.worldLocation) -- 448
			end -- 448
		end) -- 448
		rail:onTapEnded(function() -- 449
			popup.visible = false -- 449
		end) -- 449
		root:onAppEvent(function(event) -- 450
			if event == "WindowFocusLost" or event == "WindowHidden" or event == "WillEnterBackground" or event == "DidEnterBackground" then -- 450
				popup.visible = false -- 452
			end -- 452
		end) -- 450
		local hint = props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 455
		if canRefresh then -- 455
			local refresh = Node() -- 457
			refresh.tag = "mobile-project-index-refresh" -- 457
			refresh.anchor = Vec2.zero -- 458
			refresh.position = Vec2(16, 10) -- 458
			refresh.size = Size(76, 44) -- 458
			refresh.touchEnabled = not props.refreshing -- 459
			refresh.swallowTouches = true -- 459
			pressFeedback(refresh) -- 460
			refresh:onTapped(function() -- 460
				if not props.refreshing then -- 460
					local ____this_19 -- 460
					____this_19 = props -- 460
					local ____opt_18 = ____this_19.onRefresh -- 460
					if ____opt_18 ~= nil then -- 460
						____opt_18(____this_19) -- 460
					end -- 460
				end -- 460
			end) -- 460
			refresh:addTo(root) -- 460
			local border = DrawNode() -- 461
			border.renderOrder = 15001 -- 461
			border:drawPolygon( -- 462
				roundedVerts( -- 462
					0, -- 462
					6, -- 462
					76, -- 462
					32, -- 462
					16 -- 462
				), -- 462
				Color(0), -- 462
				goTheme.borderWidth / 2, -- 462
				Color(goTheme.border) -- 462
			) -- 462
			border:addTo(refresh) -- 462
			addLabel( -- 463
				refresh, -- 463
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 463
				12, -- 463
				props.refreshing and goTheme.muted or goTheme.brand, -- 464
				38, -- 464
				22, -- 464
				Vec2(0.5, 0.5) -- 464
			) -- 464
			local status = addLabel( -- 465
				root, -- 465
				"", -- 465
				11, -- 465
				goTheme.muted, -- 465
				104, -- 465
				32 -- 465
			) -- 465
			status.tag = "mobile-project-index-refresh-status" -- 466
			local function update(message) -- 467
				status.text = ellipsize( -- 467
					(string.gsub(message ~= "" and message or hint, "[\r\n]+", " ")), -- 467
					math.max( -- 467
						4, -- 467
						math.floor((props.width - 120) / 11) -- 467
					) -- 467
				) -- 467
			end -- 467
			update(props.refreshStatus or "") -- 468
			local ____this_21 -- 468
			____this_21 = props -- 468
			local ____opt_20 = ____this_21.onStatusReady -- 468
			if ____opt_20 ~= nil then -- 468
				____opt_20(____this_21, update) -- 468
			end -- 468
		else -- 468
			addLabel( -- 469
				root, -- 469
				hint, -- 469
				9, -- 469
				goTheme.muted, -- 469
				props.width / 2, -- 469
				footerHeight / 2, -- 469
				Vec2(0.5, 0.5) -- 469
			) -- 469
		end -- 469
		local function moveSelection(delta) -- 470
			if #flat == 0 then -- 470
				return -- 471
			end -- 471
			selectedIndex = math.max( -- 472
				0, -- 472
				math.min(#flat - 1, selectedIndex + delta) -- 472
			) -- 472
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 473
			selectGroup(flat[selectedIndex + 1].groupIndex, false) -- 474
			selectGamepadNode( -- 475
				root, -- 475
				rowTag(selectedIndex) -- 475
			) -- 475
		end -- 470
		local gamepadOptions = { -- 477
			initialTag = #flat > 0 and rowTag(selectedIndex) or "mobile-project-index-back", -- 478
			onBack = function() return props:onClose() end, -- 479
			onScroll = function(amount) return scrollToOffset(scroll.offset.y + amount) end, -- 480
			onButton = function(button) -- 481
				if showTags and button == "y" then -- 481
					openFilter(true) -- 482
					return true -- 482
				end -- 482
				if button == "x" and canRefresh then -- 482
					if not props.refreshing then -- 482
						local ____this_23 -- 482
						____this_23 = props -- 483
						local ____opt_22 = ____this_23.onRefresh -- 483
						if ____opt_22 ~= nil then -- 483
							____opt_22(____this_23) -- 483
						end -- 483
					end -- 483
					return true -- 483
				end -- 483
				if button == "dpup" then -- 483
					moveSelection(-1) -- 484
					return true -- 484
				end -- 484
				if button == "dpdown" then -- 484
					moveSelection(1) -- 485
					return true -- 485
				end -- 485
				if button == "dpleft" or button == "dpright" then -- 485
					local nextGroup = math.max( -- 487
						0, -- 487
						math.min(#groups - 1, activeGroup + (button == "dpright" and 1 or -1)) -- 487
					) -- 487
					if #groups > 0 then -- 487
						selectedIndex = groupFirstRows[nextGroup + 1] -- 488
						moveSelection(0) -- 488
					end -- 488
					return true -- 489
				end -- 489
				if button == "a" and flat[selectedIndex + 1] then -- 489
					props:onSelect(flat[selectedIndex + 1].entry) -- 491
					return true -- 491
				end -- 491
				return false -- 492
			end -- 481
		} -- 481
		if showTags and props.draft then -- 481
			showFilter(props.draft) -- 497
		else -- 497
			root:schedule(function() -- 498
				attachGamepad(root, gamepadOptions) -- 498
				return true -- 498
			end) -- 498
		end -- 498
		return root -- 499
	end -- 115
	return React.createElement("custom-node", { -- 501
		tag = "mobile-project-index-container", -- 501
		x = props.x, -- 501
		y = props.y, -- 501
		width = props.width, -- 501
		height = props.height, -- 501
		order = 15000, -- 501
		renderOrder = 15000, -- 501
		onCreate = onCreate -- 501
	}) -- 501
end -- 87
return ____exports -- 87