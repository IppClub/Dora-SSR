-- [ts]: ProjectPresentation.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local DB = ____Dora.DB -- 1
function ____exports.projectDisplayName(workDir, fallback) -- 2
	if not workDir then -- 2
		return fallback -- 3
	end -- 3
	local rows = DB:query("select value_str from Config where name = ? limit 1", {"goProjectTitle:" .. workDir}) -- 4
	return rows and #rows > 0 and type(rows[1][1]) == "string" and rows[1][1] or fallback -- 5
end -- 2
function ____exports.saveProjectDisplayName(workDir, title) -- 7
	return DB:exec("insert or replace into Config(name,value_str) values(?,?)", {"goProjectTitle:" .. workDir, title}) >= 0 -- 8
end -- 7
return ____exports -- 7