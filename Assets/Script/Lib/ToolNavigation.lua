-- [ts]: ToolNavigation.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local HttpServer = ____Dora.HttpServer -- 1
local emit = ____Dora.emit -- 1
local thread = ____Dora.thread -- 1
local ImGui = require("ImGui") -- 2
function ____exports.backToTools(zh) -- 4
	if not App.webIDEEnabled or HttpServer.wsConnectionCount == 0 then -- 4
		return -- 5
	end -- 5
	if ImGui.Button(zh and "返回工具" or "Back to tools") then -- 5
		thread(function() -- 7
			require("Script.Dev.Entry").stop() -- 8
			emit("AppWebView", "/ide/show", true) -- 9
		end) -- 7
	end -- 7
end -- 4
return ____exports -- 4