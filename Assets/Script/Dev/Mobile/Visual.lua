-- [tsx]: Visual.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayPush = ____lualib.__TS__ArrayPush -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local ____Dora = require("Dora") -- 3
local Color = ____Dora.Color -- 3
local DrawNode = ____Dora.DrawNode -- 3
local Node = ____Dora.Node -- 3
local Size = ____Dora.Size -- 3
local Vec2 = ____Dora.Vec2 -- 3
local View = ____Dora.View -- 3
local ____GoIconPaths = require("Dev.Mobile.GoIconPaths") -- 4
local goIconMeshes = ____GoIconPaths.goIconMeshes -- 4
local goIconSize = ____GoIconPaths.goIconSize -- 4
local nvg = require("nvg") -- 6
--- NanoVG surface following Dora-Example/UIX's PaintNode + roundedPanel pattern.
function ____exports.RoundedSurface(props) -- 26
	local function onCreate() -- 27
		local node = Node() -- 28
		node.anchor = Vec2.zero -- 29
		node.size = Size(props.width, props.height) -- 30
		node:onRender(function() -- 31
			nvg.Save() -- 32
			nvg.ApplyTransform(node) -- 33
			local radius = math.max( -- 34
				0, -- 34
				math.min(props.radius, props.width / 2, props.height / 2) -- 34
			) -- 34
			if props.shadow then -- 34
				nvg.BeginPath() -- 36
				nvg.RoundedRect( -- 37
					2, -- 37
					-3, -- 37
					props.width, -- 37
					props.height, -- 37
					radius -- 37
				) -- 37
				nvg.FillColor(Color(1375731712)) -- 38
				nvg.Fill() -- 39
			end -- 39
			nvg.BeginPath() -- 41
			nvg.RoundedRect( -- 42
				0, -- 42
				0, -- 42
				props.width, -- 42
				props.height, -- 42
				radius -- 42
			) -- 42
			if props.topColor ~= nil and props.bottomColor ~= nil then -- 42
				nvg.FillPaint(nvg.LinearGradient( -- 44
					0, -- 44
					props.height, -- 44
					0, -- 44
					0, -- 44
					Color(props.topColor), -- 44
					Color(props.bottomColor) -- 44
				)) -- 44
			else -- 44
				nvg.FillColor(Color(props.fillColor or 4294967295)) -- 46
			end -- 46
			nvg.Fill() -- 48
			local borderWidth = props.borderWidth or 0 -- 49
			if borderWidth > 0 then -- 49
				nvg.BeginPath() -- 51
				nvg.RoundedRect( -- 52
					borderWidth / 2, -- 53
					borderWidth / 2, -- 54
					props.width - borderWidth, -- 55
					props.height - borderWidth, -- 56
					math.max(0, radius - borderWidth / 2) -- 57
				) -- 57
				nvg.StrokeWidth(borderWidth) -- 59
				nvg.StrokeColor(Color(props.borderColor or 4294967295)) -- 60
				nvg.Stroke() -- 61
			end -- 61
			nvg.Restore() -- 63
			return false -- 64
		end) -- 31
		return node -- 66
	end -- 27
	return React.createElement("custom-node", { -- 68
		x = props.x or 0, -- 68
		y = props.y or 0, -- 68
		width = props.width, -- 68
		height = props.height, -- 68
		opacity = props.opacity or 1, -- 68
		renderOrder = props.renderOrder, -- 68
		onCreate = onCreate -- 68
	}) -- 68
end -- 26
function ____exports.VerticalGradient(props) -- 81
	local function onCreate() -- 82
		local node = Node() -- 83
		node.anchor = Vec2.zero -- 84
		node.size = Size(props.width, props.height) -- 85
		node:onRender(function() -- 86
			nvg.Save() -- 87
			nvg.ApplyTransform(node) -- 88
			nvg.BeginPath() -- 89
			nvg.Rect(0, 0, props.width, props.height) -- 90
			nvg.FillPaint(nvg.LinearGradient( -- 91
				0, -- 91
				props.height, -- 91
				0, -- 91
				0, -- 91
				Color(props.topColor), -- 91
				Color(props.bottomColor) -- 91
			)) -- 91
			nvg.Fill() -- 92
			nvg.Restore() -- 93
			return false -- 94
		end) -- 86
		return node -- 96
	end -- 82
	return React.createElement("custom-node", { -- 98
		x = props.x or 0, -- 98
		y = props.y or 0, -- 98
		width = props.width, -- 98
		height = props.height, -- 98
		onCreate = onCreate -- 98
	}) -- 98
end -- 81
function ____exports.roundedRectVerts(width, height, radius, bottomRadius) -- 101
	if bottomRadius == nil then -- 101
		bottomRadius = radius -- 101
	end -- 101
	local r = math.max( -- 102
		0, -- 102
		math.min(radius, width / 2, height / 2) -- 102
	) -- 102
	local b = math.max( -- 103
		0, -- 103
		math.min(bottomRadius, width / 2, height / 2) -- 103
	) -- 103
	local verts = {} -- 104
	local corners = {{x = width - b, y = b, r = b, start = -math.pi / 2}, {x = width - r, y = height - r, r = r, start = 0}, {x = r, y = height - r, r = r, start = math.pi / 2}, {x = b, y = b, r = b, start = math.pi}} -- 105
	for ____, corner in ipairs(corners) do -- 111
		do -- 111
			local step = 0 -- 112
			while step <= 12 do -- 112
				local angle = corner.start + step * math.pi / 24 -- 113
				verts[#verts + 1] = Vec2( -- 114
					corner.x + math.cos(angle) * corner.r, -- 114
					corner.y + math.sin(angle) * corner.r -- 114
				) -- 114
				step = step + 1 -- 112
			end -- 112
		end -- 112
	end -- 112
	return verts -- 117
end -- 101
--- Stencil-only rounded path for clipping sprites and other scene nodes.
function ____exports.RoundedStencil(props) -- 121
	return React.createElement( -- 122
		"draw-node", -- 122
		nil, -- 122
		React.createElement( -- 122
			"polygon-shape", -- 122
			{ -- 122
				verts = ____exports.roundedRectVerts(props.width, props.height, props.radius), -- 122
				fillColor = 4294967295 -- 122
			} -- 122
		) -- 122
	) -- 122
end -- 121
--- Ordered surfaces with a subpixel alpha fringe instead of hard polygon strokes.
function ____exports.SceneSurface(props) -- 130
	local w = props.width -- 131
	local h = props.height -- 132
	local top = Color(props.topColor or props.fillColor or 4294967295) -- 133
	local bottom = Color(props.bottomColor or props.fillColor or 4294967295) -- 134
	local function shade(y) -- 135
		local t = math.max( -- 136
			0, -- 136
			math.min( -- 136
				1, -- 136
				y / math.max(1, h) -- 136
			) -- 136
		) -- 136
		return math.floor(bottom.a + (top.a - bottom.a) * t) * 16777216 + math.floor(bottom.r + (top.r - bottom.r) * t) * 65536 + math.floor(bottom.g + (top.g - bottom.g) * t) * 256 + math.floor(bottom.b + (top.b - bottom.b) * t) -- 137
	end -- 135
	local function faded(c, alpha) -- 144
		return math.floor(Color(c).a * alpha) * 16777216 + c % 16777216 -- 144
	end -- 144
	local function loop(inset) -- 145
		return __TS__ArrayMap( -- 146
			____exports.roundedRectVerts( -- 146
				math.max(0, w - 2 * inset), -- 147
				math.max(0, h - 2 * inset), -- 148
				math.max(0, props.radius - inset), -- 149
				math.max(0, (props.bottomRadius or props.radius) - inset) -- 150
			), -- 150
			function(____, p) return Vec2(p.x + inset, p.y + inset) end -- 151
		) -- 151
	end -- 145
	local triangles = {} -- 152
	local function ring(outer, inner, outerColor, innerColor) -- 153
		local a = loop(outer) -- 154
		local b = loop(inner) -- 155
		do -- 155
			local i = 0 -- 156
			while i < #a do -- 156
				local j = (i + 1) % #a -- 157
				__TS__ArrayPush( -- 158
					triangles, -- 158
					{ -- 159
						a[i + 1], -- 159
						outerColor(a[i + 1].y) -- 159
					}, -- 159
					{ -- 160
						a[j + 1], -- 160
						outerColor(a[j + 1].y) -- 160
					}, -- 160
					{ -- 161
						b[i + 1], -- 161
						innerColor(b[i + 1].y) -- 161
					}, -- 161
					{ -- 162
						a[j + 1], -- 162
						outerColor(a[j + 1].y) -- 162
					}, -- 162
					{ -- 163
						b[j + 1], -- 163
						innerColor(b[j + 1].y) -- 163
					}, -- 163
					{ -- 164
						b[i + 1], -- 164
						innerColor(b[i + 1].y) -- 164
					} -- 164
				) -- 164
				i = i + 1 -- 156
			end -- 156
		end -- 156
	end -- 153
	local edge = 0.6 -- 168
	local inner = loop(edge) -- 169
	do -- 169
		local i = 0 -- 170
		while i < #inner do -- 170
			local a = inner[i + 1] -- 171
			local b = inner[(i + 1) % #inner + 1] -- 172
			__TS__ArrayPush( -- 173
				triangles, -- 173
				{ -- 173
					Vec2(w / 2, h / 2), -- 173
					shade(h / 2) -- 173
				}, -- 173
				{ -- 173
					a, -- 173
					shade(a.y) -- 173
				}, -- 173
				{ -- 173
					b, -- 173
					shade(b.y) -- 173
				} -- 173
			) -- 173
			i = i + 1 -- 170
		end -- 170
	end -- 170
	ring( -- 175
		-0.2, -- 175
		edge, -- 175
		function(y) return faded( -- 175
			shade(y), -- 175
			0 -- 175
		) end, -- 175
		shade -- 175
	) -- 175
	local border = props.borderWidth or 0 -- 176
	local ink = props.borderColor or 4294967295 -- 177
	if border > 0 then -- 177
		ring( -- 179
			-0.25, -- 179
			0.4, -- 181
			function() return faded(ink, 0) end, -- 182
			function() return ink end -- 183
		) -- 183
		if border > 0.8 then -- 183
			ring( -- 186
				0.4, -- 187
				border - 0.4, -- 188
				function() return ink end, -- 189
				function() return ink end -- 190
			) -- 190
		end -- 190
		ring( -- 192
			math.max(0.4, border - 0.4), -- 193
			border + 0.25, -- 194
			function() return ink end, -- 195
			function() return faded(ink, 0) end -- 196
		) -- 196
	end -- 196
	local faces = {} -- 199
	do -- 199
		local i = 0 -- 200
		while i < #triangles do -- 200
			faces[#faces + 1] = __TS__ArraySlice(triangles, i, i + 3) -- 200
			i = i + 3 -- 200
		end -- 200
	end -- 200
	return React.createElement( -- 201
		"node", -- 201
		{x = props.x or 0, y = props.y or 0, opacity = props.opacity or 1, renderOrder = props.renderOrder}, -- 201
		props.shadow and __TS__ArrayMap( -- 203
			{ -- 204
				5, -- 204
				4, -- 204
				3, -- 204
				2, -- 204
				1 -- 204
			}, -- 204
			function(____, i) return React.createElement( -- 204
				"draw-node", -- 204
				{x = 0, y = -2}, -- 204
				React.createElement( -- 204
					"polygon-shape", -- 204
					{ -- 204
						verts = loop(-i), -- 204
						fillColor = 37438767 -- 204
					} -- 204
				) -- 204
			) end -- 204
		) or nil, -- 204
		React.createElement( -- 204
			"draw-node", -- 204
			nil, -- 204
			__TS__ArrayMap( -- 211
				faces, -- 211
				function(____, face) return React.createElement("verts-shape", {verts = face}) end -- 211
			) -- 211
		) -- 211
	) -- 211
end -- 130
local function between(a, b, t) -- 221
	return Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t) -- 222
end -- 221
local function drawCornerEdge(icon, insideA, outsideA, insideB, outsideB, alphaA, alphaB, halfPixel) -- 225
	local function section(t, middle) -- 229
		if middle == nil then -- 229
			middle = 0.5 -- 229
		end -- 229
		local inside = between(insideA[1], insideB[1], t) -- 230
		local outside = between(outsideA[1], outsideB[1], t) -- 231
		local function colorAt(coverage) -- 232
			return Color( -- 232
				255, -- 232
				255, -- 232
				255, -- 232
				math.floor(255 * coverage + 0.5) -- 232
			) -- 232
		end -- 232
		return { -- 233
			{inside, insideA[2]}, -- 234
			{ -- 235
				between(outside, inside, 0.75), -- 235
				colorAt(0.75 + 0.75 * (middle - 0.5)) -- 235
			}, -- 235
			{ -- 236
				between(outside, inside, 0.5), -- 236
				colorAt(middle) -- 236
			}, -- 236
			{outside, outsideA[2]} -- 237
		} -- 237
	end -- 229
	local previous = section(0, alphaA) -- 240
	local ____end = section(1, alphaB) -- 241
	local length = previous[3][1]:distance(____end[3][1]) -- 242
	local function connect(next) -- 243
		do -- 243
			local k = 0 -- 244
			while k < 3 do -- 244
				icon:drawVertices({previous[k + 1], next[k + 1], next[k + 1 + 1], previous[k + 1 + 1]}) -- 245
				k = k + 1 -- 244
			end -- 244
		end -- 244
		previous = next -- 247
	end -- 243
	local correctedEnds = (alphaA ~= nil and 1 or 0) + (alphaB ~= nil and 1 or 0) -- 249
	if length > halfPixel * correctedEnds then -- 249
		local t = halfPixel / length -- 251
		if alphaA ~= nil then -- 251
			connect(section(t)) -- 252
		end -- 252
		if alphaB ~= nil then -- 252
			connect(section(1 - t)) -- 253
		end -- 253
	end -- 253
	connect(____end) -- 255
end -- 225
local function drawIconMesh(icon, mesh, size, halfPixel) -- 258
	local scale = size / goIconSize -- 259
	local solid = Color(4294967295) -- 260
	local clear = Color(16777215) -- 261
	local inner = {} -- 262
	local outer = {} -- 263
	local corners = {} -- 264
	do -- 264
		local k = 0 -- 265
		while k < #mesh.corners do -- 265
			corners[mesh.corners[k + 1]] = mesh.corners[k + 1 + 1] / 255 -- 266
			k = k + 2 -- 265
		end -- 265
	end -- 265
	do -- 265
		local i = 0 -- 268
		while i < #mesh.vertices do -- 268
			local x = mesh.vertices[i + 1] * scale -- 269
			local y = size - mesh.vertices[i + 1 + 1] * scale -- 270
			local dx = mesh.vertices[i + 2 + 1] * halfPixel -- 271
			local dy = -mesh.vertices[i + 3 + 1] * halfPixel -- 272
			inner[#inner + 1] = { -- 273
				Vec2(x - dx, y - dy), -- 273
				solid -- 273
			} -- 273
			outer[#outer + 1] = { -- 274
				Vec2(x + dx, y + dy), -- 274
				clear -- 274
			} -- 274
			i = i + 4 -- 268
		end -- 268
	end -- 268
	icon:clear() -- 276
	do -- 276
		local i = 0 -- 277
		while i < #mesh.indices do -- 277
			icon:drawVertices({inner[mesh.indices[i + 1] + 1], inner[mesh.indices[i + 1 + 1] + 1], inner[mesh.indices[i + 2 + 1] + 1]}) -- 278
			i = i + 3 -- 277
		end -- 277
	end -- 277
	local start = 0 -- 281
	for ____, count in ipairs(mesh.rings) do -- 282
		local ____end = start + count -- 283
		do -- 283
			local i = start -- 284
			while i < ____end do -- 284
				local next = i + 1 == ____end and start or i + 1 -- 285
				if corners[i] ~= nil or corners[next] ~= nil then -- 285
					drawCornerEdge( -- 287
						icon, -- 287
						inner[i + 1], -- 287
						outer[i + 1], -- 287
						inner[next + 1], -- 287
						outer[next + 1], -- 287
						corners[i], -- 287
						corners[next], -- 287
						halfPixel -- 287
					) -- 287
				else -- 287
					icon:drawVertices({inner[i + 1], inner[next + 1], outer[next + 1], outer[i + 1]}) -- 289
				end -- 289
				i = i + 1 -- 284
			end -- 284
		end -- 284
		start = ____end -- 292
	end -- 292
end -- 258
--- Render tintable, antialiased Lucide geometry in normal scene order.
function ____exports.createGoIcon(name, size, color) -- 297
	if color == nil then -- 297
		color = goTheme.buttonText -- 297
	end -- 297
	local icon = DrawNode() -- 298
	icon.size = Size(size, size) -- 299
	local tint = Color(color) -- 300
	icon.color3 = tint:toColor3() -- 301
	icon.opacity = tint.opacity -- 302
	local mesh = goIconMeshes[name] -- 304
	local lastHalfPixel = 0 -- 305
	local beforeDraw = Node() -- 307
	icon:addChild(beforeDraw, -1) -- 308
	beforeDraw:onRender(function() -- 309
		local origin = icon:convertToWorldSpace(Vec2.zero) -- 310
		local pixelsPerUnit = origin:distance(icon:convertToWorldSpace(Vec2(1, 0))) * View.scale -- 311
		if pixelsPerUnit > 0 then -- 311
			local halfPixel = math.min(0.5 / pixelsPerUnit, size / goIconSize) -- 313
			if math.abs(halfPixel - lastHalfPixel) > halfPixel * 0.1 then -- 313
				lastHalfPixel = halfPixel -- 316
				drawIconMesh(icon, mesh, size, halfPixel) -- 317
			end -- 317
		end -- 317
		return false -- 320
	end) -- 309
	return icon -- 322
end -- 297
function ____exports.GoIcon(props) -- 325
	local size = props.size or 20 -- 326
	return React.createElement( -- 327
		"custom-node", -- 327
		{ -- 327
			x = (props.x or 0) + size / 2, -- 327
			y = (props.y or 0) + size / 2, -- 327
			onCreate = function() return ____exports.createGoIcon(props.name, size, props.color) end -- 327
		} -- 327
	) -- 327
end -- 325
return ____exports -- 325