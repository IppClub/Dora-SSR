local Object = require("Object").Type
local Node3D = require("Node3D").Type
local Model3D = require("Model3D").Type
local Camera3D = require("Camera3D").Type
local type Material3D = require("Material3DType")
local Vec3 = require("Vec3").Type
local Color = require("Color").Type
local Color3 = require("Color3").Type
local Ease = require("Ease")

-- 由 Director 调度器自动运行的可组合 3D 补间。在第一帧运行前完成编排。每组在开始时读取属性起始值，目标对象仅以弱引用持有。
local record Tween3D
	embed Object

	-- 播放速度，默认为 1，最小为 0。
	speed: number

	-- 补间是否仍在调度中，暂停时也为 true。
	const running: boolean

	-- 补间是否已暂停。
	const paused: boolean

	-- 等待指定秒数。
	delay: function(self: Tween3D, seconds: number): Tween3D

	-- 补间局部位置。
	toPosition: function(self: Tween3D, target: Node3D, endPos: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 对局部欧拉角（度）做补间，每个轴沿最短角度变化。
	toAngles: function(self: Tween3D, target: Node3D, endAngles: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 补间局部缩放。
	toScale: function(self: Tween3D, target: Node3D, endScale: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 补间相机位置和观察目标，并保留其向上方向。
	toCameraLookAt: function(self: Tween3D, camera: Camera3D, endPos: Vec3, endTarget: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 补间 RGBA 基础颜色。
	toBaseColor: function(self: Tween3D, material: Material3D, endColor: Color, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 补间自发光颜色和强度。
	toEmissive: function(self: Tween3D, material: Material3D, endColor: Color3, endIntensity: number, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 按名称补间形变目标的权重。
	toMorphWeight: function(self: Tween3D, model: Model3D, targetName: string, endWeight: number, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 将从起点到终点的缓动数值传给更新回调。
	toNumber: function(self: Tween3D, start: number, stop: number, duration: number, updater: function(value: number), easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- 在此步骤开始时执行一次回调。
	call: function(self: Tween3D, callback: function()): Tween3D

	-- 将后续步骤加入当前并行组，直到调用 `chain()`。
	parallel: function(self: Tween3D): Tween3D

	-- 添加下一步时开启新组，并恢复顺序添加。
	chain: function(self: Tween3D): Tween3D

	-- 设置额外重复次数。0 表示只播放一次，负数表示无限重复。
	setLoops: function(self: Tween3D, count: number): Tween3D

	-- 暂停播放。
	pause: function(self: Tween3D)

	-- 恢复播放。
	resume: function(self: Tween3D)

	-- 停止并释放此补间，不触发完成回调。
	kill: function(self: Tween3D)

	-- 添加自然播放结束时触发的回调。
	onFinished: function(self: Tween3D, handler: function())
end

-- 创建一个自动调度的 Tween3D。
local record Tween3DClass
	type Type = Tween3D

	-- 创建一个自动调度的 Tween3D。
	metamethod __call: function(self: Tween3DClass): Tween3D
end

local tween3DClass: Tween3DClass
return tween3DClass
