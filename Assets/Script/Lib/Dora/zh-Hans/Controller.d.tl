-- 用于处理游戏控制器（游戏手柄）的单例类。
local record Controller
	userdata
	getIds: function(self: Controller): {integer}

	-- 键盘输入是否专用于模拟虚拟手柄。
	-- 在桌面平台启用后，普通按键与文本输入事件会被屏蔽。
	virtualGamepadEnabled: boolean

	-- 用于定义控制器轴名称的枚举。
	enum AxisName
		"leftx"
		"lefty"
		"rightx"
		"righty"
		"lefttrigger"
		"righttrigger"
	end

	-- 用于定义控制器按钮名称的枚举。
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

	-- 检查当前帧是否按下了按钮。
	-- @param controllerId (integer) 控制器ID，当连接多个控制器时从0开始递增。
	-- @param name (ButtonName) 要检查的按钮名称。
	-- @return (boolean) 按钮是否被按下。
	isButtonDown: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- 检查当前帧是否释放了按钮。
	-- @param controllerId (integer) 控制器ID，当连接多个控制器时从0开始递增。
	-- @param name (ButtonName) 要检查的按钮名称。
	-- @return (boolean) 按钮是否被释放。
	isButtonUp: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- 检查按钮是否处于按下状态。
	-- @param controllerId (integer) 控制器ID，当连接多个控制器时从0开始递增。
	-- @param name (ButtonName) 要检查的按钮名称。
	-- @return (boolean) 按钮是否处于按下状态。
	isButtonPressed: function(self: Controller, controllerId: integer, name: ButtonName): boolean

	-- 从给定控制器获取轴的值。
	-- @param controllerId (integer) 控制器ID，当连接多个控制器时从0开始递增。
	-- @param name (AxisName) 要检查的控制器轴的名称。
	-- @return (number) 轴的值范围从-1.0到1.0。
	getAxis: function(self: Controller, controllerId: integer, name: AxisName): number
	-- 手柄名称，未连接时返回空字符串。
	getName: function(self: Controller, controllerId: integer): string
	-- 读取面键标识（A、B、X、Y、cross、circle、square、triangle）。没有标识时返回空字符串。仅用于提示，保持原有按键绑定。
	getButtonLabel: function(self: Controller, controllerId: integer, name: ButtonName): string
	-- 手柄连接方式。返回 wired、wireless 或 unknown。设备缺失或未提供信息时返回 unknown。
	getConnectionState: function(self: Controller, controllerId: integer): string
	-- 手柄自身的电池电量（0–100），无法获取时返回 -1。
	getBatteryPercent: function(self: Controller, controllerId: integer): integer
	-- 设置左右马达强度（0 到 1），时长单位为秒。两个强度均设为零可停止，不支持时返回 false。
	vibrate: function(self: Controller, controllerId: integer, left: number, right: number, duration: number): boolean

end

local controller: Controller
return controller
