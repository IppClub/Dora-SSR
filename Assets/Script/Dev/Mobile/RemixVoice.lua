-- [ts]: RemixVoice.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local ____Utils = require("Agent.Utils") -- 2
local safeJsonDecode = ____Utils.safeJsonDecode -- 2
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 3
local resolveOfficialDeepSeekKey = ____ProviderProfiles.resolveOfficialDeepSeekKey -- 3
local sampleRate = 16000 -- 16
local frameSeconds = 0.02 -- 17
local frameSamples = sampleRate * frameSeconds -- 18
local frameBytes = frameSamples * 2 -- 19
local highPass = math.exp(-2 * math.pi * 85 / sampleRate) -- 20
local preRoll = 15 -- 21
local tail = 12 -- 22
local maxFrames = 60 / frameSeconds -- 23
local available, native = pcall(function() return require("dora.remix_voice") end) -- 24
local recorder = available and type(native.start) == "function" and native or nil -- 25
function ____exports.remixVoiceKey(config) -- 27
	local ____recorder_0 -- 28
	if recorder then -- 28
		____recorder_0 = resolveOfficialDeepSeekKey(config) -- 28
	else -- 28
		____recorder_0 = nil -- 28
	end -- 28
	return ____recorder_0 -- 28
end -- 27
function ____exports.createRemixVoice(onPhase, onText, onIssue) -- 31
	local phase = "idle" -- 36
	local level = 0 -- 37
	local session -- 38
	local function changePhase(next) -- 53
		if phase == next then -- 53
			return -- 54
		end -- 54
		phase = next -- 55
		if next == "idle" or next == "transcribing" then -- 55
			level = 0 -- 56
		end -- 56
		onPhase(next) -- 57
	end -- 53
	local function cancel() -- 59
		if session then -- 59
			if recorder ~= nil then -- 59
				recorder.cancel(session.handle) -- 60
			end -- 60
		end -- 60
		session = nil -- 61
		changePhase("idle") -- 62
	end -- 59
	local function fail(issue) -- 64
		cancel() -- 65
		onIssue(issue) -- 66
	end -- 64
	local function finish() -- 68
		local current = session -- 69
		if not current or not recorder or phase ~= "waiting" and phase ~= "recording" then -- 69
			return -- 70
		end -- 70
		if current.firstVoice < 0 then -- 70
			fail("silence") -- 71
			return -- 71
		end -- 71
		local pcm = table.concat( -- 72
			current.frames, -- 72
			"", -- 72
			current.firstVoice + 1, -- 72
			math.min(current.nextFrame, current.lastVoice + 1 + tail) -- 72
		) -- 72
		local header = string.pack( -- 73
			"<c4I4c8I4I2I2I4I4I2I2c4I4", -- 73
			"RIFF", -- 74
			36 + #pcm, -- 74
			"WAVEfmt ", -- 74
			16, -- 74
			1, -- 74
			1, -- 74
			sampleRate, -- 74
			sampleRate * 2, -- 74
			2, -- 74
			16, -- 74
			"data", -- 74
			#pcm -- 74
		) -- 74
		recorder.transcribe(current.handle, current.key, header .. pcm) -- 75
		changePhase("transcribing") -- 76
	end -- 68
	return { -- 78
		start = function(key) -- 79
			if not recorder or session then -- 79
				return -- 80
			end -- 80
			local now = App.runningTime -- 81
			session = { -- 82
				handle = recorder.start(), -- 82
				key = key, -- 82
				startedAt = now, -- 82
				lastAudioAt = now, -- 82
				carry = "", -- 82
				frames = {}, -- 82
				nextFrame = 0, -- 83
				firstVoice = -1, -- 83
				lastVoice = 0, -- 83
				voicedRun = 0, -- 83
				noise = 0.002, -- 83
				previousSample = 0, -- 83
				filteredSample = 0 -- 83
			} -- 83
			changePhase("opening") -- 84
		end, -- 79
		cancel = cancel, -- 86
		finish = finish, -- 87
		phase = function() return phase end, -- 88
		level = function() return level end, -- 89
		tick = function() -- 90
			local current = session -- 91
			if not current or not recorder then -- 91
				return -- 92
			end -- 92
			local state, data = recorder.poll(current.handle) -- 93
			if state == "error" then -- 93
				fail(phase == "transcribing" and "transcription" or "capture") -- 94
				return -- 94
			end -- 94
			if state == "complete" then -- 94
				local value = data and (safeJsonDecode(data)) -- 96
				if not value or type(value) ~= "table" or type(value.text) ~= "string" then -- 96
					fail("transcription") -- 97
					return -- 97
				end -- 97
				local text = __TS__StringTrim(value.text) -- 98
				if text == "" then -- 98
					fail("silence") -- 99
					return -- 99
				end -- 99
				cancel() -- 100
				onText(text) -- 101
				return -- 102
			end -- 102
			if state ~= "recording" then -- 102
				return -- 104
			end -- 104
			local now = App.runningTime -- 105
			if phase == "opening" then -- 105
				current.startedAt = now -- 107
				current.lastAudioAt = now -- 108
				changePhase("waiting") -- 109
			end -- 109
			if data then -- 109
				current.lastAudioAt = now -- 112
				local audio = current.carry .. data -- 113
				local peak = 0 -- 114
				local offset = 1 -- 115
				while offset + frameBytes - 1 <= #audio do -- 115
					local ____current_3, ____nextFrame_4 = current, "nextFrame" -- 115
					local ____current_nextFrame_5 = ____current_3[____nextFrame_4] -- 115
					____current_3[____nextFrame_4] = ____current_nextFrame_5 + 1 -- 117
					local index = ____current_nextFrame_5 -- 117
					local frame = string.sub(audio, offset, offset + frameBytes - 1) -- 118
					local ____current_frames_6 = current.frames -- 118
					____current_frames_6[#____current_frames_6 + 1] = frame -- 119
					local energy = 0 -- 120
					do -- 120
						local at = 1 -- 121
						while at <= frameBytes do -- 121
							local sample = (string.unpack("<i2", frame, at)) / 32768 -- 122
							current.filteredSample = highPass * (current.filteredSample + sample - current.previousSample) -- 123
							current.previousSample = sample -- 124
							energy = energy + current.filteredSample * current.filteredSample -- 125
							at = at + 2 -- 121
						end -- 121
					end -- 121
					local rms = math.sqrt(energy / frameSamples) -- 127
					peak = math.max(peak, rms) -- 128
					local waiting = current.firstVoice < 0 -- 129
					local voiced = rms > math.max(waiting and 0.008 or 0.005, current.noise * (waiting and 3 or 1.8)) -- 130
					if not voiced then -- 130
						current.noise = current.noise * 0.97 + rms * 0.03 -- 131
					end -- 131
					current.voicedRun = voiced and current.voicedRun + 1 or 0 -- 132
					if waiting and current.voicedRun >= 6 then -- 132
						current.firstVoice = math.max(0, index - current.voicedRun + 1 - preRoll) -- 134
						current.lastVoice = index -- 135
						changePhase("recording") -- 136
					end -- 136
					if current.firstVoice >= 0 and current.voicedRun >= 2 then -- 136
						current.lastVoice = index -- 138
					end -- 138
					if index + 1 >= maxFrames or current.firstVoice >= 0 and index - current.lastVoice >= 70 then -- 138
						finish() -- 139
						return -- 139
					end -- 139
					offset = offset + frameBytes -- 140
				end -- 140
				current.carry = string.sub(audio, offset) -- 142
				level = math.min(1, peak * 12) -- 143
			end -- 143
			if now - current.lastAudioAt >= 3 then -- 143
				fail("capture") -- 145
			elseif current.firstVoice < 0 and now - current.startedAt >= 10 then -- 145
				fail("silence") -- 146
			elseif now - current.startedAt >= 60 then -- 146
				finish() -- 147
			end -- 147
		end -- 90
	} -- 90
end -- 31
return ____exports -- 31