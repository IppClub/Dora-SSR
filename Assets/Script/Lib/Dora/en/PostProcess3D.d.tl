local View3D = require("View3D").Type
local Camera = require("Camera").Type
local RenderTarget = require("RenderTarget").Type
local Color = require("Color").Type
local SpriteEffect = require("SpriteEffect").Type

-- Scene post-processing and dynamic resolution for a View3D.
local record PostProcess3D
	record Options
		-- Adapt to frame time. Defaults to false.
		dynamic: boolean
		-- Frame budget in FPS, 10–240. Defaults to 60.
		targetFPS: number
		-- Initial linear scale. Defaults to 1.
		scale: number
		-- Lower scale bound. Defaults to 0.5.
		minScale: number
		-- Upper scale bound. Defaults to 1.
		maxScale: number
		-- Scene pixel width cap. Defaults to 3840.
		maxWidth: number
		-- Scene pixel height cap. Defaults to 2160.
		maxHeight: number
		-- Request linear HDR. Defaults to true.
		hdr: boolean
		-- Defaults to Director.clearColor.
		clearColor: Color
		-- Ordered full-resolution scene effects before bloom.
		passes: {SpriteEffect}
		-- Exposure multiplier. Defaults to 1.
		exposure: number
		-- Bloom strength. Zero disables the two bloom targets.
		bloom: number
		-- Bloom threshold. Defaults to 0.8.
		threshold: number
		-- Perspective focus distance in scene units. Defaults to 1.
		focus: number
		-- Maximum blur radius in output pixels, 0–32. Defaults to 0.
		aperture: number
	end

	record Resolution
		const scale: number
		const dynamic: boolean
		setDynamic: function(self: Resolution, enabled: boolean)
		-- Set the clamped scale and suspend automatic adjustments.
		setScale: function(self: Resolution, value: number)
		-- Supply real frame time in seconds. Attached pipelines sample automatically.
		sample: function(self: Resolution, seconds: number): number
		-- Fit the scaled buffer to its pixel caps while preserving the aspect ratio.
		size: function(self: Resolution, width: number, height: number): integer, integer
	end

	record Pipeline
		const resolution: Resolution
		const width: integer
		const height: integer
		const hdr: boolean
		const readableDepth: boolean
		const disposed: boolean
		const error: string | nil
		exposure: number
		bloom: number
		threshold: number
		focus: number
		aperture: number
		dispose: function(self: Pipeline)
	end

	record Offscreen
		embed Pipeline
		render: function(self: Offscreen, output: RenderTarget)
	end

	resolution: function(options?: Options): Resolution
	-- Attach one pipeline per view. Dispose it to restore view visibility and HDR mode.
	attach: function(view: View3D, camera: Camera, options?: Options): Pipeline
	-- Render to a separate target while preserving the displayed camera and view state.
	offscreen: function(view: View3D, camera: Camera, options?: Options): Offscreen
end

return PostProcess3D
