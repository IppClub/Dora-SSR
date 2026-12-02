-- [tsx]: PlayOverlay.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local reference = ____DoraX.reference -- 2
local toNode = ____DoraX.toNode -- 2
local ____Dora = require("Dora") -- 3
local App = ____Dora.App -- 3
local DB = ____Dora.DB -- 3
local Director = ____Dora.Director -- 3
local HttpServer = ____Dora.HttpServer -- 3
local Node = ____Dora.Node -- 3
local Vec2 = ____Dora.Vec2 -- 3
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 4
local attachGamepad = ____Gamepad.attachGamepad -- 4
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 5
local mobileFontScale = ____Accessibility.mobileFontScale -- 5
local ____Visual = require("Dev.Mobile.Visual") -- 6
local GoIcon = ____Visual.GoIcon -- 6
local RoundedSurface = ____Visual.SceneSurface -- 6
local fontName = goTheme.font -- 13
local expandedWidth = 108 -- 14
local collapsedTouchWidth = 26 -- 15
local handleWidth = 13 -- 16
local controlHeight = 44 -- 17
local collapseDelay = 3 -- 18
local dragThreshold = 5 -- 19
function ____exports.resolvePlayHandleY(startControlY, startPointerY, pointerY, height) -- 21
	return math.max( -- 22
		0, -- 22
		math.min( -- 22
			math.max(0, height - controlHeight), -- 22
			startControlY + pointerY - startPointerY -- 22
		) -- 22
	) -- 22
end -- 21
local function loadHandleRatio(portrait) -- 25
	local name = portrait and "mobilePlayHandlePortrait" or "mobilePlayHandleLandscape" -- 26
	local rows = DB:query(("select value_num from Config where name = '" .. name) .. "' limit 1") -- 27
	local ____temp_0 -- 28
	if rows and #rows > 0 then -- 28
		____temp_0 = tonumber(rows[1][1]) -- 28
	else -- 28
		____temp_0 = nil -- 28
	end -- 28
	local ratio = ____temp_0 -- 28
	return ratio == nil and 0.62 or math.max( -- 29
		0.12, -- 29
		math.min(0.88, ratio) -- 29
	) -- 29
end -- 25
local function saveHandleRatio(portrait, ratio) -- 32
	local name = portrait and "mobilePlayHandlePortrait" or "mobilePlayHandleLandscape" -- 33
	DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values(?, ?, NULL, NULL)", {name, ratio}) -- 34
end -- 32
function ____exports.startMobilePlayOverlay(options) -- 37
	local onExit = options.onExit -- 38
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 39
	local host = Node() -- 40
	host.tag = "mobile-play-overlay" -- 41
	host.order = 10000 -- 42
	host.renderGroup = true -- 43
	host.scaleX = App.devicePixelRatio -- 44
	host.scaleY = App.devicePixelRatio -- 45
	host:addTo(Director.systemUI) -- 46
	local exiting = false -- 47
	local expanded = false -- 48
	local gamepadExit = false -- 49
	local expandedTime = 0 -- 50
	local dragDistance = 0 -- 51
	local pointerDown = false -- 52
	local dragStartPointer = Vec2.zero -- 53
	local dragStartControlY = 0 -- 54
	local portrait = App.visualSize.height >= App.visualSize.width -- 55
	local handleRatio = loadHandleRatio(portrait) -- 56
	local controlRef = reference() -- 57
	local sceneRef = reference() -- 58
	local function exit() -- 60
		if exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 60
			return -- 61
		end -- 61
		exiting = true -- 62
		host:removeFromParent(true) -- 63
		onExit() -- 64
	end -- 60
	local function fail(message) -- 66
		if exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 66
			return -- 67
		end -- 67
		exiting = true -- 68
		host:removeFromParent(true) -- 69
		if options.onRuntimeError then -- 69
			options.onRuntimeError(message) -- 70
		else -- 70
			onExit() -- 71
		end -- 71
	end -- 66
	local function controlPosition(controlWidth, width, height) -- 73
		local y = math.max(0, height - controlHeight) * handleRatio -- 74
		return Vec2(width - controlWidth, y) -- 75
	end -- 73
	local function persistPosition() -- 77
		return saveHandleRatio(portrait, handleRatio) -- 77
	end -- 77
	local render -- 78
	render = function() -- 78
		host:removeAllChildren() -- 79
		host.scaleX = App.devicePixelRatio -- 80
		host.scaleY = App.devicePixelRatio -- 81
		local ____App_visualSize_1 = App.visualSize -- 82
		local width = ____App_visualSize_1.width -- 82
		local height = ____App_visualSize_1.height -- 82
		local nextPortrait = height >= width -- 83
		if nextPortrait ~= portrait then -- 83
			portrait = nextPortrait -- 85
			handleRatio = loadHandleRatio(portrait) -- 86
		end -- 86
		local controlWidth = expanded and expandedWidth or collapsedTouchWidth -- 88
		local position = controlPosition(controlWidth, width, height) -- 89
		controlRef = reference() -- 90
		sceneRef = reference() -- 91
		local ____toNode_16 = toNode -- 92
		local ____React_createElement_15 = React.createElement -- 92
		local ____temp_14 = { -- 92
			ref = sceneRef, -- 92
			x = -width / 2, -- 92
			y = -height / 2, -- 92
			width = width, -- 92
			height = height, -- 92
			anchorX = 0, -- 92
			anchorY = 0 -- 92
		} -- 92
		local ____React_createElement_13 = React.createElement -- 92
		local ____temp_12 = { -- 92
			tag = expanded and "mobile-play-exit" or "mobile-play-handle", -- 92
			ref = controlRef, -- 92
			x = position.x, -- 92
			y = position.y, -- 92
			width = controlWidth, -- 92
			height = controlHeight, -- 92
			anchorX = 0, -- 92
			anchorY = 0, -- 92
			touchEnabled = true, -- 92
			swallowTouches = true, -- 92
			onTapBegan = function(touch) -- 92
				local ____opt_2 = sceneRef.current -- 92
				local point = ____opt_2 and ____opt_2:convertToNodeSpace(touch.worldLocation) or touch.location -- 97
				dragStartPointer = point -- 98
				local ____opt_4 = controlRef.current -- 98
				dragStartControlY = ____opt_4 and ____opt_4.y or position.y -- 99
				dragDistance = 0 -- 100
				pointerDown = true -- 101
				expandedTime = 0 -- 102
			end, -- 96
			onTapMoved = function(touch) -- 96
				local ____opt_6 = sceneRef.current -- 96
				local point = ____opt_6 and ____opt_6:convertToNodeSpace(touch.worldLocation) or touch.location -- 105
				dragDistance = math.max( -- 106
					dragDistance, -- 106
					point:distance(dragStartPointer) -- 106
				) -- 106
				local control = controlRef.current -- 107
				local y = ____exports.resolvePlayHandleY(dragStartControlY, dragStartPointer.y, point.y, height) -- 108
				handleRatio = y / math.max(1, height - controlHeight) -- 109
				if control then -- 109
					control.y = y -- 110
				end -- 110
			end, -- 104
			onTapEnded = function() -- 104
				pointerDown = false -- 113
				if dragDistance > dragThreshold then -- 113
					persistPosition() -- 114
				end -- 114
			end, -- 112
			onTapped = function() -- 112
				if dragDistance > dragThreshold then -- 112
					return -- 117
				end -- 117
				if expanded then -- 117
					exit() -- 118
				else -- 118
					expanded = true -- 119
					gamepadExit = false -- 119
					expandedTime = 0 -- 119
					render() -- 119
				end -- 119
			end -- 116
		} -- 116
		local ____expanded_11 -- 121
		if expanded then -- 121
			local ____React_createElement_10 = React.createElement -- 121
			local ____array_9 = __TS__SparseArrayNew( -- 121
				"node", -- 121
				nil, -- 121
				React.createElement(RoundedSurface, { -- 121
					width = controlWidth, -- 121
					height = controlHeight, -- 121
					radius = goTheme.radius, -- 121
					fillColor = goTheme.panelRaised, -- 121
					borderWidth = goTheme.borderWidth, -- 121
					borderColor = goTheme.buttonBorder -- 121
				}), -- 121
				React.createElement(GoIcon, { -- 121
					name = "exit", -- 121
					x = 9, -- 121
					y = gamepadExit and 21 or 13, -- 121
					size = 18, -- 121
					color = goTheme.brand -- 121
				}), -- 121
				React.createElement( -- 121
					"label", -- 121
					{ -- 121
						x = (controlWidth + 26) / 2, -- 121
						y = gamepadExit and 29 or controlHeight / 2, -- 121
						fontName = fontName, -- 121
						fontSize = math.floor(14 * mobileFontScale), -- 121
						text = zh and "退出试玩" or "Exit", -- 121
						color3 = goTheme.text -- 121
					} -- 121
				) -- 121
			) -- 121
			local ____gamepadExit_8 -- 127
			if gamepadExit then -- 127
				____gamepadExit_8 = React.createElement("label", { -- 127
					x = controlWidth / 2, -- 127
					y = 10, -- 127
					fontName = fontName, -- 127
					fontSize = 10, -- 127
					text = "Back + Start", -- 127
					color3 = goTheme.muted -- 127
				}) -- 127
			else -- 127
				____gamepadExit_8 = nil -- 127
			end -- 127
			__TS__SparseArrayPush(____array_9, ____gamepadExit_8) -- 127
			____expanded_11 = ____React_createElement_10(__TS__SparseArraySpread(____array_9)) -- 127
		else -- 127
			____expanded_11 = React.createElement( -- 127
				"node", -- 127
				{x = collapsedTouchWidth - handleWidth, y = 6}, -- 127
				React.createElement(RoundedSurface, { -- 127
					width = handleWidth + 5, -- 127
					height = controlHeight - 12, -- 127
					radius = 7, -- 127
					fillColor = 3223594020, -- 127
					borderWidth = goTheme.borderWidth, -- 127
					borderColor = goTheme.buttonBorder -- 127
				}), -- 127
				React.createElement(GoIcon, { -- 127
					name = "back", -- 127
					x = (handleWidth - 12) / 2, -- 127
					y = 10, -- 127
					size = 12, -- 127
					color = goTheme.brand -- 127
				}) -- 127
			) -- 127
		end -- 127
		local scene = ____toNode_16(____React_createElement_15( -- 92
			"node", -- 92
			____temp_14, -- 92
			____React_createElement_13("node", ____temp_12, ____expanded_11) -- 92
		)) -- 92
		if scene then -- 92
			host:addChild(scene) -- 135
		end -- 135
	end -- 78
	attachGamepad( -- 138
		host, -- 138
		{ -- 138
			onBack = function() return nil end, -- 139
			onButton = function(button) -- 140
				if button == "b" and expanded then -- 140
					expanded = false -- 142
					render() -- 142
				end -- 142
				return true -- 143
			end -- 140
		} -- 140
	) -- 140
	host:gslot( -- 146
		"ControllerShortcut", -- 146
		function(_id, shortcut) -- 146
			if shortcut ~= "back+start" or exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 146
				return -- 147
			end -- 147
			if expanded then -- 147
				exit() -- 148
			else -- 148
				expanded = true -- 149
				gamepadExit = true -- 149
				expandedTime = 0 -- 149
				render() -- 149
			end -- 149
		end -- 146
	) -- 146
	host:schedule(function(dt) -- 151
		if not expanded or exiting or pointerDown then -- 151
			return false -- 152
		end -- 152
		expandedTime = expandedTime + dt -- 153
		if expandedTime >= collapseDelay then -- 153
			expanded = false -- 155
			expandedTime = 0 -- 156
			render() -- 157
		end -- 157
		return false -- 159
	end) -- 151
	host:onAppChange(function(setting) -- 161
		if setting == "Locale" then -- 161
			zh = (string.match(App.locale, "^zh")) ~= nil -- 162
		end -- 162
		if setting == "Size" or setting == "Locale" then -- 162
			render() -- 163
		end -- 163
	end) -- 161
	host:onAppEvent(function(event) -- 165
		if event == "BackButton" then -- 165
			exit() -- 165
		end -- 165
	end) -- 165
	host:gslot("ScriptError", fail) -- 166
	render() -- 167
	return host -- 168
end -- 37
return ____exports -- 37