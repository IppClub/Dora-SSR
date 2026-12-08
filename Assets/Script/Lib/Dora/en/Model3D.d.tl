local Node3D = require("Node3D").Type
local Vec3 = require("Vec3").Type
local type Material3D = require("Material3DType")

-- A glTF/GLB model node with per-instance animation and materials.
local record Model3D

	-- Inherits from `Node3D`.
	embed Node3D

	-- Defaults to false. When true, automatic pose, modifier and mesh updates are skipped while invisible or outside the view frustum. Timelines, events and root motion keep advancing.
	updateWhenVisible: boolean

	-- Playback speed multiplier.
	speed: number

	-- Duration of the current clip in seconds.
	const duration: number

	-- Playback time in seconds. Assigning a value seeks to that time.
	elapsed: number

	-- Default transition duration in seconds.
	recovery: number

	-- Name of the current animation, or an empty string.
	const current: string

	-- Name of the last animation to finish, or an empty string.
	const lastCompleted: string

	-- Whether an animation is playing.
	const playing: boolean

	-- Whether animation playback is paused.
	const paused: boolean

	-- Number of animation clips.
	const animationCount: integer

	-- Number of per-instance material slots.
	const materialCount: integer

	-- Gets a clip name by zero-based index, or an empty string.
	getAnimationName: function(self: Model3D, index: integer): string

	-- Gets the named clip duration in seconds, or zero if missing.
	getAnimationDuration: function(self: Model3D, name: string): number

	-- Checks whether an imported glTF node exists.
	hasNode: function(self: Model3D, name: string): boolean

	-- Attaches a user-owned Node3D below an imported node.
	attachToNode: function(self: Model3D, name: string, child: Node3D): boolean

	-- Gets the minimum corner of the model-space bounds.
	getLocalBoundsMin: function(self: Model3D): Vec3

	-- Gets the maximum corner of the model-space bounds.
	getLocalBoundsMax: function(self: Model3D): Vec3

	-- Gets the minimum corner of the world-space bounds.
	getWorldBoundsMin: function(self: Model3D): Vec3

	-- Gets the maximum corner of the world-space bounds.
	getWorldBoundsMax: function(self: Model3D): Vec3

	-- Gets a per-instance material by zero-based index.
	getMaterial: function(self: Model3D, index: integer): Material3D | nil

	-- Plays a named clip, or the default clip when the name is empty. A negative blend time uses recovery. Set speed to a negative value for reverse playback. Returns the duration in seconds, or zero on failure.
	play: function(self: Model3D, name?: string --[[""]], loop?: boolean --[[false]], blendTime?: number --[[-1.0]]): number

	-- Stops playback. Pass true to restore the rest pose.
	stop: function(self: Model3D, resetPose?: boolean --[[false]])

	-- Pauses animation playback.
	pause: function(self: Model3D)

	-- Resumes animation playback.
	resume: function(self: Model3D)

	-- Adds a named marker at a time in seconds within a clip.
	addAnimationEvent: function(self: Model3D, clipName: string, time: number, eventName: string): boolean

	-- Clears all markers on the given clip.
	clearAnimationEvents: function(self: Model3D, clipName: string)

	-- Sets the completion callback, which receives the clip name. This includes naturally completed one-shots.
	onAnimationEnd: function(self: Model3D, handler: function(clipName: string))

	-- Sets the loop callback, which receives the clip name. It fires on each wrap, including in reverse playback.
	onAnimationLoop: function(self: Model3D, handler: function(clipName: string))

	-- Sets the marker callback, which receives the clip name followed by the event name.
	onAnimationEvent: function(self: Model3D, handler: function(clipName: string, eventName: string))

	-- Imports compatible clips and returns the number loaded. Named joints are automatically retargeted to the target rest pose, facing and scale. Matching rest poses preserve the original animation exactly.
	loadAnimations: function(self: Model3D, path: string): integer

	-- Plays a clip on overlay layer 1–8 and returns its duration in seconds, or zero on failure.
	playLayer: function(self: Model3D, layer: integer, name: string, loop?: boolean --[[false]], blendTime?: number --[[-1.0]]): number

	-- Stops an overlay layer, optionally fading out over the given time in seconds.
	stopLayer: function(self: Model3D, layer: integer, blendTime?: number --[[0.0]])

	-- Sets the blend weight of an overlay layer.
	setLayerWeight: function(self: Model3D, layer: integer, weight: number)

	-- Sets whether an overlay layer blends additively.
	setLayerAdditive: function(self: Model3D, layer: integer, additive: boolean)

	-- Restricts an overlay layer to a named bone and optionally its descendants. Pass an empty bone name to clear the mask.
	setLayerMask: function(self: Model3D, layer: integer, boneName: string, includeChildren?: boolean --[[true]]): boolean

	-- Plays a one-shot overlay, optionally limited to a bone and its descendants. Fade times are in seconds. Returns the duration, or zero on failure.
	playOneShot: function(self: Model3D, name: string, weight?: number --[[1.0]], fadeIn?: number --[[0.1]], fadeOut?: number --[[0.15]], maskBone?: string --[[""]]): number

	-- Stops the one-shot overlay with a fade time in seconds.
	stopOneShot: function(self: Model3D, fadeOut?: number --[[0.1]])

	-- Clears the base locomotion blend space.
	clearBlendSpace1D: function(self: Model3D)

	-- Adds a clip at a point in the base locomotion blend space. Clips share a normalized phase.
	addBlendSpace1DPoint: function(self: Model3D, clipName: string, position: number): boolean

	-- Sets the sample position in the base 1D locomotion blend space.
	setBlendSpace1DPosition: function(self: Model3D, position: number)

	-- Gets the bone position in world space, or zero if missing.
	getBoneWorldPosition: function(self: Model3D, name: string): Vec3

	-- Gets the bone’s world XYZ Euler angles in degrees, or zero if missing.
	getBoneWorldAngles: function(self: Model3D, name: string): Vec3

	-- Gets the weight of a named morph target, or zero if it is missing.
	getMorphWeight: function(self: Model3D, name: string): number

	-- Overrides the weight of a named morph target. Returns false if the name is unknown or the weight is not finite.
	setMorphWeight: function(self: Model3D, name: string, weight: number): boolean

	-- Clears all morph weight overrides.
	clearMorphWeights: function(self: Model3D)

	-- Extracts motion from the named bone. Locks remove the corresponding channels from its visual pose. Pass an empty bone name to disable extraction.
	setRootMotionBone: function(self: Model3D, boneName: string, lockXZ?: boolean --[[true]], lockY?: boolean --[[false]], lockRotation?: boolean --[[true]]): boolean

	-- Gets the last root motion translation delta in the configured bone’s parent space.
	getRootMotionDeltaPosition: function(self: Model3D): Vec3

	-- Gets the last root motion rotation delta as XYZ Euler angles in degrees in the configured bone’s parent space.
	getRootMotionDeltaAngles: function(self: Model3D): Vec3

	-- Aims a bone’s local forward axis at a world-space target, with a maximum turn in degrees.
	setLookAt: function(self: Model3D, boneName: string, targetWorldPos: Vec3, weight?: number --[[1.0]], maxAngleDeg?: number --[[80.0]], forwardAxis?: Vec3 --[[Vec3(0.0, 0.0, 1.0)]]): boolean

	-- Clears the modifier for the named bone. Omit the name or pass an empty string to clear all look-at modifiers.
	clearLookAt: function(self: Model3D, boneName?: string --[[""]])

	-- Solves a two-bone chain toward a target with a pole position, both in world space.
	setTwoBoneIK: function(self: Model3D, endBoneName: string, targetWorldPos: Vec3, poleWorldPos: Vec3, weight?: number --[[1.0]]): boolean

	-- Clears the modifier for the named end bone. Omit the name or pass an empty string to clear all two-bone IK modifiers.
	clearTwoBoneIK: function(self: Model3D, endBoneName?: string --[[""]])

	-- Adds spring simulation to a bone. Gravity is in world space.
	addSpringBone: function(self: Model3D, boneName: string, stiffness?: number --[[12.0]], damping?: number --[[0.85]], gravity?: Vec3 --[[Vec3(0.0, -9.8, 0.0)]], radius?: number --[[0.05]]): boolean

	-- Adds a spherical spring collider attached to a bone with a local offset.
	addSpringCollider: function(self: Model3D, boneName: string, offset: Vec3, radius: number): boolean

	-- Clears all spring bones and spring colliders.
	clearSpringBones: function(self: Model3D)
end

-- Creates Model3D instances.
local record Model3DClass
	type Type = Model3D

	-- Loads a glTF/GLB model. Returns nil when loading fails.
	metamethod __call: function(self: Model3DClass, path: string): Model3D | nil
end

local model3DClass: Model3DClass
return model3DClass
