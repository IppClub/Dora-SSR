-- [tsx]: InputMenu.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__New = ____lualib.__TS__New -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local Color3 = ____Dora.Color3 -- 1
local Content = ____Dora.Content -- 1
local Director = ____Dora.Director -- 1
local Path = ____Dora.Path -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local reference = ____DoraX.reference -- 2
local toNode = ____DoraX.toNode -- 2
local ____GameInput = require("GameInput") -- 3
local GameInput = ____GameInput.GameInput -- 3
local ____GameMenu = require("GameMenu") -- 4
local GameMenu = ____GameMenu.GameMenu -- 4
local input = __TS__New( -- 6
	GameInput, -- 6
	{Play = {Jump = {key = "Space", button = "a"}, Attack = {key = "J", button = "x"}, Pause = {key = "Escape", button = "start", mode = "up"}}, Menu = {Up = {key = "Up", button = "dpup"}, Down = {key = "Down", button = "dpdown"}, Confirm = {key = "Return", button = "a", mode = "up"}, Back = {key = "Escape", button = "b", mode = "up"}}}, -- 6
	Path(Content.writablePath, "input-menu-example.json"), -- 18
	1 -- 18
) -- 18
input:load() -- 19
input.manager:pushContext("Play") -- 20
local menu = __TS__New(GameMenu, input) -- 21
local root = toNode(React.createElement("node", {tag = "input-menu-example"})) -- 22
root:addTo(Director.ui) -- 23
local font = "sarasa-mono-sc-regular" -- 24
local statusRef = reference() -- 25
root:addChild(toNode(React.createElement("label", { -- 26
	fontName = font, -- 26
	fontSize = 20, -- 26
	ref = statusRef, -- 26
	y = -210, -- 26
	textWidth = 680 -- 26
}))) -- 26
local status = statusRef.current -- 27
status.text = "方向键 / 十字键 / 左摇杆导航，Enter / A 确认，Esc / B 返回" -- 28
local playing = false -- 29
local ended = false -- 30
local gameplay = toNode(React.createElement( -- 31
	"node", -- 31
	{visible = false}, -- 31
	React.createElement("label", {fontName = font, fontSize = 30, y = 140}, "游戏操作示例"), -- 31
	React.createElement("label", {fontName = font, fontSize = 20, y = 90}, "按跳跃、攻击，或打开暂停菜单") -- 31
)) -- 31
root:addChild(gameplay) -- 35
local function createScreen(title) -- 37
	local node = toNode(React.createElement( -- 38
		"node", -- 38
		{visible = false}, -- 38
		React.createElement("label", {fontName = font, fontSize = 30, y = 180}, title) -- 38
	)) -- 38
	root:addChild(node) -- 41
	return { -- 42
		node = node, -- 42
		context = "Menu", -- 42
		items = {}, -- 42
		onBack = function() -- 42
			menu:pop() -- 42
		end -- 42
	} -- 42
end -- 37
local function addItem(screen, text, activate) -- 45
	local index = #screen.items -- 46
	local labelRef = reference() -- 47
	local node = toNode(React.createElement( -- 48
		"node", -- 48
		{width = 620, height = 42, y = 115 - index * 48, touchEnabled = true}, -- 48
		React.createElement("label", { -- 48
			x = 310, -- 48
			y = 21, -- 48
			fontName = font, -- 48
			fontSize = 22, -- 48
			ref = labelRef -- 48
		}, text) -- 48
	)) -- 48
	screen.node:addChild(node) -- 51
	local label = labelRef.current -- 52
	local item = { -- 53
		node = node, -- 54
		activate = activate, -- 54
		setFocused = function(focused) -- 55
			label.color3 = Color3(focused and 16765286 or 16777215) -- 55
			local ____temp_0 = focused and 1.04 or 1 -- 55
			label.scaleY = ____temp_0 -- 55
			label.scaleX = ____temp_0 -- 55
		end -- 55
	} -- 55
	local ____screen_items_1 = screen.items -- 55
	____screen_items_1[#____screen_items_1 + 1] = item -- 57
	node:onTapped(function() return menu:activate(index) end) -- 58
	return label -- 59
end -- 45
local main = createScreen("输入改绑与手柄菜单") -- 62
local pause = createScreen("暂停") -- 63
local settings = createScreen("操作设置") -- 64
local confirm = createScreen("恢复全部默认操作？") -- 65
local capture = createScreen("按下并释放新按键") -- 66
local keyboardLabels = {} -- 67
local controllerLabels = {} -- 68
local deadZoneLabel -- 69
local function refreshBindings() -- 71
	for ____, row in ipairs(keyboardLabels) do -- 72
		row.label.text = (row.action .. " 键盘：") .. input:getBinding("Play", row.action).key -- 72
	end -- 72
	for ____, row in ipairs(controllerLabels) do -- 73
		row.label.text = (row.action .. " 手柄：") .. input:getBinding("Play", row.action).button -- 73
	end -- 73
	deadZoneLabel.text = ("菜单摇杆死区：" .. tostring(math.floor(input:getDeadZone() * 100))) .. "%（确认调整）" -- 74
end -- 71
local function beginRebind(action, device) -- 77
	menu:push(capture) -- 78
	status.text = "等待输入；Esc / Select 或点击取消可退出。冲突时保留原设置。" -- 79
	input:beginCapture( -- 80
		"Play", -- 80
		action, -- 80
		device, -- 80
		function(result) -- 80
			menu:pop() -- 81
			refreshBindings() -- 82
			status.text = result.success and "已保存新按键" or (result.conflict ~= nil and ("按键已被 " .. result.conflict) .. " 使用，未修改" or (result.message or "未修改")) -- 83
		end -- 80
	) -- 80
end -- 77
addItem( -- 87
	capture, -- 87
	"取消改绑", -- 87
	function() return input:cancelCapture() end -- 87
) -- 87
capture.items[1].node:onTapped(function() return input:cancelCapture() end) -- 89
for ____, action in ipairs({"Jump", "Attack"}) do -- 91
	keyboardLabels[#keyboardLabels + 1] = { -- 92
		action = action, -- 92
		label = addItem( -- 92
			settings, -- 92
			"", -- 92
			function() return beginRebind(action, "key") end -- 92
		) -- 92
	} -- 92
	controllerLabels[#controllerLabels + 1] = { -- 93
		action = action, -- 93
		label = addItem( -- 93
			settings, -- 93
			"", -- 93
			function() return beginRebind(action, "button") end -- 93
		) -- 93
	} -- 93
end -- 93
deadZoneLabel = addItem( -- 95
	settings, -- 95
	"", -- 95
	function() -- 95
		local value = input:getDeadZone() >= 0.6 and 0.2 or input:getDeadZone() + 0.1 -- 96
		status.text = input:setDeadZone(value) and "死区已保存" or "保存失败，设置未改变" -- 97
		refreshBindings() -- 98
	end -- 95
) -- 95
addItem( -- 100
	settings, -- 100
	"恢复默认", -- 100
	function() -- 100
		menu:push(confirm) -- 100
	end -- 100
) -- 100
addItem( -- 101
	settings, -- 101
	"返回", -- 101
	function() -- 101
		menu:pop() -- 101
	end -- 101
) -- 101
addItem( -- 102
	confirm, -- 102
	"恢复默认", -- 102
	function() -- 102
		status.text = input:restoreDefaults() and "已恢复全部默认操作" or "保存失败，设置未改变" -- 103
		refreshBindings() -- 104
		menu:pop() -- 105
	end -- 102
) -- 102
addItem( -- 107
	confirm, -- 107
	"取消", -- 107
	function() -- 107
		menu:pop() -- 107
	end -- 107
) -- 107
confirm.initialIndex = 1 -- 108
refreshBindings() -- 109
local function showSettings() -- 111
	refreshBindings() -- 111
	menu:push(settings) -- 111
end -- 111
local function resume() -- 112
	menu:pop() -- 113
	playing = true -- 114
	gameplay.visible = true -- 115
	status.text = ((("跳跃：" .. input:getBinding("Play", "Jump").key) .. " / ") .. input:getBinding("Play", "Jump").button) .. "；暂停：Esc / Start" -- 116
end -- 112
local function finish() -- 118
	menu:pop() -- 119
	playing = false -- 120
	ended = true -- 121
	gameplay.visible = false -- 122
	input.manager:popContext() -- 123
	status.text = "示例已结束。重新运行可再次开始。" -- 124
end -- 118
addItem(main, "开始", resume) -- 126
addItem(main, "操作设置", showSettings) -- 127
addItem(main, "结束示例", finish) -- 128
main.onBack = function() -- 129
	status.text = "选择开始或结束示例" -- 129
end -- 129
addItem(pause, "继续", resume) -- 130
addItem(pause, "操作设置", showSettings) -- 131
addItem( -- 132
	pause, -- 132
	"返回主菜单", -- 132
	function() -- 132
		menu:pop() -- 132
		playing = false -- 132
		gameplay.visible = false -- 132
		menu:push(main) -- 132
	end -- 132
) -- 132
pause.onBack = resume -- 133
input.manager:onCompleted( -- 135
	"Jump", -- 135
	function(event) -- 135
		if event.inputManager == input.manager then -- 135
			status.text = "跳跃！" -- 135
		end -- 135
	end -- 135
) -- 135
input.manager:onCompleted( -- 136
	"Attack", -- 136
	function(event) -- 136
		if event.inputManager == input.manager then -- 136
			status.text = "攻击！" -- 136
		end -- 136
	end -- 136
) -- 136
input.manager:onCompleted( -- 137
	"Pause", -- 137
	function(event) -- 137
		if event.inputManager == input.manager and playing and not ended then -- 137
			gameplay.visible = false -- 139
			status.text = "暂停中" -- 140
			menu:push(pause) -- 141
		end -- 141
	end -- 137
) -- 137
local function touchButton(text, x, action) -- 145
	local node = toNode(React.createElement( -- 146
		"node", -- 146
		{ -- 146
			x = x, -- 146
			y = -50, -- 146
			width = 150, -- 146
			height = 70, -- 146
			touchEnabled = true -- 146
		}, -- 146
		React.createElement("label", {x = 75, y = 35, fontName = font, fontSize = 28}, text) -- 146
	)) -- 146
	gameplay:addChild(node) -- 149
	node:onTapBegan(function() return input:emitTouch("Play", action, true) end) -- 150
	node:onTapEnded(function() return input:emitTouch("Play", action, false) end) -- 151
end -- 145
touchButton("跳跃", -170, "Jump") -- 153
touchButton("攻击", 0, "Attack") -- 154
touchButton("暂停", 170, "Pause") -- 155
root:onUpdate(function() -- 156
	local size = App.visualSize -- 157
	local ____temp_2 = math.min(size.width / 720, size.height / 620, 1) * App.devicePixelRatio -- 158
	root.scaleY = ____temp_2 -- 158
	root.scaleX = ____temp_2 -- 158
	return false -- 159
end) -- 156
root:onCleanup(function() -- 161
	menu:destroy() -- 161
	input:destroy() -- 161
end) -- 161
menu:push(main) -- 162
return ____exports -- 162