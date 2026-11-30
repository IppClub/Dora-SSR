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
local ____Theme = require("Dev.Mobile.Theme") -- 3
local goTheme = ____Theme.goTheme -- 3
____exports.inputLength = function(text) return (utf8.len(text)) or 0 end -- 5
____exports.inputSlice = function(text, start, ____end) -- 6
	if ____end == nil then -- 6
		____end = ____exports.inputLength(text) -- 6
	end -- 6
	local first = utf8.offset(text, start + 1) or #text + 1 -- 7
	local last = (utf8.offset(text, ____end + 1) or #text + 1) - 1 -- 8
	return string.sub(text, first, last) -- 9
end -- 6
____exports.insertInputText = function(text, at, inserted) return (____exports.inputSlice(text, 0, at) .. inserted) .. ____exports.inputSlice(text, at) end -- 11
function ____exports.layoutInput(text, width, advance) -- 15
	local x = 0 -- 16
	local row = 0 -- 17
	local stops = {{x = 0, row = 0}} -- 18
	local display = {} -- 19
	for ____, code in utf8.codes(text) do -- 20
		local char = utf8.char(code) -- 21
		if char == "\n" then -- 21
			display[#display + 1] = char -- 23
			row = row + 1 -- 24
			x = 0 -- 25
		else -- 25
			local step = advance(char) -- 27
			if x > 0 and x + step > width then -- 27
				display[#display + 1] = "\n" -- 29
				row = row + 1 -- 30
				x = 0 -- 31
				stops[#stops] = {x = x, row = row} -- 32
			end -- 32
			display[#display + 1] = char -- 34
			x = x + step -- 35
		end -- 35
		stops[#stops + 1] = {x = x, row = row} -- 37
	end -- 37
	return { -- 39
		text = table.concat(display, ""), -- 39
		stops = stops, -- 39
		rows = row + 1 -- 39
	} -- 39
end -- 15
function ____exports.createTextInputView(input, fontSize, singleLine, background, nativeSurface, borderless, fontName) -- 42
	if singleLine == nil then -- 42
		singleLine = false -- 45
	end -- 45
	if nativeSurface == nil then -- 45
		nativeSurface = false -- 47
	end -- 47
	if borderless == nil then -- 47
		borderless = false -- 48
	end -- 48
	if fontName == nil then -- 48
		fontName = nativeSurface and goTheme.monoFont or goTheme.font -- 49
	end -- 49
	local fill = DrawNode() -- 52
	local ____input_0 = input -- 53
	local fieldWidth = ____input_0.width -- 53
	local fieldHeight = ____input_0.height -- 53
	local radius = math.min(12, fieldWidth / 2, fieldHeight / 2) -- 54
	local vertices = roundedSurfaceVertices(fieldWidth, fieldHeight, radius) -- 55
	if nativeSurface then -- 55
		paintSurface( -- 57
			fill, -- 57
			fieldWidth, -- 57
			fieldHeight, -- 57
			radius, -- 57
			{topColor = 4280953903, bottomColor = background or 4279966750} -- 57
		) -- 57
	else -- 57
		fill:drawPolygon( -- 59
			vertices, -- 59
			Color(background or goTheme.panel) -- 59
		) -- 59
	end -- 59
	input:addChild(fill, -2) -- 61
	local border = DrawNode() -- 62
	border.tag = input.tag .. "-border" -- 63
	local borderColor = nativeSurface and 3750717 or 13160891 -- 64
	border.color3 = Color3(borderColor) -- 65
	border:drawPolygon( -- 66
		vertices, -- 66
		Color(0), -- 66
		nativeSurface and 1.5 or 1, -- 66
		Color(4294967295) -- 66
	) -- 66
	input:addChild(border, -1) -- 67
	fill.visible = not borderless -- 68
	border.visible = not borderless -- 69
	local insetX = 12 -- 70
	local insetY = 8 -- 71
	local width = math.max(1, input.width - insetX * 2 - 2) -- 72
	local height = math.max(1, input.height - insetY * 2) -- 73
	local lineHeight = fontSize + 4 -- 74
	local function makeLabel() -- 75
		local label = Label(fontName, fontSize, true) -- 76
		if not label then -- 76
			error( -- 77
				__TS__New(Error, "Missing mobile input font"), -- 77
				0 -- 77
			) -- 77
		end -- 77
		label.alignment = "Left" -- 78
		label.anchor = Vec2(0, 1) -- 79
		label.textWidth = -1 -- 80
		return label -- 81
	end -- 75
	local measure = makeLabel() -- 85
	measure.tag = "remix-input-measure" -- 86
	measure.visible = false -- 87
	input:addChild(measure) -- 88
	measure.batched = false -- 89
	measure.text = "M" -- 90
	local ____opt_1 = measure:getCharacter(1) -- 90
	local markerX = ____opt_1 and ____opt_1.x or 0 -- 92
	local singleHeight = measure.height -- 93
	measure.text = "M\nM" -- 94
	local gap = measure.lineGap + lineHeight - (measure.height - singleHeight) -- 95
	local widths = {} -- 96
	local function advance(char) -- 97
		if widths[char] ~= nil then -- 97
			return widths[char] -- 98
		end -- 98
		measure.text = char .. "M" -- 99
		local ____math_max_5 = math.max -- 100
		local ____opt_3 = measure:getCharacter(2) -- 100
		local step = ____math_max_5(1, (____opt_3 and ____opt_3.x or markerX + fontSize) - markerX) -- 100
		widths[char] = step -- 101
		return step -- 102
	end -- 97
	local stencil = DrawNode() -- 104
	stencil:drawPolygon( -- 105
		{ -- 105
			Vec2.zero, -- 105
			Vec2(width + 2, 0), -- 105
			Vec2(width + 2, height), -- 105
			Vec2(0, height) -- 105
		}, -- 105
		Color(4294967295) -- 105
	) -- 105
	local clip = ClipNode(stencil) -- 106
	clip.tag = "remix-input-clip" -- 107
	clip.anchor = Vec2.zero -- 108
	clip.position = Vec2(insetX, insetY) -- 109
	clip.size = Size(width + 2, height) -- 110
	input:addChild(clip, 1) -- 111
	local content = Node() -- 112
	content.tag = "remix-input-content" -- 113
	clip:addChild(content) -- 114
	local label = makeLabel() -- 115
	label.tag = "remix-input-text" -- 116
	label.lineGap = gap -- 117
	label.color3 = Color3(nativeSurface and 16052712 or goTheme.text % 16777216) -- 118
	content:addChild(label) -- 119
	local placeholder = makeLabel() -- 120
	placeholder.tag = "remix-input-placeholder" -- 121
	placeholder.lineGap = gap -- 122
	local textTop = singleLine and (height + singleHeight) / 2 or height -- 123
	placeholder.textWidth = singleLine and -1 or width -- 124
	placeholder.y = textTop -- 125
	placeholder.color3 = Color3(nativeSurface and 11055037 or goTheme.muted % 16777216) -- 126
	clip:addChild(placeholder) -- 127
	local caret = DrawNode() -- 128
	caret.tag = "remix-input-caret" -- 129
	caret:drawPolygon( -- 130
		{ -- 130
			Vec2.zero, -- 130
			Vec2(1, 0), -- 130
			Vec2(1, fontSize + 2), -- 130
			Vec2(0, fontSize + 2) -- 130
		}, -- 130
		Color(4294954035) -- 130
	) -- 130
	content:addChild(caret) -- 131
	local layout = ____exports.layoutInput("", width, advance) -- 132
	local lastText = "" -- 133
	local active = false -- 134
	local blink = 0 -- 135
	local offset = 0 -- 136
	local index = 0 -- 137
	local function maxOffset() -- 138
		return math.max(0, singleLine and layout.stops[#layout.stops].x - width or layout.rows * lineHeight - height) -- 138
	end -- 138
	local function position() -- 139
		content.x = singleLine and -offset or 0 -- 140
		content.y = singleLine and 0 or offset -- 141
		label.y = textTop -- 142
		local stop = layout.stops[index + 1] -- 143
		caret.position = Vec2( -- 144
			singleLine and stop.x or math.min(width, stop.x), -- 145
			singleLine and (height - fontSize - 2) / 2 or height - stop.row * lineHeight - fontSize - 2 -- 146
		) -- 146
	end -- 139
	local function follow() -- 149
		local stop = layout.stops[index + 1] -- 150
		if singleLine then -- 150
			if stop.x < offset then -- 150
				offset = stop.x -- 152
			end -- 152
			if stop.x > offset + width then -- 152
				offset = stop.x - width -- 153
			end -- 153
		else -- 153
			local top = stop.row * lineHeight -- 155
			if top < offset then -- 155
				offset = top -- 156
			end -- 156
			if top + lineHeight > offset + height then -- 156
				offset = top + lineHeight - height -- 157
			end -- 157
		end -- 157
		offset = math.max( -- 159
			0, -- 159
			math.min( -- 159
				maxOffset(), -- 159
				offset -- 159
			) -- 159
		) -- 159
		position() -- 160
	end -- 149
	caret:schedule(function(dt) -- 162
		blink = blink + dt -- 163
		caret.visible = active and (blink % 1 < 0.5 or App.reducedMotion) -- 164
		return false -- 165
	end) -- 162
	local function nearest(x, row) -- 167
		local closest = 0 -- 168
		local distance = math.huge -- 169
		__TS__ArrayForEach( -- 170
			layout.stops, -- 170
			function(____, stop, i) -- 170
				local d = math.abs(stop.row - row) * (width + 1) + math.abs(stop.x - x) -- 171
				if d < distance then -- 171
					distance = d -- 173
					closest = i -- 174
				end -- 174
			end -- 170
		) -- 170
		return closest -- 177
	end -- 167
	return { -- 179
		label = label, -- 180
		caret = caret, -- 181
		placeholder = placeholder, -- 182
		clip = clip, -- 183
		border = border, -- 184
		update = function(text, hint, focused, cursor) -- 185
			if singleLine then -- 185
				text = (string.gsub(text, "[\r\n]", "")) -- 186
			end -- 186
			if lastText ~= text then -- 186
				layout = ____exports.layoutInput(text, singleLine and math.huge or width, advance) -- 188
				label.text = layout.text -- 189
				lastText = text -- 190
			end -- 190
			placeholder.text = hint -- 192
			placeholder.visible = text == "" and not focused -- 193
			border.color3 = Color3(focused and (nativeSurface and 16763955 or 11965479) or borderColor) -- 194
			active = focused -- 195
			index = math.max( -- 196
				0, -- 196
				math.min(#layout.stops - 1, cursor) -- 196
			) -- 196
			blink = 0 -- 197
			caret.visible = active -- 198
			follow() -- 199
		end, -- 185
		caretPosition = function() return Vec2(insetX + caret.x + content.x, insetY + caret.y + content.y) end, -- 201
		indexAt = function(point) return nearest( -- 202
			point.x - insetX - content.x, -- 203
			singleLine and 0 or math.max( -- 203
				0, -- 203
				math.floor((height + offset - (point.y - insetY)) / lineHeight) -- 203
			) -- 203
		) end, -- 203
		verticalIndex = function(cursor, direction) -- 204
			local stop = layout.stops[math.min(cursor, #layout.stops - 1) + 1] -- 205
			return nearest(stop.x, stop.row + direction) -- 206
		end, -- 204
		scroll = function(delta) -- 208
			offset = math.max( -- 209
				0, -- 209
				math.min( -- 209
					maxOffset(), -- 209
					offset + delta -- 209
				) -- 209
			) -- 209
			position() -- 210
		end -- 208
	} -- 208
end -- 42
function ____exports.createTextInput(options) -- 232
	local node -- 233
	local view -- 234
	local focused = false -- 235
	local composition = "" -- 236
	local compositionCursor = 0 -- 237
	local cursor = 0 -- 238
	local revision = 0 -- 239
	local dragDistance = 0 -- 240
	local function normalize(text) -- 241
		return options.singleLine and (string.gsub(text, "[\r\n]", "")) or (string.gsub((string.gsub(text, "\r\n", "\n")), "\r", "\n")) -- 242
	end -- 241
	local function updateIMEPos(next) -- 243
		local target = node -- 244
		if not target or not view then -- 244
			return -- 245
		end -- 245
		local captured = revision -- 246
		local caret = view.caretPosition() -- 247
		target:convertToWindowSpace( -- 248
			Vec2( -- 249
				math.max( -- 249
					12, -- 249
					math.min(target.width - 12, caret.x) -- 249
				), -- 249
				math.max( -- 249
					8, -- 249
					math.min(target.height - 8, caret.y) -- 249
				) -- 249
			), -- 249
			function(pos) -- 250
				if node ~= target or captured ~= revision or not options.isEnabled() then -- 250
					return -- 251
				end -- 251
				Keyboard:updateIMEPosHint(pos) -- 252
				if next ~= nil then -- 252
					next() -- 253
				end -- 253
			end -- 250
		) -- 250
	end -- 243
	local function refresh() -- 257
		local text = options.getText() -- 258
		cursor = math.min( -- 259
			cursor, -- 259
			____exports.inputLength(text) -- 259
		) -- 259
		local editing = ____exports.insertInputText(text, cursor, composition) -- 260
		local ____this_9 -- 260
		____this_9 = options -- 261
		local ____opt_8 = ____this_9.isSecure -- 261
		local display = ____opt_8 and ____opt_8(____this_9) and string.rep( -- 261
			"•", -- 261
			____exports.inputLength(editing) -- 261
		) or editing -- 261
		if view ~= nil then -- 261
			view.update( -- 262
				display, -- 262
				options.getPlaceholder(), -- 262
				focused, -- 262
				cursor + compositionCursor -- 262
			) -- 262
		end -- 262
		if focused then -- 262
			updateIMEPos() -- 263
		end -- 263
	end -- 257
	local function clearFocus() -- 265
		revision = revision + 1 -- 266
		focused = false -- 267
		composition = "" -- 268
		compositionCursor = 0 -- 269
		if node then -- 269
			node.keyboardEnabled = false -- 270
		end -- 270
		refresh() -- 271
	end -- 265
	local function blur() -- 273
		if focused then -- 273
			if node ~= nil then -- 273
				node:detachIME() -- 274
			end -- 274
		end -- 274
		clearFocus() -- 275
	end -- 273
	local function focus(reopen) -- 277
		if reopen == nil then -- 277
			reopen = true -- 277
		end -- 277
		if not options.isEnabled() then -- 277
			return -- 278
		end -- 278
		revision = revision + 1 -- 279
		updateIMEPos(function() -- 280
			if reopen then -- 280
				if node ~= nil then -- 280
					node:detachIME() -- 281
				end -- 281
			end -- 281
			if node ~= nil then -- 281
				node:attachIME() -- 282
			end -- 282
			updateIMEPos() -- 283
		end) -- 280
	end -- 277
	local function setValue(text, at) -- 286
		options.setText(text) -- 287
		cursor = at -- 288
		refresh() -- 289
	end -- 286
	local function textInput(text) -- 291
		if not options.isEnabled() then -- 291
			return -- 292
		end -- 292
		composition = "" -- 293
		compositionCursor = 0 -- 294
		local value = normalize(text) -- 295
		setValue( -- 296
			____exports.insertInputText( -- 296
				options.getText(), -- 296
				cursor, -- 296
				value -- 296
			), -- 296
			cursor + ____exports.inputLength(value) -- 296
		) -- 296
	end -- 291
	local function keyInput(key) -- 298
		if not options.isEnabled() then -- 298
			return -- 299
		end -- 299
		if key == "Escape" then -- 299
			blur() -- 301
			return -- 302
		end -- 302
		if composition ~= "" then -- 302
			return -- 304
		end -- 304
		local value = options.getText() -- 305
		if key == "BackSpace" and cursor > 0 then -- 305
			setValue( -- 306
				____exports.inputSlice(value, 0, cursor - 1) .. ____exports.inputSlice(value, cursor), -- 306
				cursor - 1 -- 306
			) -- 306
		elseif key == "Delete" and cursor < ____exports.inputLength(value) then -- 306
			setValue( -- 308
				____exports.inputSlice(value, 0, cursor) .. ____exports.inputSlice(value, cursor + 1), -- 308
				cursor -- 308
			) -- 308
		elseif key == "Home" or key == "End" or key == "Left" or key == "Right" or key == "Up" or key == "Down" then -- 308
			cursor = key == "Home" and 0 or (key == "End" and ____exports.inputLength(value) or ((key == "Up" or key == "Down") and (view and view.verticalIndex(cursor, key == "Up" and -1 or 1) or cursor) or math.max( -- 317
				0, -- 324
				math.min( -- 324
					____exports.inputLength(value), -- 324
					cursor + (key == "Left" and -1 or 1) -- 324
				) -- 324
			))) -- 324
			refresh() -- 325
		elseif key == "Return" then -- 325
			local modified = Keyboard:isKeyPressed("LCtrl") or Keyboard:isKeyPressed("RCtrl") or Keyboard:isKeyPressed("LGui") or Keyboard:isKeyPressed("RGui") -- 327
			local ____opt_20 = options.onReturn -- 327
			if not (____opt_20 and ____opt_20(modified)) and not options.singleLine then -- 327
				textInput("\n") -- 332
			end -- 332
		end -- 332
	end -- 298
	local function unmount() -- 335
		blur() -- 336
		node = nil -- 337
		view = nil -- 338
	end -- 335
	return { -- 340
		refresh = refresh, -- 341
		focus = focus, -- 342
		blur = blur, -- 343
		unmount = unmount, -- 344
		pasteFromClipboard = function(replace) -- 345
			if replace == nil then -- 345
				replace = false -- 345
			end -- 345
			if not options.isEnabled() then -- 345
				return false -- 346
			end -- 346
			local value = normalize(App:getClipboardText()) -- 347
			if value == "" then -- 347
				return false -- 348
			end -- 348
			if replace then -- 348
				setValue( -- 349
					value, -- 349
					____exports.inputLength(value) -- 349
				) -- 349
			else -- 349
				textInput(value) -- 350
			end -- 350
			return true -- 351
		end, -- 345
		isFocused = function() return focused end, -- 353
		isComposing = function() return composition ~= "" end, -- 354
		deferFocus = function() -- 355
			local captured = revision -- 356
			thread(function() -- 357
				sleep(0) -- 358
				if captured == revision then -- 358
					focus() -- 359
				end -- 359
			end) -- 357
		end, -- 355
		mount = function(target) -- 362
			unmount() -- 363
			node = target -- 364
			view = ____exports.createTextInputView( -- 365
				target, -- 366
				options.fontSize, -- 366
				options.singleLine, -- 366
				options.background, -- 366
				options.nativeSurface, -- 367
				options.borderless, -- 367
				options.fontName -- 367
			) -- 367
			target.touchEnabled = true -- 369
			target.swallowTouches = true -- 370
			target:slot( -- 371
				"GamepadActivate", -- 371
				function() -- 371
					if options.isEnabled() then -- 371
						focus() -- 372
					end -- 372
				end -- 371
			) -- 371
			target:onAttachIME(function() -- 374
				focused = true -- 375
				composition = "" -- 376
				compositionCursor = 0 -- 377
				target.keyboardEnabled = true -- 378
				refresh() -- 379
			end) -- 374
			target:onDetachIME(clearFocus) -- 381
			target:onTextInput(textInput) -- 382
			target:onTextEditing(function(text, start) -- 383
				if not options.isEnabled() then -- 383
					return -- 384
				end -- 384
				composition = normalize(text) -- 385
				compositionCursor = math.max( -- 386
					0, -- 386
					math.min( -- 386
						____exports.inputLength(composition), -- 386
						start or ____exports.inputLength(composition) -- 386
					) -- 386
				) -- 386
				refresh() -- 387
			end) -- 383
			target:onKeyDown(keyInput) -- 389
			target.keyboardEnabled = false -- 390
			target:onTapBegan(function() -- 391
				dragDistance = 0 -- 392
			end) -- 391
			target:onTapMoved(function(touch) -- 394
				if not options.isEnabled() then -- 394
					return -- 395
				end -- 395
				dragDistance = dragDistance + (math.abs(touch.delta.x) + math.abs(touch.delta.y)) -- 396
				if view ~= nil then -- 396
					view.scroll(options.singleLine and -touch.delta.x or touch.delta.y) -- 397
				end -- 397
				if focused then -- 397
					updateIMEPos() -- 398
				end -- 398
			end) -- 394
			target:onMouseWheel(function(delta) -- 400
				if not options.isEnabled() then -- 400
					return -- 401
				end -- 401
				if view ~= nil then -- 401
					view.scroll(-delta.y * 20) -- 402
				end -- 402
				if focused then -- 402
					updateIMEPos() -- 403
				end -- 403
			end) -- 400
			target:onTapped(function(touch) -- 405
				if dragDistance > 5 or not options.isEnabled() then -- 405
					return -- 406
				end -- 406
				if touch ~= nil and composition == "" then -- 406
					cursor = view and view.indexAt(touch.location) or cursor -- 407
				end -- 407
				refresh() -- 408
				if not focused then -- 408
					focus() -- 409
				end -- 409
			end) -- 405
			target:onCleanup(function() -- 411
				if node == target then -- 411
					unmount() -- 412
				end -- 412
			end) -- 411
			refresh() -- 414
		end -- 362
	} -- 362
end -- 232
return ____exports -- 232