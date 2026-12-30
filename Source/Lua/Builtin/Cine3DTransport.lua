--[[ Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. ]]

-- A caller-driven performance clock shared by the native and web players.
-- Cine3D.timeline remains the stateless shot lookup used by the director.
local cine = require("Cine3D")
local min, max, floor, abs = math.min, math.max, math.floor, math.abs
local frameEpsilon = 1e-9

local function finite(n)
	return type(n) == "number" and n > -math.huge and n < math.huge
end

local function curve(keys, mode, gain)
	if keys == nil then return nil end
	local sample = cine.track(keys, mode or "linear")
	assert(#keys[1] == 2, "expected {time, value} pairs")
	if gain then
		for _, key in ipairs(keys) do
			assert(key[2] >= 0 and key[2] <= 1, "gain outside [0,1]")
		end
	end
	local out = {}
	return function(t) return sample(t, out)[1] end
end

local function audioClips(list, duration)
	local clips, seen = {}, {}
	for i, clip in ipairs(list) do
		local source = clip.source
		assert(source and not seen[source] and not source.playing, "expected a distinct, stopped AudioSource")
		seen[source] = true
		local start, finish, offset = clip.start or 0, clip.finish or duration, clip.offset or 0
		assert(finite(start) and finite(finish) and start >= 0 and start < finish and finish <= duration,
			"invalid audio interval")
		assert(finite(offset) and offset >= 0, "invalid audio offset")
		clips[i] = {
			source = source, start = start, finish = finish, offset = offset,
			volume = source.volume, looping = source.looping, gain = curve(clip.gain, "linear", true),
		}
	end
	return clips
end

local function release(clip)
	if not clip.active then return end
	local source = clip.source
	if source.playing then source:stop() end
	source.volume, source.looping = clip.volume, clip.looping
	clip.active = false
end

local function volume(clip, t, muted)
	clip.source.volume = muted and 0 or clip.volume * (clip.gain and clip.gain(t) or 1)
end

local function sync(clip, t, muted, locate)
	if t < clip.start or t >= clip.finish then
		release(clip)
		return
	end
	local source = clip.source
	-- A short sound can finish before its timeline interval. Don't restart
	-- it on every update when the voice disappears or playback fails.
	if locate or not clip.active then
		clip.active = true
		source.looping = false
		volume(clip, t, muted)
		local playing = source.playing
		if playing or source:playBackground() then
			local position = t - clip.start + clip.offset
			if playing or position > 0 then source:seek(position) end
			source.paused = false
		end
	elseif clip.gain and not muted then
		volume(clip, t, false)
	end
end

function cine.transport(options)
	local duration, fps = options.duration, options.fps or 60
	assert(finite(duration) and duration > 0, "invalid duration")
	assert(finite(fps) and fps > 0 and finite(duration * fps), "invalid frame rate")
	-- A partial frame adds one final stop. Ignore roundoff at exact boundaries.
	local endFrame = max(1, math.ceil(duration * fps - frameEpsilon))
	local tracks, events = {}, {}
	for i, track in ipairs(options.tracks or {}) do
		assert(type(track.sample) == "function", "missing track sampler")
		tracks[i] = {sample = track.sample, map = curve(track.map, track.mode)}
	end
	local onEvent = options.onEvent
	for i, event in ipairs(options.events or {}) do
		assert(type(onEvent) == "function" and type(event.name) == "string", "invalid event or handler")
		assert(finite(event.time) and event.time >= 0 and event.time <= duration
			and (i == 1 or events[i - 1].time <= event.time), "invalid or unordered event time")
		events[i] = {time = event.time, name = event.name}
	end
	local clips = audioClips(options.audio or {}, duration)
	local master = options.syncAudio ~= false and clips[1]
	local cursor, generation = 1, 0
	local player = {
		time = 0, frame = 0, duration = duration, fps = fps,
		paused = true, ended = false, muted = false,
	}

	local function clamp(t)
		assert(finite(t), "invalid sample time")
		return min(duration, max(0, t))
	end

	-- Sampling for a renderer or an editor has no transport side effects.
	function player.sample(seconds)
		local t = clamp(seconds)
		for _, track in ipairs(tracks) do
			track.sample(track.map and track.map(t) or t, t)
		end
	end

	local function move(t, locate)
		player.time = t
		player.frame = floor(t * fps + .5)
		player.ended = t == duration
		if player.ended then player.paused = true end
		for _, clip in ipairs(clips) do
			if player.ended then
				release(clip)
			elseif not player.paused then
				sync(clip, t, player.muted, locate)
			end
		end
		player.sample(t)
	end

	local function fire()
		local pass = generation
		while events[cursor] and events[cursor].time <= player.time do
			local event = events[cursor]
			cursor = cursor + 1
			onEvent(event.name, event.time)
			-- A callback may stop, replay or seek. Drop the old interval.
			if generation ~= pass then return end
		end
	end

	function player.seek(seconds)
		local t = clamp(seconds)
		generation = generation + 1
		-- First marker strictly after the seek target.
		local lo, hi = 1, #events + 1
		while lo < hi do
			local mid = (lo + hi) // 2
			if events[mid].time <= t then lo = mid + 1 else hi = mid end
		end
		cursor = lo
		move(t, true)
	end

	function player.pause()
		if player.paused then return end
		player.paused = true
		for _, clip in ipairs(clips) do
			if clip.active then clip.source.paused = true end
		end
	end

	function player.step(frames)
		if frames == nil then frames = 1 end
		assert(finite(frames) and math.tointeger(frames), "expected an integer frame step")
		player.pause()
		local index = (player.ended and endFrame or player.frame) + frames
		player.seek(index >= endFrame and duration or index / fps)
	end

	function player.stop()
		for _, clip in ipairs(clips) do release(clip) end
		cursor, generation = 1, generation + 1
		player.paused = true
		move(0, true)
	end

	function player.replay()
		cursor, generation = 1, generation + 1
		player.paused = false
		move(0, true)
		fire()
	end

	function player.play()
		if player.ended then return player.replay() end
		if not player.paused then return end
		player.paused = false
		move(player.time, true)
		fire()
	end

	function player.setMuted(muted)
		assert(type(muted) == "boolean", "expected a boolean")
		player.muted = muted
		for _, clip in ipairs(clips) do
			if clip.active then volume(clip, player.time, muted) end
		end
	end

	function player.update(dt)
		assert(finite(dt) and dt >= 0, "invalid delta time")
		if player.paused or dt == 0 then return end
		local t = player.time + dt
		if master and master.active and t < master.finish and master.source.playing then
			-- The device clock advances in blocks. Bound drift corrections
			-- so a repeated or stale cursor can never reverse the playhead.
			local position = master.source.currentTime
			if finite(position) and position > 0 then
				local drift = position - master.offset + master.start - t
				t = t + max(-.2 * dt, min(.2 * dt, .068 * drift))
			end
		end
		-- Avoid a strike arriving one tick late after repeated 1/fps additions.
		local frame = t * fps
		local nearest = floor(frame + .5)
		if abs(frame - nearest) < frameEpsilon then t = nearest / fps end
		move(t >= duration - 1e-10 and duration or t, false)
		fire()
	end
	return player
end
