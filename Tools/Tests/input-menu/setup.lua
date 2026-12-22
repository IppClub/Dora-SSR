-- [ts]: setup.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local Content = ____Dora.Content -- 1
local Path = ____Dora.Path -- 1
Content.searchPaths = { -- 4
	Path(Content.assetPath, "Script", "Lib"), -- 4
	Path(Content.assetPath, "Script"), -- 4
	table.unpack(Content.searchPaths) -- 4
} -- 4
return ____exports -- 4