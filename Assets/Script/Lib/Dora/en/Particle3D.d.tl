local Node3D = require("Node3D").Type
local Color = require("Color").Type
local Vec3 = require("Vec3").Type

-- A 3D particle emitter.
local record Particle3D

	-- Inherits from Node3D.
	embed Node3D

	-- Enable continuous emission. Manual bursts work regardless.
	emitting: boolean

	-- Particles emitted per second.
	rate: number

	-- Base lifetime in seconds for new particles.
	lifetime: number

	-- Maximum random lifetime offset in either direction.
	lifetimeVariance: number

	-- Particle width or diameter at birth.
	startSize: number

	-- Particle width or diameter at expiry.
	endSize: number

	-- Base length multiplier for velocity-aligned streaks.
	streakLength: number

	-- One of Orb, Streak, or Ring.
	shape: integer

	-- Initial sRGB tint and opacity.
	startColor: Color

	-- Final sRGB tint and opacity.
	endColor: Color

	-- Linear radiance multiplier.
	emissiveIntensity: number

	-- Use additive instead of alpha blending.
	additive: boolean

	-- Keep particles in world space rather than carrying them with the emitter. Changing this clears the pool.
	worldSpace: boolean

	-- Acceleration in simulation space.
	gravity: Vec3

	-- Initial velocity in emitter-local coordinates.
	velocity: Vec3

	-- Maximum random velocity offset per emitter-local axis.
	velocityVariance: Vec3

	-- Full dimensions of the emitter-local spawn box.
	spawnBox: Vec3

	-- Spawns a burst at the emitter. Requests beyond remaining pool capacity are dropped.
	emit: function(self: Particle3D, count: integer)

	-- Spawns a burst at the given world position, regardless of simulation space.
	emitAt: function(self: Particle3D, worldPos: Vec3, count: integer)

	-- Removes all active particles and resets the fractional emission budget.
	clear: function(self: Particle3D)
end

-- Creates Particle3D objects.
local record Particle3DClass
	type Type = Particle3D

	-- Camera-facing particle.
	const Orb: integer

	-- Particle stretched along its velocity.
	const Streak: integer

	-- Ring perpendicular to the particle velocity.
	const Ring: integer

	-- Creates an emitter. Capacity defaults to 256 particles.
	metamethod __call: function(self: Particle3DClass, maxParticles?: integer): Particle3D
end

local classObject: Particle3DClass
return classObject
