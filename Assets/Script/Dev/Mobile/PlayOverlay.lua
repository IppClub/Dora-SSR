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
local handleWidth = 8 -- 16
local handleIconSize = 10 -- 17
local controlHeight = 44 -- 18
local collapseDelay = 3 -- 19
local dragThreshold = 5 -- 20
function ____exports.resolvePlayHandleY(startControlY, startPointerY, pointerY, height) -- 22
	return math.max( -- 23
		0, -- 23
		math.min( -- 23
			math.max(0, height - controlHeight), -- 23
			startControlY + pointerY - startPointerY -- 23
		) -- 23
	) -- 23
end -- 22
local function loadHandleRatio(portrait) -- 26
	local name = portrait and "mobilePlayHandlePortrait" or "mobilePlayHandleLandscape" -- 27
	local rows = DB:query(("select value_num from Config where name = '" .. name) .. "' limit 1") -- 28
	local ____temp_0 -- 29
	if rows and #rows > 0 then -- 29
		____temp_0 = tonumber(rows[1][1]) -- 29
	else -- 29
		____temp_0 = nil -- 29
	end -- 29
	local ratio = ____temp_0 -- 29
	return ratio == nil and 0.62 or math.max( -- 30
		0.12, -- 30
		math.min(0.88, ratio) -- 30
	) -- 30
end -- 26
local function saveHandleRatio(portrait, ratio) -- 33
	local name = portrait and "mobilePlayHandlePortrait" or "mobilePlayHandleLandscape" -- 34
	DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values(?, ?, NULL, NULL)", {name, ratio}) -- 35
end -- 33
function ____exports.startMobilePlayOverlay(options) -- 38
	local onExit = options.onExit -- 39
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 40
	local host = Node() -- 41
	host.tag = "mobile-play-overlay" -- 42
	host.order = 10000 -- 43
	host.renderGroup = true -- 44
	host.scaleX = App.devicePixelRatio -- 45
	host.scaleY = App.devicePixelRatio -- 46
	host:addTo(Director.systemUI) -- 47
	local exiting = false -- 48
	local expanded = false -- 49
	local gamepadExit = false -- 50
	local expandedTime = 0 -- 51
	local dragDistance = 0 -- 52
	local pointerDown = false -- 53
	local dragStartPointer = Vec2.zero -- 54
	local dragStartControlY = 0 -- 55
	local portrait = App.visualSize.height >= App.visualSize.width -- 56
	local handleRatio = loadHandleRatio(portrait) -- 57
	local controlRef = reference() -- 58
	local sceneRef = reference() -- 59
	local function exit() -- 61
		if exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 61
			return -- 62
		end -- 62
		exiting = true -- 63
		host:removeFromParent(true) -- 64
		onExit() -- 65
	end -- 61
	local function fail(message) -- 67
		if exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 67
			return -- 68
		end -- 68
		exiting = true -- 69
		host:removeFromParent(true) -- 70
		if options.onRuntimeError then -- 70
			options.onRuntimeError(message) -- 71
		else -- 71
			onExit() -- 72
		end -- 72
	end -- 67
	local function controlPosition(controlWidth, width, height) -- 74
		local y = math.max(0, height - controlHeight) * handleRatio -- 75
		return Vec2(width - controlWidth, y) -- 76
	end -- 74
	local function persistPosition() -- 78
		return saveHandleRatio(portrait, handleRatio) -- 78
	end -- 78
	local render -- 79
	render = function() -- 79
		host:removeAllChildren() -- 80
		host.scaleX = App.devicePixelRatio -- 81
		host.scaleY = App.devicePixelRatio -- 82
		local ____App_visualSize_1 = App.visualSize -- 83
		local width = ____App_visualSize_1.width -- 83
		local height = ____App_visualSize_1.height -- 83
		local nextPortrait = height >= width -- 84
		if nextPortrait ~= portrait then -- 84
			portrait = nextPortrait -- 86
			handleRatio = loadHandleRatio(portrait) -- 87
		end -- 87
		local controlWidth = expanded and expandedWidth or collapsedTouchWidth -- 89
		local position = controlPosition(controlWidth, width, height) -- 90
		controlRef = reference() -- 91
		sceneRef = reference() -- 92
		local ____toNode_16 = toNode -- 93
		local ____React_createElement_15 = React.createElement -- 93
		local ____temp_14 = { -- 93
			ref = sceneRef, -- 93
			x = -width / 2, -- 93
			y = -height / 2, -- 93
			width = width, -- 93
			height = height, -- 93
			anchorX = 0, -- 93
			anchorY = 0 -- 93
		} -- 93
		local ____React_createElement_13 = React.createElement -- 93
		local ____temp_12 = { -- 93
			tag = expanded and "mobile-play-exit" or "mobile-play-handle", -- 93
			ref = controlRef, -- 93
			x = position.x, -- 93
			y = position.y, -- 93
			width = controlWidth, -- 93
			height = controlHeight, -- 93
			anchorX = 0, -- 93
			anchorY = 0, -- 93
			touchEnabled = true, -- 93
			swallowTouches = true, -- 93
			onTapBegan = function(touch) -- 93
				local ____opt_2 = sceneRef.current -- 93
				local point = ____opt_2 and ____opt_2:convertToNodeSpace(touch.worldLocation) or touch.location -- 98
				dragStartPointer = point -- 99
				local ____opt_4 = controlRef.current -- 99
				dragStartControlY = ____opt_4 and ____opt_4.y or position.y -- 100
				dragDistance = 0 -- 101
				pointerDown = true -- 102
				expandedTime = 0 -- 103
			end, -- 97
			onTapMoved = function(touch) -- 97
				local ____opt_6 = sceneRef.current -- 97
				local point = ____opt_6 and ____opt_6:convertToNodeSpace(touch.worldLocation) or touch.location -- 106
				dragDistance = math.max( -- 107
					dragDistance, -- 107
					point:distance(dragStartPointer) -- 107
				) -- 107
				local control = controlRef.current -- 108
				local y = ____exports.resolvePlayHandleY(dragStartControlY, dragStartPointer.y, point.y, height) -- 109
				handleRatio = y / math.max(1, height - controlHeight) -- 110
				if control then -- 110
					control.y = y -- 111
				end -- 111
			end, -- 105
			onTapEnded = function() -- 105
				pointerDown = false -- 114
				if dragDistance > dragThreshold then -- 114
					persistPosition() -- 115
				end -- 115
			end, -- 113
			onTapped = function() -- 113
				if dragDistance > dragThreshold then -- 113
					return -- 118
				end -- 118
				if expanded then -- 118
					exit() -- 119
				else -- 119
					expanded = true -- 120
					gamepadExit = false -- 120
					expandedTime = 0 -- 120
					render() -- 120
				end -- 120
			end -- 117
		} -- 117
		local ____expanded_11 -- 122
		if expanded then -- 122
			local ____React_createElement_10 = React.createElement -- 122
			local ____array_9 = __TS__SparseArrayNew( -- 122
				"node", -- 122
				nil, -- 122
				React.createElement(RoundedSurface, { -- 122
					width = controlWidth, -- 122
					height = controlHeight, -- 122
					radius = goTheme.radius, -- 122
					fillColor = goTheme.panelRaised, -- 122
					borderWidth = goTheme.borderWidth, -- 122
					borderColor = goTheme.buttonBorder -- 122
				}), -- 122
				React.createElement(GoIcon, { -- 122
					name = "exit", -- 122
					x = 9, -- 122
					y = gamepadExit and 21 or 13, -- 122
					size = 18, -- 122
					color = goTheme.brand -- 122
				}), -- 122
				React.createElement( -- 122
					"label", -- 122
					{ -- 122
						x = (controlWidth + 26) / 2, -- 122
						y = gamepadExit and 29 or controlHeight / 2, -- 122
						fontName = fontName, -- 122
						fontSize = math.floor(14 * mobileFontScale), -- 122
						text = zh and "退出试玩" or "Exit", -- 122
						color3 = goTheme.text -- 122
					} -- 122
				) -- 122
			) -- 122
			local ____gamepadExit_8 -- 128
			if gamepadExit then -- 128
				____gamepadExit_8 = React.createElement("label", { -- 128
					x = controlWidth / 2, -- 128
					y = 10, -- 128
					fontName = fontName, -- 128
					fontSize = 10, -- 128
					text = "Back + Start", -- 128
					color3 = goTheme.muted -- 128
				}) -- 128
			else -- 128
				____gamepadExit_8 = nil -- 128
			end -- 128
			__TS__SparseArrayPush(____array_9, ____gamepadExit_8) -- 128
			____expanded_11 = ____React_createElement_10(__TS__SparseArraySpread(____array_9)) -- 128
		else -- 128
			____expanded_11 = React.createElement( -- 128
				"node", -- 128
				{x = collapsedTouchWidth - handleWidth, y = 6}, -- 128
				React.createElement(RoundedSurface, { -- 128
					width = handleWidth + 5, -- 128
					height = controlHeight - 12, -- 128
					radius = 5, -- 128
					fillColor = 3223594020, -- 128
					borderWidth = goTheme.borderWidth, -- 128
					borderColor = goTheme.buttonBorder -- 128
				}), -- 128
				React.createElement(GoIcon, { -- 128
					name = "back", -- 128
					x = (handleWidth - handleIconSize) / 2, -- 128
					y = 11, -- 128
					size = handleIconSize, -- 128
					color = goTheme.brand -- 128
				}) -- 128
			) -- 128
		end -- 128
		local scene = ____toNode_16(____React_createElement_15( -- 93
			"node", -- 93
			____temp_14, -- 93
			____React_createElement_13("node", ____temp_12, ____expanded_11) -- 93
		)) -- 93
		if scene then -- 93
			host:addChild(scene) -- 136
		end -- 136
	end -- 79
	attachGamepad( -- 139
		host, -- 139
		{ -- 139
			onBack = function() return nil end, -- 140
			onButton = function(button) -- 141
				if button == "b" and expanded then -- 141
					expanded = false -- 143
					render() -- 143
				end -- 143
				return true -- 144
			end -- 141
		} -- 141
	) -- 141
	host:gslot( -- 147
		"ControllerShortcut", -- 147
		function(_id, shortcut) -- 147
			if shortcut ~= "back+start" or exiting or not host.visible or HttpServer.wsConnectionCount > 0 then -- 147
				return -- 148
			end -- 148
			if expanded then -- 148
				exit() -- 149
			else -- 149
				expanded = true -- 150
				gamepadExit = true -- 150
				expandedTime = 0 -- 150
				render() -- 150
			end -- 150
		end -- 147
	) -- 147
	host:schedule(function(dt) -- 152
		if not expanded or exiting or pointerDown then -- 152
			return false -- 153
		end -- 153
		expandedTime = expandedTime + dt -- 154
		if expandedTime >= collapseDelay then -- 154
			expanded = false -- 156
			expandedTime = 0 -- 157
			render() -- 158
		end -- 158
		return false -- 160
	end) -- 152
	host:onAppChange(function(setting) -- 162
		if setting == "Locale" then -- 162
			zh = (string.match(App.locale, "^zh")) ~= nil -- 163
		end -- 163
		if setting == "Size" or setting == "Locale" then -- 163
			render() -- 164
		end -- 164
	end) -- 162
	host:onAppEvent(function(event) -- 166
		if event == "BackButton" or event == "Shutdown" then -- 166
			exit() -- 166
		end -- 166
	end) -- 166
	host:gslot("ScriptError", fail) -- 167
	render() -- 168
	return host -- 169
end -- 38
return ____exports -- 38