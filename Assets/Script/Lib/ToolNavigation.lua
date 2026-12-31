-- [ts]: ToolNavigation.ts
local ____exports = {} -- 1
local ImGui = require("ImGui") -- 1
function ____exports.toolReturnTarget() -- 3
	return require("Script.Dev.Entry").useToolNavigation() -- 4
end -- 3
function ____exports.finishTool() -- 7
	require("Script.Dev.Entry").finishTool() -- 8
end -- 7
function ____exports.backToTools(zh, target) -- 11
	if target == nil then -- 11
		target = ____exports.toolReturnTarget() -- 11
	end -- 11
	if not target then -- 11
		return -- 12
	end -- 12
	if ImGui.Button(zh and "返回工具" or "Back to tools") then -- 12
		____exports.finishTool() -- 14
	end -- 14
end -- 11
return ____exports -- 11