-- [ts]: Motion.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local Ease = ____Dora.Ease -- 1
local Node = ____Dora.Node -- 1
local Scale = ____Dora.Scale -- 1
local Size = ____Dora.Size -- 1
local Vec2 = ____Dora.Vec2 -- 1
--- Scale artwork around its center while keeping the control's hit area stable.
function ____exports.pressFeedback(target) -- 4
	local visual -- 5
	local function animate(pressed) -- 6
		if not visual then -- 6
			visual = Node() -- 9
			visual.tag = "go-press-visual" -- 10
			visual.size = Size(target.width, target.height) -- 11
			visual.position = Vec2(target.width / 2, target.height / 2) -- 12
			local children = {} -- 13
			target:eachChild(function(child) -- 14
				children[#children + 1] = child -- 15
				return false -- 16
			end) -- 14
			for ____, child in ipairs(children) do -- 18
				child:moveToParent(visual) -- 19
			end -- 19
			target:addChild(visual) -- 21
		end -- 21
		visual:stopAllActions() -- 23
		visual:perform(Scale(App.reducedMotion and 0 or (pressed and 0.1 or 0.18), visual.scaleX, pressed and not App.reducedMotion and 0.94 or 1, pressed and Ease.OutCubic or Ease.OutBack)) -- 24
	end -- 6
	target:slot( -- 34
		"TapBegan", -- 34
		function() return animate(true) end -- 34
	) -- 34
	target:slot( -- 35
		"TapEnded", -- 35
		function() return animate(false) end -- 35
	) -- 35
end -- 4
return ____exports -- 4