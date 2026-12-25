-- [tsx]: Cartridge.tsx
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local ____Visual = require("Dev.Mobile.Visual") -- 3
local RoundedStencil = ____Visual.RoundedStencil -- 3
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 4
local getCoverScales = ____FeedModel.getCoverScales -- 4
local ____Theme = require("Dev.Mobile.Theme") -- 5
local goTheme = ____Theme.goTheme -- 5
function ____exports.Cartridge(props) -- 9
	local function art(sprite) -- 10
		local scales = getCoverScales(sprite.width, sprite.height, 184, 167) -- 12
		local scale = sprite.width * 167 > sprite.height * 184 and scales.contain or scales.cover -- 13
		sprite.scaleX = scale -- 14
		sprite.scaleY = scale -- 15
	end -- 10
	local ____React_createElement_6 = React.createElement -- 10
	local ____temp_4 = { -- 10
		tag = "go-cartridge", -- 10
		x = props.x, -- 10
		y = props.y, -- 10
		width = 236, -- 10
		height = 308, -- 10
		anchorX = 0, -- 10
		anchorY = 0, -- 10
		scaleX = props.width / 236, -- 10
		scaleY = props.height / 308 -- 10
	} -- 10
	local ____React_createElement_result_5 = React.createElement("sprite", { -- 10
		file = "Image/GoUI/cartridge.png", -- 10
		x = 118, -- 10
		y = 154, -- 10
		scaleX = 1 / 3, -- 10
		scaleY = 1 / 3 -- 10
	}) -- 10
	local ____React_createElement_3 = React.createElement -- 10
	local ____temp_1 = { -- 10
		x = 26, -- 10
		y = 82, -- 10
		width = 184, -- 10
		height = 167, -- 10
		anchorX = 0, -- 10
		anchorY = 0, -- 10
		stencil = React.createElement(RoundedStencil, {width = 184, height = 167, radius = 2}) -- 10
	} -- 10
	local ____React_createElement_result_2 = React.createElement( -- 10
		"draw-node", -- 10
		{x = 92, y = 83.5}, -- 10
		React.createElement("rect-shape", {width = 184, height = 167, fillColor = goTheme.panelRaised}) -- 10
	) -- 10
	local ____props_entry_bannerFile_0 -- 42
	if props.entry.bannerFile then -- 42
		____props_entry_bannerFile_0 = React.createElement("sprite", {file = props.entry.bannerFile, x = 92, y = 83.5, onMount = art}) -- 42
	else -- 42
		____props_entry_bannerFile_0 = React.createElement("label", { -- 44
			x = 92, -- 44
			y = 83.5, -- 44
			fontName = goTheme.font, -- 44
			fontSize = 18, -- 44
			text = props.entry.title, -- 44
			textWidth = 156, -- 44
			color3 = goTheme.buttonText -- 44
		}) -- 44
	end -- 44
	return ____React_createElement_6( -- 17
		"node", -- 17
		____temp_4, -- 17
		____React_createElement_result_5, -- 17
		____React_createElement_3("clip-node", ____temp_1, ____React_createElement_result_2, ____props_entry_bannerFile_0) -- 17
	) -- 17
end -- 9
function ____exports.CartridgeSlot(props) -- 52
	return React.createElement( -- 53
		"node", -- 53
		{ -- 53
			x = props.x, -- 53
			y = props.y, -- 53
			width = 162, -- 53
			height = 280, -- 53
			anchorX = 0, -- 53
			anchorY = 0 -- 53
		}, -- 53
		React.createElement("sprite", { -- 53
			file = "Image/GoUI/console.png", -- 53
			x = 81, -- 53
			y = 140, -- 53
			scaleX = 1 / 3, -- 53
			scaleY = 1 / 3 -- 53
		}) -- 53
	) -- 53
end -- 52
return ____exports -- 52