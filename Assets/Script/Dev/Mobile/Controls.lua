-- [tsx]: Controls.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local fontName -- 1
local ____Motion = require("Dev.Mobile.Motion") -- 1
local pressFeedback = ____Motion.pressFeedback -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 2
local goTheme = ____Theme.goTheme -- 2
local ____DoraX = require("DoraX") -- 3
local React = ____DoraX.React -- 3
local ____Visual = require("Dev.Mobile.Visual") -- 5
local RoundedSurface = ____Visual.SceneSurface -- 5
local GoIcon = ____Visual.GoIcon -- 5
function ____exports.MobileButton(props) -- 13
	local height = props.height or 42 -- 31
	local surfaceRenderOrder = (props.renderOrder or 0) + 1 -- 32
	local ____React_createElement_11 = React.createElement -- 32
	local ____props_tag_1 = props.tag -- 35
	local ____props_x_2 = props.x -- 36
	local ____props_y_3 = props.y -- 37
	local ____props_width_4 = props.width -- 40
	local ____props_renderOrder_5 = props.renderOrder -- 42
	local ____temp_6 = props.disabled and 0.4 or 1 -- 43
	local ____temp_7 = not props.disabled -- 44
	local ____props_disabled_0 -- 46
	if props.disabled then -- 46
		____props_disabled_0 = nil -- 46
	else -- 46
		____props_disabled_0 = props.onTapped -- 46
	end -- 46
	local ____temp_9 = { -- 46
		tag = ____props_tag_1, -- 46
		x = ____props_x_2, -- 46
		y = ____props_y_3, -- 46
		anchorX = 0, -- 46
		anchorY = 0, -- 46
		width = ____props_width_4, -- 46
		height = height, -- 46
		renderOrder = ____props_renderOrder_5, -- 46
		opacity = ____temp_6, -- 46
		touchEnabled = ____temp_7, -- 46
		swallowTouches = true, -- 46
		onTapped = ____props_disabled_0, -- 46
		onMount = pressFeedback -- 46
	} -- 46
	local ____React_createElement_result_10 = React.createElement(RoundedSurface, { -- 46
		width = props.width, -- 46
		height = height, -- 46
		radius = props.segmented and 5 or goTheme.radius, -- 46
		renderOrder = surfaceRenderOrder, -- 46
		topColor = props.segmented and (props.selected and goTheme.selected or 0) or (props.danger and goTheme.danger or (props.primary and goTheme.brand or goTheme.button)), -- 46
		bottomColor = props.segmented and (props.selected and goTheme.selected or 0) or (props.danger and goTheme.danger or (props.primary and goTheme.brand or goTheme.button)), -- 46
		borderWidth = props.segmented and 0 or goTheme.borderWidth, -- 46
		borderColor = props.danger and goTheme.danger or (props.primary and goTheme.brand or goTheme.buttonBorder), -- 46
		shadow = false -- 46
	}) -- 46
	local ____props_icon_8 -- 80
	if props.icon then -- 80
		____props_icon_8 = React.createElement(GoIcon, { -- 80
			name = props.icon, -- 80
			color = (props.primary or props.danger) and goTheme.onAccent or goTheme.buttonText, -- 80
			x = props.text == "" and (props.width - 18) / 2 or 12, -- 80
			y = height / 2 - (props.text == "" and 9 or 7.5), -- 80
			size = props.text == "" and 18 or 15 -- 80
		}) -- 80
	else -- 80
		____props_icon_8 = nil -- 88
	end -- 88
	return ____React_createElement_11( -- 33
		"node", -- 33
		____temp_9, -- 33
		____React_createElement_result_10, -- 33
		____props_icon_8, -- 33
		React.createElement("label", { -- 33
			x = props.width / 2 + (props.icon and 10 or 0), -- 33
			y = height / 2, -- 33
			fontName = fontName, -- 33
			fontSize = props.fontSize or 12, -- 33
			text = props.text, -- 33
			color3 = props.segmented and (props.selected and goTheme.brand or goTheme.muted) or ((props.primary or props.danger) and goTheme.onAccent or goTheme.buttonText) -- 33
		}) -- 33
	) -- 33
end -- 13
fontName = goTheme.font -- 7
function ____exports.MobileNewButton(props) -- 9
	return React.createElement( -- 10
		____exports.MobileButton, -- 10
		__TS__ObjectAssign({}, props, {width = 76, height = 32, fontSize = 11, icon = "plus"}) -- 10
	) -- 10
end -- 9
function ____exports.MobileChoiceButton(props) -- 101
	local ____React_createElement_29 = React.createElement -- 101
	local ____props_tag_13 = props.tag -- 114
	local ____props_x_14 = props.x -- 115
	local ____props_y_15 = props.y -- 116
	local ____props_width_16 = props.width -- 117
	local ____props_renderOrder_17 = props.renderOrder -- 121
	local ____temp_18 = props.disabled and 0.45 or 1 -- 122
	local ____temp_19 = not props.disabled -- 123
	local ____props_disabled_12 -- 125
	if props.disabled then -- 125
		____props_disabled_12 = nil -- 125
	else -- 125
		____props_disabled_12 = props.onTapped -- 125
	end -- 125
	local ____temp_27 = { -- 125
		tag = ____props_tag_13, -- 125
		x = ____props_x_14, -- 125
		y = ____props_y_15, -- 125
		width = ____props_width_16, -- 125
		height = 40, -- 125
		anchorX = 0, -- 125
		anchorY = 0, -- 125
		renderOrder = ____props_renderOrder_17, -- 125
		opacity = ____temp_18, -- 125
		touchEnabled = ____temp_19, -- 125
		swallowTouches = true, -- 125
		onTapped = ____props_disabled_12, -- 125
		onMount = pressFeedback -- 125
	} -- 125
	local ____React_createElement_23 = React.createElement -- 125
	local ____RoundedSurface_22 = RoundedSurface -- 128
	local ____props_width_21 = props.width -- 129
	local ____temp_20 -- 132
	if props.renderOrder == nil then -- 132
		____temp_20 = nil -- 132
	else -- 132
		____temp_20 = props.renderOrder + 1 -- 132
	end -- 132
	local ____React_createElement_23_result_28 = ____React_createElement_23(____RoundedSurface_22, { -- 132
		width = ____props_width_21, -- 132
		height = 40, -- 132
		radius = 12, -- 132
		renderOrder = ____temp_20, -- 132
		topColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 132
		bottomColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 132
		borderWidth = goTheme.borderWidth, -- 132
		borderColor = props.selected and goTheme.brand or goTheme.buttonBorder -- 132
	}) -- 132
	local ____React_createElement_26 = React.createElement -- 132
	local ____array_25 = __TS__SparseArrayNew( -- 132
		"draw-node", -- 132
		{tag = props.tag and props.tag .. "-radio" or nil, x = 17, y = 20}, -- 132
		React.createElement("dot-shape", {radius = 7, color = props.selected and goTheme.onAccent or goTheme.muted}), -- 132
		React.createElement("dot-shape", {radius = 5, color = props.selected and goTheme.brand or goTheme.panel}) -- 132
	) -- 132
	local ____props_selected_24 -- 141
	if props.selected then -- 141
		____props_selected_24 = React.createElement( -- 141
			"draw-node", -- 141
			{tag = props.tag and props.tag .. "-radio-dot" or nil}, -- 141
			React.createElement("dot-shape", {radius = 2.5, color = goTheme.onAccent}) -- 141
		) -- 141
	else -- 141
		____props_selected_24 = nil -- 145
	end -- 145
	__TS__SparseArrayPush(____array_25, ____props_selected_24) -- 145
	return ____React_createElement_29( -- 112
		"node", -- 112
		____temp_27, -- 112
		____React_createElement_23_result_28, -- 112
		____React_createElement_26(__TS__SparseArraySpread(____array_25)), -- 112
		React.createElement("label", { -- 112
			x = 32, -- 112
			y = 20, -- 112
			anchorX = 0, -- 112
			fontName = fontName, -- 112
			fontSize = 14, -- 112
			text = props.text, -- 112
			textWidth = props.width - 44, -- 112
			alignment = "Left", -- 112
			color3 = props.selected and goTheme.onAccent or goTheme.buttonText -- 112
		}) -- 112
	) -- 112
end -- 101
function ____exports.MobilePanelSurface(props) -- 162
	return React.createElement(RoundedSurface, { -- 163
		width = props.width, -- 163
		height = props.height, -- 163
		radius = 24, -- 163
		bottomRadius = 0, -- 163
		topColor = goTheme.panel, -- 163
		bottomColor = goTheme.panel, -- 163
		borderWidth = goTheme.borderWidth, -- 163
		borderColor = goTheme.border, -- 163
		shadow = true, -- 163
		renderOrder = props.renderOrder -- 163
	}) -- 163
end -- 162
return ____exports -- 162