local Node3D = require("Node3D").Type
local Color = require("Color").Type
local Vec3 = require("Vec3").Type

-- 记录世界坐标并始终面向相机的拖尾。
local record Trail3D

	-- 继承自 Node3D。
	embed Node3D

	-- 新生段的宽度。
	width: number

	-- 末端宽度。
	endWidth: number

	-- 采样点的寿命（秒）。
	lifetime: number

	-- 固定采样点之间的最小距离，活动头部仍跟随发射器。
	minDistance: number

	-- 初始 sRGB 颜色与不透明度。
	color: Color

	-- 末端 sRGB 颜色与不透明度。
	endColor: Color

	-- 线性辐射亮度倍率。
	emissiveIntensity: number

	-- 是否自动采样节点位置。
	emitting: boolean

	-- 使用加法混合而非 Alpha 混合。
	additive: boolean

	-- 在指定世界坐标追加采样点，不受自动发射开关影响。
	addPoint: function(self: Trail3D, worldPos: Vec3)

	-- 清除全部采样点。
	clear: function(self: Trail3D)
end

-- 用于创建 Trail3D 对象。
local record Trail3DClass
	type Type = Trail3D

	-- 创建拖尾，默认容量为 64 个采样点。
	metamethod __call: function(self: Trail3DClass, maxPoints?: integer): Trail3D
end

local classObject: Trail3DClass
return classObject
