-- [ts]: Theme.ts
local ____exports = {} -- 1
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 1
local mobileFontScale = ____Accessibility.mobileFontScale -- 1
local font = "sarasa-mono-sc-regular" -- 3
--- Mirrors the Web IDE palette in Tools/dora-dora/src/Theme.ts. ARGB surfaces and RGB text use the same palette.
____exports.goTheme = { -- 6
	borderWidth = 1, -- 7
	background = 4280098077, -- 8
	backgroundTop = 4280098077, -- 9
	panel = 4279637526, -- 10
	panelRaised = 4280558628, -- 11
	text = 4293848814, -- 12
	muted = 4288716960, -- 13
	brand = 4294623293, -- 14
	border = 4282466625, -- 15
	danger = 4294198070, -- 16
	button = 4280887593, -- 17
	buttonBorder = 4282466625, -- 18
	buttonText = 4291611852, -- 19
	onAccent = 4279637526, -- 20
	info = 4289443933, -- 21
	selected = 4281872419, -- 22
	scrim = 2566914048, -- 23
	radius = 10, -- 24
	font = font, -- 25
	headingFont = font, -- 26
	fontScale = mobileFontScale, -- 27
	monoFont = font -- 28
} -- 28
return ____exports -- 28