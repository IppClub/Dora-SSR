-- [ts]: TextInput.ts
local ____lualib = require("lualib_bundle") -- 1
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach -- 1
local ____exports = {} -- 1
local ____Surface = require("Dev.Mobile.Surface") -- 1
local paintSurface = ____Surface.paintSurface -- 1
local roundedSurfaceVertices = ____Surface.roundedSurfaceVertices -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local ClipNode = ____Dora.ClipNode -- 2
local Color = ____Dora.Color -- 2
local Color3 = ____Dora.Color3 -- 2
local DrawNode = ____Dora.DrawNode -- 2
local Keyboard = ____Dora.Keyboard -- 2
local Label = ____Dora.Label -- 2
local Node = ____Dora.Node -- 2
local Size = ____Dora.Size -- 2
local sleep = ____Dora.sleep -- 2
local thread = ____Dora.thread -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ____Visual = require("Dev.Mobile.Visual") -- 3
local SceneSurface = ____Visual.SceneSurface -- 3
local ____DoraX = require("DoraX") -- 4
local toNode = ____DoraX.toNode -- 4
local ____Theme = require("Dev.Mobile.Theme") -- 5
local goTheme = ____Theme.goTheme -- 5
____exports.inputLength = function(text) return (utf8.len(text)) or 0 end -- 7
____exports.inputSlice = function(text, start, ____end) -- 8
	if ____end == nil then -- 8
		____end = ____exports.inputLength(text) -- 8
	end -- 8
	local first = utf8.offset(text, start + 1) or #text + 1 -- 9
	local last = (utf8.offset(text, ____end + 1) or #text + 1) - 1 -- 10
	return string.sub(text, first, last) -- 11
end -- 8
____exports.insertInputText = function(text, at, inserted) return (____exports.inputSlice(text, 0, at) .. inserted) .. ____exports.inputSlice(text, at) end -- 13
function ____exports.layoutInput(text, width, advance) -- 17
	local x = 0 -- 18
	local row = 0 -- 19
	local stops = {{x = 0, row = 0}} -- 20
	local display = {} -- 21
	for ____, code in utf8.codes(text) do -- 22
		local char = utf8.char(code) -- 23
		if char == "\n" then -- 23
			display[#display + 1] = char -- 25
			row = row + 1 -- 26
			x = 0 -- 27
		else -- 27
			local step = advance(char) -- 29
			if x > 0 and x + step > width then -- 29
				display[#display + 1] = "\n" -- 31
				row = row + 1 -- 32
				x = 0 -- 33
				stops[#stops] = {x = x, row = row} -- 34
			end -- 34
			display[#display + 1] = char -- 36
			x = x + step -- 37
		end -- 37
		stops[#stops + 1] = {x = x, row = row} -- 39
	end -- 39
	return { -- 41
		text = table.concat(display, ""), -- 41
		stops = stops, -- 41
		rows = row + 1 -- 41
	} -- 41
end -- 17
function ____exports.createTextInputView(input, fontSize, singleLine, background, nativeSurface, borderless, fontName) -- 44
	if singleLine == nil then -- 44
		singleLine = false -- 47
	end -- 47
	if nativeSurface == nil then -- 47
		nativeSurface = false -- 49
	end -- 49
	if borderless == nil then -- 49
		borderless = false -- 50
	end -- 50
	if fontName == nil then -- 50
		fontName = nativeSurface and goTheme.monoFont or goTheme.font -- 51
	end -- 51
	local fill = DrawNode() -- 54
	local ____input_0 = input -- 55
	local fieldWidth = ____input_0.width -- 55
	local fieldHeight = ____input_0.height -- 55
	local radius = math.min(12, fieldWidth / 2, fieldHeight / 2) -- 56
	local vertices = roundedSurfaceVertices(fieldWidth, fieldHeight, radius) -- 57
	if nativeSurface then -- 57
		paintSurface( -- 59
			fill, -- 59
			fieldWidth, -- 59
			fieldHeight, -- 59
			radius, -- 59
			{topColor = goTheme.panelRaised, bottomColor = background or goTheme.panel} -- 59
		) -- 59
	else -- 59
		fill:drawPolygon( -- 61
			vertices, -- 61
			Color(background or goTheme.panel) -- 61
		) -- 61
	end -- 61
	input:addChild(fill, -2) -- 63
	local border = borderless and Node() or toNode(SceneSurface({ -- 64
		width = fieldWidth, -- 65
		height = fieldHeight, -- 65
		radius = radius, -- 65
		fillColor = 0, -- 66
		borderWidth = goTheme.borderWidth, -- 66
		borderColor = 4294967295 -- 66
	})) -- 66
	border.tag = input.tag .. "-border" -- 68
	local borderColor = goTheme.border -- 69
	border.color3 = Color3(borderColor) -- 70
	input:addChild(border, -1) -- 71
	fill.visible = not borderless -- 72
	border.visible = not borderless -- 73
	local insetX = 12 -- 74
	local insetY = 8 -- 75
	local width = math.max(1, input.width - insetX * 2 - 2) -- 76
	local height = math.max(1, input.height - insetY * 2) -- 77
	local lineHeight = fontSize + 4 -- 78
	local function makeLabel() -- 79
		local label = Label(fontName, fontSize, true) -- 80
		if not label then -- 80
			error( -- 81
				__TS__New(Error, "Missing mobile input font"), -- 81
				0 -- 81
			) -- 81
		end -- 81
		label.alignment = "Left" -- 82
		label.anchor = Vec2(0, 1) -- 83
		label.textWidth = -1 -- 84
		return label -- 85
	end -- 79
	local measure = makeLabel() -- 89
	measure.tag = "remix-input-measure" -- 90
	measure.visible = false -- 91
	input:addChild(measure) -- 92
	measure.batched = false -- 93
	measure.text = "M" -- 94
	local ____opt_1 = measure:getCharacter(1) -- 94
	local markerX = ____opt_1 and ____opt_1.x or 0 -- 96
	local singleHeight = measure.height -- 97
	measure.text = "M\nM" -- 98
	local gap = measure.lineGap + lineHeight - (measure.height - singleHeight) -- 99
	local widths = {} -- 100
	local function advance(char) -- 101
		if widths[char] ~= nil then -- 101
			return widths[char] -- 102
		end -- 102
		measure.text = char .. "M" -- 103
		local ____math_max_5 = math.max -- 104
		local ____opt_3 = measure:getCharacter(2) -- 104
		local step = ____math_max_5(1, (____opt_3 and ____opt_3.x or markerX + fontSize) - markerX) -- 104
		widths[char] = step -- 105
		return step -- 106
	end -- 101
	local stencil = DrawNode() -- 108
	stencil:drawPolygon( -- 109
		{ -- 109
			Vec2.zero, -- 109
			Vec2(width + 2, 0), -- 109
			Vec2(width + 2, height), -- 109
			Vec2(0, height) -- 109
		}, -- 109
		Color(4294967295) -- 109
	) -- 109
	local clip = ClipNode(stencil) -- 110
	clip.tag = "remix-input-clip" -- 111
	clip.anchor = Vec2.zero -- 112
	clip.position = Vec2(insetX, insetY) -- 113
	clip.size = Size(width + 2, height) -- 114
	input:addChild(clip, 1) -- 115
	local content = Node() -- 116
	content.tag = "remix-input-content" -- 117
	clip:addChild(content) -- 118
	local label = makeLabel() -- 119
	label.tag = "remix-input-text" -- 120
	label.lineGap = gap -- 121
	label.color3 = Color3(goTheme.text % 16777216) -- 122
	content:addChild(label) -- 123
	local placeholder = makeLabel() -- 124
	placeholder.tag = "remix-input-placeholder" -- 125
	placeholder.lineGap = gap -- 126
	local textTop = singleLine and (height + singleHeight) / 2 or height -- 127
	placeholder.textWidth = singleLine and -1 or width -- 128
	placeholder.y = textTop -- 129
	placeholder.color3 = Color3(goTheme.muted % 16777216) -- 130
	clip:addChild(placeholder) -- 131
	local caret = DrawNode() -- 132
	caret.tag = "remix-input-caret" -- 133
	caret:drawPolygon( -- 134
		{ -- 134
			Vec2.zero, -- 134
			Vec2(1, 0), -- 134
			Vec2(1, fontSize + 2), -- 134
			Vec2(0, fontSize + 2) -- 134
		}, -- 134
		Color(goTheme.brand) -- 134
	) -- 134
	content:addChild(caret) -- 135
	local layout = ____exports.layoutInput("", width, advance) -- 136
	local lastText = "" -- 137
	local active = false -- 138
	local blink = 0 -- 139
	local offset = 0 -- 140
	local index = 0 -- 141
	local function maxOffset() -- 142
		return math.max(0, singleLine and layout.stops[#layout.stops].x - width or layout.rows * lineHeight - height) -- 142
	end -- 142
	local function position() -- 143
		content.x = singleLine and -offset or 0 -- 144
		content.y = singleLine and 0 or offset -- 145
		label.y = textTop -- 146
		local stop = layout.stops[index + 1] -- 147
		caret.position = Vec2( -- 148
			singleLine and stop.x or math.min(width, stop.x), -- 149
			singleLine and (height - fontSize - 2) / 2 or height - stop.row * lineHeight - fontSize - 2 -- 150
		) -- 150
	end -- 143
	local function follow() -- 153
		local stop = layout.stops[index + 1] -- 154
		if singleLine then -- 154
			if stop.x < offset then -- 154
				offset = stop.x -- 156
			end -- 156
			if stop.x > offset + width then -- 156
				offset = stop.x - width -- 157
			end -- 157
		else -- 157
			local top = stop.row * lineHeight -- 159
			if top < offset then -- 159
				offset = top -- 160
			end -- 160
			if top + lineHeight > offset + height then -- 160
				offset = top + lineHeight - height -- 161
			end -- 161
		end -- 161
		offset = math.max( -- 163
			0, -- 163
			math.min( -- 163
				maxOffset(), -- 163
				offset -- 163
			) -- 163
		) -- 163
		position() -- 164
	end -- 153
	caret:schedule(function(dt) -- 166
		blink = blink + dt -- 167
		caret.visible = active and (blink % 1 < 0.5 or App.reducedMotion) -- 168
		return false -- 169
	end) -- 166
	local function nearest(x, row) -- 171
		local closest = 0 -- 172
		local distance = math.huge -- 173
		__TS__ArrayForEach( -- 174
			layout.stops, -- 174
			function(____, stop, i) -- 174
				local d = math.abs(stop.row - row) * (width + 1) + math.abs(stop.x - x) -- 175
				if d < distance then -- 175
					distance = d -- 177
					closest = i -- 178
				end -- 178
			end -- 174
		) -- 174
		return closest -- 181
	end -- 171
	return { -- 183
		label = label, -- 184
		caret = caret, -- 185
		placeholder = placeholder, -- 186
		clip = clip, -- 187
		border = border, -- 188
		update = function(text, hint, focused, cursor) -- 189
			if singleLine then -- 189
				text = (string.gsub(text, "[\r\n]", "")) -- 190
			end -- 190
			if lastText ~= text then -- 190
				layout = ____exports.layoutInput(text, singleLine and math.huge or width, advance) -- 192
				label.text = layout.text -- 193
				lastText = text -- 194
			end -- 194
			placeholder.text = hint -- 196
			placeholder.visible = text == "" and not focused -- 197
			border.color3 = Color3(focused and goTheme.brand or borderColor) -- 198
			active = focused -- 199
			index = math.max( -- 200
				0, -- 200
				math.min(#layout.stops - 1, cursor) -- 200
			) -- 200
			blink = 0 -- 201
			caret.visible = active -- 202
			follow() -- 203
		end, -- 189
		caretPosition = function() return Vec2(insetX + caret.x + content.x, insetY + caret.y + content.y) end, -- 205
		indexAt = function(point) return nearest( -- 206
			point.x - insetX - content.x, -- 207
			singleLine and 0 or math.max( -- 207
				0, -- 207
				math.floor((height + offset - (point.y - insetY)) / lineHeight) -- 207
			) -- 207
		) end, -- 207
		verticalIndex = function(cursor, direction) -- 208
			local stop = layout.stops[math.min(cursor, #layout.stops - 1) + 1] -- 209
			return nearest(stop.x, stop.row + direction) -- 210
		end, -- 208
		scroll = function(delta) -- 212
			offset = math.max( -- 213
				0, -- 213
				math.min( -- 213
					maxOffset(), -- 213
					offset + delta -- 213
				) -- 213
			) -- 213
			position() -- 214
		end -- 212
	} -- 212
end -- 44
function ____exports.createTextInput(options) -- 235
	local node -- 236
	local view -- 237
	local focused = false -- 238
	local composition = "" -- 239
	local compositionCursor = 0 -- 240
	local cursor = 0 -- 241
	local revision = 0 -- 242
	local dragDistance = 0 -- 243
	local function normalize(text) -- 244
		return options.singleLine and (string.gsub(text, "[\r\n]", "")) or (string.gsub((string.gsub(text, "\r\n", "\n")), "\r", "\n")) -- 245
	end -- 244
	local function updateIMEPos(next) -- 246
		local target = node -- 247
		if not target or not view then -- 247
			return -- 248
		end -- 248
		local captured = revision -- 249
		local caret = view.caretPosition() -- 250
		target:convertToWindowSpace( -- 251
			Vec2( -- 252
				math.max( -- 252
					12, -- 252
					math.min(target.width - 12, caret.x) -- 252
				), -- 252
				math.max( -- 252
					8, -- 252
					math.min(target.height - 8, caret.y) -- 252
				) -- 252
			), -- 252
			function(pos) -- 253
				if node ~= target or captured ~= revision or not options.isEnabled() then -- 253
					return -- 254
				end -- 254
				Keyboard:updateIMEPosHint(pos) -- 255
				if next ~= nil then -- 255
					next() -- 256
				end -- 256
			end -- 253
		) -- 253
	end -- 246
	local function refresh() -- 260
		local text = options.getText() -- 261
		cursor = math.min( -- 262
			cursor, -- 262
			____exports.inputLength(text) -- 262
		) -- 262
		local editing = ____exports.insertInputText(text, cursor, composition) -- 263
		local ____this_9 -- 263
		____this_9 = options -- 264
		local ____opt_8 = ____this_9.isSecure -- 264
		local display = ____opt_8 and ____opt_8(____this_9) and string.rep( -- 264
			"•", -- 264
			____exports.inputLength(editing) -- 264
		) or editing -- 264
		if view ~= nil then -- 264
			view.update( -- 265
				display, -- 265
				options.getPlaceholder(), -- 265
				focused, -- 265
				cursor + compositionCursor -- 265
			) -- 265
		end -- 265
		if focused then -- 265
			updateIMEPos() -- 266
		end -- 266
	end -- 260
	local function clearFocus() -- 268
		revision = revision + 1 -- 269
		focused = false -- 270
		composition = "" -- 271
		compositionCursor = 0 -- 272
		if node then -- 272
			node.keyboardEnabled = false -- 273
		end -- 273
		refresh() -- 274
	end -- 268
	local function blur() -- 276
		if focused then -- 276
			if node ~= nil then -- 276
				node:detachIME() -- 277
			end -- 277
		end -- 277
		clearFocus() -- 278
	end -- 276
	local function focus(reopen) -- 280
		if reopen == nil then -- 280
			reopen = true -- 280
		end -- 280
		if not options.isEnabled() then -- 280
			return -- 281
		end -- 281
		revision = revision + 1 -- 282
		updateIMEPos(function() -- 283
			if reopen then -- 283
				if node ~= nil then -- 283
					node:detachIME() -- 284
				end -- 284
			end -- 284
			if node ~= nil then -- 284
				node:attachIME() -- 285
			end -- 285
			updateIMEPos() -- 286
		end) -- 283
	end -- 280
	local function setValue(text, at) -- 289
		options.setText(text) -- 290
		cursor = at -- 291
		refresh() -- 292
	end -- 289
	local function textInput(text) -- 294
		if not options.isEnabled() then -- 294
			return -- 295
		end -- 295
		composition = "" -- 296
		compositionCursor = 0 -- 297
		local value = normalize(text) -- 298
		setValue( -- 299
			____exports.insertInputText( -- 299
				options.getText(), -- 299
				cursor, -- 299
				value -- 299
			), -- 299
			cursor + ____exports.inputLength(value) -- 299
		) -- 299
	end -- 294
	local function keyInput(key) -- 301
		if not options.isEnabled() then -- 301
			return -- 302
		end -- 302
		if key == "Escape" then -- 302
			blur() -- 304
			return -- 305
		end -- 305
		if composition ~= "" then -- 305
			return -- 307
		end -- 307
		local value = options.getText() -- 308
		if key == "BackSpace" and cursor > 0 then -- 308
			setValue( -- 309
				____exports.inputSlice(value, 0, cursor - 1) .. ____exports.inputSlice(value, cursor), -- 309
				cursor - 1 -- 309
			) -- 309
		elseif key == "Delete" and cursor < ____exports.inputLength(value) then -- 309
			setValue( -- 311
				____exports.inputSlice(value, 0, cursor) .. ____exports.inputSlice(value, cursor + 1), -- 311
				cursor -- 311
			) -- 311
		elseif key == "Home" or key == "End" or key == "Left" or key == "Right" or key == "Up" or key == "Down" then -- 311
			cursor = key == "Home" and 0 or (key == "End" and ____exports.inputLength(value) or ((key == "Up" or key == "Down") and (view and view.verticalIndex(cursor, key == "Up" and -1 or 1) or cursor) or math.max( -- 320
				0, -- 327
				math.min( -- 327
					____exports.inputLength(value), -- 327
					cursor + (key == "Left" and -1 or 1) -- 327
				) -- 327
			))) -- 327
			refresh() -- 328
		elseif key == "Return" then -- 328
			local modified = Keyboard:isKeyPressed("LCtrl") or Keyboard:isKeyPressed("RCtrl") or Keyboard:isKeyPressed("LGui") or Keyboard:isKeyPressed("RGui") -- 330
			local ____opt_20 = options.onReturn -- 330
			if not (____opt_20 and ____opt_20(modified)) and not options.singleLine then -- 330
				textInput("\n") -- 335
			end -- 335
		end -- 335
	end -- 301
	local function unmount() -- 338
		blur() -- 339
		node = nil -- 340
		view = nil -- 341
	end -- 338
	return { -- 343
		refresh = refresh, -- 344
		focus = focus, -- 345
		blur = blur, -- 346
		unmount = unmount, -- 347
		pasteFromClipboard = function(replace) -- 348
			if replace == nil then -- 348
				replace = false -- 348
			end -- 348
			if not options.isEnabled() then -- 348
				return false -- 349
			end -- 349
			local value = normalize(App:getClipboardText()) -- 350
			if value == "" then -- 350
				return false -- 351
			end -- 351
			if replace then -- 351
				setValue( -- 352
					value, -- 352
					____exports.inputLength(value) -- 352
				) -- 352
			else -- 352
				textInput(value) -- 353
			end -- 353
			return true -- 354
		end, -- 348
		isFocused = function() return focused end, -- 356
		isComposing = function() return composition ~= "" end, -- 357
		deferFocus = function() -- 358
			local captured = revision -- 359
			thread(function() -- 360
				sleep(0) -- 361
				if captured == revision then -- 361
					focus() -- 362
				end -- 362
			end) -- 360
		end, -- 358
		mount = function(target, borderless) -- 365
			if borderless == nil then -- 365
				borderless = false -- 365
			end -- 365
			unmount() -- 366
			node = target -- 367
			view = ____exports.createTextInputView( -- 368
				target, -- 369
				options.fontSize, -- 369
				options.singleLine, -- 369
				options.background, -- 369
				options.nativeSurface, -- 370
				borderless, -- 370
				options.fontName -- 370
			) -- 370
			target.touchEnabled = true -- 372
			target.swallowTouches = true -- 373
			target:slot( -- 374
				"GamepadActivate", -- 374
				function() -- 374
					if options.isEnabled() then -- 374
						focus() -- 375
					end -- 375
				end -- 374
			) -- 374
			target:onAttachIME(function() -- 377
				focused = true -- 378
				composition = "" -- 379
				compositionCursor = 0 -- 380
				target.keyboardEnabled = true -- 381
				refresh() -- 382
			end) -- 377
			target:onDetachIME(clearFocus) -- 384
			target:onTextInput(textInput) -- 385
			target:onTextEditing(function(text, start) -- 386
				if not options.isEnabled() then -- 386
					return -- 387
				end -- 387
				composition = normalize(text) -- 388
				compositionCursor = math.max( -- 389
					0, -- 389
					math.min( -- 389
						____exports.inputLength(composition), -- 389
						start or ____exports.inputLength(composition) -- 389
					) -- 389
				) -- 389
				refresh() -- 390
			end) -- 386
			target:onKeyDown(keyInput) -- 392
			target.keyboardEnabled = false -- 393
			target:onTapBegan(function() -- 394
				dragDistance = 0 -- 395
			end) -- 394
			target:onTapMoved(function(touch) -- 397
				if not options.isEnabled() then -- 397
					return -- 398
				end -- 398
				dragDistance = dragDistance + (math.abs(touch.delta.x) + math.abs(touch.delta.y)) -- 399
				if view ~= nil then -- 399
					view.scroll(options.singleLine and -touch.delta.x or touch.delta.y) -- 400
				end -- 400
				if focused then -- 400
					updateIMEPos() -- 401
				end -- 401
			end) -- 397
			target:onMouseWheel(function(delta) -- 403
				if not options.isEnabled() then -- 403
					return -- 404
				end -- 404
				if view ~= nil then -- 404
					view.scroll(-delta.y * 20) -- 405
				end -- 405
				if focused then -- 405
					updateIMEPos() -- 406
				end -- 406
			end) -- 403
			target:onTapped(function(touch) -- 408
				if dragDistance > 5 or not options.isEnabled() then -- 408
					return -- 409
				end -- 409
				if touch ~= nil and composition == "" then -- 409
					cursor = view and view.indexAt(touch.location) or cursor -- 410
				end -- 410
				refresh() -- 411
				if not focused then -- 411
					focus() -- 412
				end -- 412
			end) -- 408
			target:onCleanup(function() -- 414
				if node == target then -- 414
					unmount() -- 415
				end -- 415
			end) -- 414
			refresh() -- 417
		end -- 365
	} -- 365
end -- 235
return ____exports -- 235