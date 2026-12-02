-- [tsx]: Visual.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayPush = ____lualib.__TS__ArrayPush -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__New = ____lualib.__TS__New -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local ____Dora = require("Dora") -- 3
local Color = ____Dora.Color -- 3
local Content = ____Dora.Content -- 3
local DrawNode = ____Dora.DrawNode -- 3
local json = ____Dora.json -- 3
local Node = ____Dora.Node -- 3
local Size = ____Dora.Size -- 3
local Vec2 = ____Dora.Vec2 -- 3
local View = ____Dora.View -- 3
local ____GoIconPaths = require("Dev.Mobile.GoIconPaths") -- 4
local goIconMeshFile = ____GoIconPaths.goIconMeshFile -- 4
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
local iconMeshes -- 219
local function getIconMesh(name) -- 221
	if not iconMeshes then -- 221
		local meshes, ____error = json.decode(Content:load(goIconMeshFile)) -- 223
		if not meshes then -- 223
			error( -- 224
				__TS__New(Error, "Could not read Go icon outlines: " .. ____error), -- 224
				0 -- 224
			) -- 224
		end -- 224
		iconMeshes = meshes -- 225
	end -- 225
	return iconMeshes[name] -- 227
end -- 221
local function between(a, b, t) -- 232
	return Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t) -- 233
end -- 232
local function drawCornerEdge(icon, insideA, outsideA, insideB, outsideB, alphaA, alphaB, halfPixel) -- 236
	local function section(t, middle) -- 240
		if middle == nil then -- 240
			middle = 0.5 -- 240
		end -- 240
		local inside = between(insideA[1], insideB[1], t) -- 241
		local outside = between(outsideA[1], outsideB[1], t) -- 242
		local function colorAt(coverage) -- 243
			return Color( -- 243
				255, -- 243
				255, -- 243
				255, -- 243
				math.floor(255 * coverage + 0.5) -- 243
			) -- 243
		end -- 243
		return { -- 244
			{inside, insideA[2]}, -- 245
			{ -- 246
				between(outside, inside, 0.75), -- 246
				colorAt(0.75 + 0.75 * (middle - 0.5)) -- 246
			}, -- 246
			{ -- 247
				between(outside, inside, 0.5), -- 247
				colorAt(middle) -- 247
			}, -- 247
			{outside, outsideA[2]} -- 248
		} -- 248
	end -- 240
	local previous = section(0, alphaA) -- 251
	local ____end = section(1, alphaB) -- 252
	local length = previous[3][1]:distance(____end[3][1]) -- 253
	local function connect(next) -- 254
		do -- 254
			local k = 0 -- 255
			while k < 3 do -- 255
				icon:drawVertices({previous[k + 1], next[k + 1], next[k + 1 + 1], previous[k + 1 + 1]}) -- 256
				k = k + 1 -- 255
			end -- 255
		end -- 255
		previous = next -- 258
	end -- 254
	local correctedEnds = (alphaA ~= nil and 1 or 0) + (alphaB ~= nil and 1 or 0) -- 260
	if length > halfPixel * correctedEnds then -- 260
		local t = halfPixel / length -- 262
		if alphaA ~= nil then -- 262
			connect(section(t)) -- 263
		end -- 263
		if alphaB ~= nil then -- 263
			connect(section(1 - t)) -- 264
		end -- 264
	end -- 264
	connect(____end) -- 266
end -- 236
local function drawIconMesh(icon, mesh, size, halfPixel) -- 269
	local scale = size / goIconSize -- 270
	local solid = Color(4294967295) -- 271
	local clear = Color(16777215) -- 272
	local inner = {} -- 273
	local outer = {} -- 274
	local corners = {} -- 275
	do -- 275
		local k = 0 -- 276
		while k < #mesh.corners do -- 276
			corners[mesh.corners[k + 1]] = mesh.corners[k + 1 + 1] / 255 -- 277
			k = k + 2 -- 276
		end -- 276
	end -- 276
	do -- 276
		local i = 0 -- 279
		while i < #mesh.vertices do -- 279
			local x = mesh.vertices[i + 1] * scale -- 280
			local y = size - mesh.vertices[i + 1 + 1] * scale -- 281
			local dx = mesh.vertices[i + 2 + 1] * halfPixel -- 282
			local dy = -mesh.vertices[i + 3 + 1] * halfPixel -- 283
			inner[#inner + 1] = { -- 284
				Vec2(x - dx, y - dy), -- 284
				solid -- 284
			} -- 284
			outer[#outer + 1] = { -- 285
				Vec2(x + dx, y + dy), -- 285
				clear -- 285
			} -- 285
			i = i + 4 -- 279
		end -- 279
	end -- 279
	icon:clear() -- 287
	do -- 287
		local i = 0 -- 288
		while i < #mesh.indices do -- 288
			icon:drawVertices({inner[mesh.indices[i + 1] + 1], inner[mesh.indices[i + 1 + 1] + 1], inner[mesh.indices[i + 2 + 1] + 1]}) -- 289
			i = i + 3 -- 288
		end -- 288
	end -- 288
	local start = 0 -- 292
	for ____, count in ipairs(mesh.rings) do -- 293
		local ____end = start + count -- 294
		do -- 294
			local i = start -- 295
			while i < ____end do -- 295
				local next = i + 1 == ____end and start or i + 1 -- 296
				if corners[i] ~= nil or corners[next] ~= nil then -- 296
					drawCornerEdge( -- 298
						icon, -- 298
						inner[i + 1], -- 298
						outer[i + 1], -- 298
						inner[next + 1], -- 298
						outer[next + 1], -- 298
						corners[i], -- 298
						corners[next], -- 298
						halfPixel -- 298
					) -- 298
				else -- 298
					icon:drawVertices({inner[i + 1], inner[next + 1], outer[next + 1], outer[i + 1]}) -- 300
				end -- 300
				i = i + 1 -- 295
			end -- 295
		end -- 295
		start = ____end -- 303
	end -- 303
end -- 269
--- Render tintable, antialiased Lucide geometry in normal scene order.
function ____exports.createGoIcon(name, size, color) -- 308
	if color == nil then -- 308
		color = goTheme.buttonText -- 308
	end -- 308
	local icon = DrawNode() -- 309
	icon.size = Size(size, size) -- 310
	local tint = Color(color) -- 311
	icon.color3 = tint:toColor3() -- 312
	icon.opacity = tint.opacity -- 313
	local mesh = getIconMesh(name) -- 315
	local lastHalfPixel = 0 -- 316
	local beforeDraw = Node() -- 318
	icon:addChild(beforeDraw, -1) -- 319
	beforeDraw:onRender(function() -- 320
		local origin = icon:convertToWorldSpace(Vec2.zero) -- 321
		local pixelsPerUnit = origin:distance(icon:convertToWorldSpace(Vec2(1, 0))) * View.scale -- 322
		if pixelsPerUnit > 0 then -- 322
			local halfPixel = math.min(0.5 / pixelsPerUnit, size / goIconSize) -- 324
			if math.abs(halfPixel - lastHalfPixel) > halfPixel * 0.1 then -- 324
				lastHalfPixel = halfPixel -- 327
				drawIconMesh(icon, mesh, size, halfPixel) -- 328
			end -- 328
		end -- 328
		return false -- 331
	end) -- 320
	return icon -- 333
end -- 308
function ____exports.GoIcon(props) -- 336
	local size = props.size or 20 -- 337
	return React.createElement( -- 338
		"custom-node", -- 338
		{ -- 338
			x = (props.x or 0) + size / 2, -- 338
			y = (props.y or 0) + size / 2, -- 338
			onCreate = function() return ____exports.createGoIcon(props.name, size, props.color) end -- 338
		} -- 338
	) -- 338
end -- 336
return ____exports -- 336