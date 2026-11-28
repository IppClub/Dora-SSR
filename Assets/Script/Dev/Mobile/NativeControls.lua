-- [tsx]: NativeControls.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local ____Dora = require("Dora") -- 2
local DrawNode = ____Dora.DrawNode -- 2
local ____Surface = require("Dev.Mobile.Surface") -- 3
local paintSurface = ____Surface.paintSurface -- 3
function ____exports.NativeRoundedSurface(props) -- 5
	return React.createElement( -- 6
		"custom-node", -- 6
		{ -- 6
			renderOrder = props.renderOrder, -- 6
			onCreate = function() -- 6
				local draw = DrawNode() -- 7
				paintSurface( -- 8
					draw, -- 8
					props.width, -- 8
					props.height, -- 8
					props.radius, -- 8
					props -- 8
				) -- 8
				return draw -- 9
			end -- 6
		} -- 6
	) -- 6
end -- 5
function ____exports.NativePanelSurface(props) -- 13
	return React.createElement( -- 14
		____exports.NativeRoundedSurface, -- 14
		__TS__ObjectAssign({}, props, { -- 14
			radius = 24, -- 14
			topColor = 4280953904, -- 14
			bottomColor = 4279571992, -- 14
			borderColor = 4283585624, -- 14
			shadow = true -- 14
		}) -- 14
	) -- 14
end -- 13
function ____exports.NativeDownloadProgress(props) -- 17
	local filled = props.width * math.max( -- 18
		0, -- 18
		math.min(1, props.progress) -- 18
	) -- 18
	local ____React_createElement_3 = React.createElement -- 18
	local ____temp_1 = {x = props.x, y = props.y, renderOrder = props.renderOrder} -- 18
	local ____React_createElement_result_2 = React.createElement("rect-shape", {centerX = props.width / 2, width = props.width, height = 6, fillColor = 4283585624}) -- 18
	local ____temp_0 -- 21
	if filled > 0 then -- 21
		____temp_0 = React.createElement("rect-shape", {centerX = filled / 2, width = filled, height = 6, fillColor = 4294954035}) -- 21
	else -- 21
		____temp_0 = nil -- 21
	end -- 21
	return ____React_createElement_3("draw-node", ____temp_1, ____React_createElement_result_2, ____temp_0) -- 19
end -- 17
function ____exports.NativeButton(props) -- 25
	local height = props.height or 48 -- 26
	return React.createElement( -- 27
		"node", -- 27
		{ -- 27
			tag = props.tag, -- 27
			x = props.x, -- 27
			y = props.y, -- 27
			width = props.width, -- 27
			height = height, -- 27
			anchorX = 0, -- 27
			anchorY = 0, -- 27
			touchEnabled = true, -- 27
			swallowTouches = true, -- 27
			onTapped = props.onTapped -- 27
		}, -- 27
		React.createElement(____exports.NativeRoundedSurface, { -- 27
			width = props.width, -- 27
			height = height, -- 27
			radius = 14, -- 27
			renderOrder = props.renderOrder, -- 27
			topColor = props.primary and 4294958955 or 4281282868, -- 27
			bottomColor = props.primary and 4294950190 or 4280229922, -- 27
			borderColor = props.primary and 4294958435 or 4281940797, -- 27
			shadow = props.primary -- 27
		}), -- 27
		React.createElement("label", { -- 27
			x = props.width / 2, -- 27
			y = height / 2, -- 27
			renderOrder = 0, -- 27
			fontName = "sarasa-mono-sc-regular", -- 27
			fontSize = props.fontSize or 17, -- 27
			text = props.text, -- 27
			color3 = props.primary and 1512202 or 16052712 -- 27
		}) -- 27
	) -- 27
end -- 25
return ____exports -- 25