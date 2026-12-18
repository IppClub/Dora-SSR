-- An interface for handling game controller inputs.
local record Controller
	userdata
	getIds: function(self: Controller): {integer}

	-- Whether keyboard input is exclusively routed to a virtual gamepad.
	-- When enabled on desktop platforms, regular key and text input events are suppressed.
	virtualGamepadEnabled: boolean

	-- Enumeration for defining the controller axis names.
	enum AxisName
		"leftx"
		"lefty"
		"rightx"
		"righty"
		"lefttrigger"
		"righttrigger"
	end

	-- Enumeration for defining the controller button names.
	enum ButtonName
		"a"
		"b"
		"back"
		"dpdown"
		"dpleft"
		"dpright"
		"dpup"
		"leftshoulder"
		"leftstick"
		"rightshoulder"
		"rightstick"
		"start"
		"x"
		"y"
	end

	-- Check whether a button is pressed down in current frame.
	-- @param controllerId (integer) The controller id, incrementing from 0 when multiple controllers connected.
	-- @param name (ButtonName) The name of the button to check.
	-- @return (boolean) Whether the button is pressed down.
	isButtonDown: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- Check whether a button is released in current frame.
	-- @param controllerId (integer) The controller id, incrementing from 0 when multiple controllers connected.
	-- @param name (ButtonName) The name of the button to check.
	-- @return (boolean) Whether the button is released.
	isButtonUp: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- Check whether a button is in pressed state.
	-- @param controllerId (integer) The controller id, incrementing from 0 when multiple controllers connected.
	-- @param name (ButtonName) The name of the button to check.
	-- @return (boolean) Whether the button is in pressed state.
	isButtonPressed: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- Get the axis value from a given controller.
	-- @param controllerId (integer) The controller id, incrementing from 0 when multiple controllers connected.
	-- @param name (AxisName) The name of the controller axis to check.
	-- @return (number) The axis value ranging from -1.0 to 1.0.
	getAxis: function(self: Controller, controllerId: integer, name: AxisName): number
	-- Controller name, or an empty string when missing.
	getName: function(self: Controller, controllerId: integer): string
	-- Reported face button label (A, B, X, Y, cross, circle, square or triangle). An empty string means no label. Keep the original input binding.
	getButtonLabel: function(self: Controller, controllerId: integer, name: ButtonName): string
	-- Transport reported by the gamepad. Missing or unreported devices return unknown.
	getConnectionState: function(self: Controller, controllerId: integer): string
	-- Gamepad battery percentage (0–100). Returns -1 if unavailable.
	getBatteryPercent: function(self: Controller, controllerId: integer): integer
	-- Set motor strengths from 0 to 1 for a duration in seconds. Set both to zero to stop. Returns false when unavailable.
	vibrate: function(self: Controller, controllerId: integer, left: number, right: number, duration: number): boolean

end

local controller: Controller
return controller
