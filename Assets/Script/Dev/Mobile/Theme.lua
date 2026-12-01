-- [ts]: Theme.ts
local ____exports = {} -- 1
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 1
local mobileFontScale = ____Accessibility.mobileFontScale -- 1
local font = "sarasa-mono-sc-regular" -- 3
--- Mirrors the Web IDE palette in Tools/dora-dora/src/Theme.ts. ARGB surfaces and RGB text use the same palette.
____exports.goTheme = { -- 6
	background = 4280098077, -- 7
	backgroundTop = 4280098077, -- 8
	panel = 4279637526, -- 9
	panelRaised = 4280558628, -- 10
	text = 4293848814, -- 11
	muted = 4288716960, -- 12
	brand = 4294623293, -- 13
	border = 4282466625, -- 14
	danger = 4294198070, -- 15
	button = 4280887593, -- 16
	buttonBorder = 4282466625, -- 17
	buttonText = 4291611852, -- 18
	onAccent = 4279637526, -- 19
	info = 4289443933, -- 20
	selected = 4281872419, -- 21
	scrim = 2566914048, -- 22
	radius = 10, -- 23
	font = font, -- 24
	headingFont = font, -- 25
	fontScale = mobileFontScale, -- 26
	monoFont = font -- 27
} -- 27
return ____exports -- 27