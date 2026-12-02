-- [ts]: GestureGuide.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local Color = ____Dora.Color -- 1
local Color3 = ____Dora.Color3 -- 1
local DrawNode = ____Dora.DrawNode -- 1
local Label = ____Dora.Label -- 1
local Node = ____Dora.Node -- 1
local Vec2 = ____Dora.Vec2 -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 2
local goTheme = ____Theme.goTheme -- 2
--- A short, non-interactive hint; its owner removes it on any input.
function ____exports.createGestureGuide(zh) -- 5
	local node = Node() -- 6
	node.tag = "go-gesture-guide" -- 7
	local light = DrawNode() -- 8
	light:addTo(node) -- 9
	local caption = Label(goTheme.font, 12, true) -- 10
	caption.color3 = Color3(goTheme.muted) -- 11
	caption:addTo(node) -- 12
	local elapsed = 0 -- 13
	node:schedule(function(dt) -- 14
		elapsed = elapsed + dt -- 15
		if elapsed >= 6.6 or App.reducedMotion then -- 15
			node:removeFromParent(true) -- 17
			return true -- 18
		end -- 18
		local phase = math.floor(elapsed / 2.2) -- 20
		local t = (elapsed - phase * 2.2) / 1.5 -- 21
		light:clear() -- 22
		caption.visible = t > 0.2 and t < 1 -- 23
		if t > 1 then -- 23
			return false -- 24
		end -- 24
		local function progress(v) -- 25
			local x = math.max( -- 26
				0, -- 26
				math.min(1, v) -- 26
			) -- 26
			return x * x * (3 - 2 * x) -- 27
		end -- 25
		local function point(v) -- 29
			return phase == 0 and Vec2( -- 29
				0, -- 29
				-62 + progress(v) * 145 -- 29
			) or Vec2( -- 29
				(phase == 1 and 1 or -1) * (88 - progress(v) * 176), -- 29
				12 -- 29
			) -- 29
		end -- 29
		do -- 29
			local i = 10 -- 30
			while i >= 0 do -- 30
				local p = point(t - i * 0.015) -- 31
				local alpha = math.floor((1 - i / 12) * math.min(1, t * 8, (1 - t) * 8) * 190) -- 32
				light:drawDot( -- 33
					p, -- 33
					i == 0 and 6 or 4 - i * 0.25, -- 33
					Color(alpha * 16777216 + 16777215) -- 33
				) -- 33
				i = i - 1 -- 30
			end -- 30
		end -- 30
		local tail = point(t - 0.14) -- 35
		caption.text = phase == 0 and (zh and "下一个" or "Next") or (phase == 1 and (zh and "进入游戏" or "Play") or "Remix") -- 36
		caption.position = Vec2( -- 37
			tail.x + (phase == 0 and 28 or 0), -- 37
			tail.y - 22 + math.sin(math.min(1, (t - 0.2) * 4) * math.pi) * 9 -- 37
		) -- 37
		return false -- 38
	end) -- 14
	return node -- 40
end -- 5
return ____exports -- 5