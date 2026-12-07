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
local createGoIcon = ____Visual.createGoIcon -- 4
local SceneSurface = ____Visual.SceneSurface -- 4
local ____Dora = require("Dora") -- 5
local App = ____Dora.App -- 5
local Color = ____Dora.Color -- 5
local Color3 = ____Dora.Color3 -- 5
local DrawNode = ____Dora.DrawNode -- 5
local Label = ____Dora.Label -- 5
local Node = ____Dora.Node -- 5
local Rect = ____Dora.Rect -- 5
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
				drawCapsule(bg, buttonWidth, 38, goTheme.brand) -- 167
			else -- 167
				drawCapsule(bg, buttonWidth, 38, goTheme.border) -- 169
				drawCapsule( -- 170
					bg, -- 170
					buttonWidth, -- 170
					38, -- 170
					goTheme.button, -- 170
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
				label.color3 = Color3(action.primary and goTheme.onAccent or goTheme.buttonText) -- 176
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
		add(item.title, 11, goTheme.buttonText) -- 210
		if not item.activity then -- 210
			labels[1].label.x = 34 -- 212
			labels[1].top = 5 -- 213
			top = 35 -- 214
		end -- 214
	end -- 214
	for ____, block in ipairs(parseLightMarkdown(item.text)) do -- 217
		add(block.text, block.kind == "heading1" and 17 or (block.kind == "heading2" and 15 or 13), block.kind == "code" and goTheme.brand or goTheme.text, block.kind == "code") -- 218
	end -- 218
	if not item.user and not item.activity then -- 218
		add(zh and "复制" or "Copy", 10, goTheme.muted) -- 225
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
			fillColor = item.user and goTheme.panel or goTheme.panelRaised, -- 242
			borderWidth = item.user and goTheme.borderWidth or 0, -- 243
			borderColor = goTheme.border, -- 244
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
			radius = 6, -- 257
			fillColor = goTheme.panelRaised -- 258
		})) -- 258
		if avatarBg then -- 258
			card:addChild(avatarBg) -- 261
		end -- 261
		local avatar = Sprite("Image/Mobile/dora-remix-states.png") -- 262
		if avatar then -- 262
			local portrait = Rect(18.2, 28, 237.6, 148) -- 265
			local scale = 24 / portrait.width -- 266
			avatar.textureRect = portrait -- 267
			avatar.width = portrait.width -- 268
			avatar.height = portrait.height -- 269
			avatar.filter = "Point" -- 270
			avatar.scaleX = scale -- 271
			avatar.scaleY = scale -- 272
			avatar.position = Vec2(13, card.height - 13) -- 273
			card:addChild(avatar) -- 274
		end -- 274
	end -- 274
	for ____, row in ipairs(labels) do -- 277
		row.label.y = card.height - row.top -- 278
		card:addChild(row.label) -- 279
	end -- 279
	return card -- 281
end -- 185
function ____exports.createRemixTranscript() -- 284
	local node = Node() -- 285
	node.tag = "remix-transcript" -- 286
	node.anchor = Vec2.zero -- 287
	local scroll = ScrollArea({ -- 288
		width = 1, -- 288
		height = 1, -- 288
		paddingX = 0, -- 288
		paddingY = 40, -- 288
		scrollBar = false -- 288
	}) -- 288
	scroll.tag = "remix-scroll" -- 289
	scroll:addTo(node) -- 290
	local latest = createGoIcon("down", 18, goTheme.buttonText) -- 291
	local latestButton = Node() -- 292
	latestButton.tag = "remix-latest" -- 293
	latestButton.size = Size(44, 44) -- 294
	latestButton.anchor = Vec2(0.5, 0.5) -- 295
	latestButton.touchEnabled = true -- 296
	latestButton.swallowTouches = true -- 297
	latestButton.order = 3 -- 298
	latestButton:addTo(node) -- 299
	local hintBackground = DrawNode() -- 300
	hintBackground.order = 1 -- 301
	hintBackground:addTo(latestButton) -- 302
	latest.order = 2 -- 303
	latest:addTo(latestButton) -- 304
	latest.position = Vec2(22, 22) -- 305
	pressFeedback(latestButton) -- 306
	local width = 1 -- 307
	local height = 1 -- 308
	local scale = 1 -- 309
	local zh = true -- 310
	local total = 0 -- 311
	local following = true -- 312
	local touching = false -- 313
	local layingOut = false -- 314
	local lastTouchMotion = 0 -- 315
	local rows = {} -- 316
	local function maxOffset() -- 317
		return math.max(0, total - height) -- 317
	end -- 317
	hintBackground:drawDot( -- 318
		Vec2(22, 22), -- 318
		17, -- 318
		Color(goTheme.border) -- 318
	) -- 318
	hintBackground:drawDot( -- 319
		Vec2(22, 22), -- 319
		16, -- 319
		Color(goTheme.panel) -- 319
	) -- 319
	local hintVisible -- 320
	local function updateHint() -- 321
		local visible = maxOffset() > 24 and not following -- 322
		if hintVisible == visible then -- 322
			return -- 323
		end -- 323
		hintVisible = visible -- 324
		latestButton.visible = visible -- 325
	end -- 321
	scroll:slot( -- 327
		"ScrollTouchBegan", -- 327
		function() -- 327
			touching = true -- 328
			lastTouchMotion = App.runningTime -- 329
		end -- 327
	) -- 327
	scroll:onTapMoved(function() -- 331
		lastTouchMotion = App.runningTime -- 332
	end) -- 331
	scroll:slot( -- 334
		"ScrollTouchEnded", -- 334
		function() -- 334
			touching = false -- 335
			following = maxOffset() - scroll.offset.y <= 24 -- 336
			updateHint() -- 337
		end -- 334
	) -- 334
	scroll:slot( -- 339
		"Scrolled", -- 339
		function() -- 339
			if layingOut then -- 339
				return -- 340
			end -- 340
			following = maxOffset() - scroll.offset.y <= 24 -- 341
			updateHint() -- 343
		end -- 339
	) -- 339
	latestButton:onTapped(function() -- 345
		scroll:unschedule() -- 346
		touching = false -- 347
		following = true -- 348
		scroll.offset = Vec2( -- 349
			0, -- 349
			maxOffset() -- 349
		) -- 349
		updateHint() -- 350
	end) -- 345
	return { -- 352
		node = node, -- 353
		isInteracting = function(self) -- 354
			if touching and App.runningTime - lastTouchMotion > 0.3 then -- 354
				touching = false -- 356
			end -- 356
			return touching -- 357
		end, -- 354
		scrollBy = function(self, amount) -- 359
			scroll:unschedule() -- 360
			following = false -- 361
			scroll.offset = Vec2( -- 362
				0, -- 362
				math.max( -- 362
					0, -- 362
					math.min( -- 362
						maxOffset(), -- 362
						scroll.offset.y + amount -- 362
					) -- 362
				) -- 362
			) -- 362
			scroll.view:moveAndCullItems(Vec2.zero) -- 363
			following = maxOffset() - scroll.offset.y <= 24 -- 364
			updateHint() -- 366
		end, -- 359
		update = function(self, detail, w, h, fontScale, chinese, actions) -- 368
			if actions == nil then -- 368
				actions = {} -- 374
			end -- 374
			local anchor = __TS__ArrayFind( -- 376
				rows, -- 376
				function(____, row) return row.node.y > 0 and row.node.y - row.node.height < height end -- 376
			) -- 376
			local anchorY = anchor and anchor.node.y -- 377
			local oldOffset = scroll.offset.y -- 378
			local layoutChanged = width ~= w or height ~= h or scale ~= fontScale or zh ~= chinese -- 379
			width = w -- 380
			height = h -- 381
			scale = fontScale -- 382
			zh = chinese -- 383
			node.size = Size(width, height) -- 384
			scroll.position = Vec2(width / 2, height / 2) -- 385
			latestButton.position = Vec2(width / 2, 17) -- 386
			local previous = rows -- 387
			local previousById = {} -- 388
			local nextById = {} -- 389
			for ____, row in ipairs(previous) do -- 390
				previousById[row.id] = row -- 390
			end -- 390
			local changed = layoutChanged -- 391
			rows = __TS__ArrayMap( -- 392
				itemsFor(detail, zh, actions), -- 392
				function(____, item) -- 392
					local ____safeJsonEncode_36 = safeJsonEncode -- 394
					local ____item_id_31 = item.id -- 395
					local ____item_title_32 = item.title -- 396
					local ____item_text_33 = item.text -- 397
					local ____item_user_34 = item.user -- 398
					local ____item_activity_35 = item.activity -- 399
					local ____opt_29 = item.actions -- 399
					local signature = (____safeJsonEncode_36({ -- 393
						id = ____item_id_31, -- 395
						title = ____item_title_32, -- 396
						text = ____item_text_33, -- 397
						user = ____item_user_34, -- 398
						activity = ____item_activity_35, -- 399
						actions = ____opt_29 and __TS__ArrayMap( -- 400
							item.actions, -- 400
							function(____, action) return {action.id, action.text, action.primary == true} end -- 400
						) -- 400
					})) or "" -- 400
					local existing = previousById[item.id] -- 402
					if not layoutChanged and (existing and existing.signature) == signature then -- 402
						nextById[item.id] = existing.node -- 404
						return existing -- 405
					end -- 405
					changed = true -- 407
					local card = makeCard(item, width, scale, zh) -- 408
					scroll.view:addChild(card) -- 409
					nextById[item.id] = card -- 410
					return {id = item.id, signature = signature, node = card} -- 411
				end -- 392
			) -- 392
			for ____, row in ipairs(previous) do -- 413
				if nextById[row.id] ~= row.node then -- 413
					row.node:removeFromParent(true) -- 415
					changed = true -- 416
				end -- 416
			end -- 416
			if not changed then -- 416
				return -- 418
			end -- 418
			layingOut = true -- 419
			scroll.offset = Vec2.zero -- 420
			total = 0 -- 421
			for ____, row in ipairs(rows) do -- 422
				row.node.position = Vec2(0, height - total) -- 423
				total = total + (row.node.height + 22) -- 424
			end -- 424
			if #rows > 0 then -- 424
				total = total - 22 -- 426
			end -- 426
			scroll:resetSize(width, height, width, total) -- 427
			local pinned = following and not touching -- 428
			local ____anchor_39 -- 429
			if anchor then -- 429
				____anchor_39 = __TS__ArrayFind( -- 429
					rows, -- 429
					function(____, row) return row.id == anchor.id end -- 429
				) -- 429
			else -- 429
				____anchor_39 = nil -- 429
			end -- 429
			local replacement = ____anchor_39 -- 429
			local offset = pinned and maxOffset() or (replacement and anchorY ~= nil and anchorY - replacement.node.y or oldOffset) -- 430
			scroll.offset = Vec2( -- 431
				0, -- 431
				math.max( -- 431
					0, -- 431
					math.min( -- 431
						maxOffset(), -- 431
						offset -- 431
					) -- 431
				) -- 431
			) -- 431
			scroll.view:moveAndCullItems(Vec2.zero) -- 432
			layingOut = false -- 433
			updateHint() -- 435
		end -- 368
	} -- 368
end -- 284
return ____exports -- 284