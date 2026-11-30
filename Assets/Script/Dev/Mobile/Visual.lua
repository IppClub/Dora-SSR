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
local Node = ____Dora.Node -- 2
local Size = ____Dora.Size -- 2
local Vec2 = ____Dora.Vec2 -- 2
local nvg = require("nvg") -- 3
--- NanoVG surface following Dora-Example/UIX's PaintNode + roundedPanel pattern.
function ____exports.RoundedSurface(props) -- 23
	local function onCreate() -- 24
		local node = Node() -- 25
		node.anchor = Vec2.zero -- 26
		node.size = Size(props.width, props.height) -- 27
		node:onRender(function() -- 28
			nvg.Save() -- 29
			nvg.ApplyTransform(node) -- 30
			local radius = math.max( -- 31
				0, -- 31
				math.min(props.radius, props.width / 2, props.height / 2) -- 31
			) -- 31
			if props.shadow then -- 31
				nvg.BeginPath() -- 33
				nvg.RoundedRect( -- 34
					2, -- 34
					-3, -- 34
					props.width, -- 34
					props.height, -- 34
					radius -- 34
				) -- 34
				nvg.FillColor(Color(1375731712)) -- 35
				nvg.Fill() -- 36
			end -- 36
			nvg.BeginPath() -- 38
			nvg.RoundedRect( -- 39
				0, -- 39
				0, -- 39
				props.width, -- 39
				props.height, -- 39
				radius -- 39
			) -- 39
			if props.topColor ~= nil and props.bottomColor ~= nil then -- 39
				nvg.FillPaint(nvg.LinearGradient( -- 41
					0, -- 41
					props.height, -- 41
					0, -- 41
					0, -- 41
					Color(props.topColor), -- 41
					Color(props.bottomColor) -- 41
				)) -- 41
			else -- 41
				nvg.FillColor(Color(props.fillColor or 4294967295)) -- 43
			end -- 43
			nvg.Fill() -- 45
			local borderWidth = props.borderWidth or 0 -- 46
			if borderWidth > 0 then -- 46
				nvg.BeginPath() -- 48
				nvg.RoundedRect( -- 49
					borderWidth / 2, -- 50
					borderWidth / 2, -- 51
					props.width - borderWidth, -- 52
					props.height - borderWidth, -- 53
					math.max(0, radius - borderWidth / 2) -- 54
				) -- 54
				nvg.StrokeWidth(borderWidth) -- 56
				nvg.StrokeColor(Color(props.borderColor or 4294967295)) -- 57
				nvg.Stroke() -- 58
			end -- 58
			nvg.Restore() -- 60
			return false -- 61
		end) -- 28
		return node -- 63
	end -- 24
	return React.createElement("custom-node", { -- 65
		x = props.x or 0, -- 65
		y = props.y or 0, -- 65
		width = props.width, -- 65
		height = props.height, -- 65
		opacity = props.opacity or 1, -- 65
		renderOrder = props.renderOrder, -- 65
		onCreate = onCreate -- 65
	}) -- 65
end -- 23
function ____exports.VerticalGradient(props) -- 78
	local function onCreate() -- 79
		local node = Node() -- 80
		node.anchor = Vec2.zero -- 81
		node.size = Size(props.width, props.height) -- 82
		node:onRender(function() -- 83
			nvg.Save() -- 84
			nvg.ApplyTransform(node) -- 85
			nvg.BeginPath() -- 86
			nvg.Rect(0, 0, props.width, props.height) -- 87
			nvg.FillPaint(nvg.LinearGradient( -- 88
				0, -- 88
				props.height, -- 88
				0, -- 88
				0, -- 88
				Color(props.topColor), -- 88
				Color(props.bottomColor) -- 88
			)) -- 88
			nvg.Fill() -- 89
			nvg.Restore() -- 90
			return false -- 91
		end) -- 83
		return node -- 93
	end -- 79
	return React.createElement("custom-node", { -- 95
		x = props.x or 0, -- 95
		y = props.y or 0, -- 95
		width = props.width, -- 95
		height = props.height, -- 95
		onCreate = onCreate -- 95
	}) -- 95
end -- 78
function ____exports.roundedRectVerts(width, height, radius, bottomRadius) -- 98
	if bottomRadius == nil then -- 98
		bottomRadius = radius -- 98
	end -- 98
	local r = math.max( -- 99
		0, -- 99
		math.min(radius, width / 2, height / 2) -- 99
	) -- 99
	local b = math.max( -- 100
		0, -- 100
		math.min(bottomRadius, width / 2, height / 2) -- 100
	) -- 100
	local verts = {} -- 101
	local corners = {{x = width - b, y = b, r = b, start = -math.pi / 2}, {x = width - r, y = height - r, r = r, start = 0}, {x = r, y = height - r, r = r, start = math.pi / 2}, {x = b, y = b, r = b, start = math.pi}} -- 102
	for ____, corner in ipairs(corners) do -- 108
		do -- 108
			local step = 0 -- 109
			while step <= 12 do -- 109
				local angle = corner.start + step * math.pi / 24 -- 110
				verts[#verts + 1] = Vec2( -- 111
					corner.x + math.cos(angle) * corner.r, -- 111
					corner.y + math.sin(angle) * corner.r -- 111
				) -- 111
				step = step + 1 -- 109
			end -- 109
		end -- 109
	end -- 109
	return verts -- 114
end -- 98
--- Stencil-only rounded path for clipping sprites and other scene nodes.
function ____exports.RoundedStencil(props) -- 118
	return React.createElement( -- 119
		"draw-node", -- 119
		nil, -- 119
		React.createElement( -- 119
			"polygon-shape", -- 119
			{ -- 119
				verts = ____exports.roundedRectVerts(props.width, props.height, props.radius), -- 119
				fillColor = 4294967295 -- 119
			} -- 119
		) -- 119
	) -- 119
end -- 118
--- Ordered surfaces with a subpixel alpha fringe instead of hard polygon strokes.
function ____exports.SceneSurface(props) -- 127
	local w = props.width -- 128
	local h = props.height -- 129
	local top = Color(props.topColor or props.fillColor or 4294967295) -- 130
	local bottom = Color(props.bottomColor or props.fillColor or 4294967295) -- 131
	local function shade(y) -- 132
		local t = math.max( -- 133
			0, -- 133
			math.min( -- 133
				1, -- 133
				y / math.max(1, h) -- 133
			) -- 133
		) -- 133
		return math.floor(bottom.a + (top.a - bottom.a) * t) * 16777216 + math.floor(bottom.r + (top.r - bottom.r) * t) * 65536 + math.floor(bottom.g + (top.g - bottom.g) * t) * 256 + math.floor(bottom.b + (top.b - bottom.b) * t) -- 134
	end -- 132
	local function faded(c, alpha) -- 141
		return math.floor(Color(c).a * alpha) * 16777216 + c % 16777216 -- 141
	end -- 141
	local function loop(inset) -- 142
		return __TS__ArrayMap( -- 143
			____exports.roundedRectVerts( -- 143
				math.max(0, w - 2 * inset), -- 144
				math.max(0, h - 2 * inset), -- 145
				math.max(0, props.radius - inset), -- 146
				math.max(0, (props.bottomRadius or props.radius) - inset) -- 147
			), -- 147
			function(____, p) return Vec2(p.x + inset, p.y + inset) end -- 148
		) -- 148
	end -- 142
	local triangles = {} -- 149
	local function ring(outer, inner, outerColor, innerColor) -- 150
		local a = loop(outer) -- 151
		local b = loop(inner) -- 152
		do -- 152
			local i = 0 -- 153
			while i < #a do -- 153
				local j = (i + 1) % #a -- 154
				__TS__ArrayPush( -- 155
					triangles, -- 155
					{ -- 156
						a[i + 1], -- 156
						outerColor(a[i + 1].y) -- 156
					}, -- 156
					{ -- 157
						a[j + 1], -- 157
						outerColor(a[j + 1].y) -- 157
					}, -- 157
					{ -- 158
						b[i + 1], -- 158
						innerColor(b[i + 1].y) -- 158
					}, -- 158
					{ -- 159
						a[j + 1], -- 159
						outerColor(a[j + 1].y) -- 159
					}, -- 159
					{ -- 160
						b[j + 1], -- 160
						innerColor(b[j + 1].y) -- 160
					}, -- 160
					{ -- 161
						b[i + 1], -- 161
						innerColor(b[i + 1].y) -- 161
					} -- 161
				) -- 161
				i = i + 1 -- 153
			end -- 153
		end -- 153
	end -- 150
	local edge = 0.6 -- 165
	local inner = loop(edge) -- 166
	do -- 166
		local i = 0 -- 167
		while i < #inner do -- 167
			local a = inner[i + 1] -- 168
			local b = inner[(i + 1) % #inner + 1] -- 169
			__TS__ArrayPush( -- 170
				triangles, -- 170
				{ -- 170
					Vec2(w / 2, h / 2), -- 170
					shade(h / 2) -- 170
				}, -- 170
				{ -- 170
					a, -- 170
					shade(a.y) -- 170
				}, -- 170
				{ -- 170
					b, -- 170
					shade(b.y) -- 170
				} -- 170
			) -- 170
			i = i + 1 -- 167
		end -- 167
	end -- 167
	ring( -- 172
		-0.2, -- 172
		edge, -- 172
		function(y) return faded( -- 172
			shade(y), -- 172
			0 -- 172
		) end, -- 172
		shade -- 172
	) -- 172
	local border = props.borderWidth or 0 -- 173
	local ink = props.borderColor or 4294967295 -- 174
	if border > 0 then -- 174
		ring( -- 176
			-0.25, -- 176
			0.4, -- 178
			function() return faded(ink, 0) end, -- 179
			function() return ink end -- 180
		) -- 180
		if border > 0.8 then -- 180
			ring( -- 183
				0.4, -- 184
				border - 0.4, -- 185
				function() return ink end, -- 186
				function() return ink end -- 187
			) -- 187
		end -- 187
		ring( -- 189
			math.max(0.4, border - 0.4), -- 190
			border + 0.25, -- 191
			function() return ink end, -- 192
			function() return faded(ink, 0) end -- 193
		) -- 193
	end -- 193
	local faces = {} -- 196
	do -- 196
		local i = 0 -- 197
		while i < #triangles do -- 197
			faces[#faces + 1] = __TS__ArraySlice(triangles, i, i + 3) -- 197
			i = i + 3 -- 197
		end -- 197
	end -- 197
	return React.createElement( -- 198
		"node", -- 198
		{x = props.x or 0, y = props.y or 0, opacity = props.opacity or 1, renderOrder = props.renderOrder}, -- 198
		props.shadow and __TS__ArrayMap( -- 200
			{ -- 201
				5, -- 201
				4, -- 201
				3, -- 201
				2, -- 201
				1 -- 201
			}, -- 201
			function(____, i) return React.createElement( -- 201
				"draw-node", -- 201
				{x = 0, y = -2}, -- 201
				React.createElement( -- 201
					"polygon-shape", -- 201
					{ -- 201
						verts = loop(-i), -- 201
						fillColor = 37438767 -- 201
					} -- 201
				) -- 201
			) end -- 201
		) or nil, -- 201
		React.createElement( -- 201
			"draw-node", -- 201
			nil, -- 201
			__TS__ArrayMap( -- 208
				faces, -- 208
				function(____, face) return React.createElement("verts-shape", {verts = face}) end -- 208
			) -- 208
		) -- 208
	) -- 208
end -- 127
function ____exports.GoIcon(props) -- 239
	local size = props.size or 20 -- 240
	local color = props.color or 4284178772 -- 241
	return React.createElement( -- 242
		"sprite", -- 242
		{ -- 242
			file = ("Image/GoUI/icon-" .. props.name) .. ".png", -- 242
			x = (props.x or 0) + size / 2, -- 242
			y = (props.y or 0) + size / 2, -- 242
			scaleX = size / 72, -- 242
			scaleY = size / 72, -- 242
			color3 = color % 16777216, -- 242
			opacity = math.floor(color / 16777216) / 255 -- 242
		} -- 242
	) -- 242
end -- 239
return ____exports -- 239