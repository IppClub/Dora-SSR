-- [ts]: ProjectPinyin.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local Content = ____Dora.Content -- 1
local Path = ____Dora.Path -- 1
local firstHan = 19968 -- 3
local afterLastHan = 40960 -- 4
local indexSize = (afterLastHan - firstHan) * 2 -- 5
local dictionary -- 6
local syllables = {} -- 7
local function getPinyin(code) -- 9
	if code < firstHan or code >= afterLastHan then -- 9
		return nil -- 10
	end -- 10
	if dictionary == nil then -- 10
		dictionary = Content:load(Path( -- 13
			Content.assetPath, -- 13
			"Script", -- 13
			"Dev", -- 13
			"Mobile", -- 13
			"ProjectPinyin.bin" -- 13
		)) or "" -- 13
		for syllable in string.gmatch( -- 14
			string.sub(dictionary, indexSize + 1), -- 14
			"[a-z]+" -- 14
		) do -- 14
			syllables[#syllables + 1] = syllable -- 15
		end -- 15
	end -- 15
	if string.len(dictionary) <= indexSize then -- 15
		return nil -- 18
	end -- 18
	local id = string.unpack("<I2", dictionary, (code - firstHan) * 2 + 1) -- 19
	local ____temp_0 -- 20
	if id == 0 then -- 20
		____temp_0 = nil -- 20
	else -- 20
		____temp_0 = syllables[id] -- 20
	end -- 20
	return ____temp_0 -- 20
end -- 9
function ____exports.projectPinyin(title) -- 23
	local length = utf8.len(title) -- 24
	if length == nil or length == string.len(title) then -- 24
		return title -- 25
	end -- 25
	local parts = {} -- 27
	for ____, code in utf8.codes(title) do -- 28
		parts[#parts + 1] = getPinyin(code) or utf8.char(code) -- 29
	end -- 29
	return table.concat(parts) -- 31
end -- 23
return ____exports -- 23