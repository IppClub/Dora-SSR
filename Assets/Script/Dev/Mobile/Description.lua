-- [tsx]: Description.tsx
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
--- A one-line summary expands into a three-line, independently scrolling viewport.
function ____exports.Description(props) -- 14
	return React.createElement( -- 22
		"custom-node", -- 22
		{onCreate = function() -- 22
			local root = Node() -- 25
			root.anchor = Vec2(0, 1) -- 26
			root.position = Vec2(props.x, props.y) -- 27
			root.tag = props.active and "mobile-feed-description" or "" -- 28
			local label = Label(goTheme.font, descriptionFontSize, true) -- 29
			label.alignment = "Left" -- 30
			label.lineGap = 4 -- 31
			label.textWidth = -1 -- 32
			local singleLine = (string.gsub(props.text, "[\r\n]+", " ")) -- 33
			label.text = singleLine -- 34
			local expandable = label.width > props.width - 24 or singleLine ~= props.text -- 35
			local summary = singleLine -- 36
			if expandable then -- 36
				local low = 0 -- 38
				local high = inputLength(singleLine) -- 39
				while low < high do -- 39
					local mid = math.floor((low + high + 1) / 2) -- 41
					label.text = inputSlice(singleLine, 0, mid) .. "…" -- 42
					if label.width <= props.width - 28 then -- 42
						low = mid -- 43
					else -- 43
						high = mid - 1 -- 44
					end -- 44
				end -- 44
				summary = inputSlice(singleLine, 0, low) .. "…" -- 46
			end -- 46
			label.text = "简\n简\n简" -- 48
			local expandedHeight = label.height -- 49
			label:cleanup() -- 50
			local expanded = false -- 51
			local viewport -- 52
			local maxScroll = 0 -- 53
			root:slot( -- 54
				"GamepadScroll", -- 54
				function(amount) -- 54
					if viewport then -- 54
						viewport.offset = Vec2( -- 55
							0, -- 55
							math.min( -- 55
								maxScroll, -- 55
								math.max(0, viewport.offset.y + amount) -- 55
							) -- 55
						) -- 55
					end -- 55
				end -- 54
			) -- 54
			local render -- 57
			render = function() -- 57
				root:removeAllChildren() -- 58
				viewport = nil -- 59
				root.size = Size(props.width, expanded and expandedHeight or summaryHeight) -- 60
				local function toggle() -- 61
					if not props.active or not expandable then -- 61
						return -- 62
					end -- 62
					expanded = not expanded -- 63
					render() -- 64
					props.onExpand(expanded, expandedHeight - summaryHeight) -- 65
				end -- 61
				if expanded then -- 61
					local text = Label(goTheme.font, descriptionFontSize, true) -- 68
					text.color3 = Color3(goTheme.muted) -- 69
					text.textWidth = props.width - 30 -- 70
					text.lineGap = 4 -- 71
					text.alignment = "Left" -- 72
					text.text = props.text -- 73
					text.anchor = Vec2(0, 1) -- 74
					text.position = Vec2(0, expandedHeight) -- 75
					local scroll = ScrollArea({ -- 76
						width = props.width - 30, -- 77
						height = expandedHeight, -- 78
						viewHeight = math.max(expandedHeight, text.height), -- 79
						paddingX = 0, -- 80
						paddingY = 0, -- 81
						scrollBar = false -- 82
					}) -- 82
					viewport = scroll -- 84
					maxScroll = math.max(0, text.height - expandedHeight) -- 85
					scroll.swallowTouches = true -- 86
					scroll:slot("NoneScrollTapped", toggle) -- 88
					scroll.tag = "mobile-feed-description-scroll" -- 89
					scroll.position = Vec2((props.width - 30) / 2, expandedHeight / 2) -- 90
					scroll.view:addChild(text) -- 91
					root:addChild(scroll) -- 92
				else -- 92
					local text = toNode(React.createElement("label", { -- 94
						x = 0, -- 94
						y = summaryHeight / 2, -- 94
						anchorX = 0, -- 94
						fontName = goTheme.font, -- 94
						fontSize = descriptionFontSize, -- 94
						text = summary, -- 94
						color3 = goTheme.muted, -- 94
						alignment = "Left" -- 94
					})) -- 94
					if text then -- 94
						root:addChild(text) -- 106
					end -- 106
				end -- 106
				if expandable then -- 106
					local button = toNode(React.createElement( -- 109
						"node", -- 109
						{ -- 109
							tag = props.active and "mobile-feed-description-toggle" or nil, -- 109
							x = expanded and props.width - 28 or 0, -- 109
							y = expanded and expandedHeight - 28 or -3, -- 109
							width = expanded and 28 or props.width, -- 109
							height = 28, -- 109
							anchorX = 0, -- 109
							anchorY = 0, -- 109
							touchEnabled = props.active, -- 109
							swallowTouches = true, -- 109
							onTapped = toggle, -- 109
							onMount = pressFeedback -- 109
						}, -- 109
						React.createElement( -- 109
							"node", -- 109
							{x = expanded and 14 or props.width - 10, y = 14, angle = expanded and 180 or 0}, -- 109
							React.createElement(GoIcon, {name = "dropdown", x = -7, y = -7, size = 14}) -- 109
						) -- 109
					)) -- 109
					if button then -- 109
						root:addChild(button) -- 128
					end -- 128
				end -- 128
			end -- 57
			render() -- 131
			return root -- 132
		end} -- 24
	) -- 24
end -- 14
return ____exports -- 14