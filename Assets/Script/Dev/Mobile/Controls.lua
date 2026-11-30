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
	local ____React_createElement_3 = React.createElement -- 32
	local ____temp_1 = { -- 32
		tag = props.tag, -- 32
		x = props.x, -- 32
		y = props.y, -- 32
		anchorX = 0, -- 32
		anchorY = 0, -- 32
		width = props.width, -- 32
		height = height, -- 32
		renderOrder = props.renderOrder, -- 32
		opacity = props.disabled and 0.4 or 1, -- 32
		touchEnabled = not props.disabled, -- 32
		swallowTouches = true, -- 32
		onTapped = props.onTapped, -- 32
		onMount = pressFeedback -- 32
	} -- 32
	local ____React_createElement_result_2 = React.createElement(RoundedSurface, { -- 32
		width = props.width, -- 32
		height = height, -- 32
		radius = props.segmented and 5 or goTheme.radius, -- 32
		renderOrder = surfaceRenderOrder, -- 32
		topColor = props.segmented and (props.selected and 4294967295 or 0) or (props.danger and 4294935941 or (props.primary and goTheme.brand or goTheme.button)), -- 32
		bottomColor = props.segmented and (props.selected and 4294967295 or 0) or (props.danger and 4292824662 or (props.primary and goTheme.brand or goTheme.button)), -- 32
		borderWidth = props.segmented and 0 or 1, -- 32
		borderColor = props.danger and 4294929259 or (props.primary and 4292592477 or goTheme.buttonBorder), -- 32
		shadow = false -- 32
	}) -- 32
	local ____props_icon_0 -- 80
	if props.icon then -- 80
		____props_icon_0 = React.createElement(GoIcon, {name = props.icon, x = props.text == "" and (props.width - 18) / 2 or 12, y = height / 2 - (props.text == "" and 9 or 7.5), size = props.text == "" and 18 or 15}) -- 80
	else -- 80
		____props_icon_0 = nil -- 87
	end -- 87
	return ____React_createElement_3( -- 33
		"node", -- 33
		____temp_1, -- 33
		____React_createElement_result_2, -- 33
		____props_icon_0, -- 33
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
	local ____React_createElement_13 = React.createElement -- 100
	local ____temp_11 = { -- 100
		tag = props.tag, -- 100
		x = props.x, -- 100
		y = props.y, -- 100
		width = props.width, -- 100
		height = 40, -- 100
		anchorX = 0, -- 100
		anchorY = 0, -- 100
		renderOrder = props.renderOrder, -- 100
		opacity = props.disabled and 0.45 or 1, -- 100
		touchEnabled = not props.disabled, -- 100
		swallowTouches = true, -- 100
		onTapped = props.onTapped, -- 100
		onMount = pressFeedback -- 100
	} -- 100
	local ____React_createElement_7 = React.createElement -- 100
	local ____RoundedSurface_6 = RoundedSurface -- 127
	local ____props_width_5 = props.width -- 128
	local ____temp_4 -- 131
	if props.renderOrder == nil then -- 131
		____temp_4 = nil -- 131
	else -- 131
		____temp_4 = props.renderOrder + 1 -- 131
	end -- 131
	local ____React_createElement_7_result_12 = ____React_createElement_7(____RoundedSurface_6, { -- 131
		width = ____props_width_5, -- 131
		height = 40, -- 131
		radius = 12, -- 131
		renderOrder = ____temp_4, -- 131
		topColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 131
		bottomColor = props.selected and goTheme.brand or goTheme.panelRaised, -- 131
		borderWidth = 1, -- 131
		borderColor = props.selected and 4292592477 or goTheme.buttonBorder -- 131
	}) -- 131
	local ____React_createElement_10 = React.createElement -- 131
	local ____array_9 = __TS__SparseArrayNew( -- 131
		"draw-node", -- 131
		{tag = props.tag and props.tag .. "-radio" or nil, x = 17, y = 20}, -- 131
		React.createElement("dot-shape", {radius = 7, color = props.selected and goTheme.text or goTheme.muted}), -- 131
		React.createElement("dot-shape", {radius = 5, color = props.selected and 4294954824 or goTheme.panel}) -- 131
	) -- 131
	local ____props_selected_8 -- 140
	if props.selected then -- 140
		____props_selected_8 = React.createElement( -- 140
			"draw-node", -- 140
			{tag = props.tag and props.tag .. "-radio-dot" or nil}, -- 140
			React.createElement("dot-shape", {radius = 2.5, color = goTheme.text}) -- 140
		) -- 140
	else -- 140
		____props_selected_8 = nil -- 144
	end -- 144
	__TS__SparseArrayPush(____array_9, ____props_selected_8) -- 144
	return ____React_createElement_13( -- 111
		"node", -- 111
		____temp_11, -- 111
		____React_createElement_7_result_12, -- 111
		____React_createElement_10(__TS__SparseArraySpread(____array_9)), -- 111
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