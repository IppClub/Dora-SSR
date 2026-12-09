local Node3D = require("Node3D").Type
local Color = require("Color").Type
local Vec3 = require("Vec3").Type

-- 三维粒子发射器。
local record Particle3D

	-- 继承自 Node3D。
	embed Node3D

	-- 是否连续发射，不影响手动发射。
	emitting: boolean

	-- 每秒发射的粒子数。
	rate: number

	-- 新粒子的基础寿命（秒）。
	lifetime: number

	-- 寿命的最大双向随机偏差。
	lifetimeVariance: number

	-- 新生粒子的宽度或直径。
	startSize: number

	-- 粒子消逝时的宽度或直径。
	endSize: number

	-- 沿速度方向拉伸的基础长度倍率。
	streakLength: number

	-- 形状，可选 Orb、Streak 或 Ring。
	shape: integer

	-- 初始 sRGB 颜色与不透明度。
	startColor: Color

	-- 末端 sRGB 颜色与不透明度。
	endColor: Color

	-- 线性辐射亮度倍率。
	emissiveIntensity: number

	-- 使用加法混合而非 Alpha 混合。
	additive: boolean

	-- 使用世界空间，粒子不会随发射器移动。切换时会清空已有粒子。
	worldSpace: boolean

	-- 模拟空间中的加速度。
	gravity: Vec3

	-- 发射器局部坐标中的初速度。
	velocity: Vec3

	-- 发射器局部坐标各轴上的最大随机速度偏差。
	velocityVariance: Vec3

	-- 发射器局部坐标生成盒的完整尺寸。
	spawnBox: Vec3

	-- 在发射器位置发射一批粒子。超出剩余池容量的粒子不会生成。
	emit: function(self: Particle3D, count: integer)

	-- 以指定世界坐标为中心发射一批粒子，不受模拟空间设置影响。
	emitAt: function(self: Particle3D, worldPos: Vec3, count: integer)

	-- 移除所有存活粒子并清除连续发射的计数余量。
	clear: function(self: Particle3D)
end

-- 用于创建 Particle3D 对象。
local record Particle3DClass
	type Type = Particle3D

	-- 面向相机的圆形粒子。
	const Orb: integer

	-- 沿速度方向拉伸的粒子。
	const Streak: integer

	-- 垂直于粒子速度方向的环形粒子。
	const Ring: integer

	-- 创建发射器，默认容量为 256 个粒子。
	metamethod __call: function(self: Particle3DClass, maxParticles?: integer): Particle3D
end

local classObject: Particle3DClass
return classObject
