-- [ts]: GameInput.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local __TS__SetDescriptor = ____lualib.__TS__SetDescriptor -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local Content = ____Dora.Content -- 1
local json = ____Dora.json -- 1
local ____InputManager = require("InputManager") -- 2
local CreateManager = ____InputManager.CreateManager -- 2
local Trigger = ____InputManager.Trigger -- 2
local captureContext = "__GameInputCapture" -- 13
local touchController = -1 -- 14
local function copySettings(source) -- 16
	local result = {} -- 17
	for context, actions in pairs(source) do -- 18
		local target = {} -- 19
		for action, binding in pairs(actions) do -- 20
			target[action] = __TS__ObjectAssign({}, binding) -- 20
		end -- 20
		result[context] = target -- 21
	end -- 21
	return result -- 23
end -- 16
--- Optional single-player bindings. Supply a project-specific absolute writable file path.
____exports.GameInput = __TS__Class() -- 27
local GameInput = ____exports.GameInput -- 27
GameInput.name = "GameInput" -- 27
function GameInput.prototype.____constructor(self, defaults, storagePath, version, deadZone) -- 40
	if deadZone == nil then -- 40
		deadZone = 0.3 -- 40
	end -- 40
	self.storagePath = storagePath -- 40
	self.version = version -- 40
	assert(defaults[captureContext] == nil, "Reserved input context") -- 41
	self.defaults = copySettings(defaults) -- 42
	self.settings = copySettings(defaults) -- 43
	local ____math_max_result_0 = math.max( -- 44
		0, -- 44
		math.min(0.95, deadZone) -- 44
	) -- 44
	self.deadZone = ____math_max_result_0 -- 44
	self.defaultDeadZone = ____math_max_result_0 -- 44
	local contexts = {} -- 45
	for contextKey, actions in pairs(defaults) do -- 46
		local context = contextKey -- 47
		contexts[context] = {} -- 48
		for actionKey, binding in pairs(actions) do -- 49
			local action = actionKey -- 50
			assert( -- 51
				self:findConflict( -- 51
					defaults, -- 51
					context, -- 51
					action, -- 51
					"key", -- 51
					binding.key -- 51
				) == nil, -- 51
				"Duplicate default key" -- 51
			) -- 51
			assert( -- 52
				self:findConflict( -- 52
					defaults, -- 52
					context, -- 52
					action, -- 52
					"button", -- 52
					binding.button -- 52
				) == nil, -- 52
				"Duplicate default button" -- 52
			) -- 52
			contexts[context][action] = self:makeTrigger(context, action, binding) -- 53
		end -- 53
	end -- 53
	contexts[captureContext] = {} -- 56
	self.manager = CreateManager(contexts) -- 57
	local node = self.manager:getNode() -- 58
	node.keyboardEnabled = true -- 59
	node.controllerEnabled = true -- 60
	node:onKeyDown(function(key) -- 61
		if key == "Escape" and self.capture ~= nil then -- 61
			self:cancelCapture() -- 62
		else -- 62
			local ____opt_1 = self.capture -- 62
			if ____opt_1 and ____opt_1.armed and self.capture.device == "key" then -- 62
				self.capture.pending = key -- 63
			end -- 63
		end -- 63
	end) -- 61
	node:onButtonDown(function(id, button) -- 65
		if id ~= 0 then -- 65
			return -- 66
		end -- 66
		if button == "back" and self.capture ~= nil then -- 66
			self:cancelCapture() -- 67
		else -- 67
			local ____opt_3 = self.capture -- 67
			if ____opt_3 and ____opt_3.armed and self.capture.device == "button" then -- 67
				self.capture.pending = button -- 68
			end -- 68
		end -- 68
	end) -- 65
	node:onKeyUp(function(key) -- 70
		local ____opt_5 = self.capture -- 70
		if (____opt_5 and ____opt_5.device) == "key" and self.capture.pending == key then -- 70
			self:completeCapture() -- 71
		end -- 71
	end) -- 70
	node:onButtonUp(function(id, button) -- 73
		local ____temp_9 = id == 0 -- 74
		if ____temp_9 then -- 74
			local ____opt_7 = self.capture -- 74
			____temp_9 = (____opt_7 and ____opt_7.device) == "button" -- 74
		end -- 74
		if ____temp_9 and self.capture.pending == button then -- 74
			self:completeCapture() -- 74
		end -- 74
	end) -- 73
	node:slot( -- 76
		"ControllerRemoved", -- 76
		function(id) -- 76
			if id == 0 then -- 76
				self:cancelCapture() -- 76
			end -- 76
		end -- 76
	) -- 76
end -- 40
function GameInput.prototype.makeTrigger(self, context, action, binding) -- 79
	local inputs = {{key = binding.key}, {button = binding.button}, {button = self.defaults[context][action].button, controllerId = touchController}} -- 80
	repeat -- 80
		local ____switch22 = binding.mode -- 80
		local ____cond22 = ____switch22 == "pressed" -- 80
		if ____cond22 then -- 80
			return Trigger.Pressed(inputs) -- 85
		end -- 85
		____cond22 = ____cond22 or ____switch22 == "up" -- 85
		if ____cond22 then -- 85
			return Trigger.Up(inputs) -- 86
		end -- 86
		do -- 86
			return Trigger.Down(inputs) -- 87
		end -- 87
	until true -- 87
end -- 79
function GameInput.prototype.findConflict(self, settings, context, action, device, value) -- 91
	for name, binding in pairs(settings[context]) do -- 92
		if name ~= action and binding[device] == value then -- 92
			return name -- 93
		end -- 93
	end -- 93
	return nil -- 95
end -- 91
function GameInput.prototype.save(self, settings, deadZone) -- 98
	local text = json.encode({version = self.version, settings = settings, deadZone = deadZone}) -- 99
	return text ~= nil and Content:save(self.storagePath, text) -- 100
end -- 98
function GameInput.prototype.apply(self, settings) -- 103
	self.settings = settings -- 104
	for context, actions in pairs(settings) do -- 105
		for action, binding in pairs(actions) do -- 106
			self.manager:setTrigger( -- 107
				context, -- 107
				action, -- 107
				self:makeTrigger(context, action, binding) -- 107
			) -- 107
		end -- 107
	end -- 107
end -- 103
function GameInput.prototype.getBinding(self, context, action) -- 112
	return __TS__ObjectAssign({}, self.settings[context][action]) -- 113
end -- 112
function GameInput.prototype.getDeadZone(self) -- 116
	return self.deadZone -- 116
end -- 116
function GameInput.prototype.setDeadZone(self, value) -- 118
	if not (value >= 0 and value <= 0.95) then -- 118
		return false -- 119
	end -- 119
	if not self:save(self.settings, value) then -- 119
		return false -- 120
	end -- 120
	self.deadZone = value -- 121
	return true -- 122
end -- 118
function GameInput.prototype.rebind(self, context, action, device, value) -- 127
	local ____opt_10 = self.settings[context] -- 127
	if (____opt_10 and ____opt_10[action]) == nil then -- 127
		return {success = false, message = "Unknown action"} -- 128
	end -- 128
	local conflict = self:findConflict( -- 129
		self.settings, -- 129
		context, -- 129
		action, -- 129
		device, -- 129
		value -- 129
	) -- 129
	if conflict ~= nil then -- 129
		return {success = false, conflict = conflict} -- 130
	end -- 130
	local next = copySettings(self.settings) -- 131
	if device == "key" then -- 131
		next[context][action].key = value -- 132
	else -- 132
		next[context][action].button = value -- 133
	end -- 133
	if not self:save(next, self.deadZone) then -- 133
		return {success = false, message = "Could not save input settings"} -- 134
	end -- 134
	self.settings = next -- 135
	self.manager:setTrigger( -- 136
		context, -- 136
		action, -- 136
		self:makeTrigger(context, action, next[context][action]) -- 136
	) -- 136
	return {success = true} -- 137
end -- 127
function GameInput.prototype.load(self) -- 141
	if self.capture ~= nil then -- 141
		return false -- 142
	end -- 142
	self.deadZone = self.defaultDeadZone -- 143
	self:apply(copySettings(self.defaults)) -- 144
	if not Content:exist(self.storagePath) then -- 144
		return false -- 145
	end -- 145
	local decoded = json.decode(Content:load(self.storagePath)) -- 146
	if type(decoded) ~= "table" then -- 146
		return false -- 147
	end -- 147
	local data = decoded -- 148
	if data == nil or data.version ~= self.version or type(data.settings) ~= "table" or type(data.deadZone) ~= "number" or not (data.deadZone >= 0 and data.deadZone <= 0.95) then -- 148
		return false -- 150
	end -- 150
	local next = copySettings(self.defaults) -- 151
	for context, actions in pairs(next) do -- 152
		if type(data.settings[context]) ~= "table" then -- 152
			return false -- 153
		end -- 153
		for action, binding in pairs(actions) do -- 154
			local stored = data.settings[context][action] -- 155
			if type(stored) ~= "table" or type(stored.key) ~= "string" or type(stored.button) ~= "string" then -- 155
				return false -- 156
			end -- 156
			binding.key = stored.key -- 157
			binding.button = stored.button -- 158
		end -- 158
		for action, binding in pairs(actions) do -- 160
			if self:findConflict( -- 160
				next, -- 161
				context, -- 161
				action, -- 161
				"key", -- 161
				binding.key -- 161
			) ~= nil or self:findConflict( -- 161
				next, -- 162
				context, -- 162
				action, -- 162
				"button", -- 162
				binding.button -- 162
			) ~= nil then -- 162
				return false -- 162
			end -- 162
		end -- 162
	end -- 162
	self.deadZone = data.deadZone -- 165
	self:apply(next) -- 166
	return true -- 167
end -- 141
function GameInput.prototype.restoreDefaults(self) -- 170
	if self.capture ~= nil then -- 170
		return false -- 171
	end -- 171
	local next = copySettings(self.defaults) -- 172
	if not self:save(next, self.defaultDeadZone) then -- 172
		return false -- 173
	end -- 173
	self.deadZone = self.defaultDeadZone -- 174
	self:apply(next) -- 175
	return true -- 176
end -- 170
function GameInput.prototype.emitTouch(self, context, action, down) -- 180
	local button = self.defaults[context][action].button -- 181
	if down then -- 181
		self.manager:emitButtonDown(button, touchController) -- 182
	else -- 182
		self.manager:emitButtonUp(button, touchController) -- 183
	end -- 183
end -- 180
function GameInput.prototype.beginCapture(self, context, action, device, done) -- 188
	local ____temp_14 = self.capture ~= nil -- 189
	if not ____temp_14 then -- 189
		local ____opt_12 = self.settings[context] -- 189
		____temp_14 = (____opt_12 and ____opt_12[action]) == nil -- 189
	end -- 189
	if ____temp_14 then -- 189
		return false -- 189
	end -- 189
	self.manager:pushContext(captureContext) -- 190
	self.capture = { -- 191
		context = context, -- 191
		action = action, -- 191
		device = device, -- 191
		armed = false, -- 191
		done = done -- 191
	} -- 191
	local capture = self.capture -- 192
	self.manager:getNode():onUpdate(function() -- 193
		if self.capture == capture then -- 193
			capture.armed = true -- 194
		end -- 194
		return true -- 195
	end) -- 193
	return true -- 197
end -- 188
function GameInput.prototype.completeCapture(self) -- 200
	local capture = self.capture -- 201
	if capture.pending == nil then -- 201
		return -- 202
	end -- 202
	local result = capture.device == "key" and self:rebind(capture.context, capture.action, "key", capture.pending) or self:rebind(capture.context, capture.action, "button", capture.pending) -- 203
	self:finishCapture(result) -- 206
end -- 200
function GameInput.prototype.cancelCapture(self) -- 209
	if self.capture ~= nil then -- 209
		self:finishCapture({success = false, message = "Cancelled"}) -- 210
	end -- 210
end -- 209
function GameInput.prototype.finishCapture(self, result) -- 213
	local capture = self.capture -- 214
	capture.armed = false -- 215
	capture.pending = nil -- 216
	self.manager:getNode():onUpdate(function() -- 217
		if self.capture == capture then -- 217
			self.capture = nil -- 219
			self.manager:popContext() -- 220
			capture.done(result) -- 221
		end -- 221
		return true -- 223
	end) -- 217
end -- 213
function GameInput.prototype.destroy(self) -- 227
	self.capture = nil -- 228
	self.manager:destroy() -- 229
end -- 227
__TS__SetDescriptor( -- 227
	GameInput.prototype, -- 227
	"capturing", -- 227
	{get = function(self) -- 227
		return self.capture ~= nil -- 186
	end}, -- 186
	true -- 186
) -- 186
return ____exports -- 186