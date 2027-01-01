-- [tsx]: Handheld.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local ____Dora = require("Dora") -- 2
local Color3 = ____Dora.Color3 -- 2
local Label = ____Dora.Label -- 2
local Node = ____Dora.Node -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 3
local ____Mascot = require("Dev.Mobile.Mascot") -- 5
local DoraMascot = ____Mascot.DoraMascot -- 5
local ____Motion = require("Dev.Mobile.Motion") -- 6
local pressFeedback = ____Motion.pressFeedback -- 6
local ____Theme = require("Dev.Mobile.Theme") -- 7
local theme = ____Theme.goTheme -- 7
local ____TextInput = require("Dev.Mobile.TextInput") -- 8
local inputLength = ____TextInput.inputLength -- 8
local inputSlice = ____TextInput.inputSlice -- 8
local ____Visual = require("Dev.Mobile.Visual") -- 9
local GoIcon = ____Visual.GoIcon -- 9
local RoundedStencil = ____Visual.RoundedStencil -- 9
local Surface = ____Visual.SceneSurface -- 9
local font = theme.font -- 11
function ____exports.LayoutDialog(props) -- 20
	local ____props_0 = props -- 25
	local width = ____props_0.width -- 25
	local height = ____props_0.height -- 25
	local zh = ____props_0.zh -- 25
	local w = math.min(452, width - 24) -- 26
	local h = math.min(268, height - 20) -- 26
	local cell = (w - 52) / 2 -- 27
	local tile = h - 108 -- 27
	return React.createElement( -- 28
		"node", -- 28
		{ -- 28
			tag = "mobile-layout-dialog", -- 28
			order = 3000, -- 28
			renderGroup = true, -- 28
			renderOrder = 3000, -- 28
			width = width, -- 28
			height = height, -- 28
			anchorX = 0, -- 28
			anchorY = 0, -- 28
			touchEnabled = true, -- 28
			swallowTouches = true, -- 28
			onTapped = props.onCancel -- 28
		}, -- 28
		React.createElement( -- 28
			"draw-node", -- 28
			nil, -- 28
			React.createElement("rect-shape", { -- 28
				centerX = width / 2, -- 28
				centerY = height / 2, -- 28
				width = width, -- 28
				height = height, -- 28
				fillColor = theme.scrim -- 28
			}) -- 28
		), -- 28
		React.createElement( -- 28
			"node", -- 28
			{ -- 28
				x = (width - w) / 2, -- 28
				y = (height - h) / 2, -- 28
				width = w, -- 28
				height = h, -- 28
				anchorX = 0, -- 28
				anchorY = 0, -- 28
				touchEnabled = true, -- 28
				swallowTouches = true -- 28
			}, -- 28
			React.createElement(Surface, { -- 28
				width = w, -- 28
				height = h, -- 28
				radius = 18, -- 28
				fillColor = theme.panel, -- 28
				borderWidth = 1, -- 28
				borderColor = theme.border, -- 28
				renderOrder = 1 -- 28
			}), -- 28
			React.createElement("label", { -- 28
				x = 20, -- 28
				y = h - 29, -- 28
				anchorX = 0, -- 28
				fontName = font, -- 28
				fontSize = 19, -- 28
				text = zh and "界面布局" or "Go layout", -- 28
				color3 = theme.text, -- 28
				renderOrder = 3 -- 28
			}), -- 28
			React.createElement( -- 28
				"node", -- 28
				{ -- 28
					x = w - 52, -- 28
					y = h - 49, -- 28
					anchorX = 0, -- 28
					anchorY = 0, -- 28
					width = 40, -- 28
					height = 40, -- 28
					touchEnabled = true, -- 28
					swallowTouches = true, -- 28
					onTapped = props.onCancel, -- 28
					renderOrder = 3 -- 28
				}, -- 28
				React.createElement(GoIcon, {name = "close", x = 11, y = 11, size = 18}) -- 28
			), -- 28
			__TS__ArrayMap( -- 40
				{false, true}, -- 40
				function(____, pad, i) -- 40
					local selected = props.handheld == pad -- 41
					local ink = selected and theme.brand or theme.buttonText -- 42
					local scale = math.min(1, (tile - 44) / 86, cell / 150) -- 43
					local ____React_createElement_8 = React.createElement -- 43
					local ____temp_6 = { -- 43
						tag = pad and "mobile-layout-handheld" or "mobile-layout-touch", -- 43
						x = 18 + i * (cell + 16), -- 43
						y = 50, -- 43
						width = cell, -- 43
						height = tile, -- 43
						anchorX = 0, -- 43
						anchorY = 0, -- 43
						touchEnabled = true, -- 43
						swallowTouches = true, -- 43
						onTapped = function() return props.onChoose(pad) end, -- 43
						onMount = pressFeedback -- 43
					} -- 43
					local ____React_createElement_result_7 = React.createElement(Surface, { -- 43
						width = cell, -- 43
						height = tile, -- 43
						radius = 14, -- 43
						fillColor = selected and theme.selected or theme.button, -- 43
						borderWidth = 1, -- 43
						borderColor = selected and theme.brand or theme.border, -- 43
						renderOrder = 2 -- 43
					}) -- 43
					local ____selected_1 -- 49
					if selected then -- 49
						____selected_1 = React.createElement( -- 49
							"node", -- 49
							{renderOrder = 4}, -- 49
							React.createElement(GoIcon, { -- 49
								name = "check", -- 49
								x = cell - 26, -- 49
								y = tile - 26, -- 49
								size = 17, -- 49
								color = ink -- 49
							}) -- 49
						) -- 49
					else -- 49
						____selected_1 = nil -- 49
					end -- 49
					local ____React_createElement_5 = React.createElement -- 49
					local ____temp_3 = { -- 49
						x = cell / 2, -- 49
						y = tile / 2 + 16, -- 49
						scaleX = scale, -- 49
						scaleY = scale, -- 49
						renderOrder = 3 -- 49
					} -- 49
					local ____React_createElement_result_4 = React.createElement(Surface, { -- 49
						x = pad and -62 or -24, -- 49
						y = pad and -29 or -40, -- 49
						width = pad and 124 or 48, -- 49
						height = pad and 58 or 80, -- 49
						radius = pad and 20 or 9, -- 49
						fillColor = theme.panel, -- 49
						borderWidth = 2, -- 49
						borderColor = ink -- 49
					}) -- 49
					local ____pad_2 -- 53
					if pad then -- 53
						____pad_2 = React.createElement( -- 53
							"node", -- 53
							nil, -- 53
							React.createElement(Surface, { -- 53
								x = -31, -- 53
								y = -20, -- 53
								width = 62, -- 53
								height = 40, -- 53
								radius = 4, -- 53
								fillColor = theme.panelRaised -- 53
							}), -- 53
							React.createElement( -- 53
								"draw-node", -- 53
								nil, -- 53
								React.createElement("rect-shape", {centerX = -46, width = 16, height = 5, fillColor = ink}), -- 53
								React.createElement("rect-shape", {centerX = -46, width = 5, height = 16, fillColor = ink}), -- 53
								__TS__ArrayMap( -- 58
									{0, 1, 2, 3}, -- 58
									function(____, j) return React.createElement( -- 58
										"dot-shape", -- 58
										{ -- 58
											x = 46 + 7 * math.cos(j * math.pi / 2), -- 58
											y = 7 * math.sin(j * math.pi / 2), -- 58
											radius = 2.6, -- 58
											color = ink -- 58
										} -- 58
									) end -- 58
								) -- 58
							) -- 58
						) -- 58
					else -- 58
						____pad_2 = React.createElement( -- 58
							"node", -- 58
							nil, -- 58
							React.createElement(Surface, { -- 58
								x = -18, -- 58
								y = -28, -- 58
								width = 36, -- 58
								height = 56, -- 58
								radius = 4, -- 58
								fillColor = theme.panelRaised -- 58
							}), -- 58
							React.createElement(Surface, { -- 58
								x = -7, -- 58
								y = -35, -- 58
								width = 14, -- 58
								height = 2, -- 58
								radius = 1, -- 58
								fillColor = ink -- 58
							}) -- 58
						) -- 58
					end -- 58
					return ____React_createElement_8( -- 44
						"node", -- 44
						____temp_6, -- 44
						____React_createElement_result_7, -- 44
						____selected_1, -- 44
						____React_createElement_5( -- 44
							"node", -- 44
							____temp_3, -- 44
							____React_createElement_result_4, -- 44
							____pad_2, -- 44
							React.createElement(DoraMascot, {x = 0, y = 0, size = 30, state = "idle"}) -- 44
						), -- 44
						React.createElement("label", { -- 44
							x = cell / 2, -- 44
							y = 24, -- 44
							fontName = font, -- 44
							fontSize = 16, -- 44
							renderOrder = 4, -- 44
							text = pad and (zh and "掌机模式" or "Handheld") or (zh and "移动模式" or "Mobile"), -- 44
							color3 = ink -- 44
						}) -- 44
					) -- 44
				end -- 40
			), -- 40
			React.createElement("label", { -- 40
				x = w / 2, -- 40
				y = 23, -- 40
				fontName = font, -- 40
				fontSize = 13, -- 40
				color3 = theme.muted, -- 40
				text = zh and "← → 选择      A 确认      B 取消" or "← → Select     A Confirm     B Cancel", -- 40
				renderOrder = 3 -- 40
			}) -- 40
		) -- 40
	) -- 40
end -- 20
function ____exports.handheldLayout(width, height) -- 77
	local compact = width < 520 or height < 380 -- 78
	local stacked = width < 520 and height > width -- 79
	local gap = compact and 12 or 20 -- 80
	local bar = compact and 48 or 62 -- 81
	local body = height - bar * 2 - gap -- 82
	local listHeight = stacked and math.floor(body * 0.46) or body -- 83
	local rows = math.max( -- 84
		1, -- 84
		math.min( -- 84
			12, -- 84
			math.floor(listHeight / (compact and 37 or 48)) -- 84
		) -- 84
	) -- 84
	local listWidth = stacked and width - gap * 2 or math.floor((width - gap * 3) * 0.41) -- 85
	return { -- 86
		compact = compact, -- 86
		stacked = stacked, -- 86
		gap = gap, -- 86
		bar = bar, -- 86
		body = body, -- 86
		listHeight = listHeight, -- 86
		listWidth = listWidth, -- 86
		rows = rows -- 86
	} -- 86
end -- 77
local function Line(props) -- 91
	return React.createElement( -- 92
		"custom-node", -- 92
		{ -- 92
			tag = props.tag, -- 92
			x = props.x, -- 92
			y = props.y, -- 92
			anchorX = 0, -- 92
			anchorY = 0.5, -- 92
			onCreate = function() -- 92
				local label = Label(font, props.size, true) -- 93
				local text = (string.gsub(props.text, "[\r\n]+", " ")) -- 94
				label.color3 = Color3(props.color) -- 95
				label.text = text -- 96
				if label.width > props.width then -- 96
					local low = 0 -- 98
					local high = inputLength(text) -- 98
					while low < high do -- 98
						local mid = math.floor((low + high + 1) / 2) -- 100
						label.text = inputSlice(text, 0, mid) .. "…" -- 101
						if label.width <= props.width then -- 101
							low = mid -- 102
						else -- 102
							high = mid - 1 -- 103
						end -- 103
					end -- 103
					label.text = inputSlice(text, 0, low) .. "…" -- 105
				end -- 105
				return label -- 107
			end -- 92
		} -- 92
	) -- 92
end -- 91
local function Summary(props) -- 111
	return React.createElement( -- 112
		"custom-node", -- 112
		{ -- 112
			tag = "mobile-feed-description", -- 112
			width = props.width, -- 112
			height = props.height, -- 112
			onCreate = function() -- 112
				local ____props_9 = props -- 113
				local text = ____props_9.text -- 113
				local width = ____props_9.width -- 113
				local size = ____props_9.size -- 113
				local label = Label(font, size, true) -- 114
				label.textWidth = width -- 115
				label.alignment = "Left" -- 116
				label.lineGap = 3 -- 117
				label.color3 = Color3(theme.muted) -- 118
				label.text = "M" -- 119
				local line = label.height -- 120
				label.text = "M\nM" -- 121
				local step = label.height - line -- 122
				local height = line + math.max( -- 123
					0, -- 123
					math.floor((props.height - line) / step) -- 123
				) * step -- 123
				label.text = text -- 124
				label.anchor = Vec2(0, 1) -- 125
				label.position = Vec2(0, props.height) -- 126
				local root = Node() -- 127
				root.anchor = Vec2.zero -- 128
				local limit = label.height - height -- 129
				if limit <= 0 then -- 129
					root:addChild(label) -- 130
				else -- 130
					local scroll = ScrollArea({ -- 132
						width = width, -- 132
						height = height, -- 132
						viewHeight = label.height, -- 132
						paddingX = 0, -- 132
						paddingY = 0, -- 132
						scrollBar = false -- 132
					}) -- 132
					label.position = Vec2(0, height) -- 133
					scroll.position = Vec2(width / 2, props.height - height / 2) -- 134
					scroll.tag = "mobile-feed-description-scroll" -- 135
					scroll.view:addChild(label) -- 136
					root:addChild(scroll) -- 137
					root:slot( -- 138
						"GamepadScroll", -- 138
						function(amount) -- 138
							scroll.offset = Vec2( -- 139
								0, -- 139
								math.max( -- 139
									0, -- 139
									math.min(limit, scroll.offset.y + amount) -- 139
								) -- 139
							) -- 139
						end -- 138
					) -- 138
				end -- 138
				return root -- 142
			end -- 112
		} -- 112
	) -- 112
end -- 111
local function Shortcut(props) -- 146
	local ____props_10 = props -- 150
	local width = ____props_10.width -- 150
	local primary = ____props_10.primary -- 150
	local compact = ____props_10.compact -- 150
	local keyName = ____props_10.keyName -- 150
	local text = ____props_10.text -- 150
	local size = compact and 18 or 22 -- 151
	local keyWidth = #keyName == 1 and size or #keyName * 6 + 10 -- 152
	local x = text == "" and (width - keyWidth) / 2 or (compact and 5 or 10) -- 153
	local ____React_createElement_14 = React.createElement -- 153
	local ____array_13 = __TS__SparseArrayNew("node", { -- 153
		tag = props.tag, -- 153
		x = props.x, -- 153
		y = props.y - 19, -- 153
		width = width, -- 153
		height = 38, -- 153
		anchorX = 0, -- 153
		anchorY = 0, -- 153
		touchEnabled = not props.disabled, -- 153
		opacity = props.disabled and 0.45 or 1, -- 153
		swallowTouches = true, -- 153
		onMount = pressFeedback, -- 153
		onTapped = props.onTap -- 153
	}) -- 153
	local ____primary_11 -- 156
	if primary then -- 156
		____primary_11 = React.createElement(Surface, {width = width, height = 38, radius = 11, fillColor = theme.brand}) -- 156
	else -- 156
		____primary_11 = nil -- 156
	end -- 156
	__TS__SparseArrayPush( -- 156
		____array_13, -- 156
		____primary_11, -- 156
		React.createElement(Surface, { -- 156
			x = x, -- 156
			y = 19 - size / 2, -- 156
			width = keyWidth, -- 156
			height = size, -- 156
			radius = #keyName == 1 and size / 2 or 5, -- 156
			fillColor = primary and theme.onAccent or theme.button, -- 156
			borderWidth = primary and 0 or 1, -- 156
			borderColor = theme.border -- 156
		}), -- 156
		React.createElement("label", { -- 156
			x = x + keyWidth / 2, -- 156
			y = 19, -- 156
			fontName = font, -- 156
			fontSize = #keyName > 1 and 10 or 13, -- 156
			text = keyName, -- 156
			color3 = primary and theme.brand or theme.text -- 156
		}) -- 156
	) -- 156
	local ____temp_12 -- 161
	if text ~= "" then -- 161
		____temp_12 = React.createElement("label", { -- 161
			x = x + keyWidth + (compact and 4 or 7), -- 161
			y = 19, -- 161
			anchorX = 0, -- 161
			fontName = font, -- 161
			fontSize = compact and 12 or 14, -- 161
			text = text, -- 161
			color3 = primary and theme.onAccent or theme.text -- 161
		}) -- 161
	else -- 161
		____temp_12 = nil -- 162
	end -- 162
	__TS__SparseArrayPush(____array_13, ____temp_12) -- 162
	return ____React_createElement_14(__TS__SparseArraySpread(____array_13)) -- 154
end -- 146
function ____exports.HandheldLibrary(props) -- 166
	local ____props_15 = props -- 186
	local width = ____props_15.width -- 186
	local height = ____props_15.height -- 186
	local zh = ____props_15.zh -- 186
	local entries = ____props_15.entries -- 186
	local index = ____props_15.index -- 186
	local tab = ____props_15.tab -- 186
	local ____exports_handheldLayout_result_16 = ____exports.handheldLayout(width, height) -- 187
	local compact = ____exports_handheldLayout_result_16.compact -- 187
	local stacked = ____exports_handheldLayout_result_16.stacked -- 187
	local gap = ____exports_handheldLayout_result_16.gap -- 187
	local bar = ____exports_handheldLayout_result_16.bar -- 187
	local body = ____exports_handheldLayout_result_16.body -- 187
	local listHeight = ____exports_handheldLayout_result_16.listHeight -- 187
	local listWidth = ____exports_handheldLayout_result_16.listWidth -- 187
	local rows = ____exports_handheldLayout_result_16.rows -- 187
	local item = entries[index + 1] -- 188
	local first = math.floor(index / rows) * rows -- 189
	local step = listHeight / rows -- 190
	local rowHeight = math.floor(step - 8) -- 190
	local bottom = bar + gap / 2 -- 191
	local infoX = stacked and gap or listWidth + gap * 2 -- 192
	local infoY = stacked and bottom + listHeight + gap or bottom -- 193
	local infoWidth = width - infoX - gap -- 194
	local infoHeight = stacked and body - listHeight - gap or body -- 195
	local titleSize = compact and 17 or 22 -- 196
	local details = math.min( -- 197
		math.floor(infoHeight * 0.48), -- 197
		compact and 96 or 130 -- 197
	) -- 197
	local artHeight = infoHeight - details -- 198
	local small = width < 460 -- 199
	local installed = item and item.installed and tab == "discover" -- 200
	local author = item and item.author or "" -- 201
	local metadata = props.status ~= "" and props.status or author .. (installed and (author ~= "" and "  ·  " or "") .. (zh and "已安装" or "Installed") or "") -- 202
	local summaryHeight = details - titleSize * 2 - (metadata ~= "" and 24 or 0) -- 204
	local emptyHeight = math.min(164, body - 8) -- 205
	local hasFilters = props.filterCount ~= nil -- 206
	local canEdit = item and not props.importOnly and (not item.webPlayUrl or item.sourceUrl ~= nil) -- 207
	local single = #entries <= rows -- 208
	local keyWidth = compact and (zh and 65 or 78) or (zh and 84 or 100) -- 209
	local tabWidth = small and (zh and 74 or 88) or (zh and 96 or 112) -- 210
	local pageWidth = small and (single and 0 or 68) or math.min(compact and 112 or 142, listWidth) -- 211
	local headerY = height - bar / 2 -- 212
	local footerY = bar / 2 -- 213
	local ____array_21 = __TS__SparseArrayNew(table.unpack(props.onManage and ({{tag = "mobile-feed-manage", key = "L3", text = zh and "管理" or "Manage", run = props.onManage}}) or ({}))) -- 213
	__TS__SparseArrayPush( -- 213
		____array_21, -- 213
		table.unpack(hasFilters and not item and ({}) or (hasFilters and ({{ -- 216
			tag = "mobile-feed-filter", -- 216
			key = "Y", -- 216
			text = (zh and "筛选" or "Filter") .. (props.filterCount ~= nil and props.filterCount > 0 and " " .. tostring(props.filterCount) or ""), -- 216
			run = props.onFilter -- 217
		}}) or (props.onCreate and ({{tag = "mobile-feed-create", key = "Y", text = zh and "新建" or "New", run = props.onCreate}}) or ({})))) -- 217
	) -- 217
	__TS__SparseArrayPush( -- 217
		____array_21, -- 217
		table.unpack(canEdit and ({{tag = "mobile-feed-remix", key = "X", text = item.webPlayUrl and (zh and "源码" or "Source") or (tab == "local" and (zh and "开发" or "Edit") or "Remix"), run = props.onRemix}}) or ({})) -- 219
	) -- 219
	local shortcuts = {__TS__SparseArraySpread(____array_21)} -- 214
	local playText = not item and (tab == "local" and (zh and "导入" or "Import") or (hasFilters and (zh and "筛选" or "Filter") or (zh and "打开" or "Open"))) or (props.importOnly and (item.installed and (zh and "已下载" or "Saved") or (zh and "下载" or "Get")) or (zh and "试玩" or "Play")) -- 222
	local playWidth = keyWidth + (compact and 4 or 14) -- 225
	local actionWidth = math.min( -- 226
		keyWidth + (hasFilters and 20 or 0), -- 226
		math.floor((width - gap * 2 - playWidth - pageWidth) / math.max(1, #shortcuts)) -- 227
	) -- 227
	local ____React_createElement_53 = React.createElement -- 227
	local ____array_52 = __TS__SparseArrayNew( -- 227
		"node", -- 227
		{tag = "mobile-handheld-library"}, -- 227
		React.createElement(Surface, { -- 227
			x = gap, -- 227
			y = height - bar, -- 227
			width = width - gap * 2, -- 227
			height = 1, -- 227
			radius = 0, -- 227
			fillColor = theme.border -- 227
		}), -- 227
		__TS__ArrayMap( -- 230
			{"discover", "local"}, -- 230
			function(____, kind, i) -- 230
				local active = tab == kind -- 231
				local ink = active and theme.brand or theme.muted -- 232
				local ____React_createElement_24 = React.createElement -- 232
				local ____array_23 = __TS__SparseArrayNew( -- 232
					"node", -- 232
					{ -- 232
						x = gap + i * tabWidth, -- 232
						y = headerY - 20, -- 232
						width = tabWidth, -- 232
						height = 40, -- 232
						anchorX = 0, -- 232
						anchorY = 0, -- 232
						touchEnabled = true, -- 232
						swallowTouches = true, -- 232
						onTapped = function() return props.onTab(kind) end -- 232
					}, -- 232
					React.createElement(Surface, { -- 232
						y = 10, -- 232
						width = 26, -- 232
						height = 20, -- 232
						radius = 5, -- 232
						fillColor = active and theme.selected or theme.button, -- 232
						borderWidth = 1, -- 232
						borderColor = active and theme.brand or theme.border -- 232
					}), -- 232
					React.createElement("label", { -- 232
						x = 13, -- 232
						y = 20, -- 232
						fontName = font, -- 232
						fontSize = 11, -- 232
						text = i == 0 and "LB" or "RB", -- 232
						color3 = ink -- 232
					}), -- 232
					React.createElement("label", { -- 232
						x = 33, -- 232
						y = 20, -- 232
						anchorX = 0, -- 232
						fontName = font, -- 232
						fontSize = small and 13 or 16, -- 232
						text = kind == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 232
						color3 = ink -- 232
					}) -- 232
				) -- 232
				local ____active_22 -- 240
				if active then -- 240
					____active_22 = React.createElement(Surface, { -- 240
						y = 19 - bar / 2, -- 240
						width = tabWidth - 12, -- 240
						height = 3, -- 240
						radius = 1, -- 240
						fillColor = theme.brand -- 240
					}) -- 240
				else -- 240
					____active_22 = nil -- 240
				end -- 240
				__TS__SparseArrayPush(____array_23, ____active_22) -- 240
				return ____React_createElement_24(__TS__SparseArraySpread(____array_23)) -- 233
			end -- 230
		), -- 230
		__TS__ArrayMap( -- 243
			{false, true}, -- 243
			function(____, settings, i) -- 243
				local w = small and 58 or (zh and 100 or 122) -- 244
				return React.createElement(Shortcut, { -- 245
					tag = settings and "mobile-feed-settings" or "mobile-feed-index", -- 245
					x = width - gap - w * (2 - i), -- 245
					y = headerY, -- 245
					width = w, -- 245
					compact = compact, -- 245
					keyName = settings and "SELECT" or "START", -- 245
					text = small and "" or (settings and (zh and "设置" or "Settings") or (zh and "目录" or "Index")), -- 245
					onTap = settings and props.onSettings or props.onIndex -- 245
				}) -- 245
			end -- 243
		) -- 243
	) -- 243
	local ____item_45 -- 250
	if item then -- 250
		local ____React_createElement_44 = React.createElement -- 250
		local ____temp_42 = {tag = "mobile-feed-card-" .. item.id} -- 250
		local ____TS__ArrayMap_result_43 = __TS__ArrayMap( -- 251
			__TS__ArraySlice(entries, first, first + rows), -- 251
			function(____, entry, i) -- 251
				local active = first + i == index -- 252
				local indent = listWidth < 190 and 10 or 44 -- 253
				local ____React_createElement_31 = React.createElement -- 253
				local ____temp_29 = { -- 253
					tag = active and "mobile-handheld-current" or nil, -- 253
					x = gap, -- 253
					y = bottom + listHeight - (i + 0.5) * step, -- 253
					width = listWidth, -- 253
					height = rowHeight, -- 253
					anchorX = 0, -- 253
					anchorY = 0.5, -- 253
					touchEnabled = true, -- 253
					swallowTouches = true, -- 253
					onTapped = function() -- 253
						local ____active_25 -- 256
						if active then -- 256
							____active_25 = props.onPlay() -- 256
						else -- 256
							____active_25 = props.onSelect(first + i) -- 256
						end -- 256
						return ____active_25 -- 256
					end -- 256
				} -- 256
				local ____active_26 -- 257
				if active then -- 257
					____active_26 = React.createElement(Surface, {width = listWidth, height = rowHeight, radius = 11, fillColor = theme.selected}) -- 257
				else -- 257
					____active_26 = nil -- 257
				end -- 257
				local ____temp_27 -- 258
				if indent > 10 then -- 258
					____temp_27 = React.createElement( -- 258
						"label", -- 258
						{ -- 258
							x = 12, -- 258
							y = rowHeight / 2, -- 258
							anchorX = 0, -- 258
							fontName = font, -- 258
							fontSize = 12, -- 258
							text = string.format("%02d", first + i + 1), -- 258
							color3 = active and theme.brand or theme.muted -- 258
						} -- 258
					) -- 258
				else -- 258
					____temp_27 = nil -- 259
				end -- 259
				local ____React_createElement_result_30 = React.createElement(Line, { -- 259
					x = indent, -- 259
					y = rowHeight / 2, -- 259
					width = listWidth - indent - 27, -- 259
					size = compact and 14 or 16, -- 259
					text = entry.title, -- 259
					color = active and theme.brand or theme.text -- 259
				}) -- 259
				local ____active_28 -- 262
				if active then -- 262
					____active_28 = React.createElement(GoIcon, { -- 262
						name = "next", -- 262
						x = listWidth - 25, -- 262
						y = rowHeight / 2 - 8, -- 262
						size = 16, -- 262
						color = theme.brand -- 262
					}) -- 262
				else -- 262
					____active_28 = nil -- 262
				end -- 262
				return ____React_createElement_31( -- 254
					"node", -- 254
					____temp_29, -- 254
					____active_26, -- 254
					____temp_27, -- 254
					____React_createElement_result_30, -- 254
					____active_28 -- 254
				) -- 254
			end -- 251
		) -- 251
		local ____React_createElement_41 = React.createElement -- 251
		local ____array_40 = __TS__SparseArrayNew("node", {x = infoX, y = infoY}) -- 251
		local ____React_createElement_37 = React.createElement -- 251
		local ____temp_35 = { -- 251
			width = infoWidth, -- 251
			height = artHeight, -- 251
			anchorX = 0, -- 251
			anchorY = 0, -- 251
			y = details, -- 251
			stencil = React.createElement(RoundedStencil, {width = infoWidth, height = artHeight, radius = 12}) -- 251
		} -- 251
		local ____React_createElement_result_36 = React.createElement(Surface, { -- 251
			width = infoWidth, -- 251
			height = artHeight, -- 251
			radius = 12, -- 251
			topColor = 4281807917, -- 251
			bottomColor = theme.panelRaised -- 251
		}) -- 251
		local ____item_bannerFile_34 -- 269
		if item.bannerFile then -- 269
			____item_bannerFile_34 = React.createElement( -- 269
				"sprite", -- 269
				{ -- 269
					file = item.bannerFile, -- 269
					x = infoWidth / 2, -- 269
					y = artHeight / 2, -- 269
					onMount = function(s) -- 269
						local ____s_33 = s -- 270
						local ____math_min_result_32 = math.min(infoWidth / s.width, artHeight / s.height) -- 270
						s.scaleY = ____math_min_result_32 -- 270
						____s_33.scaleX = ____math_min_result_32 -- 270
					end -- 269
				} -- 269
			) -- 269
		else -- 269
			____item_bannerFile_34 = React.createElement( -- 269
				DoraMascot, -- 271
				{ -- 271
					state = "idle", -- 271
					x = infoWidth / 2, -- 271
					y = artHeight / 2, -- 271
					size = math.min(110, artHeight * 0.74) -- 271
				} -- 271
			) -- 271
		end -- 271
		__TS__SparseArrayPush( -- 271
			____array_40, -- 271
			____React_createElement_37("clip-node", ____temp_35, ____React_createElement_result_36, ____item_bannerFile_34), -- 271
			React.createElement(Line, { -- 271
				tag = "mobile-feed-current-title", -- 271
				x = 0, -- 271
				y = details - titleSize - 1, -- 271
				width = infoWidth, -- 271
				size = titleSize, -- 271
				text = item.title, -- 271
				color = theme.text -- 271
			}) -- 271
		) -- 271
		local ____temp_38 -- 275
		if metadata ~= "" then -- 275
			____temp_38 = React.createElement(Line, { -- 275
				x = 0, -- 275
				y = details - 2 * titleSize - 7, -- 275
				width = infoWidth, -- 275
				size = compact and 12 or 14, -- 275
				text = metadata, -- 275
				color = theme.brand -- 275
			}) -- 275
		else -- 275
			____temp_38 = nil -- 276
		end -- 276
		__TS__SparseArrayPush(____array_40, ____temp_38) -- 276
		local ____temp_39 -- 277
		if summaryHeight >= 18 then -- 277
			____temp_39 = React.createElement(Summary, {text = item.description or "", width = infoWidth, height = summaryHeight, size = compact and 13 or 15}) -- 277
		else -- 277
			____temp_39 = nil -- 277
		end -- 277
		__TS__SparseArrayPush(____array_40, ____temp_39) -- 277
		____item_45 = ____React_createElement_44( -- 277
			"node", -- 277
			____temp_42, -- 277
			____TS__ArrayMap_result_43, -- 251
			____React_createElement_41(__TS__SparseArraySpread(____array_40)) -- 251
		) -- 251
	else -- 251
		____item_45 = React.createElement( -- 251
			"node", -- 251
			{ -- 251
				tag = "mobile-handheld-current", -- 251
				x = width / 2, -- 251
				y = height / 2, -- 251
				width = width - 2 * gap, -- 251
				height = emptyHeight, -- 251
				touchEnabled = true, -- 251
				swallowTouches = true, -- 251
				onTapped = props.onEmpty -- 251
			}, -- 251
			React.createElement( -- 251
				DoraMascot, -- 281
				{ -- 281
					state = "idle", -- 281
					x = (width - 2 * gap) / 2, -- 281
					y = emptyHeight * 0.65, -- 281
					size = math.min(78, body * 0.42) -- 281
				} -- 281
			), -- 281
			React.createElement("label", { -- 281
				x = (width - 2 * gap) / 2, -- 281
				y = 24, -- 281
				fontName = font, -- 281
				fontSize = compact and 14 or 17, -- 281
				text = props.emptyTitle, -- 281
				textWidth = width - 4 * gap, -- 281
				color3 = theme.text -- 281
			}) -- 281
		) -- 281
	end -- 281
	__TS__SparseArrayPush( -- 281
		____array_52, -- 281
		____item_45, -- 281
		React.createElement(Surface, { -- 281
			x = gap, -- 281
			y = bar, -- 281
			width = width - gap * 2, -- 281
			height = 1, -- 281
			radius = 0, -- 281
			fillColor = theme.border -- 281
		}) -- 281
	) -- 281
	local ____item_49 -- 286
	if item then -- 286
		local ____React_createElement_48 = React.createElement -- 286
		local ____temp_47 = {x = gap, y = footerY} -- 286
		local ____temp_46 -- 287
		if not small then -- 287
			____temp_46 = React.createElement( -- 287
				"label", -- 287
				{ -- 287
					x = pageWidth / 2, -- 287
					fontName = font, -- 287
					fontSize = 13, -- 287
					text = (tostring(index + 1) .. " / ") .. tostring(#entries), -- 287
					color3 = theme.muted -- 287
				} -- 287
			) -- 287
		else -- 287
			____temp_46 = nil -- 288
		end -- 288
		____item_49 = ____React_createElement_48( -- 288
			"node", -- 288
			____temp_47, -- 288
			____temp_46, -- 288
			not single and __TS__ArrayMap( -- 289
				{-1, 1}, -- 289
				function(____, delta) return React.createElement( -- 289
					"node", -- 289
					{ -- 289
						tag = delta < 0 and "mobile-handheld-prev" or "mobile-handheld-next", -- 289
						x = delta < 0 and 17 or pageWidth - 17, -- 289
						width = 34, -- 289
						height = 38, -- 289
						touchEnabled = true, -- 289
						swallowTouches = true, -- 289
						onTapped = function() return props.onPage(delta) end -- 289
					}, -- 289
					React.createElement(GoIcon, {name = delta < 0 and "back" or "next", size = 16, x = 9, y = 11}) -- 289
				) end -- 289
			) or nil -- 289
		) -- 289
	else -- 289
		____item_49 = nil -- 294
	end -- 294
	__TS__SparseArrayPush( -- 294
		____array_52, -- 294
		____item_49, -- 294
		__TS__ArrayMap( -- 295
			shortcuts, -- 295
			function(____, action, i) return React.createElement(Shortcut, { -- 295
				tag = action.tag, -- 295
				x = width - gap - playWidth - (#shortcuts - i) * actionWidth, -- 295
				y = footerY, -- 295
				width = actionWidth, -- 295
				compact = compact, -- 295
				keyName = action.key, -- 295
				text = actionWidth < 62 and action.key == "L3" and "" or action.text, -- 295
				onTap = action.run -- 295
			}) end -- 295
		), -- 295
		React.createElement(Shortcut, { -- 295
			tag = item and "mobile-feed-play" or (hasFilters and "mobile-feed-filter" or "mobile-feed-empty-index"), -- 295
			x = width - gap - playWidth, -- 295
			y = footerY, -- 295
			width = playWidth, -- 295
			compact = compact, -- 295
			primary = true, -- 295
			keyName = "A", -- 295
			text = playText, -- 295
			disabled = props.importOnly and (item and item.installed), -- 295
			onTap = item and props.onPlay or props.onEmpty -- 295
		}) -- 295
	) -- 295
	return ____React_createElement_53(__TS__SparseArraySpread(____array_52)) -- 228
end -- 166
return ____exports -- 166