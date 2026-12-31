-- [ts]: StartupRunner.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local ____exports = {} -- 1
local floor = 148 -- 1
local player = 86 -- 1
local rhythms = { -- 5
	{ -- 6
		1.55, -- 6
		1.38, -- 6
		1.55, -- 6
		1.28, -- 6
		1.45, -- 6
		1.75 -- 6
	}, -- 6
	{ -- 7
		1.24, -- 7
		1.08, -- 7
		1.46, -- 7
		1.16, -- 7
		1.08, -- 7
		1.62 -- 7
	}, -- 7
	{ -- 8
		1.08, -- 8
		0.98, -- 8
		1.32, -- 8
		0.96, -- 8
		1.12, -- 8
		1.52 -- 8
	}, -- 8
	{ -- 9
		0.94, -- 9
		0.92, -- 9
		1.26, -- 9
		1.08, -- 9
		0.9, -- 9
		1.46 -- 9
	}, -- 9
	{ -- 10
		0.87, -- 10
		1.14, -- 10
		0.85, -- 10
		0.92, -- 10
		1.24, -- 10
		1.4 -- 10
	} -- 10
} -- 10
function ____exports.createRunner(view) -- 19
	local score -- 19
	local rect = view.rect -- 20
	local active = false -- 21
	local crashed = false -- 21
	local best = 0 -- 21
	local distance = 0 -- 22
	local speed = 220 -- 22
	local height = 0 -- 22
	local velocity = 0 -- 22
	local queued = 0 -- 22
	local passed = 0 -- 23
	local dust = 0 -- 23
	local function first() -- 24
		return {x = 442, width = 36, saw = false, passed = false} -- 24
	end -- 24
	local traps = {first()} -- 25
	local function jump() -- 27
		if crashed then -- 27
			dust = 0 -- 29
			velocity = dust -- 29
			height = velocity -- 29
			passed = height -- 29
			distance = passed -- 29
			speed = 220 -- 30
			traps = {first()} -- 31
			crashed = false -- 32
		end -- 32
		active = true -- 34
		queued = 0.105 -- 35
	end -- 27
	local function update(dt) -- 38
		local level = math.min( -- 39
			4, -- 39
			math.floor(passed / 6) -- 39
		) -- 39
		speed = math.min(speed + dt * 22, 220 + 43 * level) -- 40
		distance = distance + speed * dt -- 41
		if queued > 0 and height == 0 then -- 41
			velocity = 495 -- 43
			queued = 0 -- 44
		end -- 44
		queued = queued - dt -- 46
		if velocity ~= 0 or height ~= 0 then -- 46
			height = height + (velocity * dt - 750 * dt * dt) -- 48
			velocity = velocity - 1500 * dt -- 49
			if height <= 0 then -- 49
				velocity = 0 -- 51
				height = velocity -- 51
				dust = 0.19 -- 52
			end -- 52
		end -- 52
		for ____, trap in ipairs(traps) do -- 55
			trap.x = trap.x - speed * dt -- 56
			local dx = math.abs(trap.x - player) -- 57
			if dx < trap.width / 2 + 8 and height < (trap.saw and 31 or 23) then -- 57
				active = false -- 59
				crashed = true -- 60
				best = math.max( -- 61
					best, -- 61
					score() -- 61
				) -- 61
				return -- 62
			end -- 62
			if not trap.passed and trap.x + trap.width / 2 < player - 10 then -- 62
				trap.passed = true -- 65
				passed = passed + 1 -- 66
			end -- 66
		end -- 66
		local last = traps[#traps] -- 69
		if last.x < 640 then -- 69
			local beat = (passed + #__TS__ArrayFilter( -- 71
				traps, -- 71
				function(____, t) return not t.passed end -- 71
			)) % 6 -- 71
			local saw = level > 0 and (beat == 2 or level >= 3 and beat == 4) -- 72
			local spikes = beat == 0 and 1 or 1 + math.floor(math.random() * math.min(4, level + 2)) -- 73
			traps[#traps + 1] = {x = last.x + speed * rhythms[level + 1][beat + 1], width = saw and 36 or spikes * 18, saw = saw, passed = false} -- 74
		end -- 74
		if traps[1].x < -50 then -- 74
			table.remove(traps, 1) -- 76
		end -- 76
	end -- 38
	score = function() return math.floor(distance / 10) end -- 79
	local function skyline() -- 80
		do -- 80
			local layer = 0 -- 81
			while layer < 2 do -- 81
				local step = layer ~= 0 and 46 or 32 -- 82
				local scroll = distance * (layer ~= 0 and 0.29 or 0.12) -- 83
				local color = layer ~= 0 and 4280890436 or 4280429367 -- 84
				do -- 84
					local i = 0 -- 85
					while i <= 640 / step + 1 do -- 85
						local n = i + math.floor(scroll / step) -- 86
						local x = i * step - scroll % step -- 87
						local h = (layer ~= 0 and 18 or 42) + n * 31 % 39 -- 88
						local y = floor - h -- 89
						rect( -- 90
							x, -- 90
							y, -- 90
							step - 3, -- 90
							h, -- 90
							color -- 90
						) -- 90
						rect( -- 91
							x + 6, -- 91
							y - 5, -- 91
							step - 16, -- 91
							6, -- 91
							color -- 91
						) -- 91
						if n % 3 == 0 then -- 91
							rect( -- 93
								x + 10, -- 93
								y - 22, -- 93
								2, -- 93
								18, -- 93
								color -- 93
							) -- 93
							rect( -- 94
								x + 9, -- 94
								y - 23, -- 94
								4, -- 94
								3, -- 94
								4289618517 -- 94
							) -- 94
						end -- 94
						do -- 94
							local k = 0 -- 96
							while k < 6 do -- 96
								if (n * 13 + k * 17) % 7 < 3 and h > 20 then -- 96
									rect( -- 98
										x + 5 + k % 3 * 8, -- 98
										y + 5 + math.floor(k / 3) * 9, -- 98
										4, -- 98
										5, -- 98
										n % 4 ~= 0 and 4282012002 or 4286670156 -- 98
									) -- 98
								end -- 98
								k = k + 1 -- 96
							end -- 96
						end -- 96
						i = i + 1 -- 85
					end -- 85
				end -- 85
				layer = layer + 1 -- 81
			end -- 81
		end -- 81
		rect( -- 102
			0, -- 102
			floor, -- 102
			640, -- 102
			3, -- 102
			4287342766 -- 102
		) -- 102
		rect( -- 103
			0, -- 103
			floor + 3, -- 103
			640, -- 103
			12, -- 103
			4281944409 -- 103
		) -- 103
		do -- 103
			local x = -distance % 32 -- 104
			while x < 640 do -- 104
				rect( -- 105
					x, -- 105
					floor, -- 105
					2, -- 105
					16, -- 105
					4279901472 -- 105
				) -- 105
				rect( -- 106
					x + 4, -- 106
					floor + 6, -- 106
					16, -- 106
					2, -- 106
					4280627260 -- 106
				) -- 106
				rect( -- 107
					x + 24, -- 107
					floor + 6, -- 107
					3, -- 107
					3, -- 107
					4287087293 -- 107
				) -- 107
				rect( -- 108
					x + 8, -- 108
					floor + 15, -- 108
					16, -- 108
					4, -- 108
					4280758588 -- 108
				) -- 108
				x = x + 32 -- 104
			end -- 104
		end -- 104
	end -- 80
	local function drawTrap(trap, time) -- 112
		local ____trap_0 = trap -- 113
		local x = ____trap_0.x -- 113
		local width = ____trap_0.width -- 113
		local saw = ____trap_0.saw -- 113
		if x > 680 then -- 113
			return -- 114
		end -- 114
		if saw then -- 114
			do -- 114
				local i = 0 -- 116
				while i < 8 do -- 116
					local a = -time * 4 + i * math.pi / 4 -- 117
					local function tooth(u, v, w, h, color) -- 118
						return rect( -- 119
							x + u * math.cos(a) - v * math.sin(a), -- 119
							floor - 16 + u * math.sin(a) + v * math.cos(a), -- 119
							w, -- 119
							h, -- 119
							color, -- 119
							a -- 119
						) -- 119
					end -- 118
					tooth( -- 120
						-6, -- 120
						-14, -- 120
						12, -- 120
						14, -- 120
						4292826445 -- 120
					) -- 120
					tooth( -- 121
						-5, -- 121
						-19, -- 121
						7, -- 121
						7, -- 121
						4294939488 -- 121
					) -- 121
					tooth( -- 122
						-5, -- 122
						-19, -- 122
						3, -- 122
						5, -- 122
						4294959266 -- 122
					) -- 122
					i = i + 1 -- 116
				end -- 116
			end -- 116
			rect( -- 124
				x - 7, -- 124
				floor - 23, -- 124
				14, -- 124
				14, -- 124
				4284034627 -- 124
			) -- 124
			rect( -- 125
				x - 3, -- 125
				floor - 19, -- 125
				6, -- 125
				6, -- 125
				4294951513 -- 125
			) -- 125
		else -- 125
			do -- 125
				local i = x - width / 2 -- 127
				while i < x + width / 2 do -- 127
					do -- 127
						local k = 0 -- 128
						while k < 8 do -- 128
							rect( -- 129
								i + 8 - k, -- 129
								floor - 27 + 3 * k, -- 129
								k + 2, -- 129
								3, -- 129
								k < 2 and 4294964926 or 4294940000 -- 129
							) -- 129
							rect( -- 130
								i + 10, -- 130
								floor - 27 + 3 * k, -- 130
								k, -- 130
								3, -- 130
								k < 3 and 4294340180 or 4290658387 -- 130
							) -- 130
							k = k + 1 -- 128
						end -- 128
					end -- 128
					rect( -- 132
						i + 6, -- 132
						floor - 15, -- 132
						2, -- 132
						6, -- 132
						4294960012 -- 132
					) -- 132
					i = i + 18 -- 127
				end -- 127
			end -- 127
		end -- 127
		rect( -- 135
			x - width / 2 - 2, -- 135
			floor - 5, -- 135
			width + 4, -- 135
			5, -- 135
			4286592587 -- 135
		) -- 135
		rect( -- 136
			x - width / 2, -- 136
			floor - 5, -- 136
			width, -- 136
			2, -- 136
			4294946149 -- 136
		) -- 136
	end -- 112
	local function draw(delta, time) -- 139
		local dt = math.min(delta, 0.05) -- 140
		dust = math.max(0, dust - dt) -- 141
		do -- 141
			local left = dt -- 143
			while active and left > 0 do -- 143
				update(math.min(left, 1 / 120)) -- 143
				left = left - 1 / 120 -- 143
			end -- 143
		end -- 143
		skyline() -- 144
		for ____, trap in ipairs(traps) do -- 145
			drawTrap(trap, time) -- 145
		end -- 145
		view.score( -- 146
			best, -- 146
			score() -- 146
		) -- 146
		rect( -- 147
			player - 14, -- 147
			floor - 2, -- 147
			28, -- 147
			3, -- 147
			4279771441 -- 147
		) -- 147
		if dust > 0 then -- 147
			do -- 147
				local i = 0 -- 148
				while i < 5 do -- 148
					rect( -- 149
						player - 15 - (0.19 - dust) * (85 + 24 * i), -- 149
						floor - 4 - 4 * (i % 3), -- 149
						5, -- 149
						3, -- 149
						4288459716 -- 149
					) -- 149
					i = i + 1 -- 148
				end -- 148
			end -- 148
		end -- 148
		local stride = active and height == 0 and math.sin(distance / 8) or 0 -- 150
		local bob = active and math.abs(stride) * 3 or math.sin(time * 3) + 1 -- 151
		view.player( -- 152
			player, -- 152
			math.floor(floor - height - bob + 0.5), -- 152
			crashed and -0.32 or (height > 0 and -velocity / 2200 or stride * 0.04) -- 152
		) -- 152
		return crashed -- 153
	end -- 139
	return {jump = jump, draw = draw} -- 155
end -- 19
return ____exports -- 19