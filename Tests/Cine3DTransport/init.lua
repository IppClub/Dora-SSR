-- Run with Dora --asset "$PWD/Tests/Cine3DTransport".
local cine = require("Cine3D")
local function near(a, b)
	assert(math.abs(a - b) < 1e-8, ("%f ~= %f"):format(a, b))
end

-- The shot timeline still takes zero-based frame numbers.
local cuts = cine.timeline({{3, 0, 2}, {8, 2, 1}}, 60)
assert(cuts.shot(119) == 3 and cuts.shot(120) == 8)

local body, sparks, evaluated, order = 0, 0, 0, {}
local show = cine.transport {
	duration = 3,
	tracks = {
		{
			-- Freeze from 1 to 1.2. Run at half speed until 2.2.
			map = {{0, 0}, {1, 1}, {1.2, 1}, {2.2, 1.5}, {3, 3}},
			sample = function(localTime, t) body, evaluated = localTime, t end,
		},
		{sample = function(t) sparks = t end},
	},
	events = {
		{time = 0, name = "start"},
		{time = .1, name = "draw"},
		{time = 1, name = "strike"},
		{time = 1, name = "flash"},
		{time = 3, name = "end"},
	},
	onEvent = function(name, time)
		assert(time <= evaluated)
		order[#order + 1] = name
	end,
}
assert(show.paused and not show.ended and show.frame == 0)
show.sample(1.6)
near(body, 1.2)
near(sparks, 1.6)
show.sample(1.1)
near(body, 1)
near(sparks, 1.1)
assert(show.time == 0 and #order == 0)
show.play()
show.play()
for i = 1, 6 do show.update(1 / 60) end
assert(order[2] == "draw")
show.update(1.05)
near(body, 1)
near(sparks, 1.15)
assert(table.concat(order, ",") == "start,draw,strike,flash")
show.pause()
show.update(1)
near(show.time, 1.15)
show.step(-9)
assert(show.frame == 60)
show.step()
assert(show.paused and show.frame == 61)
show.seek(1)
show.play()
show.update(5)
assert(show.ended and show.paused and show.time == 3 and show.frame == 180)
show.update(100)
assert(#order == 5 and order[5] == "end")
show.step()
assert(show.ended)
show.play()
assert(not show.paused and show.time == 0 and order[6] == "start")
show.seek(.6)
show.update(.4)
assert(order[7] == "strike" and order[8] == "flash")
show.seek(8)
assert(show.ended and #order == 8)
show.replay()
assert(order[9] == "start")
show.stop()
assert(show.paused and not show.ended and show.time == 0)
show.seek(-1)
assert(show.time == 0)
local partial = cine.transport {duration = 1.01, fps = 25}
partial.seek(2)
partial.step(-1)
near(partial.time, 1)
partial.step()
near(partial.time, 1.01)
local exact = cine.transport {duration = .07, fps = 100}
exact.step(7)
assert(exact.ended)
exact.step(-1)
near(exact.time, .06)
assert(not exact.ended)

-- An event can replace the interval without triggering later stale events.
local branched
branched = cine.transport {
	duration = 2,
	events = {{time = 1, name = "skip"}, {time = 1.5, name = "unused"}},
	onEvent = function(name)
		assert(name == "skip")
		branched.seek(.25)
	end,
}
branched.play()
branched.update(1.8)
near(branched.time, .25)

-- Deterministic audio clocks also let us simulate a voice ending early.
local function fake()
	local s = {playing = false, currentTime = 0, starts = 0, seeks = 0, volume = .8, looping = true}
	function s:playBackground()
		self.starts, self.playing, self.currentTime = self.starts + 1, true, 0
		return true
	end
	function s:seek(pos)
		self.seeks, self.currentTime = self.seeks + 1, pos
	end
	function s:stop() self.playing = false end
	return s
end
local music, hit = fake(), fake()
local mix = cine.transport {
	duration = 4,
	audio = {
		{source = music, gain = {{0, 1}, {2, .5}}},
		{source = hit, start = 1, finish = 2, offset = .3},
	},
}
mix.play()
assert(music.playing and not music.looping and not hit.playing)
music.currentTime = 1.5
mix.update(1.5)
near(music.volume, .5)
near(hit.currentTime, .8)
mix.pause()
mix.seek(1.8)
mix.step(-6)
mix.sample(3.2)
assert(music.paused and hit.paused and music.seeks == 0 and hit.seeks == 1)
mix.play()
near(music.currentTime, 1.7)
near(hit.currentTime, 1)
mix.setMuted(true)
assert(music.volume == 0 and hit.volume == 0)
mix.setMuted(false)
near(music.volume, .46)
music.currentTime = .2
mix.update(.1)
near(mix.time, 1.78) -- a stale block cannot rewind the show
music.currentTime = 3.8
mix.update(.1)
near(mix.time, 1.9)
music.playing, music.currentTime = false, 0
mix.update(.5)
near(mix.time, 2.4)
assert(not hit.playing and music.starts == 1)
mix.update(5)
assert(mix.ended and music.looping and hit.looping)
mix.replay()
assert(music.starts == 2 and not hit.playing)
mix.stop()
assert(not music.playing and music.volume == .8)
local fixed = cine.transport {duration = 3, syncAudio = false, audio = {{source = music}}}
fixed.play()
music.currentTime = 2
fixed.update(.5)
near(fixed.time, .5)
fixed.stop()
assert(not pcall(cine.transport, {duration = 0}))
assert(not pcall(cine.transport, {duration = 1, fps = math.huge}))
assert(not pcall(cine.transport, {duration = 1, tracks = {{map = {{1, 0}, {1, 2}}, sample = print}}}))
assert(not pcall(cine.transport, {duration = 1, events = {{time = .5, name = "a"}, {time = .4, name = "b"}}, onEvent = print}))
assert(not pcall(cine.transport, {duration = 1, audio = {{source = music}, {source = music}}}))
assert(not pcall(cine.transport, {duration = 1, audio = {{source = music, gain = {{0, -1}}}}}))
assert(not pcall(show.update, -1))
assert(not pcall(show.seek, 0/0))
assert(not pcall(show.step, .5))

local function testAudio()
	assert(Dora.Cine3D == cine)
	-- A silent PCM source exercises the real engine without requiring a fixture.
	local content = Dora.Content
	local path = Dora.Path(content.writablePath, "Cine3D-" .. tostring(Dora.App.rand) .. ".wav")
	local wav = string.pack("<c4I4c4c4I4I2I2I4I4I2I2c4I4", "RIFF", 32036, "WAVE", "fmt ",
		16, 1, 1, 8000, 16000, 2, 16, "data", 32000) .. string.rep("\0", 32000)
	assert(not content:exist(path) and content:save(path, wav))
	local ok, err = pcall(function()
		local sound = assert(Dora.AudioSource(path, false))
		Dora.Director.ui:addChild(sound)
		local clock = cine.transport {duration = 2, audio = {{source = sound}}}
		clock.play()
		assert(sound.playing)
		clock.pause()
		assert(sound.paused)
		clock.seek(.75)
		clock.play()
		assert(not sound.paused and sound.currentTime >= .74)
		clock.seek(2)
		assert(clock.ended and not sound.playing)
		clock.replay()
		assert(sound.playing)
		clock.stop()
		sound:removeFromParent()
	end)
	Dora.Cache:unload(path)
	assert(content:remove(path))
	assert(ok, err)
end
if Dora then
	Dora.thread(function()
		local ok, err = pcall(testAudio)
		if ok then print("Cine3DTransport PASS") else print("Cine3DTransport FAIL", err) end
		Dora.App.devMode = false
		Dora.App:shutdown()
	end)
else
	print("Cine3DTransport PASS")
end
