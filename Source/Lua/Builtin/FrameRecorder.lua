--[[ Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. ]]

local D, Recorder = Dora, {}
local function finite(x)
	return type(x) == "number" and x > -math.huge and x < math.huge
end

local function integer(x, limit)
	return finite(x) and x >= 1 and x <= limit and x == math.floor(x)
end

-- The sampler owns all scene clocks. Tick rate and the duration of a yielding
-- consumer must have no influence on which sample is rendered next.
function Recorder.capture(options)
	assert(type(options) == "table", "expected frame recorder options")
	local width, height, frames = options.width, options.height, options.frames
	local fps, start, queue = options.fps or 60, options.start or 0, options.queue or 3
	local sample, consume = options.sample, options.onFrame
	local format = options.format or "RGBA8"
	assert(integer(width, 65535) and integer(height, 65535), "invalid frame size")
	assert(integer(frames, 0x7fffffff) and integer(queue, 8), "invalid frame count or queue capacity")
	assert(finite(fps) and fps > 0 and finite(start) and start >= 0
		and finite(start + (frames - 1) / fps), "invalid capture time")
	assert(type(sample) == "function" and type(consume) == "function", "expected sample and onFrame")
	assert(format == "RGBA8" or format == "RGBA16F" or format == "RG11B10F", "invalid frame format")
	assert(coroutine.isyieldable(), "FrameRecorder.capture must run in a thread")
	local size = width * height * (format == "RGBA16F" and 8 or 4)
	assert(size <= 0xffffffff, "frame exceeds the readback buffer limit")
	local target = D.RenderTarget(width, height, format, options.readableDepth == true)
	assert(target and target.format == format, "requested frame format unavailable")
	assert(not options.readableDepth or target.readableDepth, "readable depth unavailable")
	local pending, sent, delivered = {}, 0, 0
	while delivered < frames do
		local head = pending[delivered]
		if head and head.bytes then
			assert(#head.bytes == size, "unexpected frame byte count")
			pending[delivered] = nil
			local keep = consume(delivered, head.time, head.bytes)
			head = nil
			delivered = delivered + 1
			-- Outstanding readbacks only refer to their own slots. They are
			-- safely retired by the system scheduler even after cancellation.
			if keep == false or delivered == frames then return delivered end
		end
		if sent < frames and sent - delivered < queue then
			local slot = {time = start + sent / fps}
			pending[sent] = slot
			sample(sent, slot.time, target)
			assert(target:readRawAsync(function(bytes) slot.bytes = bytes end), "frame readback unavailable")
			sent = sent + 1
		end
		D.sleep()
	end
	return delivered
end

rawset(D, "FrameRecorder", Recorder)
