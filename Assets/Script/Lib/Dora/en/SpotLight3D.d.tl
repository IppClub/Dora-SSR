local Node3D = require("Node3D").Type
local Color3 = require("Color3").Type

-- A spotlight that points along its local -Z axis.
local record SpotLight3D

	-- Inherits from Node3D.
	embed Node3D

	-- Light color in sRGB space.
	color: Color3

	-- Light intensity.
	intensity: number

	-- Maximum range in world units.
	range: number

	-- Inner cone half-angle in degrees.
	innerAngle: number

	-- Outer cone half-angle in degrees.
	outerAngle: number
end

-- Creates SpotLight3D objects.
local record SpotLight3DClass
	type Type = SpotLight3D

	-- Creates a spotlight.
	metamethod __call: function(self: SpotLight3DClass): SpotLight3D
end

local classObject: SpotLight3DClass
return classObject
