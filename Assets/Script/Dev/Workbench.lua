-- [yue]: Script\Dev\Workbench.yue
local _ENV = Dora(Dora.ImGui) -- 2
local App <const> = App -- 3
local Director <const> = Director -- 3
local Buffer <const> = Buffer -- 3
local math <const> = math -- 3
local Color <const> = Color -- 3
local require <const> = require -- 3
local Texture2D <const> = Texture2D -- 3
local Path <const> = Path -- 3
local Content <const> = Content -- 3
local ImageTexture <const> = ImageTexture -- 3
local Vec2 <const> = Vec2 -- 3
local GetCursorPosX <const> = GetCursorPosX -- 3
local GetCursorPosY <const> = GetCursorPosY -- 3
local PushStyleColor <const> = PushStyleColor -- 3
local Button <const> = Button -- 3
local SetCursorPos <const> = SetCursorPos -- 3
local Dummy <const> = Dummy -- 3
local ipairs <const> = ipairs -- 3
local table <const> = table -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local GetTextLineHeight <const> = GetTextLineHeight -- 3
local Text <const> = Text -- 3
local type <const> = type -- 3
local Label <const> = Label -- 3
local RenderTarget <const> = RenderTarget -- 3
local GetCursorScreenPos <const> = GetCursorScreenPos -- 3
local PushClipRect <const> = PushClipRect -- 3
local os <const> = os -- 3
local TextColored <const> = TextColored -- 3
local SetNextWindowBgAlpha <const> = SetNextWindowBgAlpha -- 3
local PushStyleVar <const> = PushStyleVar -- 3
local BeginPopup <const> = BeginPopup -- 3
local OpenPopup <const> = OpenPopup -- 3
local SetNextWindowPos <const> = SetNextWindowPos -- 3
local CloseCurrentPopup <const> = CloseCurrentPopup -- 3
local Separator <const> = Separator -- 3
local DrawNode <const> = DrawNode -- 3
local SetNextWindowPosCenter <const> = SetNextWindowPosCenter -- 3
local SetNextWindowSizeConstraints <const> = SetNextWindowSizeConstraints -- 3
local BeginPopupModal <const> = BeginPopupModal -- 3
local BeginChild <const> = BeginChild -- 3
local SetNextItemWidth <const> = SetNextItemWidth -- 3
local SetKeyboardFocusHere <const> = SetKeyboardFocusHere -- 3
local InputText <const> = InputText -- 3
local InputTextMultiline <const> = InputTextMultiline -- 3
local IsItemActive <const> = IsItemActive -- 3
local SameLine <const> = SameLine -- 3
local emit <const> = emit -- 3
local thread <const> = thread -- 3
local SetNextWindowSize <const> = SetNextWindowSize -- 3
local Begin <const> = Begin -- 3
local TextWrapped <const> = TextWrapped -- 3
local SetScrollY <const> = SetScrollY -- 3
local PushTextWrapPos <const> = PushTextWrapPos -- 3
local Combo <const> = Combo -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(entries) -- 25
	local _obj_0 = entries[1] -- 25
	if _obj_0 ~= nil then -- 25
		return _obj_0.projectPath -- 25
	end -- 25
	return nil -- 25
end -- 25
local _anon_func_1 = function(gold, i, muted, page) -- 387
	if page == i then -- 387
		return gold -- 387
	else -- 387
		return muted -- 387
	end -- 387
end -- 387
local _anon_func_2 = function(server) -- 405
	if server ~= nil then -- 405
		return server.url -- 405
	end -- 405
	return nil -- 405
end -- 405
local _anon_func_3 = function(zh) -- 575
	if zh then -- 575
		return { -- 575
			"最近打开", -- 575
			"名称升序", -- 575
			"名称降序" -- 575
		} -- 575
	else -- 575
		return { -- 575
			"Recent", -- 575
			"Name A-Z", -- 575
			"Name Z-A" -- 575
		} -- 575
	end -- 575
end -- 575
return function(host) -- 5
	local page = 1 -- 6
	local startup, message, choices -- 7
	local creating = false -- 8
	local open -- 9
	open = function(root, prompt, intent) -- 9
		if App.webIDEEnabled then -- 10
			return host.open(root, prompt, intent) -- 11
		else -- 13
			message = App.locale:match("^zh") and "内嵌 Web IDE 已停用，请使用浏览器访问。" or "Embedded IDE disabled. Open the browser IDE." -- 13
		end -- 10
	end -- 9
	local play -- 14
	play = function(root) -- 14
		local project = Director:findProjectEntry(root, false) -- 15
		if project then -- 15
			return host.runProject(project) -- 16
		else -- 18
			message = App.locale:match("^zh") and "没有可运行的入口，请先在编辑器中构建项目。" or "No runnable entry. Build the project in the editor first." -- 18
		end -- 15
	end -- 14
	local community -- 19
	community = function(root, run) -- 19
		if not run then -- 20
			return open(root, nil, "communityOpen") -- 20
		end -- 20
		local entries = host.scan(root) -- 21
		if #entries > 1 then -- 22
			choices = entries -- 23
		else -- 25
			return play(_anon_func_0(entries) or root) -- 25
		end -- 22
	end -- 19
	local query = Buffer(128) -- 26
	local projectName = Buffer(128) -- 27
	local language, order = 1, math.tointeger(host.config.workbenchOrder) or 1 -- 29
	if not (1 <= order and order <= 3) then -- 30
		order = 1 -- 30
	end -- 30
	local notice = "" -- 31
	local gold = Color(0xffffce67) -- 32
	local muted = Color(0xffaeb4bf) -- 33
	local panel = Color(0xff202224) -- 34
	local ink = Color(0xff141516) -- 35
	local catalog = nil -- 36
	local prompt = Buffer(8192) -- 37
	local useAgent, tutorial = true, false -- 38
	local types = require("Script.Dev.ProjectTemplates").folderProjectTypes -- 39
	local projects = require("Script.Dev.ProjectCreate") -- 40
	local recentsStore = require("Script.Dev.RecentProjects") -- 41
	local gridPosition -- 42
	gridPosition = function(index, columns, dx, dy) -- 42
		return (index - 1) % columns * dx, math.floor((index - 1) / columns) * dy -- 43
	end -- 42
	local textures = { } -- 45
	local texture -- 46
	texture = function(name) -- 46
		textures[name] = textures[name] or Texture2D(Path(Content.assetPath, "Image", "Workbench", name .. ".png")) -- 47
		return textures[name] -- 48
	end -- 46
	local transparent = Color(0x00000000) -- 49
	local icon -- 50
	icon = function(name, tint) -- 50
		local tex = texture(name) -- 51
		if tex then -- 51
			return ImageTexture(tex, Vec2(18, 18), transparent, tint or Color(0xffffffff)) -- 52
		end -- 51
	end -- 50
	local primary -- 53
	primary = function(label, width, arrow) -- 53
		if arrow == nil then -- 53
			arrow = false -- 53
		end -- 53
		local x, y = GetCursorPosX(), GetCursorPosY() -- 54
		local clicked = false -- 55
		PushStyleColor("Button", gold, function() -- 56
			return PushStyleColor("ButtonHovered", Color(0xffffdc8c), function() -- 57
				return PushStyleColor("ButtonActive", Color(0xffebb14e), function() -- 58
					return PushStyleColor("Text", ink, function() -- 59
						clicked = Button((arrow and label .. "   " or label), Vec2(width, 40)) -- 60
						if arrow then -- 61
							SetCursorPos(Vec2(x + width - 30, y + 11)) -- 62
							icon("ArrowUpRight", ink) -- 63
							SetCursorPos(Vec2(x, y)) -- 64
							return Dummy(Vec2(width, 40)) -- 65
						end -- 61
					end) -- 59
				end) -- 58
			end) -- 57
		end) -- 56
		return clicked -- 66
	end -- 53
	local art = { -- 67
		"project-3", -- 67
		"template-ts", -- 67
		"project-1", -- 67
		"template-tsx", -- 67
		"project-2" -- 67
	} -- 67
	local covers -- 68
	do -- 68
		local _accum_0 = { } -- 68
		local _len_0 = 1 -- 68
		for _index_0 = 1, #art do -- 68
			local name = art[_index_0] -- 68
			_accum_0[_len_0] = texture(name) -- 68
			_len_0 = _len_0 + 1 -- 68
		end -- 68
		covers = _accum_0 -- 68
	end -- 68
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 69
	local list, resume = { }, nil -- 70
	local refresh -- 71
	refresh = function(games) -- 71
		local history = host.config.webIDERecentProjects -- 72
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 73
			return -- 73
		end -- 73
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 74
		local recents = { } -- 75
		local _list_0 = recentsStore.parse(history) -- 76
		for _index_0 = 1, #_list_0 do -- 76
			local item = _list_0[_index_0] -- 76
			recents[item.projectRoot] = item.lastOpenedAt -- 77
		end -- 76
		list, resume = { }, nil -- 78
		local needle = query.text:lower() -- 79
		for i, game in ipairs(games) do -- 80
			local name = host.title(game) -- 81
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 82
			local item = { -- 83
				cover = (i - 1) % #art + 1, -- 83
				game = game, -- 83
				root = root, -- 83
				name = name, -- 83
				time = recents[root] or 0 -- 83
			} -- 83
			if item.time > 0 and (not resume or resume.time < item.time) then -- 84
				resume = item -- 85
			end -- 84
			if name:lower():find(needle, 1, true) then -- 86
				list[#list + 1] = item -- 86
			end -- 86
		end -- 80
		return table.sort(list, function(a, b) -- 87
			if order == 1 and a.time ~= b.time then -- 88
				return a.time > b.time -- 89
			end -- 88
			if order == 3 then -- 90
				return a.name > b.name -- 91
			end -- 90
			return a.name < b.name -- 92
		end) -- 87
	end -- 71
	local at -- 94
	at = function(x, y) -- 94
		return SetCursorPos(Vec2(x, y)) -- 94
	end -- 94
	local command -- 95
	command = function(id, symbol, label, w, h, tint, tip) -- 95
		if h == nil then -- 95
			h = 40 -- 95
		end -- 95
		if tint == nil then -- 95
			tint = nil -- 95
		end -- 95
		if tip == nil then -- 95
			tip = nil -- 95
		end -- 95
		local x, y = GetCursorPosX(), GetCursorPosY() -- 96
		local clicked = Button("##" .. id, Vec2(w, h)) -- 97
		if tip and IsItemHovered() and not clicked then -- 98
			SetTooltip(tip) -- 98
		end -- 98
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 99
		icon(symbol, tint) -- 100
		if label then -- 101
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 102
			Text(label) -- 103
		end -- 101
		at(x, y) -- 104
		Dummy(Vec2(w, h)) -- 105
		return clicked -- 106
	end -- 95
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 107
	local titles = { } -- 109
	local heading -- 110
	heading = function(key, text, size, limit, tint) -- 110
		local cache = type(key) == "table" and key or titles -- 111
		local slot = cache == titles and key or "heading" -- 112
		local entry = cache[slot] -- 113
		if not (entry and entry.text == text and entry.size == size) then -- 114
			entry = { -- 115
				text = text, -- 115
				size = size -- 115
			} -- 115
			cache[slot] = entry -- 116
			Director.systemScheduler:schedule(function() -- 118
				do -- 119
					local label = Label("sarasa-mono-sc-regular", size, true) -- 119
					if label then -- 119
						label.outlineColor = Color(0xffffffff) -- 120
						label.outlineWidth = 0.07 -- 121
						label.text = text -- 122
						entry.w, entry.h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 123
						label.position = Vec2(entry.w / 2, entry.h / 2) -- 124
						entry.target = RenderTarget(entry.w, entry.h) -- 125
						entry.target:renderWithClear(label, transparent) -- 126
					end -- 119
				end -- 119
				return true -- 127
			end) -- 118
		end -- 114
		local p = GetCursorScreenPos() -- 128
		if not entry.target then -- 129
			PushClipRect(p, p + Vec2(limit, size + 4), true, function() -- 130
				return Text(text) -- 130
			end) -- 130
			return -- 131
		end -- 129
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 132
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h), transparent, tint or Color(0xffffffff)) -- 133
		end) -- 132
	end -- 110
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 134
	local artwork -- 135
	artwork = function(tex, x, y, w, h) -- 135
		if not tex then -- 136
			return -- 136
		end -- 136
		local scale = math.max(w / tex.width, h / tex.height) -- 137
		local tw, th = tex.width * scale, tex.height * scale -- 138
		at(x, y) -- 139
		local p = GetCursorScreenPos() -- 140
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 141
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 142
			return ImageTexture(tex, Vec2(tw, th)) -- 143
		end) -- 141
	end -- 135
	local cover -- 144
	cover = function(item, x, y, w, h) -- 144
		return artwork((item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover], x, y, w, h) -- 145
	end -- 144
	local languages = { -- 146
		ts = "TypeScript", -- 146
		tsx = "TypeScript", -- 146
		lua = "Lua", -- 146
		yue = "YueScript", -- 146
		tl = "Teal" -- 146
	} -- 146
	local metadata -- 147
	metadata = function(item, zh) -- 147
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 148
		if item.time > 0 then -- 149
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 150
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 151
			if mins >= 1440 then -- 152
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 153
			elseif mins >= 60 then -- 154
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 155
			end -- 152
			if name ~= "" then -- 156
				name = name .. "  ·  " -- 156
			end -- 156
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 157
		end -- 149
		return TextColored(muted, name) -- 158
	end -- 147
	local pendingDelete -- 159
	local deleteError = false -- 160
	local popup -- 161
	popup = function(id, inside) -- 161
		SetNextWindowBgAlpha(1) -- 162
		return PushStyleVar("WindowPadding", Vec2(8, 8), function() -- 163
			return PushStyleVar("PopupRounding", 8, function() -- 164
				return PushStyleVar("PopupBorderSize", 1, function() -- 165
					return PushStyleVar("ItemSpacing", Vec2(6, 4), function() -- 166
						return PushStyleColor("Border", Color(0xff44464a), function() -- 167
							return BeginPopup(id, inside) -- 168
						end) -- 167
					end) -- 166
				end) -- 165
			end) -- 164
		end) -- 163
	end -- 161
	local more -- 169
	more = function(item, zh, size) -- 169
		if size == nil then -- 169
			size = 36 -- 169
		end -- 169
		local anchor = GetCursorScreenPos() -- 170
		if command("more", "Ellipsis", nil, size, size, nil, (zh and "更多操作" or "More actions")) then -- 171
			OpenPopup("actions") -- 172
		end -- 171
		local w = zh and 158 or 190 -- 173
		local above = anchor.y + size + 156 > App.visualSize.height -- 174
		local x = math.max(w + 24, anchor.x + size) -- 175
		SetNextWindowPos(Vec2(x, above and anchor.y - 6 or anchor.y + size + 6), "Always", Vec2(1, above and 1 or 0)) -- 176
		return popup("actions", function() -- 177
			return PushStyleColor("Button", transparent, function() -- 178
				return PushStyleColor("ButtonHovered", Color(0xff383b40), function() -- 179
					return PushStyleColor("ButtonActive", Color(0xff474a50), function() -- 180
						if command("open", "FolderOpen", (zh and "打开项目" or "Open project"), w, 38, muted) then -- 181
							CloseCurrentPopup() -- 182
							open(item.root) -- 183
						end -- 181
						if command("run", "Play", (zh and "运行游戏" or "Run game"), w, 38, muted) then -- 184
							CloseCurrentPopup() -- 185
							play(item.root) -- 186
						end -- 184
						Separator() -- 187
						local danger = Color(0xffff897e) -- 188
						return PushStyleColor("Text", danger, function() -- 189
							return PushStyleColor("ButtonHovered", Color(0xff482c2c), function() -- 190
								if command("delete", "Trash2", (zh and "删除项目…" or "Delete project…"), w, 38, danger) then -- 191
									CloseCurrentPopup() -- 192
									pendingDelete = item -- 193
									deleteError = false -- 194
								end -- 191
							end) -- 190
						end) -- 189
					end) -- 180
				end) -- 179
			end) -- 178
		end) -- 177
	end -- 169
	local fade = RenderTarget(256, 2) -- 197
	local draw = DrawNode() -- 198
	local dark = Color(0xff1a1d20) -- 199
	draw:drawVertices({ -- 201
		{ -- 201
			Vec2(0, 0), -- 201
			dark -- 201
		}, -- 201
		{ -- 201
			Vec2(256, 0), -- 201
			transparent -- 201
		}, -- 201
		{ -- 202
			Vec2(256, 2), -- 202
			transparent -- 202
		}, -- 202
		{ -- 202
			Vec2(0, 2), -- 202
			dark -- 202
		} -- 202
	}) -- 200
	fade:renderWithClear(draw, transparent) -- 204
	local templateWidths = { -- 205
		106, -- 205
		51, -- 205
		58, -- 205
		50, -- 205
		96, -- 205
		44, -- 205
		87, -- 205
		87 -- 205
	} -- 205
	local createDialog -- 206
	createDialog = function(zh, width, height, opened) -- 206
		local window = math.min(892, width - 36) -- 207
		local margin = window < 720 and 16 or 28 -- 208
		local body = window - 2 * margin -- 209
		local short = height < 580 -- 210
		SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 211
		SetNextWindowSizeConstraints(Vec2(window, 0), Vec2(window, height - 20)) -- 212
		SetNextWindowBgAlpha(1) -- 213
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 214
			return PushStyleVar("WindowRounding", 14, function() -- 215
				return PushStyleVar("WindowBorderSize", 1, function() -- 216
					return PushStyleColor("PopupBg", panel, function() -- 217
						return PushStyleColor("Border", Color(0xff564b40), function() -- 218
							return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 219
								return BeginPopupModal("new-project", { -- 220
									"NoTitleBar", -- 220
									"AlwaysAutoResize", -- 220
									"NoMove" -- 220
								}, function() -- 220
									local header = short and 76 or 108 -- 221
									BeginChild("art", Vec2(window, header), { }, { -- 222
										"NoScrollbar", -- 222
										"NoScrollWithMouse" -- 222
									}, function() -- 222
										local left = zh and 344 or 392 -- 223
										if window - left >= 220 then -- 224
											local step = (window - left) / #covers -- 225
											for i, index in ipairs({ -- 226
												5, -- 226
												2, -- 226
												3, -- 226
												4, -- 226
												1 -- 226
											}) do -- 226
												artwork(covers[index], left + (i - 1) * step, 0, step - 5, header) -- 227
											end -- 226
											at(left, 0) -- 228
											ImageTexture(fade.texture, Vec2(step, header)) -- 229
										end -- 224
										at(margin - 6, short and 6 or 32) -- 230
										heading("create", (zh and "新建项目" or "New project"), 27, body) -- 231
										at(margin, header - 30) -- 232
										TextColored(muted, zh and "描述游戏想法，或跳过 AI 直接创建。" or "Describe your game or skip AI.") -- 233
										at(window - 50, 12) -- 234
										return PushStyleColor("Button", Color(0xe51a1b1d), function() -- 235
											if Button("×", Vec2(34, 34)) then -- 236
												notice = "" -- 237
												CloseCurrentPopup() -- 238
											end -- 236
											if IsItemHovered() then -- 239
												return SetTooltip((zh and "取消" or "Cancel")) -- 239
											end -- 239
										end) -- 235
									end) -- 222
									local x, y = 0, header + 30 -- 240
									PushStyleVar("FrameRounding", 17, function() -- 241
										return PushStyleVar("FramePadding", Vec2(4, 6), function() -- 242
											return PushStyleVar("FrameBorderSize", 1, function() -- 243
												for i, label in ipairs(types) do -- 244
													local w = templateWidths[i] -- 245
													if x + w > body then -- 246
														x, y = 0, y + 42 -- 247
													end -- 246
													at(margin + x, y) -- 248
													local selected = language == i -- 249
													PushStyleColor("Button", (selected and Color(0xff493724) or panel), function() -- 250
														return PushStyleColor("Border", (selected and Color(0xffb78130) or Color(0xff404246)), function() -- 251
															return PushStyleColor("Text", (selected and gold or muted), function() -- 252
																if Button(label, Vec2(w, 34)) then -- 253
																	language = i -- 254
																	if i ~= 1 then -- 255
																		tutorial = false -- 255
																	end -- 255
																end -- 253
															end) -- 252
														end) -- 251
													end) -- 250
													x = x + (w + 7) -- 256
												end -- 244
											end) -- 243
										end) -- 242
									end) -- 241
									if body - x < 156 or y > header + 30 then -- 257
										x, y = 0, y + 66 -- 258
									end -- 257
									at(margin + x, y - 3) -- 259
									PushStyleVar("FrameBorderSize", 1, function() -- 260
										return PushStyleColor("FrameBg", ink, function() -- 261
											return PushStyleColor("Border", Color(0xff86817b), function() -- 262
												SetNextItemWidth(body - x) -- 263
												if opened then -- 264
													SetKeyboardFocusHere() -- 264
												end -- 264
												return InputText("##project-name", projectName) -- 265
											end) -- 262
										end) -- 261
									end) -- 260
									at(margin + x + 4, y - 26) -- 266
									TextColored(muted, zh and "项目名称" or "Project name") -- 267
									y = y + (short and 52 or 60) -- 268
									if useAgent then -- 269
										at(margin, y) -- 270
										local h = short and 86 or 148 -- 271
										PushStyleColor("FrameBg", Color(0xff2b2827), function() -- 272
											return PushStyleVar("FrameBorderSize", 1, function() -- 273
												return InputTextMultiline("##prompt", prompt, Vec2(body, h)) -- 274
											end) -- 273
										end) -- 272
										if prompt.text == "" and not IsItemActive() then -- 275
											at(margin + 14, y + 10) -- 276
											TextColored(muted, zh and "描述你想做的游戏，比如玩法、画风和操作方式…" or "Describe your game, art style and controls…") -- 277
										end -- 275
										y = y + (h + 14) -- 278
									end -- 269
									if notice ~= "" then -- 279
										at(margin, y) -- 280
										TextColored(gold, notice) -- 281
										y = y + 32 -- 282
									end -- 279
									at(margin, y) -- 283
									PushStyleColor("Button", transparent, function() -- 284
										if Button((useAgent and (zh and "跳过 AI 创建" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 285
											useAgent, tutorial = not useAgent, false -- 286
											notice = "" -- 287
										end -- 285
										SameLine() -- 288
										if Button(zh and "从仓库导入" or "Import Git") then -- 289
											CloseCurrentPopup() -- 290
											emit("RepositoryImport", nil) -- 291
										end -- 289
										if App.webIDEEnabled then -- 292
											if body >= 390 then -- 293
												SameLine() -- 293
											end -- 293
											if Button((tutorial and (zh and "退出教学" or "Exit tutorial") or (zh and "新手教学" or "Tutorial"))) then -- 294
												tutorial = not tutorial -- 295
												if tutorial then -- 296
													language, useAgent = 1, false -- 296
												end -- 296
												notice = "" -- 297
											end -- 294
										end -- 292
									end) -- 284
									if body < (zh and 510 or 565) then -- 298
										y = y + 48 -- 298
									end -- 298
									if body < 390 then -- 299
										y = y + 48 -- 299
									end -- 299
									at(margin + body - 146, y) -- 300
									if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 146) then -- 301
										local name = projectName.text:match("^%s*(.-)%s*$") -- 302
										local root = host.config.writablePath -- 303
										local errorCode = projects.validate(root, name) -- 304
										if errorCode == "InvalidName" then -- 305
											notice = zh and "请输入有效项目名称" or "Invalid project name" -- 306
										elseif errorCode == "TargetExisted" then -- 307
											notice = zh and "项目已经存在" or "Project already exists" -- 308
										elseif useAgent and not prompt.text:find("%S") then -- 309
											notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 310
										elseif not creating then -- 311
											creating = true -- 312
											local kind, initial = types[language], useAgent and prompt.text or nil -- 313
											local intent = tutorial and "tutorial" or "created" -- 314
											CloseCurrentPopup() -- 315
											thread(function() -- 316
												local result = projects.create(root, name, kind) -- 317
												creating = false -- 318
												if not result.success then -- 319
													message = result.message or (zh and "创建项目失败" or "Failed to create project") -- 320
													return -- 321
												end -- 319
												host.refresh() -- 322
												if result.message and result.message ~= "" then -- 323
													message = result.message -- 324
												elseif App.webIDEEnabled then -- 325
													return open(result.root, initial, intent) -- 326
												end -- 323
											end) -- 316
										end -- 305
									end -- 301
									at(margin, y + 40) -- 327
									return Dummy(Vec2(body, margin)) -- 328
								end) -- 220
							end) -- 219
						end) -- 218
					end) -- 217
				end) -- 216
			end) -- 215
		end) -- 214
	end -- 206
	return function(games, tools, server, logo, requestedPage, starting) -- 329
		page = requestedPage or page -- 330
		local zh = (App.locale:match("^zh") ~= nil) -- 331
		if requestedPage == 4 then -- 332
			settings(server, zh, 0, true) -- 332
		end -- 332
		local width, height = App.visualSize.width, App.visualSize.height -- 333
		local small = width <= (zh and 720 or 810) -- 334
		local pad = math.max((small and 28 or width <= 960 and 32 or 48), (width - 1184) / 2) -- 335
		local span = width - pad * 2 -- 336
		local labels -- 337
		if zh then -- 337
			labels = { -- 337
				"项目", -- 337
				"社区", -- 337
				"工具", -- 337
				"设置" -- 337
			} -- 337
		else -- 337
			labels = { -- 337
				"Projects", -- 337
				"Community", -- 337
				"Tools", -- 337
				"Settings" -- 337
			} -- 337
		end -- 337
		SetNextWindowPos(Vec2.zero) -- 338
		SetNextWindowSize(Vec2(width, height)) -- 339
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 340
			return PushStyleVar("FrameRounding", 7, function() -- 341
				return PushStyleVar("ChildRounding", 8, function() -- 342
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 343
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 344
							return PushStyleColor("WindowBg", ink, function() -- 345
								return PushStyleColor("PopupBg", Color(0xff242629), function() -- 346
									return PushStyleColor("Button", Color(0xff242528), function() -- 347
										return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 348
											return PushStyleColor("FrameBg", Color(0xff242528), function() -- 349
												return Begin("Dora SSR##Workbench", host.flags, function() -- 350
													if starting then -- 351
														startup = startup or require("Script.Dev.Startup")(server, primary) -- 352
														do -- 353
															local selected = startup(width, height, zh, logo) -- 353
															if selected then -- 353
																host.enter(selected) -- 354
															end -- 353
														end -- 353
														return -- 355
													end -- 351
													startup = nil -- 356
													if choices or message then -- 357
														OpenPopup("workbench-action") -- 358
														BeginPopup("workbench-action", function() -- 359
															if choices then -- 360
																for _index_0 = 1, #choices do -- 361
																	local entry = choices[_index_0] -- 361
																	if Button(entry.projectPath) then -- 362
																		choices = nil -- 363
																		play(entry.projectPath) -- 364
																		CloseCurrentPopup() -- 365
																		break -- 366
																	end -- 362
																end -- 361
															else -- 368
																TextWrapped(message) -- 368
															end -- 360
															if Button((zh and "关闭" or "Close"), Vec2(100, 36)) then -- 369
																message, choices = nil, nil -- 370
																return CloseCurrentPopup() -- 371
															end -- 369
														end) -- 359
													end -- 357
													local top = small and 111 or 68 -- 372
													PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 373
														return BeginChild("header", Vec2(width, top), function() -- 374
															at(pad + 7, 16) -- 375
															if logo then -- 376
																ImageTexture(logo, Vec2(36, 36)) -- 376
															end -- 376
															at(pad + 47, 20) -- 377
															heading("brand", "Dora", 24, 62, gold) -- 378
															at(pad + 105, 20) -- 379
															heading("brandSSR", "SSR", 24, 48) -- 380
															local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 381
															local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 382
															for i, label in ipairs(labels) do -- 383
																local x = nav + (i - 1) * step -- 384
																at(x, small and 66 or 12) -- 385
																PushStyleColor("Button", transparent, function() -- 386
																	return PushStyleColor("Text", (_anon_func_1(gold, i, muted, page)), function() -- 387
																		if Button(label, Vec2(step - 4, 42)) then -- 388
																			notice = "" -- 389
																			page = i -- 390
																			return SetScrollY(0) -- 391
																		end -- 388
																	end) -- 387
																end) -- 386
																if i == page then -- 392
																	at(x + step * 0.5 - 18, top - 4) -- 393
																	PushStyleColor("ChildBg", gold, function() -- 394
																		return BeginChild("active", Vec2(34, 3), function() -- 395
																			return nil -- 395
																		end) -- 395
																	end) -- 394
																end -- 392
															end -- 383
															at(width - pad - (zh and 134 or 166), 23) -- 396
															TextColored(Color(0xff74d8a6), "●") -- 397
															at(width - pad - (zh and 118 or 150), 12) -- 398
															PushStyleColor("Button", transparent, function() -- 399
																if Button((zh and "浏览器访问   " or "Browser access   "), Vec2((zh and 118 or 150), 42)) then -- 400
																	return OpenPopup("browser-access") -- 401
																end -- 400
															end) -- 399
															at(width - pad - 21, 24) -- 402
															icon("ArrowUpRight", muted) -- 403
															return popup("browser-access", function() -- 404
																Text(_anon_func_2(server) or "localhost:8866") -- 405
																TextColored(gold, host.code()) -- 406
																if Button(zh and "在浏览器打开" or "Open in browser") then -- 407
																	return App:openURL("http://localhost:8866") -- 408
																end -- 407
															end) -- 404
														end) -- 374
													end) -- 373
													local y = top + (small and 18 or 35) -- 409
													if page == 2 then -- 410
														catalog = catalog or host.community(community) -- 411
														catalog:update(pad, top, span, height - top) -- 412
														return -- 413
													end -- 410
													if page == 4 or page == 3 then -- 414
														local body = math.min(span, page == 4 and 1080 or 960) -- 415
														at((width - body) / 2, y) -- 416
														BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 417
															if page == 4 then -- 418
																settings(server, zh, body) -- 419
																return -- 420
															end -- 418
															heading("tools", (zh and "工具" or "Tools"), 27, body) -- 421
															at(body - 118, 0) -- 422
															if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 423
																host.refresh() -- 424
															end -- 423
															at(0, 48) -- 425
															TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 426
															local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 427
															local cell = math.floor((body - 24 * (n - 1)) / n) -- 428
															local i = 0 -- 429
															for _index_0 = 1, #tools do -- 430
																local tool = tools[_index_0] -- 430
																if tool.builtin and tool.entryName == "ResourceDownloader" then -- 431
																	goto _continue_0 -- 431
																end -- 431
																i = i + 1 -- 432
																local x, row = gridPosition(i, n, cell + 24, 100) -- 433
																row = row + 102 -- 434
																at(x, row) -- 435
																if Button("##tool" .. i, Vec2(cell, 76)) then -- 436
																	host.run(tool) -- 437
																end -- 436
																at(x + 22, row + 29) -- 438
																icon("Wrench", gold) -- 439
																at(x + 56, row + 28) -- 440
																Text(host.title(tool)) -- 441
																::_continue_0:: -- 431
															end -- 430
														end) -- 417
														return -- 442
													end -- 414
													if pendingDelete then -- 443
														OpenPopup("delete-project") -- 444
														SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 445
														SetNextWindowBgAlpha(1) -- 446
														PushStyleColor("PopupBg", panel, function() -- 447
															return PushStyleColor("Border", Color(0xff44464a), function() -- 448
																return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 449
																	return PushStyleVar("WindowBorderSize", 1, function() -- 450
																		return PushStyleVar("WindowRounding", 8, function() -- 451
																			return PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 452
																				return BeginPopupModal("delete-project", { -- 453
																					"NoTitleBar", -- 453
																					"AlwaysAutoResize", -- 453
																					"NoMove" -- 453
																				}, function() -- 453
																					heading("delete", (zh and "删除项目" or "Delete project"), 24, span) -- 454
																					PushTextWrapPos(math.min(480, span - 20), function() -- 455
																						TextWrapped(pendingDelete.name) -- 456
																						PushStyleColor("Text", muted, function() -- 457
																							return TextWrapped(pendingDelete.root) -- 457
																						end) -- 457
																						TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 458
																						if deleteError then -- 459
																							return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 460
																						end -- 459
																					end) -- 455
																					if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 461
																						pendingDelete = nil -- 462
																						CloseCurrentPopup() -- 463
																						return -- 464
																					end -- 461
																					SameLine() -- 465
																					return PushStyleColor("Button", Color(0xffa83438), function() -- 466
																						return PushStyleColor("ButtonHovered", Color(0xffc14449), function() -- 467
																							return PushStyleColor("ButtonActive", Color(0xff8e3035), function() -- 468
																								if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 469
																									if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 470
																										pendingDelete = nil -- 471
																										return CloseCurrentPopup() -- 472
																									else -- 474
																										deleteError = true -- 474
																									end -- 470
																								end -- 469
																							end) -- 468
																						end) -- 467
																					end) -- 466
																				end) -- 453
																			end) -- 452
																		end) -- 451
																	end) -- 450
																end) -- 449
															end) -- 448
														end) -- 447
													end -- 443
													refresh(games) -- 475
													at(pad - 8, y + 3) -- 476
													local empty = #games == 0 -- 477
													heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 30, span) -- 478
													local actions = zh and 456 or 572 -- 479
													local dirWidth = span - actions - (zh and 178 or 282) -- 480
													local stack = dirWidth < 330 -- 481
													if stack then -- 482
														y = y + 44 -- 483
														dirWidth = span -- 484
													end -- 482
													at(pad + (stack and 0 or span - actions - dirWidth - 12), y + 10) -- 485
													local p = GetCursorScreenPos() -- 486
													PushClipRect(p, p + Vec2(dirWidth, 26), true, function() -- 487
														TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 488
														if IsItemHovered() then -- 489
															return SetTooltip(host.config.writablePath) -- 489
														end -- 489
													end) -- 487
													if stack then -- 490
														y = y + 40 -- 490
													end -- 490
													at(pad + math.max(0, span - actions), y) -- 491
													if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 492
														host.choose(function(result) -- 493
															if result.code == "INVALID_WORKSPACE" then -- 494
																notice = zh and "无效的工作目录" or "Invalid workspace" -- 495
															end -- 494
														end) -- 493
													end -- 492
													if span >= (zh and 300 or 404) then -- 496
														SameLine() -- 497
													else -- 499
														y = y + 52 -- 499
														at(pad, y) -- 500
													end -- 496
													if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 501
														open(host.config.writablePath) -- 502
													end -- 501
													if span >= actions then -- 503
														SameLine() -- 504
													else -- 506
														y = y + 52 -- 506
														at(pad, y) -- 507
													end -- 503
													local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 508
													local cols = small and 1 or width <= 960 and 2 or 3 -- 509
													local w = math.floor((span + 22) / cols - 22) -- 510
													if empty then -- 511
														for i, name in ipairs(types) do -- 512
															local x, row = gridPosition(i, cols, w + 22, 210) -- 513
															x, row = pad + x, y + 69 + row -- 514
															at(x, row) -- 515
															if Button("##template" .. i, Vec2(w, 188)) then -- 516
																language, newProject = i, true -- 517
															end -- 516
															at(x + 20, row + 84) -- 518
															TextColored(gold, name) -- 519
															at(x + w / 2, row) -- 520
															ImageTexture(covers[({ -- 521
																2, -- 521
																4, -- 521
																5, -- 521
																1, -- 521
																3, -- 521
																2, -- 521
																2, -- 521
																4 -- 521
															})[i]], Vec2(w / 2, 188)) -- 521
														end -- 512
													elseif newProject then -- 522
														language = 1 -- 523
													end -- 511
													if newProject then -- 524
														projectName.text = "" -- 525
														prompt.text = "" -- 526
														useAgent, tutorial = true, false -- 527
														notice = "" -- 528
														OpenPopup("new-project") -- 529
													end -- 524
													createDialog(zh, width, height, newProject) -- 530
													if empty then -- 531
														return -- 531
													end -- 531
													y = y + 69 -- 532
													if resume then -- 533
														at(pad, y) -- 534
														local h = small and 230 or 276 -- 535
														PushStyleColor("ChildBg", dark, function() -- 536
															return BeginChild("resume", Vec2(span, h), { }, { -- 537
																"NoScrollbar", -- 537
																"NoScrollWithMouse" -- 537
															}, function() -- 537
																local x = small and 14 or 38 -- 538
																local left = span * 0.3 -- 539
																cover(resume, left, 0, span - left, h) -- 540
																at(left, 0) -- 541
																ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 542
																at(x, 32) -- 543
																icon("History", gold) -- 544
																SameLine() -- 545
																TextColored(gold, zh and "继续开发" or "Continue Development") -- 546
																at(x - 10, 66) -- 547
																heading("resume", resume.name, (small and 30 or 40), span * 0.62) -- 548
																at(x, 122) -- 549
																metadata(resume, zh) -- 550
																at(x, h - (small and 64 or 97)) -- 551
																if primary((zh and "打开项目" or "Open project"), (zh and 126 or 154), true) then -- 552
																	open(resume.root) -- 553
																end -- 552
																SameLine() -- 554
																if command("play", "Play", (span >= 400 and (zh and "运行游戏" or "Run game") or nil), (span >= 400 and 122 or 40)) then -- 555
																	play(resume.root) -- 556
																end -- 555
																SameLine() -- 557
																return more(resume, zh, 40) -- 558
															end) -- 537
														end) -- 536
														y = y + (h + 32) -- 559
													end -- 533
													at(pad - 7, y + 6) -- 560
													heading("all", (zh and "所有项目" or "All projects"), 25, span) -- 561
													if small then -- 562
														y = y + 44 -- 562
													end -- 562
													at(pad + math.max(0, span - 404), y) -- 563
													return PushStyleColor("Border", Color(0xff424448), function() -- 564
														return PushStyleVar("FrameBorderSize", 1, function() -- 565
															SetNextItemWidth(math.min(236, span - 168)) -- 566
															InputText("##search", query) -- 567
															if query.text == "" and not IsItemActive() then -- 568
																at(pad + math.max(0, span - 404) + 12, y + 10) -- 569
																icon("Search", muted) -- 570
																SameLine() -- 571
																TextColored(muted, zh and "搜索项目" or "Search projects") -- 572
															end -- 568
															at(pad + span - 156, y) -- 573
															SetNextItemWidth(156) -- 574
															do -- 575
																local changed, index = Combo("##order", order, _anon_func_3(zh)) -- 575
																if changed then -- 575
																	order = index -- 576
																	host.config.workbenchOrder = order -- 577
																end -- 575
															end -- 575
															y = y + 66 -- 578
															if #list == 0 then -- 579
																at(pad, y) -- 580
																TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 581
																y = y + 56 -- 582
															end -- 579
															for i, item in ipairs(list) do -- 583
																local x, row = gridPosition(i, cols, w + 22, 270) -- 584
																at(pad + x, y + row) -- 585
																local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 586
																PushStyleColor("ChildBg", panel, function() -- 587
																	return PushStyleVar("FrameBorderSize", 0, function() -- 588
																		return PushStyleColor("Border", (hover and gold or panel), function() -- 589
																			return PushStyleVar("ChildBorderSize", 1, function() -- 590
																				return BeginChild(item.root, Vec2(w, 248), { -- 591
																					"Borders" -- 591
																				}, { -- 591
																					"NoScrollbar", -- 591
																					"NoScrollWithMouse" -- 591
																				}, function() -- 591
																					cover(item, 0, 0, w, 160) -- 592
																					at(11, 177) -- 593
																					p = GetCursorScreenPos() -- 594
																					PushClipRect(p, p + Vec2(w - 104, 65), true, function() -- 595
																						heading(item, item.name, 21, w - 111) -- 596
																						at(18, 210) -- 597
																						return metadata(item, zh) -- 598
																					end) -- 595
																					at(0, 0) -- 599
																					if InvisibleButton("open", Vec2(w, 160)) then -- 600
																						open(item.root) -- 601
																					end -- 600
																					at(0, 160) -- 602
																					if InvisibleButton("name", Vec2(w - 96, 88)) then -- 603
																						open(item.root) -- 604
																					end -- 603
																					if IsItemHovered() then -- 605
																						SetTooltip(item.name) -- 605
																					end -- 605
																					at(w - 84, 186) -- 606
																					if command("play", "Play", nil, 36, 36, nil, (zh and "运行游戏" or "Run game")) then -- 607
																						play(item.root) -- 608
																					end -- 607
																					at(w - 48, 186) -- 609
																					return more(item, zh) -- 610
																				end) -- 591
																			end) -- 590
																		end) -- 589
																	end) -- 588
																end) -- 587
															end -- 583
															at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 611
															if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 612
																host.refresh() -- 613
																lastList = nil -- 614
															end -- 612
														end) -- 565
													end) -- 564
												end) -- 350
											end) -- 349
										end) -- 348
									end) -- 347
								end) -- 346
							end) -- 345
						end) -- 344
					end) -- 343
				end) -- 342
			end) -- 341
		end) -- 340
	end -- 329
end -- 5
