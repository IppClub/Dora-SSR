-- [ts]: Theme.ts
local ____exports = {} -- 1
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 1
local mobileFontScale = ____Accessibility.mobileFontScale -- 1
local font = "sarasa-mono-sc-regular" -- 3
--- Shared Go appearance. ARGB surfaces and RGB text use the same palette.
____exports.goTheme = { -- 6
	background = 4293585381, -- 7
	backgroundTop = 4294045149, -- 8
	panel = 4294638581, -- 9
	panelRaised = 4293783268, -- 10
	text = 4281349419, -- 11
	muted = 4286349935, -- 12
	brand = 4294957926, -- 13
	border = 4292007621, -- 14
	danger = 4290333772, -- 15
	button = 4294439641, -- 16
	buttonBorder = 4291349417, -- 17
	buttonText = 4284443200, -- 18
	radius = 10, -- 19
	font = font, -- 20
	headingFont = font, -- 21
	fontScale = mobileFontScale, -- 22
	monoFont = font -- 23
} -- 23
return ____exports -- 23