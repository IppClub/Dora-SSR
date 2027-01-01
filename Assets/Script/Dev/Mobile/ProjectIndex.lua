-- [tsx]: ProjectIndex.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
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
local filterTag = "mobile-filter" -- 16
local backTag = "mobile-project-index-back" -- 17
local refreshTag = "mobile-project-index-refresh" -- 18
local function nextFilterControl(rows, tag, direction) -- 32
	do -- 32
		local i = 0 -- 33
		while i < #rows do -- 33
			do -- 33
				local row = rows[i + 1] -- 34
				local col = __TS__ArrayFindIndex( -- 35
					row, -- 35
					function(____, item) return item.id == tag end -- 35
				) -- 35
				if col < 0 then -- 35
					goto __continue4 -- 36
				end -- 36
				local next -- 37
				if direction == "dpleft" or direction == "dpright" then -- 37
					next = row[col + (direction == "dpleft" and -1 or 1) + 1] -- 39
				else -- 39
					local adjacent = rows[i + (direction == "dpup" and -1 or 1) + 1] -- 41
					local x = row[col + 1].x -- 42
					if adjacent ~= nil then -- 42
						for ____, item in ipairs(adjacent) do -- 44
							if not next or math.abs(item.x - x) < math.abs(next.x - x) then -- 44
								next = item -- 45
							end -- 45
						end -- 45
					end -- 45
				end -- 45
				return next and next.id -- 49
			end -- 49
			::__continue4:: -- 49
			i = i + 1 -- 33
		end -- 33
	end -- 33
end -- 32
local function ellipsize(text, limit) -- 59
	local length = (utf8.len(text)) or 0 -- 60
	if length <= limit then -- 60
		return text -- 61
	end -- 61
	local stop = utf8.offset( -- 62
		text, -- 62
		math.max(2, limit) -- 62
	) or #text -- 62
	return string.sub(text, 1, stop - 1) .. "…" -- 63
end -- 59
local function addLabel(parent, text, size, color, x, y, anchor) -- 66
	if anchor == nil then -- 66
		anchor = Vec2(0, 0.5) -- 66
	end -- 66
	local label = Label(fontName, size, true) -- 67
	label.text = text -- 68
	label.color3 = Color3(color) -- 68
	label.position = Vec2(x, y) -- 68
	label.anchor = anchor -- 68
	label.renderOrder = math.max(15000, parent.renderOrder) + 2 -- 69
	label:addTo(parent) -- 70
	return label -- 71
end -- 66
local function roundedVerts(x, y, width, height, radius) -- 74
	local verts = {} -- 75
	local r = math.max( -- 76
		0, -- 76
		math.min(radius, width / 2, height / 2) -- 76
	) -- 76
	local corners = {{x = x + width - r, y = y + r, start = -math.pi / 2}, {x = x + width - r, y = y + height - r, start = 0}, {x = x + r, y = y + height - r, start = math.pi / 2}, {x = x + r, y = y + r, start = math.pi}} -- 77
	for ____, corner in ipairs(corners) do -- 83
		do -- 83
			local step = 0 -- 84
			while step <= 6 do -- 84
				local angle = corner.start + step * math.pi / 12 -- 85
				verts[#verts + 1] = Vec2( -- 86
					corner.x + math.cos(angle) * r, -- 86
					corner.y + math.sin(angle) * r -- 86
				) -- 86
				step = step + 1 -- 84
			end -- 84
		end -- 84
	end -- 84
	return verts -- 89
end -- 74
function ____exports.createFilterButton(tag, selected, zh, compact, tap) -- 93
	local count = #__TS__ArrayFilter( -- 94
		selected, -- 94
		function(____, value) return value ~= "mobile-feed" end -- 94
	) -- 94
	local active = count > 0 -- 95
	local width = compact and 48 or 100 -- 96
	local node = Node() -- 97
	node.tag = tag -- 98
	node.size = Size(width, 42) -- 99
	node.anchor = Vec2.zero -- 100
	node.touchEnabled = true -- 101
	node.swallowTouches = true -- 102
	node.renderGroup = true -- 103
	pressFeedback(node) -- 104
	node:onTapped(tap) -- 105
	local ink = active and goTheme.brand or goTheme.buttonText -- 106
	local bg = DrawNode() -- 107
	bg:drawPolygon( -- 108
		roundedVerts( -- 108
			0, -- 108
			4, -- 108
			width, -- 108
			34, -- 108
			goTheme.radius -- 108
		), -- 108
		Color(active and goTheme.selected or goTheme.button), -- 108
		goTheme.borderWidth / 2, -- 109
		Color(active and goTheme.selected or goTheme.buttonBorder) -- 109
	) -- 109
	local x = compact and 14 or 17 -- 110
	for ____, ____value in ipairs({{5, 8}, {0, 5}, {-5, 2}}) do -- 111
		local offset = ____value[1] -- 111
		local half = ____value[2] -- 111
		bg:drawSegment( -- 112
			Vec2(x - half, 21 + offset), -- 112
			Vec2(x + half, 21 + offset), -- 112
			0.9, -- 112
			Color(ink) -- 112
		) -- 112
	end -- 112
	bg:addTo(node) -- 114
	if not compact then -- 114
		addLabel( -- 115
			node, -- 115
			zh and "筛选" or "Filter", -- 115
			12, -- 115
			ink, -- 115
			49, -- 115
			21, -- 115
			Vec2(0.5, 0.5) -- 115
		) -- 115
	end -- 115
	local badgeX = width - (compact and 13 or 16) -- 116
	bg:drawDot( -- 117
		Vec2(badgeX, 21), -- 117
		10, -- 117
		Color(active and goTheme.brand or goTheme.border) -- 117
	) -- 117
	addLabel( -- 118
		node, -- 118
		active and tostring(count) or (zh and "全" or "All"), -- 118
		count > 99 and 9 or 11, -- 118
		active and goTheme.onAccent or goTheme.buttonText, -- 119
		badgeX, -- 119
		21, -- 119
		Vec2(0.5, 0.5) -- 119
	) -- 119
	return node -- 120
end -- 93
function ____exports.ProjectIndex(props) -- 123
	local function onCreate() -- 153
		local root = Node() -- 154
		root.tag = "mobile-project-index" -- 155
		root.anchor = Vec2.zero -- 156
		root.size = Size(props.width, props.height) -- 157
		root.renderGroup = true -- 158
		root.renderOrder = 15000 -- 159
		root.touchEnabled = true -- 160
		root.swallowTouches = true -- 161
		local discover = props.kind == "discover" -- 162
		local canRefresh = discover and props.onRefresh ~= nil -- 163
		local tags = props.tags or ({}) -- 164
		local showTags = #tags > 1 -- 165
		local indexFocus = props.indexFocus or ({}) -- 166
		local headerHeight = showTags and props.width < 390 and 110 or 72 -- 167
		local function openFilter(gamepad) -- 168
			if gamepad == nil then -- 168
				gamepad = false -- 168
			end -- 168
			return props:onEdit( -- 168
				__TS__ArraySlice(props.selected), -- 168
				0, -- 168
				"mobile-filter-0", -- 168
				gamepad -- 168
			) -- 168
		end -- 168
		local focusRows = {} -- 169
		local function button(parent, id, title, x, y, width, tap, style, height) -- 170
			if style == nil then -- 170
				style = "normal" -- 171
			end -- 171
			if height == nil then -- 171
				height = 40 -- 171
			end -- 171
			local control = {id = id, x = x + width / 2, y = y} -- 172
			local row = focusRows[#focusRows] -- 173
			if row == nil or row[1].y ~= y then -- 173
				focusRows[#focusRows + 1] = {control} -- 174
			else -- 174
				row[#row + 1] = control -- 175
			end -- 175
			local node = Node() -- 176
			node.tag = id -- 177
			node.anchor = Vec2.zero -- 178
			node.position = Vec2(x, y - height / 2) -- 179
			node.size = Size(width, height) -- 180
			node.touchEnabled = true -- 181
			node.swallowTouches = true -- 182
			pressFeedback(node) -- 183
			node:onTapped(tap) -- 184
			node.renderOrder = parent.renderOrder -- 185
			node:addTo(parent) -- 186
			local primary = style == "primary" -- 187
			local checked = style == "selected" -- 188
			local highlighted = checked or style == "toggle" -- 189
			local bg = DrawNode() -- 190
			bg.renderOrder = parent.renderOrder + 1 -- 191
			bg:drawPolygon( -- 192
				roundedVerts( -- 192
					0, -- 192
					0, -- 192
					width, -- 192
					height, -- 192
					goTheme.radius -- 192
				), -- 192
				Color(primary and goTheme.brand or (highlighted and goTheme.selected or goTheme.button)), -- 193
				goTheme.borderWidth / 2, -- 194
				Color(primary and goTheme.brand or (highlighted and goTheme.selected or goTheme.buttonBorder)) -- 194
			) -- 194
			if checked then -- 194
				local mid = height / 2 -- 196
				bg:drawSegment( -- 197
					Vec2(12, mid), -- 197
					Vec2(16, mid - 4), -- 197
					1, -- 197
					Color(goTheme.brand) -- 197
				) -- 197
				bg:drawSegment( -- 198
					Vec2(16, mid - 4), -- 198
					Vec2(23, mid + 4), -- 198
					1, -- 198
					Color(goTheme.brand) -- 198
				) -- 198
			end -- 198
			bg:addTo(node) -- 200
			local label = addLabel( -- 201
				node, -- 201
				title, -- 201
				13, -- 201
				primary and goTheme.onAccent or (highlighted and goTheme.brand or goTheme.buttonText), -- 201
				width / 2 + (checked and 8 or 0), -- 202
				height / 2, -- 202
				Vec2(0.5, 0.5) -- 202
			) -- 202
			local length = (utf8.len(title)) or 0 -- 203
			do -- 203
				local limit = length -- 204
				while limit > 3 and label.width > width - (checked and 40 or 14) do -- 204
					label.text = ellipsize(title, limit - 1) -- 204
					limit = limit - 1 -- 204
				end -- 204
			end -- 204
			return label -- 205
		end -- 170
		local function showFilter(draft) -- 207
			local zh = props.zh -- 208
			local overlay = Node() -- 209
			overlay.tag = "mobile-tag-dialog" -- 210
			overlay.size = root.size -- 211
			overlay.anchor = Vec2.zero -- 212
			overlay.order = 16000 -- 213
			overlay.renderOrder = 16000 -- 214
			overlay.touchEnabled = true -- 215
			overlay.swallowTouches = true -- 216
			overlay:addTo(root) -- 217
			local width = math.min(560, props.width - 24) -- 218
			local padding = width < 360 and 12 or 20 -- 219
			local inner = width - padding * 2 -- 220
			local gap = 10 -- 221
			local cols = math.max( -- 222
				1, -- 222
				math.floor((inner + gap) / 138) -- 222
			) -- 222
			local cell = (inner + gap) / cols -- 223
			local compact = props.height < 380 -- 224
			local top = compact and 62 or 82 -- 225
			local bottom = compact and 60 or 76 -- 226
			local step = compact and 46 or 50 -- 227
			local available = props.height - 20 - top - bottom -- 228
			local pages = #tags > cols * math.max( -- 229
				1, -- 229
				math.floor(available / step) -- 229
			) -- 229
			local selectedOnly = pages and props.page < 0 -- 230
			local visible = selectedOnly and draft or tags -- 231
			local pager = pages and 44 or 0 -- 232
			local rows = math.min( -- 233
				math.ceil(#tags / cols), -- 233
				math.max( -- 233
					1, -- 233
					math.floor((available - pager) / step) -- 233
				) -- 233
			) -- 233
			local height = top + rows * step + pager + bottom -- 234
			local perPage = cols * rows -- 235
			local last = math.ceil(#visible / perPage) - 1 -- 236
			local page = math.max( -- 237
				0, -- 237
				math.min(selectedOnly and -props.page - 1 or props.page, last) -- 237
			) -- 237
			local function pageKey(value) -- 238
				return selectedOnly and -value - 1 or value -- 238
			end -- 238
			local pageTags = __TS__ArraySlice(visible, page * perPage, (page + 1) * perPage) -- 239
			local panel = Node() -- 240
			panel.anchor = Vec2.zero -- 241
			panel.position = Vec2((props.width - width) / 2, (props.height - height) / 2) -- 242
			panel.size = Size(width, height) -- 243
			panel.renderOrder = overlay.renderOrder -- 244
			panel:addTo(overlay) -- 245
			local surface = DrawNode() -- 246
			surface.renderOrder = panel.renderOrder -- 247
			surface:drawPolygon( -- 248
				roundedVerts( -- 248
					-panel.x, -- 248
					-panel.y, -- 248
					props.width, -- 248
					props.height, -- 248
					0 -- 248
				), -- 248
				Color(goTheme.scrim), -- 248
				0, -- 248
				Color(0) -- 248
			) -- 248
			surface:drawPolygon( -- 249
				roundedVerts( -- 249
					0, -- 249
					0, -- 249
					width, -- 249
					height, -- 249
					16 -- 249
				), -- 249
				Color(goTheme.panel), -- 249
				goTheme.borderWidth / 2, -- 249
				Color(goTheme.border) -- 249
			) -- 249
			surface:addTo(panel) -- 250
			local usingPad = false -- 251
			local function edit(values, nextPage, focus) -- 252
				return props:onEdit(values, nextPage, focus, usingPad) -- 252
			end -- 252
			local function change(delta, focus) -- 253
				if focus == nil then -- 253
					focus = "mobile-filter-0" -- 253
				end -- 253
				if last > 0 then -- 253
					edit( -- 254
						draft, -- 254
						pageKey((page + last + 1 + delta) % (last + 1)), -- 254
						focus -- 254
					) -- 254
				end -- 254
			end -- 253
			local function cancel() -- 256
				return props:onEdit(nil, 0, "") -- 256
			end -- 256
			local function apply() -- 257
				return props:onApply(draft) -- 257
			end -- 257
			local function reset() -- 258
				return edit({tags[1]}, 0, "mobile-filter-0") -- 258
			end -- 258
			local labels = { -- 259
				["mobile-feed"] = zh and "全部作品" or "All games", -- 260
				["ktr-2026"] = zh and "KTR 掌机赛道" or "KTR 2026", -- 261
				["minigame-2026"] = zh and "2026 社区小游戏" or "Minigames 2026", -- 262
				gamepad = zh and "手柄" or "Gamepad", -- 263
				touch = zh and "触屏" or "Touch", -- 264
				dora = "Dora", -- 265
				godot = "Godot", -- 265
				love2d = "LÖVE" -- 265
			} -- 265
			local titleY = height - (compact and 20 or 28) -- 267
			addLabel( -- 268
				panel, -- 268
				zh and "筛选作品" or "Filter games", -- 268
				18, -- 268
				goTheme.text, -- 268
				padding, -- 268
				titleY -- 268
			) -- 268
			local count = zh and ((("已选 " .. tostring(#draft)) .. " · 匹配 ") .. tostring(props.matches)) .. " 款" or ((tostring(#draft) .. " selected · ") .. tostring(props.matches)) .. " games" -- 269
			local summary = inner >= 400 and count .. (zh and "  ·  同时满足所选标签" or "  ·  Match all tags") or count -- 270
			local status = addLabel( -- 271
				panel, -- 271
				summary, -- 271
				12, -- 271
				props.matches == 0 and goTheme.brand or goTheme.muted, -- 271
				padding, -- 271
				height - top + 17 -- 271
			) -- 271
			if pages then -- 271
				button( -- 272
					panel, -- 272
					"mobile-filter-selected", -- 272
					selectedOnly and (zh and "看全部" or "All tags") or (zh and "看已选" or "Selected"), -- 272
					width - padding - 86, -- 273
					titleY, -- 273
					86, -- 273
					function() return edit(draft, selectedOnly and 0 or -1, "mobile-filter-0") end, -- 273
					selectedOnly and "toggle" or "normal", -- 273
					32 -- 273
				) -- 273
			end -- 273
			__TS__ArrayForEach( -- 274
				pageTags, -- 274
				function(____, tag, i) -- 274
					local active = __TS__ArrayIndexOf(draft, tag) >= 0 -- 275
					local id = "mobile-filter-" .. tostring(i) -- 276
					button( -- 277
						panel, -- 277
						id, -- 277
						labels[tag] or tag, -- 277
						padding + i % cols * cell, -- 277
						height - top - (math.floor(i / cols) + 0.5) * step, -- 278
						cell - gap, -- 278
						function() -- 278
							if active and #draft == 1 then -- 278
								status.text = zh and "请至少保留一个标签" or "Keep at least one tag" -- 280
								status.color3 = Color3(goTheme.brand) -- 281
								local remaining = 1.4 -- 282
								status:schedule(function(dt) -- 283
									remaining = remaining - dt -- 284
									if remaining > 0 then -- 284
										return false -- 285
									end -- 285
									status.text = summary -- 286
									status.color3 = Color3(props.matches == 0 and goTheme.brand or goTheme.muted) -- 287
									return true -- 288
								end) -- 283
								return -- 290
							end -- 290
							local ____temp_4 -- 292
							if tag == "mobile-feed" then -- 292
								____temp_4 = {tag} -- 292
							else -- 292
								local ____active_3 -- 292
								if active then -- 292
									____active_3 = __TS__ArrayFilter( -- 292
										draft, -- 292
										function(____, value) return value ~= tag end -- 292
									) -- 292
								else -- 292
									local ____array_2 = __TS__SparseArrayNew(table.unpack(__TS__ArrayFilter( -- 292
										draft, -- 293
										function(____, value) return value ~= "mobile-feed" end -- 293
									))) -- 293
									__TS__SparseArrayPush(____array_2, tag) -- 293
									____active_3 = {__TS__SparseArraySpread(____array_2)} -- 293
								end -- 293
								____temp_4 = ____active_3 -- 292
							end -- 292
							local next = ____temp_4 -- 292
							local nextPage = selectedOnly and math.min( -- 294
								page, -- 294
								math.floor((#next - 1) / perPage) -- 294
							) or page -- 294
							local nextIndex = selectedOnly and math.min(i, #next - nextPage * perPage - 1) or i -- 295
							edit( -- 296
								next, -- 296
								pageKey(nextPage), -- 296
								"mobile-filter-" .. tostring(nextIndex) -- 296
							) -- 296
						end, -- 278
						active and "selected" or "normal", -- 297
						compact and 36 or 40 -- 297
					) -- 297
				end -- 274
			) -- 274
			if last > 0 then -- 274
				button( -- 300
					panel, -- 300
					"mobile-filter-prev", -- 300
					"‹ LB", -- 300
					padding, -- 300
					bottom + 20, -- 300
					68, -- 300
					function() return change(-1, "mobile-filter-prev") end, -- 300
					"normal", -- 300
					32 -- 300
				) -- 300
				addLabel( -- 301
					panel, -- 301
					(tostring(page + 1) .. " / ") .. tostring(last + 1), -- 301
					13, -- 301
					goTheme.muted, -- 301
					width / 2, -- 301
					bottom + 20, -- 301
					Vec2(0.5, 0.5) -- 301
				) -- 301
				button( -- 302
					panel, -- 302
					"mobile-filter-next", -- 302
					"RB ›", -- 302
					width - padding - 68, -- 302
					bottom + 20, -- 302
					68, -- 302
					function() return change(1, "mobile-filter-next") end, -- 302
					"normal", -- 302
					32 -- 302
				) -- 302
			end -- 302
			local w = (inner + gap) / 3 -- 304
			local footerY = bottom / 2 -- 305
			local cancelLabel = button( -- 306
				panel, -- 306
				"mobile-filter-cancel", -- 306
				zh and "取消" or "Cancel", -- 306
				padding, -- 306
				footerY, -- 306
				w - gap, -- 306
				cancel -- 306
			) -- 306
			local resetLabel = button( -- 307
				panel, -- 307
				"mobile-filter-reset", -- 307
				zh and "重置" or "Reset", -- 307
				padding + w, -- 307
				footerY, -- 307
				w - gap, -- 307
				reset -- 307
			) -- 307
			local applyLabel = button( -- 308
				panel, -- 308
				"mobile-filter-apply", -- 308
				zh and "应用" or "Apply", -- 308
				padding + 2 * w, -- 308
				footerY, -- 308
				w - gap, -- 308
				apply, -- 308
				"primary" -- 308
			) -- 308
			local function hints() -- 309
				cancelLabel.text = zh and "B  取消" or "B Cancel" -- 310
				resetLabel.text = zh and "X  重置" or "X Reset" -- 311
				applyLabel.text = zh and "Start 应用" or "Start Apply" -- 312
				if applyLabel.width > w - gap - 8 then -- 312
					applyLabel.text = zh and "应用" or "Apply" -- 313
				end -- 313
			end -- 309
			if props.gamepad then -- 309
				hints() -- 315
			end -- 315
			local initialTag = __TS__ArraySome( -- 316
				focusRows, -- 316
				function(____, row) return __TS__ArraySome( -- 316
					row, -- 316
					function(____, item) return item.id == props.focus end -- 316
				) end -- 316
			) and props.focus or "mobile-filter-0" -- 316
			attachGamepad( -- 317
				overlay, -- 317
				{ -- 317
					initialTag = initialTag, -- 317
					initiallyActive = props.gamepad, -- 317
					compactFocus = true, -- 317
					onActive = function() -- 318
						indexFocus.gamepad = true -- 318
						hints() -- 318
					end, -- 318
					onBack = cancel, -- 319
					onActivate = function(target) -- 320
						usingPad = true -- 320
						target:emit("Tapped") -- 320
						usingPad = false -- 320
					end, -- 320
					onButton = function(key, _id, selectedTag) -- 321
						if key == "dpleft" or key == "dpright" or key == "dpup" or key == "dpdown" then -- 321
							local next = nextFilterControl(focusRows, selectedTag or initialTag, key) -- 323
							if next ~= nil then -- 323
								selectGamepadNode(overlay, next) -- 325
								local ____this_6 -- 325
								____this_6 = props -- 326
								local ____opt_5 = ____this_6.onFilterFocus -- 326
								if ____opt_5 ~= nil then -- 326
									____opt_5(____this_6, next) -- 326
								end -- 326
							end -- 326
							return true -- 328
						end -- 328
						usingPad = true -- 330
						if key == "start" then -- 330
							apply() -- 331
						elseif key == "x" then -- 331
							reset() -- 332
						elseif key == "leftshoulder" or key == "rightshoulder" then -- 332
							change(key == "leftshoulder" and -1 or 1) -- 333
						else -- 333
							usingPad = false -- 334
							return false -- 334
						end -- 334
						usingPad = false -- 335
						return true -- 336
					end -- 321
				} -- 321
			) -- 321
		end -- 207
		if props.dialogOnly and props.draft then -- 207
			showFilter(props.draft) -- 343
			return root -- 344
		end -- 344
		if showTags then -- 344
			local filter = ____exports.createFilterButton( -- 347
				filterTag, -- 347
				props.selected, -- 347
				props.zh, -- 347
				false, -- 347
				function() return openFilter() end -- 347
			) -- 347
			filter.position = Vec2(headerHeight > 72 and 14 or props.width - 202, props.height - (headerHeight > 72 and 101 or 57)) -- 348
			filter:addTo(root) -- 349
		end -- 349
		local footerHeight = canRefresh and 64 or 36 -- 351
		addLabel( -- 352
			root, -- 352
			((discover and (props.zh and "发现作品" or "DISCOVER") or (props.zh and "本地作品" or "LOCAL")) .. " · ") .. tostring(#props.entries), -- 352
			18, -- 352
			goTheme.text, -- 352
			16, -- 353
			props.height - 34 -- 353
		) -- 353
		local back = Node() -- 354
		back.tag = backTag -- 354
		back.anchor = Vec2.zero -- 354
		back.position = Vec2(props.width - 96, props.height - 62) -- 355
		back.size = Size(80, 44) -- 355
		back.touchEnabled = true -- 355
		back.swallowTouches = true -- 355
		local backIcon = toNode(GoIcon({name = "next", x = 68, y = 13, size = 18})) -- 356
		if backIcon then -- 356
			back:addChild(backIcon) -- 357
		end -- 357
		pressFeedback(back) -- 358
		back:onTapped(props.onClose) -- 359
		back:addTo(root) -- 359
		addLabel( -- 360
			back, -- 360
			props.zh and "返回" or "Back", -- 360
			14, -- 360
			goTheme.brand, -- 360
			60, -- 360
			22, -- 360
			Vec2(1, 0.5) -- 360
		) -- 360
		local groups = groupFeedProjects(props.entries, props.sortCache) -- 362
		local listX = railWidth + 8 -- 363
		local listWidth = math.max(40, props.width - listX - 14) -- 364
		local listHeight = math.max(40, props.height - headerHeight - footerHeight) -- 365
		local scroll = ScrollArea({ -- 366
			width = listWidth, -- 366
			height = listHeight, -- 366
			paddingX = 0, -- 366
			paddingY = 28, -- 366
			scrollBar = false -- 366
		}) -- 366
		scroll.tag = "mobile-project-index-scroll" -- 367
		scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2) -- 367
		scroll:addTo(root) -- 367
		local flat = {} -- 368
		local groupOffsets = {} -- 369
		local groupFirstRows = {} -- 370
		local function isCurrent(entry) -- 371
			local ____temp_11 = entry == props.current -- 371
			if not ____temp_11 then -- 371
				local ____temp_10 = entry.fileName ~= nil -- 372
				if ____temp_10 then -- 372
					local ____entry_fileName_9 = entry.fileName -- 372
					local ____opt_7 = props.current -- 372
					____temp_10 = ____entry_fileName_9 == (____opt_7 and ____opt_7.fileName) -- 372
				end -- 372
				____temp_11 = ____temp_10 -- 371
			end -- 371
			local ____temp_11_16 = ____temp_11 -- 371
			if not ____temp_11_16 then -- 371
				local ____temp_15 = entry.workDir ~= nil -- 373
				if ____temp_15 then -- 373
					local ____entry_workDir_14 = entry.workDir -- 373
					local ____opt_12 = props.current -- 373
					____temp_15 = ____entry_workDir_14 == (____opt_12 and ____opt_12.workDir) -- 373
				end -- 373
				____temp_11_16 = ____temp_15 -- 371
			end -- 371
			return ____temp_11_16 -- 371
		end -- 371
		local total = 0 -- 374
		do -- 374
			local groupIndex = 0 -- 375
			while groupIndex < #groups do -- 375
				local group = groups[groupIndex + 1] -- 376
				groupOffsets[#groupOffsets + 1] = total -- 377
				groupFirstRows[#groupFirstRows + 1] = #flat -- 378
				local heading = Node() -- 379
				heading.tag = "mobile-project-index-group-" .. group.key -- 379
				heading.anchor = Vec2(0, 1) -- 380
				heading.position = Vec2(0, listHeight - total) -- 380
				heading.size = Size(listWidth, groupHeight) -- 381
				heading:addTo(scroll.view) -- 381
				local groupTitle = group.key == "#" and (props.zh and "其它" or "Other") or group.key -- 382
				local headingBg = DrawNode() -- 383
				headingBg:drawSegment( -- 384
					Vec2(38, 18), -- 384
					Vec2(listWidth - 4, 18), -- 384
					0.5, -- 384
					Color(goTheme.border) -- 384
				) -- 384
				headingBg:addTo(heading) -- 385
				addLabel( -- 386
					heading, -- 386
					groupTitle, -- 386
					12, -- 386
					goTheme.brand, -- 386
					8, -- 386
					18 -- 386
				) -- 386
				total = total + groupHeight -- 387
				for ____, entry in ipairs(group.entries) do -- 388
					flat[#flat + 1] = {entry = entry, groupIndex = groupIndex, centerFromTop = total + rowHeight / 2} -- 389
					total = total + rowHeight -- 390
				end -- 390
				groupIndex = groupIndex + 1 -- 375
			end -- 375
		end -- 375
		local function rowTag(index) -- 393
			return "mobile-project-index-entry-" .. tostring(index) -- 393
		end -- 393
		local titleLimit = math.max( -- 394
			6, -- 394
			math.floor((listWidth - (discover and 108 or 54)) / 10) -- 394
		) -- 394
		local function mountRow(index, offset) -- 395
			local ____flat_index_17 = flat[index + 1] -- 396
			local entry = ____flat_index_17.entry -- 396
			local centerFromTop = ____flat_index_17.centerFromTop -- 396
			local top = listHeight + offset - centerFromTop + rowHeight / 2 -- 397
			local row = Node() -- 398
			row.tag = rowTag(index) -- 398
			row.anchor = Vec2(0, 1) -- 398
			row.position = Vec2(0, top) -- 399
			row.size = Size(listWidth, rowHeight) -- 399
			row.visible = top >= 0 and top - rowHeight <= listHeight -- 400
			pressFeedback(row) -- 401
			row.touchEnabled = true -- 401
			row.swallowTouches = true -- 401
			row:onTapped(function() return props:onSelect(entry) end) -- 402
			row:addTo(scroll.view) -- 402
			local selected = isCurrent(entry) -- 403
			local rowBg = DrawNode() -- 404
			rowBg:drawSegment( -- 405
				Vec2(8, 1), -- 405
				Vec2(listWidth - 8, 1), -- 405
				0.5, -- 405
				Color(goTheme.border) -- 405
			) -- 405
			if selected then -- 405
				rowBg:drawSegment( -- 406
					Vec2(5, 13), -- 406
					Vec2(5, rowHeight - 13), -- 406
					1.5, -- 406
					Color(goTheme.brand) -- 406
				) -- 406
			end -- 406
			rowBg:addTo(row) -- 407
			addLabel( -- 408
				row, -- 408
				ellipsize(entry.title, titleLimit), -- 408
				14, -- 408
				selected and goTheme.brand or goTheme.text, -- 409
				16, -- 409
				rowHeight / 2 -- 409
			) -- 409
			if discover and entry.installed then -- 409
				addLabel( -- 410
					row, -- 410
					props.zh and "已下载" or "Ready", -- 410
					11, -- 410
					goTheme.brand, -- 410
					listWidth - 8, -- 410
					rowHeight / 2, -- 410
					Vec2(1, 0.5) -- 410
				) -- 410
			end -- 410
			return row -- 411
		end -- 395
		local function firstRowAtOrAfter(y) -- 413
			local first = 0 -- 414
			local last = #flat -- 415
			while first < last do -- 415
				local middle = math.floor((first + last) / 2) -- 417
				if flat[middle + 1].centerFromTop < y then -- 417
					first = middle + 1 -- 418
				else -- 418
					last = middle -- 419
				end -- 419
			end -- 419
			return first -- 421
		end -- 413
		local mountedRows = {} -- 423
		local mountedFirst = 0 -- 424
		local mountedEnd = 0 -- 425
		local function updateRows(offset) -- 426
			local first = firstRowAtOrAfter(offset - rowBuffer) -- 427
			local ____end = firstRowAtOrAfter(offset + listHeight + rowBuffer) -- 428
			if first == mountedFirst and ____end == mountedEnd then -- 428
				return -- 429
			end -- 429
			do -- 429
				local i = mountedFirst -- 430
				while i < mountedEnd do -- 430
					do -- 430
						if i >= first and i < ____end then -- 430
							goto __continue90 -- 431
						end -- 431
						local ____opt_18 = mountedRows[i] -- 431
						if ____opt_18 ~= nil then -- 431
							____opt_18:removeFromParent(true) -- 432
						end -- 432
						mountedRows[i] = nil -- 433
					end -- 433
					::__continue90:: -- 433
					i = i + 1 -- 430
				end -- 430
			end -- 430
			do -- 430
				local i = first -- 435
				while i < ____end do -- 435
					if i < mountedFirst or i >= mountedEnd then -- 435
						mountedRows[i] = mountRow(i, offset) -- 436
					end -- 436
					i = i + 1 -- 435
				end -- 435
			end -- 435
			mountedFirst = first -- 438
			mountedEnd = ____end -- 439
		end -- 426
		if #groups == 0 then -- 426
			addLabel( -- 442
				scroll.view, -- 442
				discover and (props.discoverEmptyTitle or (props.zh and "暂无发现作品" or "No discovered games yet")) or (props.zh and "还没有本地作品" or "No local games yet"), -- 442
				14, -- 442
				goTheme.muted, -- 442
				listWidth / 2, -- 443
				listHeight / 2, -- 443
				Vec2(0.5, 0.5) -- 443
			) -- 443
		end -- 443
		scroll:resetSize(listWidth, listHeight, listWidth, total) -- 445
		local function maxOffset() -- 446
			return math.max(0, total - listHeight) -- 446
		end -- 446
		local function scrollToOffset(offset) -- 447
			scroll:unschedule() -- 448
			scroll:scrollTo(Vec2( -- 449
				0, -- 449
				math.max( -- 449
					0, -- 449
					math.min( -- 449
						maxOffset(), -- 449
						offset -- 449
					) -- 449
				) -- 449
			)) -- 449
		end -- 447
		local selectedIndex = indexFocus.entryId == nil and -1 or __TS__ArrayFindIndex( -- 451
			flat, -- 451
			function(____, item) return item.entry.id == indexFocus.entryId end -- 451
		) -- 451
		if selectedIndex < 0 then -- 451
			selectedIndex = math.max( -- 452
				0, -- 452
				__TS__ArrayFindIndex( -- 452
					flat, -- 452
					function(____, item) return isCurrent(item.entry) end -- 452
				) -- 452
			) -- 452
		end -- 452
		local headerTag = showTags and filterTag or backTag -- 453
		local refreshFocusable = canRefresh and (not props.refreshing or indexFocus.action == refreshTag) -- 456
		local function focus(action) -- 457
			local ____opt_20 = flat[selectedIndex + 1] -- 457
			indexFocus.entryId = ____opt_20 and ____opt_20.entry.id -- 458
			indexFocus.action = action -- 459
			selectGamepadNode( -- 460
				root, -- 460
				action or rowTag(selectedIndex) -- 460
			) -- 460
		end -- 457
		local popup = Node() -- 463
		popup.visible = false -- 463
		popup.position = Vec2(railWidth + 48, props.height / 2) -- 463
		popup:addTo(root) -- 463
		local popupShape = DrawNode() -- 464
		popupShape:drawPolygon( -- 465
			roundedVerts( -- 465
				-28, -- 465
				-28, -- 465
				56, -- 465
				56, -- 465
				16 -- 465
			), -- 465
			Color(goTheme.panel), -- 465
			goTheme.borderWidth / 2, -- 465
			Color(goTheme.border) -- 465
		) -- 465
		popupShape:addTo(popup) -- 465
		local popupLabel = addLabel( -- 466
			popup, -- 466
			"", -- 466
			18, -- 466
			goTheme.brand, -- 466
			0, -- 466
			0, -- 466
			Vec2(0.5, 0.5) -- 466
		) -- 466
		popupLabel.tag = "mobile-project-index-popup-label" -- 467
		local rail = Node() -- 468
		rail.tag = "mobile-project-index-rail" -- 468
		rail.anchor = Vec2.zero -- 468
		rail.position = Vec2(0, footerHeight) -- 469
		rail.size = Size(railWidth, listHeight) -- 469
		rail.touchEnabled = #groups > 0 -- 470
		rail.swallowTouches = true -- 470
		rail:addTo(root) -- 470
		local railLabels = {} -- 471
		do -- 471
			local i = 0 -- 472
			while i < #groups do -- 472
				local y = listHeight - (i + 0.5) * listHeight / #groups -- 473
				railLabels[#railLabels + 1] = addLabel( -- 474
					rail, -- 474
					groups[i + 1].key, -- 474
					#groups > 20 and 9 or 11, -- 474
					goTheme.muted, -- 474
					railWidth / 2, -- 474
					y, -- 474
					Vec2(0.5, 0.5) -- 474
				) -- 474
				i = i + 1 -- 472
			end -- 472
		end -- 472
		local ____opt_22 = flat[selectedIndex + 1] -- 472
		local activeGroup = ____opt_22 and ____opt_22.groupIndex or 0 -- 476
		local function selectGroup(groupIndex, showPopup) -- 477
			if #groups == 0 then -- 477
				return -- 478
			end -- 478
			activeGroup = math.max( -- 479
				0, -- 479
				math.min(#groups - 1, groupIndex) -- 479
			) -- 479
			do -- 479
				local i = 0 -- 480
				while i < #railLabels do -- 480
					railLabels[i + 1].color3 = Color3(i == activeGroup and goTheme.brand or goTheme.muted) -- 480
					i = i + 1 -- 480
				end -- 480
			end -- 480
			popupLabel.text = groups[activeGroup + 1].key == "#" and (props.zh and "其它" or "Other") or groups[activeGroup + 1].key -- 481
			popup.visible = showPopup -- 482
		end -- 477
		selectGroup(activeGroup, false) -- 484
		scroll:slot( -- 485
			"Scrolled", -- 485
			function() -- 485
				local offset = scroll.offset.y -- 486
				updateRows(offset) -- 487
				local selected = flat[selectedIndex + 1] -- 488
				if selected == nil or selected.centerFromTop >= offset and selected.centerFromTop <= offset + listHeight then -- 488
					return -- 489
				end -- 489
				local nearest = selected.centerFromTop < offset and firstRowAtOrAfter(offset) or firstRowAtOrAfter(offset + listHeight) - 1 -- 490
				selectedIndex = math.max( -- 493
					0, -- 493
					math.min(#flat - 1, nearest) -- 493
				) -- 493
				selectGroup(flat[selectedIndex + 1].groupIndex, popup.visible) -- 494
				focus(indexFocus.action) -- 495
			end -- 485
		) -- 485
		if flat[selectedIndex + 1] ~= nil then -- 485
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 497
		end -- 497
		local function jumpToGroup(worldLocation) -- 498
			if #groups == 0 then -- 498
				return -- 499
			end -- 499
			local point = rail:convertToNodeSpace(worldLocation) -- 500
			if point.x < 0 or point.x > railWidth or point.y < 0 or point.y > listHeight then -- 500
				popup.visible = false -- 502
				return -- 503
			end -- 503
			popup.y = footerHeight + math.max( -- 505
				32, -- 505
				math.min(listHeight - 32, point.y) -- 505
			) -- 505
			local groupIndex = math.min( -- 506
				#groups - 1, -- 506
				math.floor((listHeight - point.y) / listHeight * #groups) -- 506
			) -- 506
			selectedIndex = groupFirstRows[groupIndex + 1] -- 507
			selectGroup(groupIndex, true) -- 508
			scrollToOffset(groupOffsets[groupIndex + 1]) -- 509
			focus() -- 510
		end -- 498
		rail:onTapBegan(function(touch) return jumpToGroup(touch.worldLocation) end) -- 512
		rail:onTapMoved(function(touch) -- 514
			if popup.visible then -- 514
				jumpToGroup(touch.worldLocation) -- 514
			end -- 514
		end) -- 514
		rail:onTapEnded(function() -- 515
			popup.visible = false -- 515
		end) -- 515
		root:onAppEvent(function(event) -- 516
			if event == "WindowFocusLost" or event == "WindowHidden" or event == "WillEnterBackground" or event == "DidEnterBackground" then -- 516
				popup.visible = false -- 518
			end -- 518
		end) -- 516
		local function hint() -- 521
			if not indexFocus.gamepad then -- 521
				return props.zh and "拖动左侧刻度快速定位" or "Drag the index to jump" -- 522
			end -- 522
			local filter = showTags and (props.zh and "Y 筛选 · " or "Y Filter · ") or "" -- 523
			local refresh = canRefresh and (props.zh and "X 刷新 · " or "X Refresh · ") or "" -- 524
			return (filter .. refresh) .. (props.zh and "B 返回" or "B Back") -- 525
		end -- 521
		local showHint -- 527
		if canRefresh then -- 527
			local refresh = Node() -- 529
			refresh.tag = refreshTag -- 529
			refresh.anchor = Vec2.zero -- 530
			refresh.position = Vec2(16, 10) -- 530
			refresh.size = Size(76, 44) -- 530
			refresh.touchEnabled = refreshFocusable -- 531
			refresh.swallowTouches = true -- 531
			pressFeedback(refresh) -- 532
			refresh:onTapped(function() -- 532
				if not props.refreshing then -- 532
					local ____this_25 -- 532
					____this_25 = props -- 532
					local ____opt_24 = ____this_25.onRefresh -- 532
					if ____opt_24 ~= nil then -- 532
						____opt_24(____this_25) -- 532
					end -- 532
				end -- 532
			end) -- 532
			refresh:addTo(root) -- 532
			local border = DrawNode() -- 533
			border.renderOrder = 15001 -- 533
			border:drawPolygon( -- 534
				roundedVerts( -- 534
					0, -- 534
					6, -- 534
					76, -- 534
					32, -- 534
					16 -- 534
				), -- 534
				Color(0), -- 534
				goTheme.borderWidth / 2, -- 534
				Color(goTheme.border) -- 534
			) -- 534
			border:addTo(refresh) -- 534
			addLabel( -- 535
				refresh, -- 535
				props.refreshing and (props.zh and "刷新中…" or "Syncing…") or (props.zh and "刷新" or "Refresh"), -- 535
				12, -- 535
				props.refreshing and goTheme.muted or goTheme.brand, -- 536
				38, -- 536
				22, -- 536
				Vec2(0.5, 0.5) -- 536
			) -- 536
			local status = addLabel( -- 537
				root, -- 537
				"", -- 537
				11, -- 537
				goTheme.muted, -- 537
				104, -- 537
				32 -- 537
			) -- 537
			status.tag = "mobile-project-index-refresh-status" -- 538
			local currentStatus = props.refreshStatus or "" -- 539
			showHint = function() -- 540
				if currentStatus == "" then -- 540
					status.text = hint() -- 541
					return -- 541
				end -- 541
				local width = props.width - 120 -- 542
				local text = ellipsize( -- 543
					(string.gsub(currentStatus, "[\r\n]+", " ")), -- 543
					math.max( -- 543
						4, -- 543
						math.floor(width / 11) -- 543
					) -- 543
				) -- 543
				status.text = indexFocus.gamepad and not props.refreshing and (hint() .. "  ·  ") .. text or text -- 544
				if status.width > width then -- 544
					status.text = text -- 545
				end -- 545
			end -- 540
			local ____this_27 -- 540
			____this_27 = props -- 547
			local ____opt_26 = ____this_27.onStatusReady -- 547
			if ____opt_26 ~= nil then -- 547
				____opt_26( -- 547
					____this_27, -- 547
					function(message) -- 547
						currentStatus = message -- 547
						showHint() -- 547
					end -- 547
				) -- 547
			end -- 547
		else -- 547
			local status = addLabel( -- 549
				root, -- 549
				"", -- 549
				11, -- 549
				goTheme.muted, -- 549
				props.width / 2, -- 549
				footerHeight / 2, -- 549
				Vec2(0.5, 0.5) -- 549
			) -- 549
			showHint = function() -- 550
				status.text = hint() -- 550
			end -- 550
		end -- 550
		showHint() -- 552
		local function moveSelection(delta) -- 553
			if #flat == 0 then -- 553
				return -- 554
			end -- 554
			selectedIndex = math.max( -- 555
				0, -- 555
				math.min(#flat - 1, selectedIndex + delta) -- 555
			) -- 555
			scrollToOffset(flat[selectedIndex + 1].centerFromTop - listHeight / 2) -- 556
			selectGroup(flat[selectedIndex + 1].groupIndex, false) -- 557
			focus() -- 558
		end -- 553
		local actions = {backTag} -- 560
		if showTags then -- 560
			actions[#actions + 1] = filterTag -- 561
		end -- 561
		if #flat > 0 then -- 561
			actions[#actions + 1] = "list" -- 562
		end -- 562
		if refreshFocusable then -- 562
			actions[#actions + 1] = refreshTag -- 563
		end -- 563
		local initialTag = indexFocus.action ~= nil and __TS__ArrayIndexOf(actions, indexFocus.action) >= 0 and indexFocus.action or (#flat > 0 and rowTag(selectedIndex) or headerTag) -- 564
		local gamepadOptions = { -- 566
			initialTag = initialTag, -- 567
			initiallyActive = indexFocus.gamepad, -- 568
			onActive = function() -- 569
				indexFocus.gamepad = true -- 569
				showHint() -- 569
			end, -- 569
			onBack = function() return props:onClose() end, -- 570
			onScroll = function(amount) return scrollToOffset(scroll.offset.y + amount) end, -- 571
			onButton = function(button, _id, selectedTag) -- 572
				local tag = selectedTag or initialTag -- 573
				local header = tag == filterTag or tag == backTag -- 574
				local list = not header and tag ~= refreshTag -- 575
				if showTags and (button == "y" or button == "a" and tag == filterTag) then -- 575
					local ____list_28 -- 577
					if list then -- 577
						____list_28 = nil -- 577
					else -- 577
						____list_28 = tag -- 577
					end -- 577
					indexFocus.action = ____list_28 -- 577
					local ____opt_29 = flat[selectedIndex + 1] -- 577
					indexFocus.entryId = ____opt_29 and ____opt_29.entry.id -- 578
					openFilter(true) -- 579
					return true -- 580
				end -- 580
				if button == "x" and canRefresh then -- 580
					if not props.refreshing then -- 580
						local ____this_32 -- 580
						____this_32 = props -- 582
						local ____opt_31 = ____this_32.onRefresh -- 582
						if ____opt_31 ~= nil then -- 582
							____opt_31(____this_32) -- 582
						end -- 582
					end -- 582
					return true -- 582
				end -- 582
				if button == "leftshoulder" or button == "rightshoulder" then -- 582
					local pos = __TS__ArrayIndexOf(actions, list and "list" or tag) -- 584
					local next = actions[(pos + #actions + (button == "leftshoulder" and -1 or 1)) % #actions + 1] -- 585
					if next == "list" then -- 585
						moveSelection(0) -- 586
					else -- 586
						focus(next) -- 587
					end -- 587
					return true -- 588
				end -- 588
				if button == "dpup" then -- 588
					if not header then -- 588
						if #flat == 0 or list and selectedIndex == 0 then -- 588
							focus(headerTag) -- 592
						else -- 592
							moveSelection(list and -1 or 0) -- 593
						end -- 593
					end -- 593
					return true -- 595
				end -- 595
				if button == "dpdown" then -- 595
					if header and #flat > 0 then -- 595
						moveSelection(0) -- 598
					elseif list and selectedIndex + 1 < #flat then -- 598
						moveSelection(1) -- 599
					elseif refreshFocusable then -- 599
						focus(refreshTag) -- 600
					end -- 600
					return true -- 601
				end -- 601
				if button == "dpleft" or button == "dpright" then -- 601
					if header then -- 601
						focus(button == "dpleft" and headerTag or backTag) -- 604
					elseif list then -- 604
						local nextGroup = activeGroup + (button == "dpright" and 1 or -1) -- 606
						if nextGroup >= 0 and nextGroup < #groups then -- 606
							selectedIndex = groupFirstRows[nextGroup + 1] -- 607
							moveSelection(0) -- 607
						end -- 607
					end -- 607
					return true -- 609
				end -- 609
				return false -- 612
			end -- 572
		} -- 572
		if showTags and props.draft then -- 572
			showFilter(props.draft) -- 615
		else -- 615
			attachGamepad(root, gamepadOptions) -- 616
		end -- 616
		return root -- 617
	end -- 153
	return React.createElement("custom-node", { -- 619
		tag = "mobile-project-index-container", -- 619
		x = props.x, -- 619
		y = props.y, -- 619
		width = props.width, -- 619
		height = props.height, -- 619
		order = 15000, -- 619
		renderOrder = 15000, -- 619
		onCreate = onCreate -- 619
	}) -- 619
end -- 123
return ____exports -- 123