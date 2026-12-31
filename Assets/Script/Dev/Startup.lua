-- [yue]: Script\Dev\Startup.yue
local _ENV = Dora(Dora.ImGui) -- 1
local RenderTarget <const> = RenderTarget -- 2
local Node <const> = Node -- 2
local DrawNode <const> = DrawNode -- 2
local Sprite <const> = Sprite -- 2
local Vec2 <const> = Vec2 -- 2
local Label <const> = Label -- 2
local Color <const> = Color -- 2
local require <const> = require -- 2
local math <const> = math -- 2
local SetCursorPos <const> = SetCursorPos -- 2
local ImageTexture <const> = ImageTexture -- 2
local App <const> = App -- 2
local IsItemClicked <const> = IsItemClicked -- 2
local Keyboard <const> = Keyboard -- 2
local Button <const> = Button -- 2
local SetCursorPosX <const> = SetCursorPosX -- 2
local PushStyleColor <const> = PushStyleColor -- 2
local hasAgent -- 4
hasAgent = function(server) -- 4
	local _list_0 = (server.llm.list().items or { }) -- 5
	for _index_0 = 1, #_list_0 do -- 5
		local item = _list_0[_index_0] -- 5
		if item.key:find("%S") and item.url:find("%S") and item.model:find("%S") then -- 6
			return true -- 6
		end -- 6
	end -- 5
	local _list_1 = server.localAgent.listConfigs() -- 7
	for _index_0 = 1, #_list_1 do -- 7
		local item = _list_1[_index_0] -- 7
		if item.verifiedAt then -- 8
			return true -- 8
		end -- 8
	end -- 7
	return false -- 9
end -- 4
return function(server, primary) -- 11
	local configured = hasAgent(server) -- 12
	local board = RenderTarget(640, 180) -- 13
	local scene = Node() -- 14
	local draw = DrawNode() -- 15
	scene:addChild(draw) -- 16
	local sprite = Sprite("Image/StartupDora.png") -- 17
	sprite.anchor = Vec2(0.5, 0) -- 18
	sprite.scaleX, sprite.scaleY = -48 / sprite.width, 48 / sprite.height -- 19
	sprite.filter = "Point" -- 20
	scene:addChild(sprite) -- 21
	local scoreLabel -- 22
	scoreLabel = function(x, color) -- 22
		local label = Label("sarasa-mono-sc-regular", 16) -- 23
		label.color = Color(color) -- 24
		label.position = Vec2(x, 165) -- 25
		scene:addChild(label) -- 26
		return label -- 27
	end -- 22
	local best, score = scoreLabel(524, 0xff9cb3c4), scoreLabel(607, 0xffffd061) -- 28
	local runner = require("Script.Dev.StartupRunner").createRunner({ -- 30
		rect = function(x, y, w, h, color, angle) -- 30
			if w == 0 then -- 31
				return -- 31
			end -- 31
			local p = Vec2(math.floor(x + 0.5), 180 - math.floor(y + 0.5)) -- 32
			local c, s = math.cos(angle or 0), math.sin(angle or 0) -- 33
			local u, v = Vec2(w * c, -w * s), Vec2(-h * s, -h * c) -- 34
			return draw:drawPolygon({ -- 35
				p, -- 35
				p + v, -- 35
				p + u + v, -- 35
				p + u -- 35
			}, Color(color)) -- 35
		end, -- 30
		player = function(x, y, a) -- 36
			sprite.position = Vec2(x, 180 - y) -- 37
			sprite.angle = math.deg(a) -- 38
		end, -- 36
		score = function(high, current) -- 39
			best.text = ("HI %05d"):format(high) -- 40
			score.text = ("%05d"):format(current) -- 41
		end -- 39
	}) -- 29
	return function(width, height, zh, logo) -- 42
		local size = math.min(640, width * 0.92, height * 1.75) -- 43
		local x, y = (width - size) / 2, (height - size * 0.28125) / 2 -- 44
		if logo then -- 45
			local w = math.min(112, y - 24) -- 46
			SetCursorPos(Vec2((width - w) / 2, y - w - 18)) -- 47
			ImageTexture(logo, Vec2(w, w)) -- 48
		end -- 45
		SetCursorPos(Vec2(x, y)) -- 49
		draw:clear() -- 50
		local crashed = runner.draw(App.deltaTime, App.runningTime) -- 51
		board:renderWithClear(scene, Color(0xff1a1d20)) -- 52
		ImageTexture(board.texture, Vec2(size, size * 0.28125)) -- 53
		if IsItemClicked() or Keyboard:isKeyDown("Space") or Keyboard:isKeyDown("Up") then -- 54
			runner.jump() -- 55
		end -- 54
		if crashed then -- 56
			SetCursorPos(Vec2(width / 2 - 70, y + size * 0.09)) -- 57
			if Button((zh and "重新开始" or "Retry"), Vec2(140, 32)) then -- 58
				runner.jump() -- 58
			end -- 58
		end -- 56
		SetCursorPos(Vec2(width / 2 - 80, y + size * 0.28125 + 18)) -- 59
		if configured then -- 60
			if primary((zh and "进入" or "Enter"), 160, true) then -- 61
				return 1 -- 61
			end -- 61
		else -- 63
			if primary((zh and "配置 API Key" or "Set up API key"), 160) then -- 63
				return 4 -- 63
			end -- 63
			SetCursorPosX(width / 2 - 80) -- 64
			local skip = false -- 65
			PushStyleColor("Button", Color(0), function() -- 66
				skip = Button((zh and "跳过" or "Skip"), Vec2(160, 32)) -- 66
			end) -- 66
			if skip then -- 67
				return 1 -- 67
			end -- 67
		end -- 60
		return nil -- 68
	end -- 42
end -- 11
