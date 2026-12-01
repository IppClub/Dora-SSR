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
		topColor = props.segmented and (props.selected and 4294967295 or 0) or (props.danger and 4294935941 or (props.primary and goTheme.brand or goTheme.button)), -- 46
		bottomColor = props.segmented and (props.selected and 4294967295 or 0) or (props.danger and 4292824662 or (props.primary and goTheme.brand or goTheme.button)), -- 46
		borderWidth = props.segmented and 0 or 1, -- 46
		borderColor = props.danger and 4294929259 or (props.primary and 4292592477 or goTheme.buttonBorder), -- 46
		shadow = false -- 46
	}) -- 46
	local ____props_icon_8 -- 80
	if props.icon then -- 80
		____props_icon_8 = React.createElement(GoIcon, {name = props.icon, x = props.text == "" and (props.width - 18) / 2 or 12, y = height / 2 - (props.text == "" and 9 or 7.5), size = props.text == "" and 18 or 15}) -- 80
	else -- 80
		____props_icon_8 = nil -- 87
	end -- 87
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
			color3 = props.segmented and (props.selected and 4806208 or 8752761) or (props.primary and 5392671 or 6253120) -- 33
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
function ____exports.MobileChoiceButton(props) -- 100
	local ____React_createElement_29 = React.createElement -- 100
	local ____props_tag_13 = props.tag -- 113
	local ____props_x_14 = props.x -- 114
	local ____props_y_15 = props.y -- 115
	local ____props_width_16 = props.width -- 116
	local ____props_renderOrder_17 = props.renderOrder -- 120
	local ____temp_18 = props.disabled and 0.45 or 1 -- 121
	local ____temp_19 = not props.disabled -- 122
	local ____props_disabled_12 -- 124
	if props.disabled then -- 124
		____props_disabled_12 = nil -- 124
	else -- 124
		____props_disabled_12 = props.onTapped -- 124
	end -- 124
	local ____temp_27 = { -- 124
		tag = ____props_tag_13, -- 124
		x = ____props_x_14, -- 124
		y = ____props_y_15, -- 124
		width = ____props_width_16, -- 124
		height = 40, -- 124
		anchorX = 0, -- 124
		anchorY = 0, -- 124
		renderOrder = ____props_renderOrder_17, -- 124
		opacity = ____temp_18, -- 124
		touchEnabled = ____temp_19, -- 124
		swallowTouches = true, -- 124
		onTapped = ____props_disabled_12, -- 124
		onMount = pressFeedback -- 124
	} -- 124
	local ____React_createElement_23 = React.createElement -- 124
	local ____RoundedSurface_22 = RoundedSurface -- 127
	local ____props_width_21 = props.width -- 128
	local ____temp_20 -- 131
	if props.renderOrder == nil then -- 131
		____temp_20 = nil -- 131
	else -- 131
		____temp_20 = props.renderOrder + 1 -- 131
	end -- 131
	local ____React_createElement_23_result_28 = ____React_createElement_23(____RoundedSurface_22, { -- 131
		width = ____props_width_21, -- 131
		height = 40, -- 131
		radius = 12, -- 131
		renderOrder = ____temp_20, -- 131
		topColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 131
		bottomColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 131
		borderWidth = 1, -- 131
		borderColor = props.selected and 4292592477 or goTheme.buttonBorder -- 131
	}) -- 131
	local ____React_createElement_26 = React.createElement -- 131
	local ____array_25 = __TS__SparseArrayNew( -- 131
		"draw-node", -- 131
		{tag = props.tag and props.tag .. "-radio" or nil, x = 17, y = 20}, -- 131
		React.createElement("dot-shape", {radius = 7, color = props.selected and goTheme.text or goTheme.muted}), -- 131
		React.createElement("dot-shape", {radius = 5, color = props.selected and 4294954824 or goTheme.panel}) -- 131
	) -- 131
	local ____props_selected_24 -- 140
	if props.selected then -- 140
		____props_selected_24 = React.createElement( -- 140
			"draw-node", -- 140
			{tag = props.tag and props.tag .. "-radio-dot" or nil}, -- 140
			React.createElement("dot-shape", {radius = 2.5, color = goTheme.text}) -- 140
		) -- 140
	else -- 140
		____props_selected_24 = nil -- 144
	end -- 144
	__TS__SparseArrayPush(____array_25, ____props_selected_24) -- 144
	return ____React_createElement_29( -- 111
		"node", -- 111
		____temp_27, -- 111
		____React_createElement_23_result_28, -- 111
		____React_createElement_26(__TS__SparseArraySpread(____array_25)), -- 111
		React.createElement("label", { -- 111
			x = 32, -- 111
			y = 20, -- 111
			anchorX = 0, -- 111
			fontName = fontName, -- 111
			fontSize = 14, -- 111
			text = props.text, -- 111
			textWidth = props.width - 44, -- 111
			alignment = "Left", -- 111
			color3 = props.selected and 1512202 or 6253120 -- 111
		}) -- 111
	) -- 111
end -- 100
function ____exports.MobilePanelSurface(props) -- 161
	return React.createElement(RoundedSurface, { -- 162
		width = props.width, -- 162
		height = props.height, -- 162
		radius = 24, -- 162
		bottomRadius = 0, -- 162
		topColor = goTheme.panel, -- 162
		bottomColor = goTheme.panel, -- 162
		borderWidth = 1, -- 162
		borderColor = goTheme.border, -- 162
		shadow = true, -- 162
		renderOrder = props.renderOrder -- 162
	}) -- 162
end -- 161
return ____exports -- 161