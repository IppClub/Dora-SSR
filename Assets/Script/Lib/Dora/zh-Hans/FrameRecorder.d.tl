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
		-- 按帧号接收二进制像素数据。返回 false 可在当前帧后停止。
		onFrame: function(integer, number, string): boolean | nil
	end
	-- 在 Dora 协程中按固定时间采样，返回已交付的帧数。
	capture: function(options: Options): integer
end

return FrameRecorder
