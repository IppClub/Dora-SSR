local Object = require("Object").Type
local Node3D = require("Node3D").Type
local Model3D = require("Model3D").Type
local Camera3D = require("Camera3D").Type
local type Material3D = require("Material3DType")
local Vec3 = require("Vec3").Type
local Color = require("Color").Type
local Color3 = require("Color3").Type
local Ease = require("Ease")

-- A composable 3D tween scheduled automatically on the Director scheduler. Build the sequence before its first tick. Each group captures property start values when it begins. Targets are weakly held.
local record Tween3D
	embed Object

	-- Playback speed. Defaults to 1 and clamps to a nonnegative value.
	speed: number

	-- Whether the tween is still scheduled, including when paused.
	const running: boolean

	-- Whether this tween is paused.
	const paused: boolean

	-- Waits for the given number of seconds.
	delay: function(self: Tween3D, seconds: number): Tween3D

	-- Tweens the local position.
	toPosition: function(self: Tween3D, target: Node3D, endPos: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens local Euler angles in degrees along the shortest arc per axis.
	toAngles: function(self: Tween3D, target: Node3D, endAngles: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens local scale.
	toScale: function(self: Tween3D, target: Node3D, endScale: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens the camera eye and target while preserving its up direction.
	toCameraLookAt: function(self: Tween3D, camera: Camera3D, endPos: Vec3, endTarget: Vec3, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens the RGBA base color.
	toBaseColor: function(self: Tween3D, material: Material3D, endColor: Color, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens emissive color and intensity.
	toEmissive: function(self: Tween3D, material: Material3D, endColor: Color3, endIntensity: number, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Tweens the weight of a named morph target.
	toMorphWeight: function(self: Tween3D, model: Model3D, targetName: string, endWeight: number, duration: number, easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Calls an updater with eased values from start to stop.
	toNumber: function(self: Tween3D, start: number, stop: number, duration: number, updater: function(value: number), easing?: Ease.EaseFunc --[[Ease.Linear]]): Tween3D

	-- Runs the callback once when the step begins.
	call: function(self: Tween3D, callback: function()): Tween3D

	-- Appends subsequent steps to the current group until `chain()` is called.
	parallel: function(self: Tween3D): Tween3D

	-- Starts a new group on the next append and restores sequential appending.
	chain: function(self: Tween3D): Tween3D

	-- Sets the number of extra repeats. Zero plays once. Negative values repeat indefinitely.
	setLoops: function(self: Tween3D, count: number): Tween3D

	-- Pauses playback.
	pause: function(self: Tween3D)

	-- Resumes playback.
	resume: function(self: Tween3D)

	-- Stops and releases this tween without firing finish handlers.
	kill: function(self: Tween3D)

	-- Adds a handler for natural completion.
	onFinished: function(self: Tween3D, handler: function())
end

-- Creates a scheduled Tween3D.
local record Tween3DClass
	type Type = Tween3D

	-- Creates a scheduled Tween3D.
	metamethod __call: function(self: Tween3DClass): Tween3D
end

local tween3DClass: Tween3DClass
return tween3DClass
