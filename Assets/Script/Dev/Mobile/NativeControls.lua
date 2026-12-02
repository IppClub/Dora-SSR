-- [tsx]: NativeControls.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local ____Dora = require("Dora") -- 3
local DrawNode = ____Dora.DrawNode -- 3
local ____Surface = require("Dev.Mobile.Surface") -- 4
local paintSurface = ____Surface.paintSurface -- 4
function ____exports.NativeRoundedSurface(props) -- 6
	return React.createElement( -- 7
		"custom-node", -- 7
		{ -- 7
			renderOrder = props.renderOrder, -- 7
			onCreate = function() -- 7
				local draw = DrawNode() -- 8
				paintSurface( -- 9
					draw, -- 9
					props.width, -- 9
					props.height, -- 9
					props.radius, -- 9
					props -- 9
				) -- 9
				return draw -- 10
			end -- 7
		} -- 7
	) -- 7
end -- 6
function ____exports.NativePanelSurface(props) -- 14
	return React.createElement( -- 15
		____exports.NativeRoundedSurface, -- 15
		__TS__ObjectAssign({}, props, { -- 15
			radius = 24, -- 15
			topColor = goTheme.panelRaised, -- 15
			bottomColor = goTheme.panel, -- 15
			borderColor = goTheme.border, -- 15
			shadow = true -- 15
		}) -- 15
	) -- 15
end -- 14
function ____exports.NativeDownloadProgress(props) -- 18
	local filled = props.width * math.max( -- 19
		0, -- 19
		math.min(1, props.progress) -- 19
	) -- 19
	local ____React_createElement_3 = React.createElement -- 19
	local ____temp_1 = {x = props.x, y = props.y, renderOrder = props.renderOrder} -- 19
	local ____React_createElement_result_2 = React.createElement("rect-shape", {centerX = props.width / 2, width = props.width, height = 6, fillColor = goTheme.border}) -- 19
	local ____temp_0 -- 22
	if filled > 0 then -- 22
		____temp_0 = React.createElement("rect-shape", {centerX = filled / 2, width = filled, height = 6, fillColor = goTheme.brand}) -- 22
	else -- 22
		____temp_0 = nil -- 22
	end -- 22
	return ____React_createElement_3("draw-node", ____temp_1, ____React_createElement_result_2, ____temp_0) -- 20
end -- 18
function ____exports.NativeButton(props) -- 26
	local height = props.height or 48 -- 27
	return React.createElement( -- 28
		"node", -- 28
		{ -- 28
			tag = props.tag, -- 28
			x = props.x, -- 28
			y = props.y, -- 28
			width = props.width, -- 28
			height = height, -- 28
			anchorX = 0, -- 28
			anchorY = 0, -- 28
			touchEnabled = true, -- 28
			swallowTouches = true, -- 28
			onTapped = props.onTapped -- 28
		}, -- 28
		React.createElement(____exports.NativeRoundedSurface, { -- 28
			width = props.width, -- 28
			height = height, -- 28
			radius = 14, -- 28
			renderOrder = props.renderOrder, -- 28
			topColor = props.primary and goTheme.brand or goTheme.panelRaised, -- 28
			bottomColor = props.primary and goTheme.brand or goTheme.panelRaised, -- 28
			borderColor = props.primary and goTheme.brand or goTheme.border, -- 28
			shadow = props.primary -- 28
		}), -- 28
		React.createElement("label", { -- 28
			x = props.width / 2, -- 28
			y = height / 2, -- 28
			renderOrder = 0, -- 28
			fontName = "sarasa-mono-sc-regular", -- 28
			fontSize = props.fontSize or 17, -- 28
			text = props.text, -- 28
			color3 = props.primary and goTheme.onAccent or goTheme.text -- 28
		}) -- 28
	) -- 28
end -- 26
return ____exports -- 26