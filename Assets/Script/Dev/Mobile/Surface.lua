-- [ts]: Surface.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayPush = ____lualib.__TS__ArrayPush -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____Dora = require("Dora") -- 2
local Color = ____Dora.Color -- 2
local Vec2 = ____Dora.Vec2 -- 2
function ____exports.surfaceColor(bottom, top, fraction) -- 12
	local t = math.max( -- 13
		0, -- 13
		math.min(1, fraction) -- 13
	) -- 13
	local result = 0 -- 14
	for ____, divisor in ipairs({16777216, 65536, 256, 1}) do -- 15
		local a = math.floor(bottom / divisor) % 256 -- 16
		local b = math.floor(top / divisor) % 256 -- 17
		result = result + math.floor(a + (b - a) * t + 0.5) * divisor -- 18
	end -- 18
	return result -- 20
end -- 12
function ____exports.roundedSurfaceVertices(width, height, radius) -- 23
	local verts = {} -- 24
	local r = math.max( -- 25
		0, -- 25
		math.min(radius, width / 2, height / 2) -- 25
	) -- 25
	for ____, corner in ipairs({{x = width - r, y = r, a = -math.pi / 2}, {x = width - r, y = height - r, a = 0}, {x = r, y = height - r, a = math.pi / 2}, {x = r, y = r, a = math.pi}}) do -- 26
		do -- 26
			local i = 0 -- 27
			while i <= 8 do -- 27
				local a = corner.a + i * math.pi / 16 -- 28
				verts[#verts + 1] = Vec2( -- 29
					corner.x + math.cos(a) * r, -- 29
					corner.y + math.sin(a) * r -- 29
				) -- 29
				i = i + 1 -- 27
			end -- 27
		end -- 27
	end -- 27
	return verts -- 32
end -- 23
function ____exports.paintSurface(draw, width, height, radius, style) -- 38
	local outline = ____exports.roundedSurfaceVertices(width, height, radius) -- 39
	if style.shadow then -- 39
		draw:drawPolygon( -- 41
			__TS__ArrayMap( -- 41
				outline, -- 41
				function(____, v) return Vec2(v.x + 2, v.y - 3) end -- 41
			), -- 41
			Color(1375731712) -- 41
		) -- 41
	end -- 41
	local bottom = style.bottomColor or style.topColor -- 43
	local function colorAt(y) -- 44
		return Color(____exports.surfaceColor(bottom, style.topColor, height > 0 and y / height or 0)) -- 44
	end -- 44
	local center = Vec2(width / 2, height / 2) -- 45
	local centerColor = colorAt(center.y) -- 46
	local verts = {} -- 47
	do -- 47
		local i = 0 -- 48
		while i < #outline do -- 48
			local a = outline[i + 1] -- 49
			local b = outline[(i + 1) % #outline + 1] -- 49
			__TS__ArrayPush( -- 50
				verts, -- 50
				{center, centerColor}, -- 50
				{ -- 50
					a, -- 50
					colorAt(a.y) -- 50
				}, -- 50
				{ -- 50
					b, -- 50
					colorAt(b.y) -- 50
				} -- 50
			) -- 50
			i = i + 1 -- 48
		end -- 48
	end -- 48
	draw:drawVertices(verts) -- 52
	if style.borderColor ~= nil then -- 52
		draw:drawPolygon( -- 53
			outline, -- 53
			Color(0), -- 53
			(style.borderWidth or goTheme.borderWidth) / 2, -- 53
			Color(style.borderColor) -- 53
		) -- 53
	end -- 53
end -- 38
return ____exports -- 38