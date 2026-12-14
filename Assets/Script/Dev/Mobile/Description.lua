-- [tsx]: Description.tsx
local ____lualib = require("lualib_bundle") -- 1
local Map = ____lualib.Map -- 1
local __TS__New = ____lualib.__TS__New -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local Color3 = ____Dora.Color3 -- 1
local Label = ____Dora.Label -- 1
local Node = ____Dora.Node -- 1
local Size = ____Dora.Size -- 1
local Vec2 = ____Dora.Vec2 -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local toNode = ____DoraX.toNode -- 2
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 3
local ____Visual = require("Dev.Mobile.Visual") -- 4
local GoIcon = ____Visual.GoIcon -- 4
local ____TextInput = require("Dev.Mobile.TextInput") -- 5
local inputLength = ____TextInput.inputLength -- 5
local inputSlice = ____TextInput.inputSlice -- 5
local ____Theme = require("Dev.Mobile.Theme") -- 6
local goTheme = ____Theme.goTheme -- 6
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 7
local mobileFontScale = ____Accessibility.mobileFontScale -- 7
local ____Motion = require("Dev.Mobile.Motion") -- 8
local pressFeedback = ____Motion.pressFeedback -- 8
local descriptionFontSize = math.floor(15 * mobileFontScale) -- 10
local summaryHeight = 25 -- 11
local layouts = __TS__New(Map) -- 12
local layoutWidth -- 13
local function measureDescription(text, width) -- 15
	if layoutWidth ~= width then -- 15
		layoutWidth = width -- 17
		layouts:clear() -- 18
	end -- 18
	local cached = layouts:get(text) -- 20
	if cached then -- 20
		return cached -- 21
	end -- 21
	local label = Label(goTheme.font, descriptionFontSize, true) -- 22
	label.alignment = "Left" -- 23
	label.lineGap = 4 -- 24
	label.textWidth = -1 -- 25
	local singleLine = (string.gsub(text, "[\r\n]+", " ")) -- 26
	label.text = singleLine -- 27
	local expandable = label.width > width - 24 or singleLine ~= text -- 28
	local summary = singleLine -- 29
	if expandable then -- 29
		local low = 0 -- 31
		local high = inputLength(singleLine) -- 32
		while low < high do -- 32
			local mid = math.floor((low + high + 1) / 2) -- 34
			label.text = inputSlice(singleLine, 0, mid) .. "…" -- 35
			if label.width <= width - 28 then -- 35
				low = mid -- 36
			else -- 36
				high = mid - 1 -- 37
			end -- 37
		end -- 37
		summary = inputSlice(singleLine, 0, low) .. "…" -- 39
	end -- 39
	label.text = "简\n简\n简" -- 41
	local expandedHeight = label.height -- 42
	label:cleanup() -- 43
	local layout = {summary = summary, expandable = expandable, expandedHeight = expandedHeight} -- 44
	if #text <= 4096 then -- 44
		if layouts.size >= 64 then -- 44
			layouts:clear() -- 47
		end -- 47
		layouts:set(text, layout) -- 48
	end -- 48
	return layout -- 50
end -- 15
--- A one-line summary expands into a three-line, independently scrolling viewport.
function ____exports.Description(props) -- 54
	return React.createElement( -- 62
		"custom-node", -- 62
		{onCreate = function() -- 62
			local root = Node() -- 65
			root.anchor = Vec2(0, 1) -- 66
			root.position = Vec2(props.x, props.y) -- 67
			root.tag = props.active and "mobile-feed-description" or "" -- 68
			local ____measureDescription_result_0 = measureDescription(props.text, props.width) -- 69
			local summary = ____measureDescription_result_0.summary -- 69
			local expandable = ____measureDescription_result_0.expandable -- 69
			local expandedHeight = ____measureDescription_result_0.expandedHeight -- 69
			local expanded = false -- 70
			local viewport -- 71
			local maxScroll = 0 -- 72
			root:slot( -- 73
				"GamepadScroll", -- 73
				function(amount) -- 73
					if viewport then -- 73
						viewport.offset = Vec2( -- 74
							0, -- 74
							math.min( -- 74
								maxScroll, -- 74
								math.max(0, viewport.offset.y + amount) -- 74
							) -- 74
						) -- 74
					end -- 74
				end -- 73
			) -- 73
			local render -- 76
			render = function() -- 76
				root:removeAllChildren() -- 77
				viewport = nil -- 78
				root.size = Size(props.width, expanded and expandedHeight or summaryHeight) -- 79
				local function toggle() -- 80
					if not props.active or not expandable then -- 80
						return -- 81
					end -- 81
					expanded = not expanded -- 82
					render() -- 83
					props.onExpand(expanded, expandedHeight - summaryHeight) -- 84
				end -- 80
				if expanded then -- 80
					local text = Label(goTheme.font, descriptionFontSize, true) -- 87
					text.color3 = Color3(goTheme.muted) -- 88
					text.textWidth = props.width - 30 -- 89
					text.lineGap = 4 -- 90
					text.alignment = "Left" -- 91
					text.text = props.text -- 92
					text.anchor = Vec2(0, 1) -- 93
					text.position = Vec2(0, expandedHeight) -- 94
					local scroll = ScrollArea({ -- 95
						width = props.width - 30, -- 96
						height = expandedHeight, -- 97
						viewHeight = math.max(expandedHeight, text.height), -- 98
						paddingX = 0, -- 99
						paddingY = 0, -- 100
						scrollBar = false -- 101
					}) -- 101
					viewport = scroll -- 103
					maxScroll = math.max(0, text.height - expandedHeight) -- 104
					scroll.swallowTouches = true -- 105
					scroll:slot("NoneScrollTapped", toggle) -- 107
					scroll.tag = "mobile-feed-description-scroll" -- 108
					scroll.position = Vec2((props.width - 30) / 2, expandedHeight / 2) -- 109
					scroll.view:addChild(text) -- 110
					root:addChild(scroll) -- 111
				else -- 111
					local text = toNode(React.createElement("label", { -- 113
						x = 0, -- 113
						y = summaryHeight / 2, -- 113
						anchorX = 0, -- 113
						fontName = goTheme.font, -- 113
						fontSize = descriptionFontSize, -- 113
						text = summary, -- 113
						color3 = goTheme.muted, -- 113
						alignment = "Left" -- 113
					})) -- 113
					if text then -- 113
						root:addChild(text) -- 125
					end -- 125
				end -- 125
				if expandable then -- 125
					local button = toNode(React.createElement( -- 128
						"node", -- 128
						{ -- 128
							tag = props.active and "mobile-feed-description-toggle" or nil, -- 128
							x = expanded and props.width - 28 or 0, -- 128
							y = expanded and expandedHeight - 28 or -3, -- 128
							width = expanded and 28 or props.width, -- 128
							height = 28, -- 128
							anchorX = 0, -- 128
							anchorY = 0, -- 128
							touchEnabled = props.active, -- 128
							swallowTouches = true, -- 128
							onTapped = toggle, -- 128
							onMount = pressFeedback -- 128
						}, -- 128
						React.createElement( -- 128
							"node", -- 128
							{x = expanded and 14 or props.width - 10, y = 14, angle = expanded and 180 or 0}, -- 128
							React.createElement(GoIcon, {name = "dropdown", x = -7, y = -7, size = 14}) -- 128
						) -- 128
					)) -- 128
					if button then -- 128
						root:addChild(button) -- 147
					end -- 147
				end -- 147
			end -- 76
			render() -- 150
			return root -- 151
		end} -- 64
	) -- 64
end -- 54
return ____exports -- 54