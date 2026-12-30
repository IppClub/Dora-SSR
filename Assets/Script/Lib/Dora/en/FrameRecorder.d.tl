local RenderTarget = require("RenderTarget").Type

local record FrameRecorder
	record Options
		width: integer
		height: integer
		frames: integer
		fps: number
		start: number
		queue: integer
		format: string
		readableDepth: boolean
		sample: function(integer, number, RenderTarget)
		-- Receives binary pixel data in index order. Return false to stop after the current frame.
		onFrame: function(integer, number, string): boolean | nil
	end
	-- Capture fixed-time samples in a Dora thread. Returns the number of frames delivered.
	capture: function(options: Options): integer
end

return FrameRecorder
