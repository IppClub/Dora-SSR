local AudioSource = require("AudioSource").Type

-- Animation, camera and material helpers shared with Dora.Cine3D.
local record Cine3D

	-- Constant or time-dependent scalar.
	type Scalar = number | function(number): number

	-- Constant or time-dependent vector.
	type Vector = {number} | function(number): {number}

	-- Samples a packed pose at the requested time.
	type Rig = function(number): string | nil

	-- A local pose layer. Fade uses the same units as first and last.
	record Layer

		-- Start of the active interval.
		first: number

		-- End of the active interval.
		last: number

		-- Duration of the fade at the layer boundaries.
		fade: number

		-- Contribution to the result.
		weight: Scalar

		-- Per-joint weights indexed from one. Missing entries have zero weight.
		mask: {Scalar}

		-- Sample local joint transforms using layer age and timeline time.
		sample: function(number, number): {{number}}
	end

	-- Two-bone IK target and pole in model space.
	record Goal

		-- Zero-based end joint index.
		joint: integer

		-- Desired end position in model space.
		target: Vector

		-- Model-space pole controlling the bend plane.
		pole: Vector

		-- Contribution to the result.
		weight: Scalar
	end

	-- Uniform track starting at a one-based float component slot.
	record Binding

		-- First float component, numbered from one.
		slot: integer

		-- Keyframes in time order.
		keys: {{number}}

		-- Uniform operation: set, add or multiply.
		op: string

		-- Interpolation mode: smooth, linear or step.
		mode: string
	end

	-- Each key contains time, eye XYZ, target XYZ, roll in radians, vertical FOV in degrees and focus distance.
	record Cut

		-- Shot identifier.
		id: number

		-- Shot start in seconds.
		start: number

		-- Shot length in seconds.
		duration: number

		-- Keyframes in time order.
		keys: {{number}}

		-- Interpolation mode: smooth, linear or step.
		mode: string

		-- Transition duration in seconds.
		blend: number
	end

	-- Camera state sampled by the director.
	record Camera

		-- Shot identifier.
		id: number

		-- Column-major view matrix.
		view: {number}

		-- Elapsed time within the shot.
		seconds: number

		-- Shot length in seconds.
		duration: number

		-- Vertical field of view in degrees.
		fov: number

		-- Focus distance.
		focus: number
	end

	-- Mix local poses at the given time. Returns nil when no layer contributes.
	mixer: function(integer, {Layer}): Rig

	-- Pack a mixed pose and up to eight IK goals for one skeleton.
	rig: function(count: integer, layers?: {Layer}, goals?: {Goal}): Rig

	-- Combine skeleton packets and append optional trailing data.
	rigs: function({Rig}): function(t: number, tail?: string): string

	-- Apply set, add or multiply tracks to a base uniform block.
	material: function({Binding}): function(t: number, base: {number}, out?: {number}): {number}

	-- Sample a camera by frame number, blending across cuts.
	director: function(cuts: {Cut}, fps: number, offset?: number): function(integer): Camera | nil

	-- First frame of a shot.
	record Mark

		-- Shot identifier.
		id: number

		-- Zero-based first frame.
		first: integer
	end

	-- Frame-based lookup of the shot schedule.
	record Timeline

		-- Ordered shot boundaries.
		marks: {Mark}

		-- Return the shot ID, one-based cut index, elapsed seconds and duration. Returns nil before the first cut.
		shot: function(integer): number, integer, number, number
	end

	-- Each row starts with time. Interpolation is smooth (default), linear or step.
	track: function(keys: {{number}}, mode?: string): function(t: number, out?: {number}): {number}

	-- Column-major right-handed view matrix. Roll is in radians.
	lookAt: function(x: number, y: number, z: number, a: number, b: number, c: number, roll?: number, out?: {number}): {number}

	-- Signed distance along the camera axis.
	depth: function({number}, number, number, number): number

	-- Each row contains the shot ID, start time and duration in seconds.
	timeline: function(cuts: {{number}}, fps: number, offset?: number): Timeline

	record PerformanceTrack
		-- Each pair maps show seconds to local seconds. Defaults to the show clock.
		map: {{number}}
		mode: string
		sample: function(localTime: number, time: number)
	end

	record AudioClip
		-- A dedicated, stopped source created with autoRemove=false.
		source: AudioSource
		start: number
		-- Exclusive end in show seconds. Defaults to the show duration.
		finish: number
		offset: number
		-- Pairs of show seconds and linear gain, from 0 to 1.
		gain: {{number}}
	end

	record Event
		time: number
		name: string
	end

	record TransportOptions
		duration: number
		-- Frames per second for stepping and the frame index. Defaults to 60.
		fps: number
		tracks: {PerformanceTrack}
		audio: {AudioClip}
		-- Follow the first audio clip with bounded drift correction. Defaults to true.
		syncAudio: boolean
		-- Ordered by show time. Equal times preserve array order.
		events: {Event}
		onEvent: function(name: string, time: number)
	end

	record Transport
		const duration: number
		const fps: number
		const time: number
		const frame: integer
		const paused: boolean
		const ended: boolean
		const muted: boolean
		play: function()
		pause: function()
		stop: function()
		replay: function()
		setMuted: function(muted: boolean)
		update: function(dt: number)
		-- Evaluate only the visual tracks without moving the playhead or firing events.
		sample: function(seconds: number)
		-- Locate without events. Paused audio seeks once on resume.
		seek: function(seconds: number)
		-- Pause and move by a signed number of frames. Defaults to one.
		step: function(frames?: integer)
	end

	-- Create a paused multi-track clock. Drive it with update(dt) in seconds.
	transport: function(options: TransportOptions): Transport
end
return Cine3D
