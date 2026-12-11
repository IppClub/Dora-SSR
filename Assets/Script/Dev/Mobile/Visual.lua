-- [tsx]: Visual.tsx
local ____lualib = require("lualib_bundle") -- 1
local Map = ____lualib.Map -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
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
	if props.topColor == props.bottomColor then -- 81
		return React.createElement( -- 83
			"draw-node", -- 83
			{x = props.x or 0, y = props.y or 0, anchorX = 0, anchorY = 0}, -- 83
			React.createElement("rect-shape", { -- 83
				centerX = props.width / 2, -- 83
				centerY = props.height / 2, -- 83
				width = props.width, -- 83
				height = props.height, -- 83
				fillColor = props.topColor -- 83
			}) -- 83
		) -- 83
	end -- 83
	local function onCreate() -- 87
		local node = Node() -- 88
		node.anchor = Vec2.zero -- 89
		node.size = Size(props.width, props.height) -- 90
		node:onRender(function() -- 91
			nvg.Save() -- 92
			nvg.ApplyTransform(node) -- 93
			nvg.BeginPath() -- 94
			nvg.Rect(0, 0, props.width, props.height) -- 95
			nvg.FillPaint(nvg.LinearGradient( -- 96
				0, -- 96
				props.height, -- 96
				0, -- 96
				0, -- 96
				Color(props.topColor), -- 96
				Color(props.bottomColor) -- 96
			)) -- 96
			nvg.Fill() -- 97
			nvg.Restore() -- 98
			return false -- 99
		end) -- 91
		return node -- 101
	end -- 87
	return React.createElement("custom-node", { -- 103
		x = props.x or 0, -- 103
		y = props.y or 0, -- 103
		width = props.width, -- 103
		height = props.height, -- 103
		onCreate = onCreate -- 103
	}) -- 103
end -- 81
function ____exports.roundedRectVerts(width, height, radius, bottomRadius) -- 106
	if bottomRadius == nil then -- 106
		bottomRadius = radius -- 106
	end -- 106
	local r = math.max( -- 107
		0, -- 107
		math.min(radius, width / 2, height / 2) -- 107
	) -- 107
	local b = math.max( -- 108
		0, -- 108
		math.min(bottomRadius, width / 2, height / 2) -- 108
	) -- 108
	local verts = {} -- 109
	local corners = {{x = width - b, y = b, r = b, start = -math.pi / 2}, {x = width - r, y = height - r, r = r, start = 0}, {x = r, y = height - r, r = r, start = math.pi / 2}, {x = b, y = b, r = b, start = math.pi}} -- 110
	for ____, corner in ipairs(corners) do -- 116
		do -- 116
			local step = 0 -- 117
			while step <= 12 do -- 117
				local angle = corner.start + step * math.pi / 24 -- 118
				verts[#verts + 1] = Vec2( -- 119
					corner.x + math.cos(angle) * corner.r, -- 119
					corner.y + math.sin(angle) * corner.r -- 119
				) -- 119
				step = step + 1 -- 117
			end -- 117
		end -- 117
	end -- 117
	return verts -- 122
end -- 106
--- Stencil-only rounded path for clipping sprites and other scene nodes.
function ____exports.RoundedStencil(props) -- 126
	local ____props_0 = props -- 127
	local width = ____props_0.width -- 127
	local height = ____props_0.height -- 127
	local radius = ____props_0.radius -- 127
	local verts = radius == 0 and ({ -- 128
		Vec2(width, 0), -- 129
		Vec2(width, height), -- 129
		Vec2(0, height), -- 129
		Vec2.zero -- 129
	}) or ____exports.roundedRectVerts(width, height, radius) -- 129
	return React.createElement( -- 131
		"draw-node", -- 131
		nil, -- 131
		React.createElement("polygon-shape", {verts = verts, fillColor = 4294967295}) -- 131
	) -- 131
end -- 126
local surfaceMeshes = __TS__New(Map) -- 139
local function buildSurfaceMesh(props) -- 141
	local w = props.width -- 142
	local h = props.height -- 143
	local top = Color(props.topColor or props.fillColor or 4294967295) -- 144
	local bottom = Color(props.bottomColor or props.fillColor or 4294967295) -- 145
	local function shade(y) -- 146
		local t = math.max( -- 147
			0, -- 147
			math.min( -- 147
				1, -- 147
				y / math.max(1, h) -- 147
			) -- 147
		) -- 147
		return math.floor(bottom.a + (top.a - bottom.a) * t) * 16777216 + math.floor(bottom.r + (top.r - bottom.r) * t) * 65536 + math.floor(bottom.g + (top.g - bottom.g) * t) * 256 + math.floor(bottom.b + (top.b - bottom.b) * t) -- 148
	end -- 146
	local function faded(c) -- 155
		return c % 16777216 -- 155
	end -- 155
	local function loop(inset) -- 156
		return __TS__ArrayMap( -- 157
			____exports.roundedRectVerts( -- 157
				math.max(0, w - 2 * inset), -- 158
				math.max(0, h - 2 * inset), -- 159
				math.max(0, props.radius - inset), -- 160
				math.max(0, (props.bottomRadius or props.radius) - inset) -- 161
			), -- 161
			function(____, p) return Vec2(p.x + inset, p.y + inset) end -- 162
		) -- 162
	end -- 156
	local faces = {} -- 163
	local function ring(outer, inner, outerColor, innerColor) -- 164
		local function vertices(points, color) -- 165
			return __TS__ArrayMap( -- 166
				points, -- 166
				function(____, p) return { -- 166
					p, -- 166
					Color(color(p.y)) -- 166
				} end -- 166
			) -- 166
		end -- 165
		local a = vertices( -- 167
			loop(outer), -- 167
			outerColor -- 167
		) -- 167
		local b = vertices( -- 168
			loop(inner), -- 168
			innerColor -- 168
		) -- 168
		do -- 168
			local i = 0 -- 169
			while i < #a do -- 169
				local j = (i + 1) % #a -- 170
				faces[#faces + 1] = {b[i + 1], a[i + 1], a[j + 1], b[j + 1]} -- 172
				i = i + 1 -- 169
			end -- 169
		end -- 169
	end -- 164
	local edge = 0.6 -- 175
	local inner = loop(edge) -- 176
	local fill = {{ -- 177
		Vec2(w / 2, h / 2), -- 177
		Color(shade(h / 2)) -- 177
	}} -- 177
	for ____, p in ipairs(inner) do -- 178
		fill[#fill + 1] = { -- 178
			p, -- 178
			Color(shade(p.y)) -- 178
		} -- 178
	end -- 178
	fill[#fill + 1] = fill[2] -- 179
	faces[#faces + 1] = fill -- 180
	ring( -- 181
		-0.2, -- 181
		edge, -- 181
		function(y) return faded(shade(y)) end, -- 181
		shade -- 181
	) -- 181
	local border = props.borderWidth or 0 -- 182
	local ink = props.borderColor or 4294967295 -- 183
	if border > 0 then -- 183
		ring( -- 185
			-0.25, -- 185
			0.4, -- 187
			function() return faded(ink) end, -- 188
			function() return ink end -- 189
		) -- 189
		if border > 0.8 then -- 189
			ring( -- 192
				0.4, -- 193
				border - 0.4, -- 194
				function() return ink end, -- 195
				function() return ink end -- 196
			) -- 196
		end -- 196
		ring( -- 198
			math.max(0.4, border - 0.4), -- 199
			border + 0.25, -- 200
			function() return ink end, -- 201
			function() return faded(ink) end -- 202
		) -- 202
	end -- 202
	return { -- 205
		faces = faces, -- 205
		shadows = props.shadow and __TS__ArrayMap( -- 205
			{ -- 205
				5, -- 205
				4, -- 205
				3, -- 205
				2, -- 205
				1 -- 205
			}, -- 205
			function(____, i) return loop(-i) end -- 205
		) or ({}) -- 205
	} -- 205
end -- 141
--- Ordered surfaces with a subpixel alpha fringe instead of hard polygon strokes.
function ____exports.SceneSurface(props) -- 209
	local key = table.concat({ -- 210
		props.width, -- 210
		props.height, -- 210
		props.radius, -- 210
		props.bottomRadius or props.radius, -- 210
		props.topColor or props.fillColor or 4294967295, -- 211
		props.bottomColor or props.fillColor or 4294967295, -- 211
		props.borderWidth or 0, -- 212
		props.borderColor or 4294967295, -- 212
		props.shadow and 1 or 0 -- 212
	}, ":") -- 212
	local mesh = surfaceMeshes:get(key) -- 213
	if mesh == nil then -- 213
		mesh = buildSurfaceMesh(props) -- 215
		if surfaceMeshes.size >= 64 then -- 215
			surfaceMeshes:clear() -- 217
		end -- 217
		surfaceMeshes:set(key, mesh) -- 218
	end -- 218
	local ____mesh_1 = mesh -- 220
	local faces = ____mesh_1.faces -- 220
	local shadows = ____mesh_1.shadows -- 220
	return React.createElement( -- 221
		"node", -- 221
		{x = props.x or 0, y = props.y or 0, opacity = props.opacity or 1, renderOrder = props.renderOrder}, -- 221
		__TS__ArrayMap( -- 223
			shadows, -- 223
			function(____, verts) return React.createElement( -- 223
				"draw-node", -- 223
				{y = -2}, -- 223
				React.createElement("polygon-shape", {verts = verts, fillColor = 37438767}) -- 223
			) end -- 223
		), -- 223
		React.createElement( -- 223
			"draw-node", -- 223
			{onMount = function(node) -- 223
				for ____, face in ipairs(faces) do -- 229
					node:drawVertices(face) -- 229
				end -- 229
			end} -- 228
		) -- 228
	) -- 228
end -- 209
local function between(a, b, t) -- 237
	return Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t) -- 238
end -- 237
local function drawCornerEdge(icon, insideA, outsideA, insideB, outsideB, alphaA, alphaB, halfPixel) -- 241
	local function section(t, middle) -- 245
		if middle == nil then -- 245
			middle = 0.5 -- 245
		end -- 245
		local inside = between(insideA[1], insideB[1], t) -- 246
		local outside = between(outsideA[1], outsideB[1], t) -- 247
		local function colorAt(coverage) -- 248
			return Color( -- 248
				255, -- 248
				255, -- 248
				255, -- 248
				math.floor(255 * coverage + 0.5) -- 248
			) -- 248
		end -- 248
		return { -- 249
			{inside, insideA[2]}, -- 250
			{ -- 251
				between(outside, inside, 0.75), -- 251
				colorAt(0.75 + 0.75 * (middle - 0.5)) -- 251
			}, -- 251
			{ -- 252
				between(outside, inside, 0.5), -- 252
				colorAt(middle) -- 252
			}, -- 252
			{outside, outsideA[2]} -- 253
		} -- 253
	end -- 245
	local previous = section(0, alphaA) -- 256
	local ____end = section(1, alphaB) -- 257
	local length = previous[3][1]:distance(____end[3][1]) -- 258
	local function connect(next) -- 259
		do -- 259
			local k = 0 -- 260
			while k < 3 do -- 260
				icon:drawVertices({previous[k + 1], next[k + 1], next[k + 1 + 1], previous[k + 1 + 1]}) -- 261
				k = k + 1 -- 260
			end -- 260
		end -- 260
		previous = next -- 263
	end -- 259
	local correctedEnds = (alphaA ~= nil and 1 or 0) + (alphaB ~= nil and 1 or 0) -- 265
	if length > halfPixel * correctedEnds then -- 265
		local t = halfPixel / length -- 267
		if alphaA ~= nil then -- 267
			connect(section(t)) -- 268
		end -- 268
		if alphaB ~= nil then -- 268
			connect(section(1 - t)) -- 269
		end -- 269
	end -- 269
	connect(____end) -- 271
end -- 241
local function drawIconMesh(icon, mesh, size, halfPixel) -- 274
	local scale = size / goIconSize -- 275
	local solid = Color(4294967295) -- 276
	local clear = Color(16777215) -- 277
	local inner = {} -- 278
	local outer = {} -- 279
	local corners = {} -- 280
	do -- 280
		local k = 0 -- 281
		while k < #mesh.corners do -- 281
			corners[mesh.corners[k + 1]] = mesh.corners[k + 1 + 1] / 255 -- 282
			k = k + 2 -- 281
		end -- 281
	end -- 281
	do -- 281
		local i = 0 -- 284
		while i < #mesh.vertices do -- 284
			local x = mesh.vertices[i + 1] * scale -- 285
			local y = size - mesh.vertices[i + 1 + 1] * scale -- 286
			local dx = mesh.vertices[i + 2 + 1] * halfPixel -- 287
			local dy = -mesh.vertices[i + 3 + 1] * halfPixel -- 288
			inner[#inner + 1] = { -- 289
				Vec2(x - dx, y - dy), -- 289
				solid -- 289
			} -- 289
			outer[#outer + 1] = { -- 290
				Vec2(x + dx, y + dy), -- 290
				clear -- 290
			} -- 290
			i = i + 4 -- 284
		end -- 284
	end -- 284
	icon:clear() -- 292
	do -- 292
		local i = 0 -- 293
		while i < #mesh.indices do -- 293
			icon:drawVertices({inner[mesh.indices[i + 1] + 1], inner[mesh.indices[i + 1 + 1] + 1], inner[mesh.indices[i + 2 + 1] + 1]}) -- 294
			i = i + 3 -- 293
		end -- 293
	end -- 293
	local start = 0 -- 297
	for ____, count in ipairs(mesh.rings) do -- 298
		local ____end = start + count -- 299
		do -- 299
			local i = start -- 300
			while i < ____end do -- 300
				local next = i + 1 == ____end and start or i + 1 -- 301
				if corners[i] ~= nil or corners[next] ~= nil then -- 301
					drawCornerEdge( -- 303
						icon, -- 303
						inner[i + 1], -- 303
						outer[i + 1], -- 303
						inner[next + 1], -- 303
						outer[next + 1], -- 303
						corners[i], -- 303
						corners[next], -- 303
						halfPixel -- 303
					) -- 303
				else -- 303
					icon:drawVertices({inner[i + 1], inner[next + 1], outer[next + 1], outer[i + 1]}) -- 305
				end -- 305
				i = i + 1 -- 300
			end -- 300
		end -- 300
		start = ____end -- 308
	end -- 308
end -- 274
--- Render tintable, antialiased Lucide geometry in normal scene order.
function ____exports.createGoIcon(name, size, color) -- 313
	if color == nil then -- 313
		color = goTheme.buttonText -- 313
	end -- 313
	local icon = DrawNode() -- 314
	icon.size = Size(size, size) -- 315
	local tint = Color(color) -- 316
	icon.color3 = tint:toColor3() -- 317
	icon.opacity = tint.opacity -- 318
	local mesh = goIconMeshes[name] -- 320
	local lastHalfPixel = 0 -- 321
	local beforeDraw = Node() -- 323
	icon:addChild(beforeDraw, -1) -- 324
	beforeDraw:onRender(function() -- 325
		local origin = icon:convertToWorldSpace(Vec2.zero) -- 326
		local pixelsPerUnit = origin:distance(icon:convertToWorldSpace(Vec2(1, 0))) * View.scale -- 327
		if pixelsPerUnit > 0 then -- 327
			local halfPixel = math.min(0.5 / pixelsPerUnit, size / goIconSize) -- 329
			if math.abs(halfPixel - lastHalfPixel) > halfPixel * 0.1 then -- 329
				lastHalfPixel = halfPixel -- 332
				drawIconMesh(icon, mesh, size, halfPixel) -- 333
			end -- 333
		end -- 333
		return false -- 336
	end) -- 325
	return icon -- 338
end -- 313
function ____exports.GoIcon(props) -- 341
	local size = props.size or 20 -- 342
	return React.createElement( -- 343
		"custom-node", -- 343
		{ -- 343
			x = (props.x or 0) + size / 2, -- 343
			y = (props.y or 0) + size / 2, -- 343
			onCreate = function() return ____exports.createGoIcon(props.name, size, props.color) end -- 343
		} -- 343
	) -- 343
end -- 341
return ____exports -- 341