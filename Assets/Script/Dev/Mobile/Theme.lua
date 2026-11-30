-- [ts]: Theme.ts
local ____exports = {} -- 1
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 1
local mobileFontScale = ____Accessibility.mobileFontScale -- 1
--- Shared Go appearance. ARGB surfaces and RGB text use the same palette.
____exports.goTheme = { -- 4
	background = 4293585381, -- 5
	backgroundTop = 4294045149, -- 6
	panel = 4294638581, -- 7
	panelRaised = 4293783268, -- 8
	text = 4281349419, -- 9
	muted = 4286349935, -- 10
	brand = 4294957926, -- 11
	border = 4292007621, -- 12
	danger = 4290333772, -- 13
	button = 4294439641, -- 14
	buttonBorder = 4291349417, -- 15
	buttonText = 4284443200, -- 16
	radius = 10, -- 17
	font = "DoraUISans-Regular", -- 18
	headingFont = "DoraUISans-Medium", -- 19
	fontScale = mobileFontScale, -- 20
	monoFont = "sarasa-mono-sc-regular" -- 21
} -- 21
return ____exports -- 21