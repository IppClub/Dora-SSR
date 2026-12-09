local Node3D = require("Node3D").Type
local Color3 = require("Color3").Type

-- 沿本地 -Z 轴照射的聚光灯。
local record SpotLight3D

	-- 继承自 Node3D。
	embed Node3D

	-- sRGB 光源颜色。
	color: Color3

	-- 光照强度。
	intensity: number

	-- 最大光照范围（世界单位）。
	range: number

	-- 内锥半角（度）。
	innerAngle: number

	-- 外锥半角（度）。
	outerAngle: number
end

-- 用于创建 SpotLight3D 对象。
local record SpotLight3DClass
	type Type = SpotLight3D

	-- 创建聚光灯。
	metamethod __call: function(self: SpotLight3DClass): SpotLight3D
end

local classObject: SpotLight3DClass
return classObject
