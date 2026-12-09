local Node3D = require("Node3D").Type
local Color = require("Color").Type
local Vec3 = require("Vec3").Type

-- A camera-facing ribbon that records world positions.
local record Trail3D

	-- Inherits from Node3D.
	embed Node3D

	-- Ribbon width at birth.
	width: number

	-- Ribbon width at expiry.
	endWidth: number

	-- Point lifetime in seconds.
	lifetime: number

	-- Distance between committed samples. The live head still follows the emitter.
	minDistance: number

	-- Initial sRGB tint and opacity.
	color: Color

	-- Final sRGB tint and opacity.
	endColor: Color

	-- Linear radiance multiplier.
	emissiveIntensity: number

	-- Whether to sample the node automatically.
	emitting: boolean

	-- Use additive instead of alpha blending.
	additive: boolean

	-- Adds a point at a world-space position, even when automatic emission is off.
	addPoint: function(self: Trail3D, worldPos: Vec3)

	-- Removes all recorded points.
	clear: function(self: Trail3D)
end

-- Creates Trail3D objects.
local record Trail3DClass
	type Type = Trail3D

	-- Creates a trail. Capacity defaults to 64 points.
	metamethod __call: function(self: Trail3DClass, maxPoints?: integer): Trail3D
end

local classObject: Trail3DClass
return classObject
