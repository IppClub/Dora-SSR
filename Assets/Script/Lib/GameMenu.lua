-- [ts]: GameMenu.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local ____exports = {} -- 1
--- Vertical menus. Each context must define Up, Down, Confirm and Back actions.
____exports.GameMenu = __TS__Class() -- 20
local GameMenu = ____exports.GameMenu -- 20
GameMenu.name = "GameMenu" -- 20
function GameMenu.prototype.____constructor(self, input) -- 36
	self.input = input -- 36
	self.stack = {} -- 21
	self.direction = 0 -- 22
	self.repeatTime = 0 -- 23
	self.held = {up = false, down = false, axis = 0} -- 24
	self.confirmDown = false -- 25
	self.backDown = false -- 26
	self.disposed = false -- 27
	self.keyDown = function(key) return self:handle("key", key, true) end -- 37
	self.keyUp = function(key) return self:handle("key", key, false) end -- 38
	self.buttonDown = function(id, button) -- 39
		if id == 0 then -- 39
			self:handle("button", button, true) -- 39
		end -- 39
	end -- 39
	self.buttonUp = function(id, button) -- 40
		if id == 0 then -- 40
			self:handle("button", button, false) -- 40
		end -- 40
	end -- 40
	self.axis = function(id, axis, value) -- 41
		if id ~= 0 or axis ~= "lefty" or not self:active() then -- 41
			return -- 42
		end -- 42
		local deadZone = input:getDeadZone() -- 43
		self.held.axis = math.abs(value) <= deadZone and 0 or (value > 0 and 1 or -1) -- 44
		self:updateDirection() -- 45
	end -- 41
	local node = input.manager:getNode() -- 47
	node:onKeyDown(self.keyDown) -- 48
	node:onKeyUp(self.keyUp) -- 49
	node:onButtonDown(self.buttonDown) -- 50
	node:onButtonUp(self.buttonUp) -- 51
	node:onAxis(self.axis) -- 52
	self.removed = function(id) -- 53
		if id == 0 then -- 53
			self:clearHeld() -- 53
		end -- 53
	end -- 53
	node:slot("ControllerRemoved", self.removed) -- 54
	self.appSlot = node:gslot( -- 55
		"AppEvent", -- 55
		function(event) -- 55
			if event == "WindowFocusLost" or event == "WillEnterBackground" or event == "DidEnterBackground" then -- 55
				self:clearHeld() -- 56
			end -- 56
		end -- 55
	) -- 55
	node:onUpdate(function(dt) -- 58
		if self.disposed then -- 58
			return true -- 59
		end -- 59
		if not self:active() then -- 59
			self:clearHeld() -- 60
			return false -- 60
		end -- 60
		self:ensureFocus() -- 61
		if self.direction ~= 0 then -- 61
			self.repeatTime = self.repeatTime - dt -- 63
			if self.repeatTime <= 0 then -- 63
				self.repeatTime = 0.12 -- 65
				self:move(self.direction) -- 66
			end -- 66
		end -- 66
		return false -- 69
	end) -- 58
end -- 36
function GameMenu.prototype.active(self) -- 73
	return not self.disposed and #self.stack > 0 and not self.input.capturing -- 73
end -- 73
function GameMenu.prototype.clearHeld(self) -- 75
	self.held = {up = false, down = false, axis = 0} -- 76
	self.direction = 0 -- 77
	self.backDown = false -- 78
	self.confirmDown = false -- 78
end -- 75
function GameMenu.prototype.handle(self, device, value, down) -- 81
	if not self:active() then -- 81
		return -- 82
	end -- 82
	local ____self_stack_index_0 = self.stack[#self.stack] -- 83
	local screen = ____self_stack_index_0.screen -- 83
	local function matches(action) -- 84
		return self.input:getBinding(screen.context, action)[device] == value -- 84
	end -- 84
	if matches("Up") then -- 84
		self.held.up = down -- 85
	elseif matches("Down") then -- 85
		self.held.down = down -- 86
	elseif matches("Confirm") then -- 86
		local activate = self.confirmDown and not down -- 88
		self.confirmDown = down -- 89
		if activate then -- 89
			self:activate() -- 90
		end -- 90
	elseif matches("Back") then -- 90
		local back = self.backDown and not down -- 92
		self.backDown = down -- 93
		if back then -- 93
			self:clearHeld() -- 94
			screen.onBack() -- 94
		end -- 94
	end -- 94
	self:updateDirection() -- 96
end -- 81
function GameMenu.prototype.updateDirection(self) -- 99
	local next = self.held.up == self.held.down and self.held.axis or (self.held.up and -1 or 1) -- 100
	if next == self.direction then -- 100
		return -- 101
	end -- 101
	self.direction = next -- 102
	self.repeatTime = 0.4 -- 103
	if next ~= 0 then -- 103
		self:move(next) -- 104
	end -- 104
end -- 99
function GameMenu.prototype.enabled(self, item) -- 107
	return item.node.parent ~= nil and item.node.visible and item.node.touchEnabled and (item.isEnabled == nil or item.isEnabled()) -- 108
end -- 107
function GameMenu.prototype.ensureFocus(self) -- 112
	local top = self.stack[#self.stack] -- 113
	if top == nil then -- 113
		return -- 114
	end -- 114
	if top.index >= 0 and self:enabled(top.screen.items[top.index + 1]) then -- 114
		return -- 115
	end -- 115
	self:move(1) -- 116
end -- 112
function GameMenu.prototype.move(self, direction) -- 119
	if not self:active() then -- 119
		return -- 120
	end -- 120
	local top = self.stack[#self.stack] -- 121
	local items = top.screen.items -- 122
	local previous = top.index -- 123
	if previous >= 0 then -- 123
		items[previous + 1].setFocused(false) -- 124
	end -- 124
	top.index = -1 -- 125
	do -- 125
		local step = 1 -- 126
		while step <= #items do -- 126
			local index = (previous + (direction < 0 and -step or step) + #items * 2) % #items -- 127
			if self:enabled(items[index + 1]) then -- 127
				top.index = index -- 129
				items[index + 1].setFocused(true) -- 130
				break -- 131
			end -- 131
			step = step + 1 -- 126
		end -- 126
	end -- 126
end -- 119
function GameMenu.prototype.activate(self, index) -- 137
	if not self:active() then -- 137
		return -- 138
	end -- 138
	local top = self.stack[#self.stack] -- 139
	local selected = index or top.index -- 140
	local item = top.screen.items[selected + 1] -- 141
	if item == nil or not self:enabled(item) then -- 141
		return -- 142
	end -- 142
	if top.index >= 0 then -- 142
		top.screen.items[top.index + 1].setFocused(false) -- 143
	end -- 143
	top.index = selected -- 144
	item.setFocused(true) -- 145
	self:clearHeld() -- 146
	item.activate() -- 147
end -- 137
function GameMenu.prototype.push(self, screen) -- 150
	if self.disposed or self.input.capturing then -- 150
		return false -- 151
	end -- 151
	for ____, action in ipairs({"Up", "Down", "Confirm", "Back"}) do -- 152
		self.input:getBinding(screen.context, action) -- 152
	end -- 152
	if not self.input.manager:pushContext(screen.context) then -- 152
		return false -- 153
	end -- 153
	local previous = self.stack[#self.stack] -- 154
	if previous ~= nil then -- 154
		if previous.index >= 0 then -- 154
			previous.screen.items[previous.index + 1].setFocused(false) -- 156
		end -- 156
		previous.screen.node.visible = false -- 157
	end -- 157
	self:clearHeld() -- 159
	local ____self_stack_1 = self.stack -- 159
	____self_stack_1[#____self_stack_1 + 1] = {screen = screen, index = -1} -- 160
	screen.node.visible = true -- 161
	local initial = screen.initialIndex or 0 -- 162
	local top = self.stack[#self.stack] -- 163
	if screen.items[initial + 1] ~= nil and self:enabled(screen.items[initial + 1]) then -- 163
		top.index = initial -- 165
		screen.items[initial + 1].setFocused(true) -- 166
	else -- 166
		self:ensureFocus() -- 167
	end -- 167
	return true -- 168
end -- 150
function GameMenu.prototype.pop(self) -- 171
	if not self:active() then -- 171
		return false -- 172
	end -- 172
	local top = table.remove(self.stack) -- 173
	if top.index >= 0 then -- 173
		top.screen.items[top.index + 1].setFocused(false) -- 174
	end -- 174
	top.screen.node.visible = false -- 175
	self:clearHeld() -- 176
	self.input.manager:popContext() -- 177
	local previous = self.stack[#self.stack] -- 178
	if previous ~= nil then -- 178
		previous.screen.node.visible = true -- 180
		if previous.index >= 0 and self:enabled(previous.screen.items[previous.index + 1]) then -- 180
			previous.screen.items[previous.index + 1].setFocused(true) -- 182
		else -- 182
			self:ensureFocus() -- 183
		end -- 183
	end -- 183
	return true -- 185
end -- 171
function GameMenu.prototype.destroy(self) -- 188
	if self.disposed then -- 188
		return -- 189
	end -- 189
	self.input:cancelCapture() -- 190
	if self.input.capturing then -- 190
		self.input.manager:getNode():onUpdate(function() -- 192
			self:destroy() -- 192
			return true -- 192
		end) -- 192
		return -- 193
	end -- 193
	while #self.stack > 0 do -- 193
		self:pop() -- 195
	end -- 195
	self.disposed = true -- 196
	self.appSlot.enabled = false -- 197
	local node = self.input.manager:getNode() -- 198
	node:slot("KeyDown"):remove(self.keyDown) -- 199
	node:slot("KeyUp"):remove(self.keyUp) -- 200
	node:slot("ButtonDown"):remove(self.buttonDown) -- 201
	node:slot("ButtonUp"):remove(self.buttonUp) -- 202
	node:slot("Axis"):remove(self.axis) -- 203
	node:slot("ControllerRemoved"):remove(self.removed) -- 204
end -- 188
return ____exports -- 188