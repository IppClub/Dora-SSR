-- [ts]: ToolNavigation.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local HttpServer = ____Dora.HttpServer -- 1
local emit = ____Dora.emit -- 1
local thread = ____Dora.thread -- 1
local ImGui = require("ImGui") -- 2
function ____exports.backToTools(zh) -- 4
	if not App.webIDEEnabled then -- 4
		return -- 5
	end -- 5
	local entry = require("Script.Dev.Entry") -- 6
	local fromWorkbench = entry.isWorkbenchTool() -- 7
	if not fromWorkbench and HttpServer.wsConnectionCount == 0 then -- 7
		return -- 8
	end -- 8
	if ImGui.Button(zh and "返回工具" or "Back to tools") then -- 8
		thread(function() -- 10
			entry.stop() -- 11
			if not fromWorkbench then -- 11
				emit("AppWebView", "/ide/show", true) -- 12
			end -- 12
		end) -- 10
	end -- 10
end -- 4
return ____exports -- 4