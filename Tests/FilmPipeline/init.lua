-- Run with Dora --asset "$PWD/Tests/FilmPipeline" on a GPU with readback.
local D = require("Dora")
local w, h = 32, 18
D.App.winSize = D.Size(480, 270)
local function read(target)
	local pixels
	assert(target:readRawAsync(function(data) pixels = data end))
	repeat D.sleep() until pixels
	return pixels
end

local function png(format)
	local target = assert(D.RenderTarget(w, h, format))
	if target.format ~= format then
		print("FilmPipeline unsupported", format, target.format)
		return
	end
	local filename = D.Path(D.Content.writablePath, "Dora-film-" .. tostring(D.App.rand) .. ".png")
	assert(not D.Content:exist(filename))
	local ok, err = pcall(function()
		for _, rgb in ipairs({0xff0000, 0x00ff00, 0x0000ff, 0x4080c0}) do
			target:renderWithClear(D.Color(0xff000000 | rgb))
			local pixels = read(target)
			assert(#pixels == w * h * (format == "RGBA16F" and 8 or 4))
			assert(target:saveAsync(filename))
			local image = assert(D.Sprite(filename))
			assert(image.width == w and image.height == h)
			local copy = assert(D.RenderTarget(w, h))
			image.position = D.Vec2(w / 2, h / 2)
			copy:renderWithClear(image, D.Color(0xff000000))
			local converted = read(copy)
			local tolerance = format == "RG11B10F" and 5 or 1
			for i = 1, #converted, 4 do
				local r, g, b, a = converted:byte(i, i + 3)
				assert(math.abs(r - (rgb >> 16)) <= tolerance and math.abs(g - (rgb >> 8 & 255)) <= tolerance
					and math.abs(b - (rgb & 255)) <= tolerance and a == 255,
					("%s pixel %d expected %06x got %d,%d,%d,%d"):format(format, i, rgb, r, g, b, a))
			end
			D.Cache:unload(filename)
		end
	end)
	D.Cache:unload(filename)
	if D.Content:exist(filename) then assert(D.Content:remove(filename)) end
	assert(ok, err)
	print("FilmPipeline PNG PASS", format)
end

local function sequence(queue, cancel)
	local sent, received, peak = 0, 0, 0
	local function time(i) return 0.125 + i / 23.976 end
	local count = D.FrameRecorder.capture {
		width = w, height = h, frames = 17, fps = 23.976, start = 0.125, queue = queue,
		sample = function(i, t, target)
			assert(sent == i and time(i) == t)
			sent = sent + 1
			peak = math.max(peak, sent - received)
			assert(peak <= queue)
			target:renderWithClear(D.Color(0xff000000 | ((i * 13) << 16)))
		end,
		onFrame = function(i, t, bytes)
			assert(received == i and time(i) == t)
			assert(bytes == string.char(i * 13, 0, 0, 255):rep(w * h), "wrong pixels at frame " .. i)
			if i == 1 and queue == 1 then
				local path = D.Path(D.Content.writablePath, "Dora-film-" .. tostring(D.App.rand) .. ".rgba")
				assert(not D.Content:exist(path) and D.Content:saveAsync(path, bytes))
				local saved = D.Content:load(path)
				assert(D.Content:remove(path))
				assert(saved == bytes, "binary output was truncated")
			end
			if i % 3 == 0 then D.sleep() D.sleep() end
			received = received + 1
			if received == cancel then return false end
		end,
	}
	assert(count == (cancel or 17) and count == received)
	print("FilmPipeline sequence PASS", count, peak)
end

local function verify()
	for _, fmt in ipairs({"RGBA8", "RGBA16F", "RG11B10F"}) do png(fmt) end
	assert(not pcall(D.FrameRecorder.capture, {
		width = 65535, height = 65535, frames = 1, sample = function() end, onFrame = function() end,
	}))
	for _, q in ipairs({0, 9, 1.5}) do
		assert(not pcall(D.FrameRecorder.capture, {
			width = w, height = h, frames = 1, queue = q, sample = function() end, onFrame = function() end,
		}))
	end
	sequence(3, 4)
	sequence(1)
	sequence(3)
	print("FilmPipeline PASS")
end
D.thread(function()
	local ok, err = pcall(verify)
	if not ok then print("FilmPipeline FAIL", err) end
	D.App.devMode = false
	D.App:shutdown()
end)
