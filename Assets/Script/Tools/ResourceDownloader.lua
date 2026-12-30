-- [ts]: ResourceDownloader.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__New = ____lualib.__TS__New -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Node = ____Dora.Node -- 2
local ____View = require("Script.Tools.ResourceDownloader.View") -- 3
local ResourceDownloader = ____View.ResourceDownloader -- 3
local node = Node() -- 5
local catalog = __TS__New(ResourceDownloader, node) -- 6
node:schedule(function() -- 7
	local ____App_visualSize_0 = App.visualSize -- 8
	local width = ____App_visualSize_0.width -- 8
	local height = ____App_visualSize_0.height -- 8
	catalog:update(0, 0, width, height) -- 9
	return false -- 10
end) -- 7
return ____exports -- 7