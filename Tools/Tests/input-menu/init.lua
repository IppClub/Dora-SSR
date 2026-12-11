-- [tsx]: init.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__New = ____lualib.__TS__New -- 1
local ____exports = {} -- 1
require("setup") -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Node = ____Dora.Node -- 2
local Path = ____Dora.Path -- 2
local emit = ____Dora.emit -- 2
local sleep = ____Dora.sleep -- 2
local thread = ____Dora.thread -- 2
local ____DoraX = require("DoraX") -- 3
local React = ____DoraX.React -- 3
local toNode = ____DoraX.toNode -- 3
local ____GameInput = require("GameInput") -- 4
local GameInput = ____GameInput.GameInput -- 4
local ____GameMenu = require("GameMenu") -- 5
local GameMenu = ____GameMenu.GameMenu -- 5
local ____InputManager = require("InputManager") -- 6
local CreateManager = ____InputManager.CreateManager -- 6
local Trigger = ____InputManager.Trigger -- 6
local report = Path(Content.writablePath, "input-menu.result") -- 8
local settingsPath = Path(Content.writablePath, "input-menu-test.json") -- 9
Content:save(report, "running") -- 10
local defaults = {Play = {Jump = {key = "Space", button = "a"}, Attack = {key = "J", button = "x"}}, Menu = {Up = {key = "Up", button = "dpup"}, Down = {key = "Down", button = "dpdown"}, Confirm = {key = "Return", button = "a", mode = "up"}, Back = {key = "Escape", button = "b", mode = "up"}}} -- 11
thread(function() -- 24
	local input -- 25
	local menu -- 26
	local checks = {} -- 27
	local function check(ok, message) -- 28
		assert(ok, message) -- 29
		checks[#checks + 1] = message -- 30
	end -- 28
	do -- 28
		local function ____catch(____error) -- 28
			if menu ~= nil then -- 28
				menu:destroy() -- 173
			end -- 173
			if input ~= nil then -- 173
				input:destroy() -- 174
			end -- 174
			Content:save( -- 175
				report, -- 175
				(("failed: " .. tostring(____error)) .. "\n") .. table.concat(checks, "\n") -- 175
			) -- 175
		end -- 175
		local ____try, ____hasReturned = pcall(function() -- 175
			local previous = Trigger.KeyDown("Q") -- 33
			local manager = CreateManager({Test = {Replace = previous}, Idle = {}}) -- 34
			local replacements = 0 -- 35
			manager:onCompleted( -- 36
				"Replace", -- 36
				function(event) -- 36
					if event.inputManager == manager then -- 36
						replacements = replacements + 1 -- 36
					end -- 36
				end -- 36
			) -- 36
			manager:pushContext("Test") -- 37
			manager:emitKeyDown("Q") -- 38
			manager:emitKeyUp("Q") -- 39
			check( -- 40
				manager:setTrigger( -- 40
					"Test", -- 40
					"Replace", -- 40
					Trigger.KeyDown("W") -- 40
				), -- 40
				"replace active trigger" -- 40
			) -- 40
			manager:emitKeyDown("Q") -- 41
			manager:emitKeyUp("Q") -- 42
			manager:emitKeyDown("W") -- 43
			manager:emitKeyUp("W") -- 44
			check(replacements == 2, "old key stops, new key works, handler retained") -- 45
			manager:pushContext("Idle") -- 46
			manager:setTrigger( -- 47
				"Test", -- 47
				"Replace", -- 47
				Trigger.KeyDown("E") -- 47
			) -- 47
			manager:emitKeyDown("E") -- 48
			manager:emitKeyUp("E") -- 49
			check(replacements == 2, "inactive replacement stays inactive") -- 50
			manager:popContext() -- 51
			manager:emitKeyDown("E") -- 52
			manager:emitKeyUp("E") -- 53
			check(replacements == 3, "inactive replacement starts on context restoration") -- 54
			manager:destroy() -- 55
			emit( -- 56
				"Input.Replace", -- 56
				"Completed", -- 56
				0, -- 56
				false, -- 56
				"Replace", -- 56
				"Test", -- 56
				previous, -- 56
				manager -- 56
			) -- 56
			check(replacements == 3, "destroy removes action subscriptions") -- 57
			local unsavable = __TS__New(GameInput, defaults, Content.writablePath, 1) -- 58
			check( -- 59
				not unsavable:rebind("Play", "Jump", "key", "K").success and unsavable:getBinding("Play", "Jump").key == "Space", -- 59
				"failed save preserves active binding" -- 59
			) -- 59
			unsavable:destroy() -- 60
			input = __TS__New(GameInput, defaults, settingsPath, 1) -- 62
			check( -- 63
				input:restoreDefaults(), -- 63
				"save default settings" -- 63
			) -- 63
			input.manager:pushContext("Play") -- 64
			local jumps = 0 -- 65
			input.manager:onCompleted( -- 66
				"Jump", -- 66
				function(event) -- 66
					if event.inputManager == input.manager then -- 66
						jumps = jumps + 1 -- 66
					end -- 66
				end -- 66
			) -- 66
			local function key(key) -- 67
				input.manager:emitKeyDown(key) -- 67
				input.manager:emitKeyUp(key) -- 67
			end -- 67
			local function button(button) -- 68
				input.manager:emitButtonDown(button) -- 68
				input.manager:emitButtonUp(button) -- 68
			end -- 68
			key("Space") -- 69
			check( -- 70
				not input:rebind("Play", "Jump", "key", "J").success, -- 70
				"same-context conflict rejected" -- 70
			) -- 70
			check( -- 71
				input:getBinding("Play", "Jump").key == "Space", -- 71
				"rejected conflict preserves binding" -- 71
			) -- 71
			check( -- 72
				input:rebind("Play", "Jump", "key", "K").success, -- 72
				"keyboard rebind saved" -- 72
			) -- 72
			key("Space") -- 73
			key("K") -- 74
			button("a") -- 75
			check(jumps == 3, "keyboard change retains controller binding") -- 76
			check( -- 77
				input:rebind("Play", "Jump", "button", "b").success, -- 77
				"different contexts may share a button" -- 77
			) -- 77
			button("a") -- 78
			button("b") -- 79
			input:emitTouch("Play", "Jump", true) -- 80
			input:emitTouch("Play", "Jump", false) -- 81
			check(jumps == 5, "touch action survives controller rebind") -- 82
			check( -- 83
				input:setDeadZone(0.45), -- 83
				"dead zone saved" -- 83
			) -- 83
			input:destroy() -- 84
			input = __TS__New(GameInput, defaults, settingsPath, 1) -- 85
			check( -- 86
				input:load() and input:getBinding("Play", "Jump").key == "K" and input:getDeadZone() == 0.45, -- 86
				"new input instance loads saved settings" -- 86
			) -- 86
			input:destroy() -- 87
			input = __TS__New(GameInput, defaults, settingsPath, 2) -- 88
			check( -- 89
				not input:load() and input:getBinding("Play", "Jump").key == "Space" and input:getDeadZone() == 0.3, -- 89
				"version mismatch discards old settings" -- 89
			) -- 89
			input.manager:pushContext("Play") -- 90
			local result = false -- 91
			input:beginCapture( -- 92
				"Play", -- 92
				"Jump", -- 92
				"key", -- 92
				function(value) -- 92
					result = value.success -- 92
				end -- 92
			) -- 92
			sleep(0.05) -- 93
			key("L") -- 94
			check(input.capturing, "capture resumes context after input dispatch") -- 95
			sleep(0.05) -- 96
			check( -- 97
				result and not input.capturing and input:getBinding("Play", "Jump").key == "L", -- 97
				"capture finishes on release" -- 97
			) -- 97
			input:beginCapture( -- 98
				"Play", -- 98
				"Jump", -- 98
				"button", -- 98
				function() -- 98
				end -- 98
			) -- 98
			sleep(0.05) -- 99
			key("Escape") -- 100
			sleep(0.05) -- 101
			check( -- 102
				not input.capturing and input:getBinding("Play", "Jump").button == "a", -- 102
				"Escape cancels capture without rebinding" -- 102
			) -- 102
			input:beginCapture( -- 103
				"Play", -- 103
				"Jump", -- 103
				"button", -- 103
				function() -- 103
				end -- 103
			) -- 103
			sleep(0.05) -- 104
			button("b") -- 105
			sleep(0.05) -- 106
			check( -- 107
				input:getBinding("Play", "Jump").button == "b", -- 107
				"controller B remains available for rebinding" -- 107
			) -- 107
			input:beginCapture( -- 108
				"Play", -- 108
				"Jump", -- 108
				"button", -- 108
				function() -- 108
				end -- 108
			) -- 108
			sleep(0.05) -- 109
			button("back") -- 110
			sleep(0.05) -- 111
			check( -- 112
				not input.capturing and input:getBinding("Play", "Jump").button == "b", -- 112
				"Select cancels capture without rebinding" -- 112
			) -- 112
			menu = __TS__New(GameMenu, input) -- 114
			local menuJumps = 0 -- 115
			input:rebind("Play", "Jump", "key", "Return") -- 116
			input.manager:onCompleted( -- 117
				"Jump", -- 117
				function(event) -- 117
					if event.inputManager == input.manager then -- 117
						menuJumps = menuJumps + 1 -- 117
					end -- 117
				end -- 117
			) -- 117
			local host = toNode(React.createElement("node", nil)) -- 118
			local selected = -1 -- 119
			local activated = 0 -- 120
			local function screen(count) -- 121
				local node = Node() -- 122
				host:addChild(node) -- 123
				local items = {} -- 124
				do -- 124
					local i = 0 -- 125
					while i < count do -- 125
						local index = i -- 126
						local child = Node() -- 127
						child.touchEnabled = true -- 128
						node:addChild(child) -- 129
						items[#items + 1] = { -- 130
							node = child, -- 130
							activate = function() -- 130
								activated = activated + 1 -- 130
							end, -- 130
							setFocused = function(focused) -- 130
								if focused then -- 130
									selected = index -- 130
								end -- 130
							end -- 130
						} -- 130
						i = i + 1 -- 125
					end -- 125
				end -- 125
				return { -- 132
					node = node, -- 132
					context = "Menu", -- 132
					items = items, -- 132
					onBack = function() -- 132
						menu:pop() -- 132
					end -- 132
				} -- 132
			end -- 121
			local main = screen(3) -- 134
			main.items[2].node.visible = false -- 135
			menu:push(main) -- 136
			check(selected == 0, "default menu focus") -- 137
			key("Down") -- 138
			check(selected == 2, "navigation skips hidden item") -- 139
			key("Return") -- 140
			check(activated == 1, "confirm activates on release") -- 141
			check(menuJumps == 0, "menu confirmation does not trigger gameplay sharing the key") -- 142
			local modal = screen(1) -- 143
			menu:push(modal) -- 144
			check(not main.node.visible and modal.node.visible, "modal owns visible menu") -- 145
			key("Escape") -- 146
			check(main.node.visible and not modal.node.visible and selected == 2, "back restores previous focus") -- 147
			main.items[3].node.touchEnabled = false -- 148
			sleep(0.05) -- 149
			check(selected == 0, "invalid focus falls back to enabled item") -- 150
			main.items[2].node.visible = true -- 151
			main.items[3].node.touchEnabled = true -- 152
			input.manager:emitAxis("lefty", 0.2) -- 153
			check(selected == 0, "axis inside dead zone does not navigate") -- 154
			input.manager:emitAxis("lefty", 0.8) -- 155
			check(selected == 1, "positive SDL left-Y navigates down") -- 156
			input.manager:emitAxis("lefty", 0) -- 157
			input.manager:emitKeyDown("Down") -- 158
			sleep(0.46) -- 159
			input.manager:emitKeyUp("Down") -- 160
			check(selected == 0, "held direction repeats after delay") -- 161
			do -- 161
				local i = 0 -- 162
				while i < 20 do -- 162
					menu:push(modal) -- 162
					menu:pop() -- 162
					i = i + 1 -- 162
				end -- 162
			end -- 162
			local before = activated -- 163
			button("a") -- 164
			check(activated == before + 1, "reopening menus does not duplicate activation") -- 165
			menu:destroy() -- 166
			key("Return") -- 167
			check(menuJumps == 1, "closing menus restores gameplay input") -- 168
			input:destroy() -- 169
			host:removeFromParent() -- 170
			Content:save( -- 171
				report, -- 171
				"passed\n" .. table.concat(checks, "\n") -- 171
			) -- 171
		end) -- 171
		if not ____try then -- 171
			____catch(____hasReturned) -- 171
		end -- 171
	end -- 171
end) -- 24
return ____exports -- 24