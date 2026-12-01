-- [tsx]: Visual.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayPush = ____lualib.__TS__ArrayPush -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local ____Dora = require("Dora") -- 2
local Color = ____Dora.Color -- 2
local DrawNode = ____Dora.DrawNode -- 2
local Node = ____Dora.Node -- 2
local Rect = ____Dora.Rect -- 2
local Size = ____Dora.Size -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ____GoIconPaths = require("Dev.Mobile.GoIconPaths") -- 3
local goIconPaths = ____GoIconPaths.goIconPaths -- 3
local goIconSize = ____GoIconPaths.goIconSize -- 3
local goIconStrokeWidth = ____GoIconPaths.goIconStrokeWidth -- 3
local nvg = require("nvg") -- 5
--- NanoVG surface following Dora-Example/UIX's PaintNode + roundedPanel pattern.
function ____exports.RoundedSurface(props) -- 25
	local function onCreate() -- 26
		local node = Node() -- 27
		node.anchor = Vec2.zero -- 28
		node.size = Size(props.width, props.height) -- 29
		node:onRender(function() -- 30
			nvg.Save() -- 31
			nvg.ApplyTransform(node) -- 32
			local radius = math.max( -- 33
				0, -- 33
				math.min(props.radius, props.width / 2, props.height / 2) -- 33
			) -- 33
			if props.shadow then -- 33
				nvg.BeginPath() -- 35
				nvg.RoundedRect( -- 36
					2, -- 36
					-3, -- 36
					props.width, -- 36
					props.height, -- 36
					radius -- 36
				) -- 36
				nvg.FillColor(Color(1375731712)) -- 37
				nvg.Fill() -- 38
			end -- 38
			nvg.BeginPath() -- 40
			nvg.RoundedRect( -- 41
				0, -- 41
				0, -- 41
				props.width, -- 41
				props.height, -- 41
				radius -- 41
			) -- 41
			if props.topColor ~= nil and props.bottomColor ~= nil then -- 41
				nvg.FillPaint(nvg.LinearGradient( -- 43
					0, -- 43
					props.height, -- 43
					0, -- 43
					0, -- 43
					Color(props.topColor), -- 43
					Color(props.bottomColor) -- 43
				)) -- 43
			else -- 43
				nvg.FillColor(Color(props.fillColor or 4294967295)) -- 45
			end -- 45
			nvg.Fill() -- 47
			local borderWidth = props.borderWidth or 0 -- 48
			if borderWidth > 0 then -- 48
				nvg.BeginPath() -- 50
				nvg.RoundedRect( -- 51
					borderWidth / 2, -- 52
					borderWidth / 2, -- 53
					props.width - borderWidth, -- 54
					props.height - borderWidth, -- 55
					math.max(0, radius - borderWidth / 2) -- 56
				) -- 56
				nvg.StrokeWidth(borderWidth) -- 58
				nvg.StrokeColor(Color(props.borderColor or 4294967295)) -- 59
				nvg.Stroke() -- 60
			end -- 60
			nvg.Restore() -- 62
			return false -- 63
		end) -- 30
		return node -- 65
	end -- 26
	return React.createElement("custom-node", { -- 67
		x = props.x or 0, -- 67
		y = props.y or 0, -- 67
		width = props.width, -- 67
		height = props.height, -- 67
		opacity = props.opacity or 1, -- 67
		renderOrder = props.renderOrder, -- 67
		onCreate = onCreate -- 67
	}) -- 67
end -- 25
function ____exports.VerticalGradient(props) -- 80
	local function onCreate() -- 81
		local node = Node() -- 82
		node.anchor = Vec2.zero -- 83
		node.size = Size(props.width, props.height) -- 84
		node:onRender(function() -- 85
			nvg.Save() -- 86
			nvg.ApplyTransform(node) -- 87
			nvg.BeginPath() -- 88
			nvg.Rect(0, 0, props.width, props.height) -- 89
			nvg.FillPaint(nvg.LinearGradient( -- 90
				0, -- 90
				props.height, -- 90
				0, -- 90
				0, -- 90
				Color(props.topColor), -- 90
				Color(props.bottomColor) -- 90
			)) -- 90
			nvg.Fill() -- 91
			nvg.Restore() -- 92
			return false -- 93
		end) -- 85
		return node -- 95
	end -- 81
	return React.createElement("custom-node", { -- 97
		x = props.x or 0, -- 97
		y = props.y or 0, -- 97
		width = props.width, -- 97
		height = props.height, -- 97
		onCreate = onCreate -- 97
	}) -- 97
end -- 80
function ____exports.roundedRectVerts(width, height, radius, bottomRadius) -- 100
	if bottomRadius == nil then -- 100
		bottomRadius = radius -- 100
	end -- 100
	local r = math.max( -- 101
		0, -- 101
		math.min(radius, width / 2, height / 2) -- 101
	) -- 101
	local b = math.max( -- 102
		0, -- 102
		math.min(bottomRadius, width / 2, height / 2) -- 102
	) -- 102
	local verts = {} -- 103
	local corners = {{x = width - b, y = b, r = b, start = -math.pi / 2}, {x = width - r, y = height - r, r = r, start = 0}, {x = r, y = height - r, r = r, start = math.pi / 2}, {x = b, y = b, r = b, start = math.pi}} -- 104
	for ____, corner in ipairs(corners) do -- 110
		do -- 110
			local step = 0 -- 111
			while step <= 12 do -- 111
				local angle = corner.start + step * math.pi / 24 -- 112
				verts[#verts + 1] = Vec2( -- 113
					corner.x + math.cos(angle) * corner.r, -- 113
					corner.y + math.sin(angle) * corner.r -- 113
				) -- 113
				step = step + 1 -- 111
			end -- 111
		end -- 111
	end -- 111
	return verts -- 116
end -- 100
--- Stencil-only rounded path for clipping sprites and other scene nodes.
function ____exports.RoundedStencil(props) -- 120
	return React.createElement( -- 121
		"draw-node", -- 121
		nil, -- 121
		React.createElement( -- 121
			"polygon-shape", -- 121
			{ -- 121
				verts = ____exports.roundedRectVerts(props.width, props.height, props.radius), -- 121
				fillColor = 4294967295 -- 121
			} -- 121
		) -- 121
	) -- 121
end -- 120
--- Ordered surfaces with a subpixel alpha fringe instead of hard polygon strokes.
function ____exports.SceneSurface(props) -- 129
	local w = props.width -- 130
	local h = props.height -- 131
	local top = Color(props.topColor or props.fillColor or 4294967295) -- 132
	local bottom = Color(props.bottomColor or props.fillColor or 4294967295) -- 133
	local function shade(y) -- 134
		local t = math.max( -- 135
			0, -- 135
			math.min( -- 135
				1, -- 135
				y / math.max(1, h) -- 135
			) -- 135
		) -- 135
		return math.floor(bottom.a + (top.a - bottom.a) * t) * 16777216 + math.floor(bottom.r + (top.r - bottom.r) * t) * 65536 + math.floor(bottom.g + (top.g - bottom.g) * t) * 256 + math.floor(bottom.b + (top.b - bottom.b) * t) -- 136
	end -- 134
	local function faded(c, alpha) -- 143
		return math.floor(Color(c).a * alpha) * 16777216 + c % 16777216 -- 143
	end -- 143
	local function loop(inset) -- 144
		return __TS__ArrayMap( -- 145
			____exports.roundedRectVerts( -- 145
				math.max(0, w - 2 * inset), -- 146
				math.max(0, h - 2 * inset), -- 147
				math.max(0, props.radius - inset), -- 148
				math.max(0, (props.bottomRadius or props.radius) - inset) -- 149
			), -- 149
			function(____, p) return Vec2(p.x + inset, p.y + inset) end -- 150
		) -- 150
	end -- 144
	local triangles = {} -- 151
	local function ring(outer, inner, outerColor, innerColor) -- 152
		local a = loop(outer) -- 153
		local b = loop(inner) -- 154
		do -- 154
			local i = 0 -- 155
			while i < #a do -- 155
				local j = (i + 1) % #a -- 156
				__TS__ArrayPush( -- 157
					triangles, -- 157
					{ -- 158
						a[i + 1], -- 158
						outerColor(a[i + 1].y) -- 158
					}, -- 158
					{ -- 159
						a[j + 1], -- 159
						outerColor(a[j + 1].y) -- 159
					}, -- 159
					{ -- 160
						b[i + 1], -- 160
						innerColor(b[i + 1].y) -- 160
					}, -- 160
					{ -- 161
						a[j + 1], -- 161
						outerColor(a[j + 1].y) -- 161
					}, -- 161
					{ -- 162
						b[j + 1], -- 162
						innerColor(b[j + 1].y) -- 162
					}, -- 162
					{ -- 163
						b[i + 1], -- 163
						innerColor(b[i + 1].y) -- 163
					} -- 163
				) -- 163
				i = i + 1 -- 155
			end -- 155
		end -- 155
	end -- 152
	local edge = 0.6 -- 167
	local inner = loop(edge) -- 168
	do -- 168
		local i = 0 -- 169
		while i < #inner do -- 169
			local a = inner[i + 1] -- 170
			local b = inner[(i + 1) % #inner + 1] -- 171
			__TS__ArrayPush( -- 172
				triangles, -- 172
				{ -- 172
					Vec2(w / 2, h / 2), -- 172
					shade(h / 2) -- 172
				}, -- 172
				{ -- 172
					a, -- 172
					shade(a.y) -- 172
				}, -- 172
				{ -- 172
					b, -- 172
					shade(b.y) -- 172
				} -- 172
			) -- 172
			i = i + 1 -- 169
		end -- 169
	end -- 169
	ring( -- 174
		-0.2, -- 174
		edge, -- 174
		function(y) return faded( -- 174
			shade(y), -- 174
			0 -- 174
		) end, -- 174
		shade -- 174
	) -- 174
	local border = props.borderWidth or 0 -- 175
	local ink = props.borderColor or 4294967295 -- 176
	if border > 0 then -- 176
		ring( -- 178
			-0.25, -- 178
			0.4, -- 180
			function() return faded(ink, 0) end, -- 181
			function() return ink end -- 182
		) -- 182
		if border > 0.8 then -- 182
			ring( -- 185
				0.4, -- 186
				border - 0.4, -- 187
				function() return ink end, -- 188
				function() return ink end -- 189
			) -- 189
		end -- 189
		ring( -- 191
			math.max(0.4, border - 0.4), -- 192
			border + 0.25, -- 193
			function() return ink end, -- 194
			function() return faded(ink, 0) end -- 195
		) -- 195
	end -- 195
	local faces = {} -- 198
	do -- 198
		local i = 0 -- 199
		while i < #triangles do -- 199
			faces[#faces + 1] = __TS__ArraySlice(triangles, i, i + 3) -- 199
			i = i + 3 -- 199
		end -- 199
	end -- 199
	return React.createElement( -- 200
		"node", -- 200
		{x = props.x or 0, y = props.y or 0, opacity = props.opacity or 1, renderOrder = props.renderOrder}, -- 200
		props.shadow and __TS__ArrayMap( -- 202
			{ -- 203
				5, -- 203
				4, -- 203
				3, -- 203
				2, -- 203
				1 -- 203
			}, -- 203
			function(____, i) return React.createElement( -- 203
				"draw-node", -- 203
				{x = 0, y = -2}, -- 203
				React.createElement( -- 203
					"polygon-shape", -- 203
					{ -- 203
						verts = loop(-i), -- 203
						fillColor = 37438767 -- 203
					} -- 203
				) -- 203
			) end -- 203
		) or nil, -- 203
		React.createElement( -- 203
			"draw-node", -- 203
			nil, -- 203
			__TS__ArrayMap( -- 210
				faces, -- 210
				function(____, face) return React.createElement("verts-shape", {verts = face}) end -- 210
			) -- 210
		) -- 210
	) -- 210
end -- 129
--- Render the Lucide outlines in scene order, including inside clipped or animated controls.
function ____exports.createGoIcon(name, size, color) -- 219
	if color == nil then -- 219
		color = 4284178772 -- 219
	end -- 219
	local icon = DrawNode() -- 220
	icon.size = Size(size, size) -- 221
	local scale = size / goIconSize -- 222
	local radius = goIconStrokeWidth * scale / 2 -- 223
	local ink = Color(4294967295) -- 224
	local function point(x, y) -- 225
		return Vec2(x * scale, (goIconSize - y) * scale) -- 225
	end -- 225
	for ____, stroke in ipairs(goIconPaths[name]) do -- 226
		repeat -- 226
			local ____switch44 = stroke[1] -- 226
			local ____cond44 = ____switch44 == "line" -- 226
			if ____cond44 then -- 226
				icon:drawSegment( -- 229
					point(stroke[2], stroke[3]), -- 229
					point(stroke[4], stroke[5]), -- 229
					radius, -- 229
					ink -- 229
				) -- 229
				break -- 230
			end -- 230
			____cond44 = ____cond44 or ____switch44 == "cubic" -- 230
			if ____cond44 then -- 230
				icon:drawCubicBezier( -- 232
					point(stroke[2], stroke[3]), -- 233
					point(stroke[4], stroke[5]), -- 233
					point(stroke[6], stroke[7]), -- 234
					point(stroke[8], stroke[9]), -- 234
					radius, -- 234
					ink -- 234
				) -- 234
				break -- 236
			end -- 236
			____cond44 = ____cond44 or ____switch44 == "circle" -- 236
			if ____cond44 then -- 236
				do -- 236
					local center = point(stroke[2], stroke[3]) -- 238
					local r = stroke[4] * scale -- 239
					if r <= radius then -- 239
						icon:drawDot(center, r + radius, ink) -- 240
					else -- 240
						icon:drawRing(center, r - radius, r + radius, ink) -- 241
					end -- 241
					break -- 242
				end -- 242
			end -- 242
			____cond44 = ____cond44 or ____switch44 == "rect" -- 242
			if ____cond44 then -- 242
				do -- 242
					local ____, x, y, w, h, rx = table.unpack(stroke, 1, 6) -- 245
					icon:drawRoundedRect( -- 246
						Rect(x * scale, (goIconSize - y - h) * scale, w * scale, h * scale), -- 246
						rx * scale, -- 247
						Color(0), -- 247
						radius, -- 247
						ink -- 247
					) -- 247
					break -- 248
				end -- 248
			end -- 248
		until true -- 248
	end -- 248
	local tint = Color(color) -- 252
	icon.color3 = tint:toColor3() -- 253
	icon.opacity = tint.opacity -- 254
	return icon -- 255
end -- 219
function ____exports.GoIcon(props) -- 258
	local size = props.size or 20 -- 259
	return React.createElement( -- 260
		"custom-node", -- 260
		{ -- 260
			x = (props.x or 0) + size / 2, -- 260
			y = (props.y or 0) + size / 2, -- 260
			onCreate = function() return ____exports.createGoIcon(props.name, size, props.color) end -- 260
		} -- 260
	) -- 260
end -- 258
return ____exports -- 258