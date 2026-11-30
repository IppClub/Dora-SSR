-- [ts]: RemixTranscript.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArrayPushArray = ____lualib.__TS__ArrayPushArray -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local ____exports = {} -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 1
local goTheme = ____Theme.goTheme -- 1
local ____Motion = require("Dev.Mobile.Motion") -- 2
local pressFeedback = ____Motion.pressFeedback -- 2
local ____DoraX = require("DoraX") -- 3
local toNode = ____DoraX.toNode -- 3
local ____Visual = require("Dev.Mobile.Visual") -- 4
local RoundedStencil = ____Visual.RoundedStencil -- 4
local SceneSurface = ____Visual.SceneSurface -- 4
local ____Dora = require("Dora") -- 5
local App = ____Dora.App -- 5
local Color = ____Dora.Color -- 5
local Color3 = ____Dora.Color3 -- 5
local DrawNode = ____Dora.DrawNode -- 5
local Label = ____Dora.Label -- 5
local Node = ____Dora.Node -- 5
local Size = ____Dora.Size -- 5
local Sprite = ____Dora.Sprite -- 5
local Vec2 = ____Dora.Vec2 -- 5
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 6
local ____Utils = require("Agent.Utils") -- 8
local safeJsonEncode = ____Utils.safeJsonEncode -- 8
local ____RemixModel = require("Dev.Mobile.RemixModel") -- 9
local compactAgentActivity = ____RemixModel.compactAgentActivity -- 9
local ____LightMarkdown = require("Dev.Mobile.LightMarkdown") -- 10
local parseLightMarkdown = ____LightMarkdown.parseLightMarkdown -- 10
local ____RemixHistory = require("Dev.Mobile.RemixHistory") -- 11
local remixHistory = ____RemixHistory.remixHistory -- 11
local REMIX_HISTORY_ROUNDS = ____RemixHistory.REMIX_HISTORY_ROUNDS -- 11
local font = goTheme.font -- 32
function ____exports.remixDisplayRevision(detail) -- 35
	if not detail.success then -- 35
		return detail.message -- 36
	end -- 36
	local history = remixHistory(detail) -- 37
	return (safeJsonEncode({ -- 38
		status = detail.session.status, -- 40
		mode = detail.session.workMode, -- 41
		plan = detail.hasActivePlan, -- 42
		finalizing = detail.session.currentTaskFinalizing, -- 43
		questionnaire = detail.pendingQuestionnaire, -- 44
		currentTaskId = detail.session.currentTaskId, -- 45
		currentTaskStatus = detail.session.currentTaskStatus, -- 46
		hasEarlierMessages = history.hasEarlierMessages, -- 47
		messages = __TS__ArrayMap( -- 48
			history.messages, -- 48
			function(____, m) return {m.id, m.taskId or 0, m.role, m.displayContent or m.content} end -- 48
		), -- 48
		steps = __TS__ArrayMap( -- 49
			history.steps, -- 49
			function(____, s) -- 49
				local ____array_12 = __TS__SparseArrayNew(s.id, s.tool, s.status, s.reason) -- 49
				local ____opt_0 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_0 and ____opt_0.progress) -- 49
				local ____opt_2 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_2 and ____opt_2.stage) -- 49
				local ____opt_4 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_4 and ____opt_4.message) -- 49
				local ____opt_6 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_6 and ____opt_6.assets) -- 49
				local ____opt_8 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_8 and ____opt_8.report) -- 49
				local ____opt_10 = s.result -- 49
				__TS__SparseArrayPush(____array_12, ____opt_10 and ____opt_10.model) -- 49
				return {__TS__SparseArraySpread(____array_12)} -- 49
			end -- 49
		) -- 49
	})) or "" -- 49
end -- 35
local function itemsFor(detail, zh, actions) -- 65
	if not detail.success then -- 65
		return {} -- 66
	end -- 66
	local items = {} -- 67
	local history = remixHistory(detail) -- 68
	if history.hasEarlierMessages then -- 68
		items[#items + 1] = { -- 70
			id = "remix-history-limit", -- 71
			title = zh and "历史记录" or "History", -- 72
			text = zh and ("仅展示最近 " .. tostring(REMIX_HISTORY_ROUNDS)) .. " 轮，更早记录可在 Web IDE 查看。" or ("Showing the latest " .. tostring(REMIX_HISTORY_ROUNDS)) .. " rounds. View earlier messages in Web IDE.", -- 73
			user = false, -- 76
			activity = true -- 77
		} -- 77
	end -- 77
	local activities = __TS__ArrayMap( -- 79
		history.steps, -- 79
		function(____, s) -- 79
			local state = s.status == "DONE" and (zh and "已完成" or "Done") or (s.status == "FAILED" and (zh and "失败" or "Failed") or (s.status == "STOPPED" and (zh and "已停止" or "Stopped") or (s.status == "PENDING" and (zh and "等待中" or "Pending") or (zh and "进行中" or "Working")))) -- 80
			local ____temp_15 = s.status == "RUNNING" -- 100
			if ____temp_15 then -- 100
				local ____opt_13 = s.result -- 100
				____temp_15 = type(____opt_13 and ____opt_13.progress) == "number" -- 100
			end -- 100
			local progress = ____temp_15 and (" · " .. tostring(math.floor(s.result.progress * 100))) .. "%" or "" -- 100
			local vision = s.tool == "analyze_image" -- 101
			local ____temp_18 = s.status == "RUNNING" or vision -- 102
			if ____temp_18 then -- 102
				local ____opt_16 = s.result -- 102
				____temp_18 = type(____opt_16 and ____opt_16.message) == "string" -- 102
			end -- 102
			local message = ____temp_18 and s.result.message or "" -- 102
			local ____vision_21 = vision -- 103
			if ____vision_21 then -- 103
				local ____opt_19 = s.result -- 103
				____vision_21 = type(____opt_19 and ____opt_19.report) == "string" -- 103
			end -- 103
			local report = ____vision_21 and s.result.report or "" -- 103
			local ____vision_24 = vision -- 104
			if ____vision_24 then -- 104
				local ____opt_22 = s.result -- 104
				____vision_24 = type(____opt_22 and ____opt_22.model) == "string" -- 104
			end -- 104
			local model = ____vision_24 and s.result.model or "" -- 104
			local title = compactAgentActivity(s.tool, "", zh, s.status == "RUNNING") -- 105
			return { -- 106
				id = "step-" .. tostring(s.id), -- 107
				title = ((state .. progress) .. " · ") .. title, -- 108
				text = ((s.reason .. (message ~= "" and "\n" .. message or "")) .. (model ~= "" and (("\n" .. (zh and "看图模型" or "Vision model")) .. ": ") .. model or "")) .. (report ~= "" and "\n" .. report or ""), -- 109
				user = false, -- 114
				activity = true -- 115
			} -- 115
		end -- 79
	) -- 79
	local inserted = false -- 118
	for ____, m in ipairs(history.messages) do -- 119
		if not inserted and m.role == "assistant" and m.taskId == detail.session.currentTaskId then -- 119
			__TS__ArrayPushArray(items, activities) -- 122
			inserted = true -- 123
		end -- 123
		items[#items + 1] = { -- 125
			id = "message-" .. tostring(m.id), -- 126
			title = m.role == "user" and (zh and "你" or "You") or "Dora", -- 127
			text = m.displayContent or m.content, -- 128
			user = m.role == "user", -- 129
			activity = false -- 130
		} -- 130
	end -- 130
	if not inserted then -- 130
		__TS__ArrayPushArray(items, activities) -- 133
	end -- 133
	if #actions > 0 then -- 133
		items[#items + 1] = { -- 134
			id = "remix-terminal-actions", -- 134
			title = "", -- 134
			text = "", -- 134
			user = false, -- 134
			activity = true, -- 134
			actions = actions -- 134
		} -- 134
	end -- 134
	return items -- 135
end -- 65
local function drawCapsule(target, width, height, color, inset) -- 138
	if inset == nil then -- 138
		inset = 0 -- 138
	end -- 138
	local radius = height / 2 - inset -- 139
	local left = height / 2 -- 140
	local right = width - height / 2 -- 141
	target:drawPolygon( -- 142
		{ -- 142
			Vec2(left, inset), -- 142
			Vec2(right, inset), -- 142
			Vec2(right, height - inset), -- 142
			Vec2(left, height - inset) -- 142
		}, -- 142
		Color(color) -- 142
	) -- 142
	target:drawDot( -- 143
		Vec2(left, height / 2), -- 143
		radius, -- 143
		Color(color) -- 143
	) -- 143
	target:drawDot( -- 144
		Vec2(right, height / 2), -- 144
		radius, -- 144
		Color(color) -- 144
	) -- 144
end -- 138
local function makeActionRow(actions, width, scale) -- 147
	local card = Node() -- 148
	card.tag = "remix-terminal-actions" -- 149
	card.anchor = Vec2(0, 1) -- 150
	card.width = width -- 151
	card.height = 44 -- 152
	local gap = 10 -- 153
	local buttonWidth = #actions > 1 and math.min((width - gap) / 2, 184) or math.min(width, 184) -- 154
	do -- 154
		local i = 0 -- 155
		while i < #actions do -- 155
			local action = actions[i + 1] -- 156
			local button = Node() -- 157
			button.tag = "remix-action-" .. action.id -- 158
			button.anchor = Vec2.zero -- 159
			button.position = Vec2(i * (buttonWidth + gap), 3) -- 160
			button.size = Size(buttonWidth, 38) -- 161
			button.touchEnabled = true -- 162
			button.swallowTouches = true -- 163
			button:onTapped(action.onTapped) -- 164
			pressFeedback(button) -- 165
			local bg = DrawNode() -- 166
			if action.primary then -- 166
				drawCapsule(bg, buttonWidth, 38, 4294954035) -- 167
			else -- 167
				drawCapsule(bg, buttonWidth, 38, 4291349417) -- 169
				drawCapsule( -- 170
					bg, -- 170
					buttonWidth, -- 170
					38, -- 170
					4294439641, -- 170
					1 -- 170
				) -- 170
			end -- 170
			button:addChild(bg) -- 172
			local label = Label( -- 173
				font, -- 173
				math.floor(14 * scale), -- 173
				true -- 173
			) -- 173
			if label then -- 173
				label.position = Vec2(buttonWidth / 2, 19) -- 175
				label.color3 = Color3(action.primary and 1512202 or 6253120) -- 176
				label.text = action.text -- 177
				button:addChild(label) -- 178
			end -- 178
			card:addChild(button) -- 180
			i = i + 1 -- 155
		end -- 155
	end -- 155
	return card -- 182
end -- 147
local function makeCard(item, width, scale, zh) -- 185
	if item.actions then -- 185
		return makeActionRow(item.actions, width, scale) -- 186
	end -- 186
	local card = Node() -- 187
	card.tag = item.id -- 188
	card.anchor = Vec2(0, 1) -- 189
	card.width = width -- 190
	local bubbleWidth = item.user and width * 0.9 or width -- 191
	local origin = item.user and width - bubbleWidth or 0 -- 192
	local padding = (item.user or item.activity) and 14 or 0 -- 193
	local labels = {} -- 194
	local top = (item.user or item.activity) and 11 or 0 -- 195
	local function add(text, size, color, code) -- 196
		if code == nil then -- 196
			code = false -- 196
		end -- 196
		local l = Label( -- 197
			code and goTheme.monoFont or font, -- 197
			math.floor(size * scale), -- 197
			true -- 197
		) -- 197
		if not l then -- 197
			return -- 198
		end -- 198
		l.anchor = Vec2(0, 1) -- 199
		l.x = origin + padding -- 200
		l.textWidth = math.max(20, bubbleWidth - padding * 2) -- 201
		l.alignment = "Left" -- 202
		l.lineGap = 6 -- 203
		l.color3 = Color3(color) -- 204
		l.text = text -- 205
		labels[#labels + 1] = {label = l, top = top} -- 206
		top = top + (l.height + 9) -- 207
	end -- 196
	if not item.user then -- 196
		add(item.title, 11, 4806208) -- 210
		if not item.activity then -- 210
			labels[1].label.x = 34 -- 212
			labels[1].top = 5 -- 213
			top = 35 -- 214
		end -- 214
	end -- 214
	for ____, block in ipairs(parseLightMarkdown(item.text)) do -- 217
		add(block.text, block.kind == "heading1" and 17 or (block.kind == "heading2" and 15 or 13), block.kind == "code" and 9072679 or 3159339, block.kind == "code") -- 218
	end -- 218
	if not item.user and not item.activity then -- 218
		add(zh and "复制" or "Copy", 10, 8753269) -- 225
		local ____opt_25 = labels[#labels] -- 225
		local copy = ____opt_25 and ____opt_25.label -- 226
		if copy ~= nil then -- 226
			copy.tag = "remix-copy" -- 228
			copy.touchEnabled = true -- 229
			copy:onTapped(function() return App:setClipboardText(item.text) end) -- 230
			pressFeedback(copy) -- 231
		end -- 231
	end -- 231
	card.height = top + (item.user and 2 or 0) -- 234
	if item.user or item.activity then -- 234
		local bg = toNode(SceneSurface({ -- 236
			x = origin, -- 238
			width = bubbleWidth, -- 239
			height = card.height, -- 240
			radius = item.user and 15 or 10, -- 241
			fillColor = item.user and 4294638581 or 905969663, -- 242
			borderWidth = item.user and 0.6 or 0, -- 243
			borderColor = 2583691263, -- 244
			shadow = item.user -- 245
		})) -- 245
		if bg then -- 245
			card:addChild(bg) -- 248
		end -- 248
	end -- 248
	if not item.user and not item.activity then -- 248
		local avatarBg = toNode(SceneSurface({ -- 251
			x = 0, -- 253
			y = card.height - 26, -- 254
			width = 26, -- 255
			height = 26, -- 256
			radius = 9, -- 257
			fillColor = 2298478591, -- 258
			borderWidth = 0.6, -- 259
			borderColor = 4294967295 -- 260
		})) -- 260
		if avatarBg then -- 260
			card:addChild(avatarBg) -- 263
		end -- 263
		local avatarClip = toNode({ -- 264
			type = "clip-node", -- 265
			children = {}, -- 266
			props = { -- 267
				x = 2, -- 268
				y = card.height - 24, -- 269
				width = 22, -- 270
				height = 22, -- 271
				anchorX = 0, -- 272
				anchorY = 0, -- 273
				stencil = RoundedStencil({width = 22, height = 22, radius = 7}) -- 274
			} -- 274
		}) -- 274
		if avatarClip then -- 274
			card:addChild(avatarClip) -- 277
		end -- 277
		local avatar = Sprite("Image/GoUI/mascot.png") -- 278
		if avatar and avatarClip then -- 278
			local scale = 22 / math.max(avatar.width, avatar.height) -- 280
			avatar.scaleX = scale -- 281
			avatar.scaleY = scale -- 282
			avatar.position = Vec2(11, 11) -- 283
			avatarClip:addChild(avatar) -- 284
		end -- 284
	end -- 284
	for ____, row in ipairs(labels) do -- 287
		row.label.y = card.height - row.top -- 288
		card:addChild(row.label) -- 289
	end -- 289
	return card -- 291
end -- 185
function ____exports.createRemixTranscript() -- 294
	local node = Node() -- 295
	node.tag = "remix-transcript" -- 296
	node.anchor = Vec2.zero -- 297
	local scroll = ScrollArea({ -- 298
		width = 1, -- 298
		height = 1, -- 298
		paddingX = 0, -- 298
		paddingY = 40, -- 298
		scrollBar = false -- 298
	}) -- 298
	scroll.tag = "remix-scroll" -- 299
	scroll:addTo(node) -- 300
	local latest = Sprite("Image/GoUI/icon-down.png") -- 301
	local ____temp_27 = 18 / 72 -- 302
	latest.scaleY = ____temp_27 -- 302
	latest.scaleX = ____temp_27 -- 302
	latest.color3 = Color3(7110230) -- 303
	local latestButton = Node() -- 304
	latestButton.tag = "remix-latest" -- 305
	latestButton.size = Size(44, 44) -- 306
	latestButton.anchor = Vec2(0.5, 0.5) -- 307
	latestButton.touchEnabled = true -- 308
	latestButton.swallowTouches = true -- 309
	latestButton.order = 3 -- 310
	latestButton:addTo(node) -- 311
	local hintBackground = DrawNode() -- 312
	hintBackground.order = 1 -- 313
	hintBackground:addTo(latestButton) -- 314
	latest.order = 2 -- 315
	latest:addTo(latestButton) -- 316
	latest.position = Vec2(22, 22) -- 317
	pressFeedback(latestButton) -- 318
	local width = 1 -- 319
	local height = 1 -- 320
	local scale = 1 -- 321
	local zh = true -- 322
	local total = 0 -- 323
	local following = true -- 324
	local touching = false -- 325
	local layingOut = false -- 326
	local lastTouchMotion = 0 -- 327
	local rows = {} -- 328
	local function maxOffset() -- 329
		return math.max(0, total - height) -- 329
	end -- 329
	hintBackground:drawDot( -- 330
		Vec2(22, 22), -- 330
		17, -- 330
		Color(4291350971) -- 330
	) -- 330
	hintBackground:drawDot( -- 331
		Vec2(22, 22), -- 331
		16, -- 331
		Color(4294770166) -- 331
	) -- 331
	local hintVisible -- 332
	local function updateHint() -- 333
		local visible = maxOffset() > 24 and not following -- 334
		if hintVisible == visible then -- 334
			return -- 335
		end -- 335
		hintVisible = visible -- 336
		latestButton.visible = visible -- 337
	end -- 333
	scroll:slot( -- 339
		"ScrollTouchBegan", -- 339
		function() -- 339
			touching = true -- 340
			lastTouchMotion = App.runningTime -- 341
		end -- 339
	) -- 339
	scroll:onTapMoved(function() -- 343
		lastTouchMotion = App.runningTime -- 344
	end) -- 343
	scroll:slot( -- 346
		"ScrollTouchEnded", -- 346
		function() -- 346
			touching = false -- 347
			following = maxOffset() - scroll.offset.y <= 24 -- 348
			updateHint() -- 349
		end -- 346
	) -- 346
	scroll:slot( -- 351
		"Scrolled", -- 351
		function() -- 351
			if layingOut then -- 351
				return -- 352
			end -- 352
			following = maxOffset() - scroll.offset.y <= 24 -- 353
			updateHint() -- 355
		end -- 351
	) -- 351
	latestButton:onTapped(function() -- 357
		scroll:unschedule() -- 358
		touching = false -- 359
		following = true -- 360
		scroll.offset = Vec2( -- 361
			0, -- 361
			maxOffset() -- 361
		) -- 361
		updateHint() -- 362
	end) -- 357
	return { -- 364
		node = node, -- 365
		isInteracting = function(self) -- 366
			if touching and App.runningTime - lastTouchMotion > 0.3 then -- 366
				touching = false -- 368
			end -- 368
			return touching -- 369
		end, -- 366
		scrollBy = function(self, amount) -- 371
			scroll:unschedule() -- 372
			following = false -- 373
			scroll.offset = Vec2( -- 374
				0, -- 374
				math.max( -- 374
					0, -- 374
					math.min( -- 374
						maxOffset(), -- 374
						scroll.offset.y + amount -- 374
					) -- 374
				) -- 374
			) -- 374
			scroll.view:moveAndCullItems(Vec2.zero) -- 375
			following = maxOffset() - scroll.offset.y <= 24 -- 376
			updateHint() -- 378
		end, -- 371
		update = function(self, detail, w, h, fontScale, chinese, actions) -- 380
			if actions == nil then -- 380
				actions = {} -- 386
			end -- 386
			local anchor = __TS__ArrayFind( -- 388
				rows, -- 388
				function(____, row) return row.node.y > 0 and row.node.y - row.node.height < height end -- 388
			) -- 388
			local anchorY = anchor and anchor.node.y -- 389
			local oldOffset = scroll.offset.y -- 390
			local layoutChanged = width ~= w or height ~= h or scale ~= fontScale or zh ~= chinese -- 391
			width = w -- 392
			height = h -- 393
			scale = fontScale -- 394
			zh = chinese -- 395
			node.size = Size(width, height) -- 396
			scroll.position = Vec2(width / 2, height / 2) -- 397
			latestButton.position = Vec2(width / 2, 17) -- 398
			local previous = rows -- 399
			local previousById = {} -- 400
			local nextById = {} -- 401
			for ____, row in ipairs(previous) do -- 402
				previousById[row.id] = row -- 402
			end -- 402
			local changed = layoutChanged -- 403
			rows = __TS__ArrayMap( -- 404
				itemsFor(detail, zh, actions), -- 404
				function(____, item) -- 404
					local ____safeJsonEncode_37 = safeJsonEncode -- 406
					local ____item_id_32 = item.id -- 407
					local ____item_title_33 = item.title -- 408
					local ____item_text_34 = item.text -- 409
					local ____item_user_35 = item.user -- 410
					local ____item_activity_36 = item.activity -- 411
					local ____opt_30 = item.actions -- 411
					local signature = (____safeJsonEncode_37({ -- 405
						id = ____item_id_32, -- 407
						title = ____item_title_33, -- 408
						text = ____item_text_34, -- 409
						user = ____item_user_35, -- 410
						activity = ____item_activity_36, -- 411
						actions = ____opt_30 and __TS__ArrayMap( -- 412
							item.actions, -- 412
							function(____, action) return {action.id, action.text, action.primary == true} end -- 412
						) -- 412
					})) or "" -- 412
					local existing = previousById[item.id] -- 414
					if not layoutChanged and (existing and existing.signature) == signature then -- 414
						nextById[item.id] = existing.node -- 416
						return existing -- 417
					end -- 417
					changed = true -- 419
					local card = makeCard(item, width, scale, zh) -- 420
					scroll.view:addChild(card) -- 421
					nextById[item.id] = card -- 422
					return {id = item.id, signature = signature, node = card} -- 423
				end -- 404
			) -- 404
			for ____, row in ipairs(previous) do -- 425
				if nextById[row.id] ~= row.node then -- 425
					row.node:removeFromParent(true) -- 427
					changed = true -- 428
				end -- 428
			end -- 428
			if not changed then -- 428
				return -- 430
			end -- 430
			layingOut = true -- 431
			scroll.offset = Vec2.zero -- 432
			total = 0 -- 433
			for ____, row in ipairs(rows) do -- 434
				row.node.position = Vec2(0, height - total) -- 435
				total = total + (row.node.height + 22) -- 436
			end -- 436
			if #rows > 0 then -- 436
				total = total - 22 -- 438
			end -- 438
			scroll:resetSize(width, height, width, total) -- 439
			local pinned = following and not touching -- 440
			local ____anchor_40 -- 441
			if anchor then -- 441
				____anchor_40 = __TS__ArrayFind( -- 441
					rows, -- 441
					function(____, row) return row.id == anchor.id end -- 441
				) -- 441
			else -- 441
				____anchor_40 = nil -- 441
			end -- 441
			local replacement = ____anchor_40 -- 441
			local offset = pinned and maxOffset() or (replacement and anchorY ~= nil and anchorY - replacement.node.y or oldOffset) -- 442
			scroll.offset = Vec2( -- 443
				0, -- 443
				math.max( -- 443
					0, -- 443
					math.min( -- 443
						maxOffset(), -- 443
						offset -- 443
					) -- 443
				) -- 443
			) -- 443
			scroll.view:moveAndCullItems(Vec2.zero) -- 444
			layingOut = false -- 445
			updateHint() -- 447
		end -- 380
	} -- 380
end -- 294
return ____exports -- 294