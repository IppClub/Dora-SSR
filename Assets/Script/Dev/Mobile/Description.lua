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
			local render -- 52
			render = function() -- 52
				root:removeAllChildren() -- 53
				root.size = Size(props.width, expanded and expandedHeight or summaryHeight) -- 54
				local function toggle() -- 55
					if not props.active or not expandable then -- 55
						return -- 56
					end -- 56
					expanded = not expanded -- 57
					render() -- 58
					props.onExpand(expanded, expandedHeight - summaryHeight) -- 59
				end -- 55
				if expanded then -- 55
					local text = Label(goTheme.font, descriptionFontSize, true) -- 62
					text.color3 = Color3(goTheme.muted) -- 63
					text.textWidth = props.width - 30 -- 64
					text.lineGap = 4 -- 65
					text.alignment = "Left" -- 66
					text.text = props.text -- 67
					text.anchor = Vec2(0, 1) -- 68
					text.position = Vec2(0, expandedHeight) -- 69
					local scroll = ScrollArea({ -- 70
						width = props.width - 30, -- 71
						height = expandedHeight, -- 72
						viewHeight = math.max(expandedHeight, text.height), -- 73
						paddingX = 0, -- 74
						paddingY = 0, -- 75
						scrollBar = false -- 76
					}) -- 76
					scroll.swallowTouches = true -- 78
					scroll:slot("NoneScrollTapped", toggle) -- 80
					scroll.tag = "mobile-feed-description-scroll" -- 81
					scroll.position = Vec2((props.width - 30) / 2, expandedHeight / 2) -- 82
					scroll.view:addChild(text) -- 83
					root:addChild(scroll) -- 84
				else -- 84
					local text = toNode(React.createElement("label", { -- 86
						x = 0, -- 86
						y = summaryHeight / 2, -- 86
						anchorX = 0, -- 86
						fontName = goTheme.font, -- 86
						fontSize = descriptionFontSize, -- 86
						text = summary, -- 86
						color3 = goTheme.muted, -- 86
						alignment = "Left" -- 86
					})) -- 86
					if text then -- 86
						root:addChild(text) -- 98
					end -- 98
				end -- 98
				if expandable then -- 98
					local button = toNode(React.createElement( -- 101
						"node", -- 101
						{ -- 101
							tag = props.active and "mobile-feed-description-toggle" or nil, -- 101
							x = expanded and props.width - 28 or 0, -- 101
							y = expanded and expandedHeight - 28 or -3, -- 101
							width = expanded and 28 or props.width, -- 101
							height = 28, -- 101
							anchorX = 0, -- 101
							anchorY = 0, -- 101
							touchEnabled = props.active, -- 101
							swallowTouches = true, -- 101
							onTapped = toggle, -- 101
							onMount = pressFeedback -- 101
						}, -- 101
						React.createElement( -- 101
							"node", -- 101
							{x = expanded and 14 or props.width - 10, y = 14, angle = expanded and 180 or 0}, -- 101
							React.createElement(GoIcon, {name = "dropdown", x = -7, y = -7, size = 14}) -- 101
						) -- 101
					)) -- 101
					if button then -- 101
						root:addChild(button) -- 120
					end -- 120
				end -- 120
			end -- 52
			render() -- 123
			return root -- 124
		end} -- 24
	) -- 24
end -- 14
return ____exports -- 14