-- [yue]: Script/Dev/Workbench.yue
local _ENV = Dora(Dora.ImGui) -- 2
local App <const> = App -- 3
local Director <const> = Director -- 3
local Buffer <const> = Buffer -- 3
local math <const> = math -- 3
local Color <const> = Color -- 3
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
local json <const> = json -- 3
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
local require <const> = require -- 3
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
local _anon_func_1 = function(gold, i, muted, page) -- 373
	if page == i then -- 373
		return gold -- 373
	else -- 373
		return muted -- 373
	end -- 373
end -- 373
local _anon_func_2 = function(server) -- 391
	if server ~= nil then -- 391
		return server.url -- 391
	end -- 391
	return nil -- 391
end -- 391
local _anon_func_3 = function(zh) -- 559
	if zh then -- 559
		return { -- 559
			"最近打开", -- 559
			"名称升序", -- 559
			"名称降序" -- 559
		} -- 559
	else -- 559
		return { -- 559
			"Recent", -- 559
			"Name A-Z", -- 559
			"Name Z-A" -- 559
		} -- 559
	end -- 559
end -- 559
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
	local useAgent = true -- 38
	local types = { -- 39
		"TypeScript", -- 39
		"TSX", -- 39
		"Teal", -- 39
		"Lua", -- 39
		"YueScript", -- 39
		"Wa", -- 39
		"Godot 2D", -- 39
		"Godot 3D" -- 39
	} -- 39
	local textures = { } -- 41
	local texture -- 42
	texture = function(name) -- 42
		textures[name] = textures[name] or Texture2D(Path(Content.assetPath, "www", "workbench", name .. ".png")) -- 43
		return textures[name] -- 44
	end -- 42
	local transparent = Color(0x00000000) -- 45
	local icon -- 46
	icon = function(name, tint) -- 46
		local tex = texture(name) -- 47
		if tex then -- 47
			return ImageTexture(tex, Vec2(18, 18), transparent, tint or Color(0xffffffff)) -- 48
		end -- 47
	end -- 46
	local primary -- 49
	primary = function(label, width, arrow) -- 49
		if arrow == nil then -- 49
			arrow = false -- 49
		end -- 49
		local x, y = GetCursorPosX(), GetCursorPosY() -- 50
		local clicked = false -- 51
		PushStyleColor("Button", gold, function() -- 52
			return PushStyleColor("ButtonHovered", Color(0xffffdc8c), function() -- 53
				return PushStyleColor("ButtonActive", Color(0xffebb14e), function() -- 54
					return PushStyleColor("Text", ink, function() -- 55
						clicked = Button((arrow and label .. "   " or label), Vec2(width, 40)) -- 56
						if arrow then -- 57
							SetCursorPos(Vec2(x + width - 30, y + 11)) -- 58
							icon("ArrowUpRight", ink) -- 59
							SetCursorPos(Vec2(x, y)) -- 60
							return Dummy(Vec2(width, 40)) -- 61
						end -- 57
					end) -- 55
				end) -- 54
			end) -- 53
		end) -- 52
		return clicked -- 62
	end -- 49
	local art = { -- 63
		"project-3", -- 63
		"template-ts", -- 63
		"project-1", -- 63
		"template-tsx", -- 63
		"project-2" -- 63
	} -- 63
	local covers -- 64
	do -- 64
		local _accum_0 = { } -- 64
		local _len_0 = 1 -- 64
		for _index_0 = 1, #art do -- 64
			local name = art[_index_0] -- 64
			_accum_0[_len_0] = texture(name) -- 64
			_len_0 = _len_0 + 1 -- 64
		end -- 64
		covers = _accum_0 -- 64
	end -- 64
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 65
	local list, resume = { }, nil -- 66
	local refresh -- 67
	refresh = function(games) -- 67
		local history = host.config.webIDERecentProjects -- 68
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 69
			return -- 69
		end -- 69
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 70
		local recents = { } -- 71
		local _list_0 = (json.decode(history or "[]") or { }) -- 72
		for _index_0 = 1, #_list_0 do -- 72
			local item = _list_0[_index_0] -- 72
			recents[item.projectRoot] = item.lastOpenedAt -- 73
		end -- 72
		list, resume = { }, nil -- 74
		local needle = query.text:lower() -- 75
		for i, game in ipairs(games) do -- 76
			local name = host.title(game) -- 77
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 78
			local item = { -- 79
				cover = (i - 1) % #art + 1, -- 79
				game = game, -- 79
				root = root, -- 79
				name = name, -- 79
				time = recents[root] or 0 -- 79
			} -- 79
			if item.time > 0 and (not resume or resume.time < item.time) then -- 80
				resume = item -- 81
			end -- 80
			if name:lower():find(needle, 1, true) then -- 82
				list[#list + 1] = item -- 82
			end -- 82
		end -- 76
		return table.sort(list, function(a, b) -- 83
			if order == 1 and a.time ~= b.time then -- 84
				return a.time > b.time -- 85
			end -- 84
			if order == 3 then -- 86
				return a.name > b.name -- 87
			end -- 86
			return a.name < b.name -- 88
		end) -- 83
	end -- 67
	local at -- 90
	at = function(x, y) -- 90
		return SetCursorPos(Vec2(x, y)) -- 90
	end -- 90
	local command -- 91
	command = function(id, symbol, label, w, h, tint, tip) -- 91
		if h == nil then -- 91
			h = 40 -- 91
		end -- 91
		if tint == nil then -- 91
			tint = nil -- 91
		end -- 91
		if tip == nil then -- 91
			tip = nil -- 91
		end -- 91
		local x, y = GetCursorPosX(), GetCursorPosY() -- 92
		local clicked = Button("##" .. id, Vec2(w, h)) -- 93
		if tip and IsItemHovered() and not clicked then -- 94
			SetTooltip(tip) -- 94
		end -- 94
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 95
		icon(symbol, tint) -- 96
		if label then -- 97
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 98
			Text(label) -- 99
		end -- 97
		at(x, y) -- 100
		Dummy(Vec2(w, h)) -- 101
		return clicked -- 102
	end -- 91
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 103
	local titles = { } -- 105
	local heading -- 106
	heading = function(key, text, size, limit, tint) -- 106
		local cache = type(key) == "table" and key or titles -- 107
		local slot = cache == titles and key or "heading" -- 108
		local entry = cache[slot] -- 109
		if not (entry and entry.text == text and entry.size == size) then -- 110
			entry = { -- 111
				text = text, -- 111
				size = size -- 111
			} -- 111
			cache[slot] = entry -- 112
			Director.systemScheduler:schedule(function() -- 114
				do -- 115
					local label = Label("sarasa-mono-sc-regular", size, true) -- 115
					if label then -- 115
						label.outlineColor = Color(0xffffffff) -- 116
						label.outlineWidth = 0.07 -- 117
						label.text = text -- 118
						entry.w, entry.h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 119
						label.position = Vec2(entry.w / 2, entry.h / 2) -- 120
						entry.target = RenderTarget(entry.w, entry.h) -- 121
						entry.target:renderWithClear(label, transparent) -- 122
					end -- 115
				end -- 115
				return true -- 123
			end) -- 114
		end -- 110
		local p = GetCursorScreenPos() -- 124
		if not entry.target then -- 125
			PushClipRect(p, p + Vec2(limit, size + 4), true, function() -- 126
				return Text(text) -- 126
			end) -- 126
			return -- 127
		end -- 125
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 128
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h), transparent, tint or Color(0xffffffff)) -- 129
		end) -- 128
	end -- 106
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 130
	local artwork -- 131
	artwork = function(tex, x, y, w, h) -- 131
		if not tex then -- 132
			return -- 132
		end -- 132
		local scale = math.max(w / tex.width, h / tex.height) -- 133
		local tw, th = tex.width * scale, tex.height * scale -- 134
		at(x, y) -- 135
		local p = GetCursorScreenPos() -- 136
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 137
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 138
			return ImageTexture(tex, Vec2(tw, th)) -- 139
		end) -- 137
	end -- 131
	local cover -- 140
	cover = function(item, x, y, w, h) -- 140
		return artwork((item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover], x, y, w, h) -- 141
	end -- 140
	local languages = { -- 142
		ts = "TypeScript", -- 142
		tsx = "TypeScript", -- 142
		lua = "Lua", -- 142
		yue = "YueScript", -- 142
		tl = "Teal" -- 142
	} -- 142
	local metadata -- 143
	metadata = function(item, zh) -- 143
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 144
		if item.time > 0 then -- 145
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 146
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 147
			if mins >= 1440 then -- 148
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 149
			elseif mins >= 60 then -- 150
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 151
			end -- 148
			if name ~= "" then -- 152
				name = name .. "  ·  " -- 152
			end -- 152
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 153
		end -- 145
		return TextColored(muted, name) -- 154
	end -- 143
	local pendingDelete -- 155
	local deleteError = false -- 156
	local popup -- 157
	popup = function(id, inside) -- 157
		SetNextWindowBgAlpha(1) -- 158
		return PushStyleVar("WindowPadding", Vec2(8, 8), function() -- 159
			return PushStyleVar("PopupRounding", 8, function() -- 160
				return PushStyleVar("PopupBorderSize", 1, function() -- 161
					return PushStyleVar("ItemSpacing", Vec2(6, 4), function() -- 162
						return PushStyleColor("Border", Color(0xff44464a), function() -- 163
							return BeginPopup(id, inside) -- 164
						end) -- 163
					end) -- 162
				end) -- 161
			end) -- 160
		end) -- 159
	end -- 157
	local more -- 165
	more = function(item, zh, size) -- 165
		if size == nil then -- 165
			size = 36 -- 165
		end -- 165
		local anchor = GetCursorScreenPos() -- 166
		if command("more", "Ellipsis", nil, size, size, nil, (zh and "更多操作" or "More actions")) then -- 167
			OpenPopup("actions") -- 168
		end -- 167
		local w = zh and 158 or 190 -- 169
		local above = anchor.y + size + 156 > App.visualSize.height -- 170
		local x = math.max(w + 24, anchor.x + size) -- 171
		SetNextWindowPos(Vec2(x, above and anchor.y - 6 or anchor.y + size + 6), "Always", Vec2(1, above and 1 or 0)) -- 172
		return popup("actions", function() -- 173
			return PushStyleColor("Button", transparent, function() -- 174
				return PushStyleColor("ButtonHovered", Color(0xff383b40), function() -- 175
					return PushStyleColor("ButtonActive", Color(0xff474a50), function() -- 176
						if command("open", "FolderOpen", (zh and "打开项目" or "Open project"), w, 38, muted) then -- 177
							CloseCurrentPopup() -- 178
							open(item.root) -- 179
						end -- 177
						if command("run", "Play", (zh and "运行游戏" or "Run game"), w, 38, muted) then -- 180
							CloseCurrentPopup() -- 181
							play(item.root) -- 182
						end -- 180
						Separator() -- 183
						local danger = Color(0xffff897e) -- 184
						return PushStyleColor("Text", danger, function() -- 185
							return PushStyleColor("ButtonHovered", Color(0xff482c2c), function() -- 186
								if command("delete", "Trash2", (zh and "删除项目…" or "Delete project…"), w, 38, danger) then -- 187
									CloseCurrentPopup() -- 188
									pendingDelete = item -- 189
									deleteError = false -- 190
								end -- 187
							end) -- 186
						end) -- 185
					end) -- 176
				end) -- 175
			end) -- 174
		end) -- 173
	end -- 165
	local fade = RenderTarget(256, 2) -- 193
	local draw = DrawNode() -- 194
	local dark = Color(0xff1a1d20) -- 195
	draw:drawVertices({ -- 197
		{ -- 197
			Vec2(0, 0), -- 197
			dark -- 197
		}, -- 197
		{ -- 197
			Vec2(256, 0), -- 197
			transparent -- 197
		}, -- 197
		{ -- 198
			Vec2(256, 2), -- 198
			transparent -- 198
		}, -- 198
		{ -- 198
			Vec2(0, 2), -- 198
			dark -- 198
		} -- 198
	}) -- 196
	fade:renderWithClear(draw, transparent) -- 200
	local templateWidths = { -- 201
		106, -- 201
		51, -- 201
		58, -- 201
		50, -- 201
		96, -- 201
		44, -- 201
		87, -- 201
		87 -- 201
	} -- 201
	local createDialog -- 202
	createDialog = function(zh, width, height, opened) -- 202
		local window = math.min(892, width - 36) -- 203
		local margin = window < 720 and 16 or 28 -- 204
		local body = window - 2 * margin -- 205
		local short = height < 580 -- 206
		SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 207
		SetNextWindowSizeConstraints(Vec2(window, 0), Vec2(window, height - 20)) -- 208
		SetNextWindowBgAlpha(1) -- 209
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 210
			return PushStyleVar("WindowRounding", 14, function() -- 211
				return PushStyleVar("WindowBorderSize", 1, function() -- 212
					return PushStyleColor("PopupBg", panel, function() -- 213
						return PushStyleColor("Border", Color(0xff564b40), function() -- 214
							return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 215
								return BeginPopupModal("new-project", { -- 216
									"NoTitleBar", -- 216
									"AlwaysAutoResize", -- 216
									"NoMove" -- 216
								}, function() -- 216
									local header = short and 76 or 108 -- 217
									BeginChild("art", Vec2(window, header), { }, { -- 218
										"NoScrollbar", -- 218
										"NoScrollWithMouse" -- 218
									}, function() -- 218
										local left = zh and 344 or 392 -- 219
										if window - left >= 220 then -- 220
											local step = (window - left) / #covers -- 221
											for i, index in ipairs({ -- 222
												5, -- 222
												2, -- 222
												3, -- 222
												4, -- 222
												1 -- 222
											}) do -- 222
												artwork(covers[index], left + (i - 1) * step, 0, step - 5, header) -- 223
											end -- 222
											at(left, 0) -- 224
											ImageTexture(fade.texture, Vec2(step, header)) -- 225
										end -- 220
										at(margin - 6, short and 6 or 32) -- 226
										heading("create", (zh and "新建项目" or "New project"), 27, body) -- 227
										at(margin, header - 30) -- 228
										TextColored(muted, zh and "描述游戏想法，或跳过 AI 直接创建。" or "Describe your game or skip AI.") -- 229
										at(window - 50, 12) -- 230
										return PushStyleColor("Button", Color(0xe51a1b1d), function() -- 231
											if Button("×", Vec2(34, 34)) then -- 232
												notice = "" -- 233
												CloseCurrentPopup() -- 234
											end -- 232
											if IsItemHovered() then -- 235
												return SetTooltip((zh and "取消" or "Cancel")) -- 235
											end -- 235
										end) -- 231
									end) -- 218
									local x, y = 0, header + 30 -- 236
									PushStyleVar("FrameRounding", 17, function() -- 237
										return PushStyleVar("FramePadding", Vec2(4, 6), function() -- 238
											return PushStyleVar("FrameBorderSize", 1, function() -- 239
												for i, label in ipairs(types) do -- 240
													local w = templateWidths[i] -- 241
													if x + w > body then -- 242
														x, y = 0, y + 42 -- 243
													end -- 242
													at(margin + x, y) -- 244
													local selected = language == i -- 245
													PushStyleColor("Button", (selected and Color(0xff493724) or panel), function() -- 246
														return PushStyleColor("Border", (selected and Color(0xffb78130) or Color(0xff404246)), function() -- 247
															return PushStyleColor("Text", (selected and gold or muted), function() -- 248
																if Button(label, Vec2(w, 34)) then -- 249
																	language = i -- 249
																end -- 249
															end) -- 248
														end) -- 247
													end) -- 246
													x = x + (w + 7) -- 250
												end -- 240
											end) -- 239
										end) -- 238
									end) -- 237
									if body - x < 156 or y > header + 30 then -- 251
										x, y = 0, y + 66 -- 252
									end -- 251
									at(margin + x, y - 3) -- 253
									PushStyleVar("FrameBorderSize", 1, function() -- 254
										return PushStyleColor("FrameBg", ink, function() -- 255
											return PushStyleColor("Border", Color(0xff86817b), function() -- 256
												SetNextItemWidth(body - x) -- 257
												if opened then -- 258
													SetKeyboardFocusHere() -- 258
												end -- 258
												return InputText("##project-name", projectName) -- 259
											end) -- 256
										end) -- 255
									end) -- 254
									at(margin + x + 4, y - 26) -- 260
									TextColored(muted, zh and "项目名称" or "Project name") -- 261
									y = y + (short and 52 or 60) -- 262
									if useAgent then -- 263
										at(margin, y) -- 264
										local h = short and 86 or 148 -- 265
										PushStyleColor("FrameBg", Color(0xff2b2827), function() -- 266
											return PushStyleVar("FrameBorderSize", 1, function() -- 267
												return InputTextMultiline("##prompt", prompt, Vec2(body, h)) -- 268
											end) -- 267
										end) -- 266
										if prompt.text == "" and not IsItemActive() then -- 269
											at(margin + 14, y + 10) -- 270
											TextColored(muted, zh and "描述你想做的游戏，比如玩法、画风和操作方式…" or "Describe your game, art style and controls…") -- 271
										end -- 269
										y = y + (h + 14) -- 272
									end -- 263
									if notice ~= "" then -- 273
										at(margin, y) -- 274
										TextColored(gold, notice) -- 275
										y = y + 32 -- 276
									end -- 273
									at(margin, y) -- 277
									PushStyleColor("Button", transparent, function() -- 278
										if Button((useAgent and (zh and "跳过 AI 创建" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 279
											useAgent = not useAgent -- 280
											notice = "" -- 281
										end -- 279
										SameLine() -- 282
										if Button(zh and "从仓库导入" or "Import Git") then -- 283
											CloseCurrentPopup() -- 284
											return emit("RepositoryImport", nil) -- 285
										end -- 283
									end) -- 278
									if body < 420 then -- 286
										y = y + 48 -- 286
									end -- 286
									at(margin + body - 146, y) -- 287
									if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 146) then -- 288
										local name = projectName.text:match("^%s*(.-)%s*$") -- 289
										local root = host.config.writablePath -- 290
										if name == "" or name:find('[\\/:*?"<>|]') or name == "." or name == ".." then -- 291
											notice = zh and "请输入有效项目名称" or "Invalid project name" -- 292
										elseif Content:exist(Path(root, name)) then -- 293
											notice = zh and "项目已经存在" or "Project already exists" -- 294
										elseif useAgent and not prompt.text:find("%S") then -- 295
											notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 296
										elseif not creating then -- 297
											creating = true -- 298
											local kind, initial = types[language], useAgent and prompt.text or nil -- 299
											local target = Path(root, name) -- 300
											CloseCurrentPopup() -- 301
											thread(function() -- 302
												local result = require("Script.Dev.ProjectCreate").create(target, name, kind) -- 303
												creating = false -- 304
												if not result.success then -- 305
													message = result.message or (zh and "创建项目失败" or "Failed to create project") -- 306
													return -- 307
												end -- 305
												host.refresh() -- 308
												if result.message and result.message ~= "" then -- 309
													message = result.message -- 310
												elseif App.webIDEEnabled then -- 311
													return open(target, initial, "created") -- 312
												end -- 309
											end) -- 302
										end -- 291
									end -- 288
									at(margin, y + 40) -- 313
									return Dummy(Vec2(body, margin)) -- 314
								end) -- 216
							end) -- 215
						end) -- 214
					end) -- 213
				end) -- 212
			end) -- 211
		end) -- 210
	end -- 202
	return function(games, tools, server, logo, requestedPage, starting) -- 315
		page = requestedPage or page -- 316
		local zh = (App.locale:match("^zh") ~= nil) -- 317
		if requestedPage == 4 then -- 318
			settings(server, zh, 0, true) -- 318
		end -- 318
		local width, height = App.visualSize.width, App.visualSize.height -- 319
		local small = width <= (zh and 720 or 810) -- 320
		local pad = math.max((small and 28 or width <= 960 and 32 or 48), (width - 1184) / 2) -- 321
		local span = width - pad * 2 -- 322
		local labels -- 323
		if zh then -- 323
			labels = { -- 323
				"项目", -- 323
				"社区", -- 323
				"工具", -- 323
				"设置" -- 323
			} -- 323
		else -- 323
			labels = { -- 323
				"Projects", -- 323
				"Community", -- 323
				"Tools", -- 323
				"Settings" -- 323
			} -- 323
		end -- 323
		SetNextWindowPos(Vec2.zero) -- 324
		SetNextWindowSize(Vec2(width, height)) -- 325
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 326
			return PushStyleVar("FrameRounding", 7, function() -- 327
				return PushStyleVar("ChildRounding", 8, function() -- 328
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 329
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 330
							return PushStyleColor("WindowBg", ink, function() -- 331
								return PushStyleColor("PopupBg", Color(0xff242629), function() -- 332
									return PushStyleColor("Button", Color(0xff242528), function() -- 333
										return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 334
											return PushStyleColor("FrameBg", Color(0xff242528), function() -- 335
												return Begin("Dora SSR##Workbench", host.flags, function() -- 336
													if starting then -- 337
														startup = startup or require("Script.Dev.Startup")(server, primary) -- 338
														do -- 339
															local selected = startup(width, height, zh, logo) -- 339
															if selected then -- 339
																host.enter(selected) -- 340
															end -- 339
														end -- 339
														return -- 341
													end -- 337
													startup = nil -- 342
													if choices or message then -- 343
														OpenPopup("workbench-action") -- 344
														BeginPopup("workbench-action", function() -- 345
															if choices then -- 346
																for _index_0 = 1, #choices do -- 347
																	local entry = choices[_index_0] -- 347
																	if Button(entry.projectPath) then -- 348
																		choices = nil -- 349
																		play(entry.projectPath) -- 350
																		CloseCurrentPopup() -- 351
																		break -- 352
																	end -- 348
																end -- 347
															else -- 354
																TextWrapped(message) -- 354
															end -- 346
															if Button((zh and "关闭" or "Close"), Vec2(100, 36)) then -- 355
																message, choices = nil, nil -- 356
																return CloseCurrentPopup() -- 357
															end -- 355
														end) -- 345
													end -- 343
													local top = small and 111 or 68 -- 358
													PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 359
														return BeginChild("header", Vec2(width, top), function() -- 360
															at(pad + 7, 16) -- 361
															if logo then -- 362
																ImageTexture(logo, Vec2(36, 36)) -- 362
															end -- 362
															at(pad + 47, 20) -- 363
															heading("brand", "Dora", 24, 62, gold) -- 364
															at(pad + 105, 20) -- 365
															heading("brandSSR", "SSR", 24, 48) -- 366
															local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 367
															local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 368
															for i, label in ipairs(labels) do -- 369
																local x = nav + (i - 1) * step -- 370
																at(x, small and 66 or 12) -- 371
																PushStyleColor("Button", transparent, function() -- 372
																	return PushStyleColor("Text", (_anon_func_1(gold, i, muted, page)), function() -- 373
																		if Button(label, Vec2(step - 4, 42)) then -- 374
																			notice = "" -- 375
																			page = i -- 376
																			return SetScrollY(0) -- 377
																		end -- 374
																	end) -- 373
																end) -- 372
																if i == page then -- 378
																	at(x + step * 0.5 - 18, top - 4) -- 379
																	PushStyleColor("ChildBg", gold, function() -- 380
																		return BeginChild("active", Vec2(34, 3), function() -- 381
																			return nil -- 381
																		end) -- 381
																	end) -- 380
																end -- 378
															end -- 369
															at(width - pad - (zh and 134 or 166), 23) -- 382
															TextColored(Color(0xff74d8a6), "●") -- 383
															at(width - pad - (zh and 118 or 150), 12) -- 384
															PushStyleColor("Button", transparent, function() -- 385
																if Button((zh and "浏览器访问   " or "Browser access   "), Vec2((zh and 118 or 150), 42)) then -- 386
																	return OpenPopup("browser-access") -- 387
																end -- 386
															end) -- 385
															at(width - pad - 21, 24) -- 388
															icon("ArrowUpRight", muted) -- 389
															return popup("browser-access", function() -- 390
																Text(_anon_func_2(server) or "localhost:8866") -- 391
																TextColored(gold, host.code()) -- 392
																if Button(zh and "在浏览器打开" or "Open in browser") then -- 393
																	return App:openURL("http://localhost:8866") -- 394
																end -- 393
															end) -- 390
														end) -- 360
													end) -- 359
													local y = top + (small and 18 or 35) -- 395
													if page == 2 then -- 396
														catalog = catalog or host.community(community) -- 397
														catalog:update(pad, top, span, height - top) -- 398
														return -- 399
													end -- 396
													if page == 4 or page == 3 then -- 400
														local body = math.min(span, page == 4 and 1080 or 960) -- 401
														at((width - body) / 2, y) -- 402
														BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 403
															if page == 4 then -- 404
																settings(server, zh, body) -- 405
																return -- 406
															end -- 404
															heading("tools", (zh and "工具" or "Tools"), 27, body) -- 407
															at(body - 118, 0) -- 408
															if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 409
																host.refresh() -- 410
															end -- 409
															at(0, 48) -- 411
															TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 412
															local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 413
															local cell = math.floor((body - 24 * (n - 1)) / n) -- 414
															local i = 0 -- 415
															for _index_0 = 1, #tools do -- 416
																local tool = tools[_index_0] -- 416
																if tool.builtin and tool.entryName == "ResourceDownloader" then -- 417
																	goto _continue_0 -- 417
																end -- 417
																i = i + 1 -- 418
																local x, row = (i - 1) % n * (cell + 24), 102 + math.floor((i - 1) / n) * 100 -- 419
																at(x, row) -- 420
																if Button("##tool" .. i, Vec2(cell, 76)) then -- 421
																	host.run(tool) -- 422
																end -- 421
																at(x + 22, row + 29) -- 423
																icon("Wrench", gold) -- 424
																at(x + 56, row + 28) -- 425
																Text(host.title(tool)) -- 426
																::_continue_0:: -- 417
															end -- 416
														end) -- 403
														return -- 427
													end -- 400
													if pendingDelete then -- 428
														OpenPopup("delete-project") -- 429
														SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 430
														SetNextWindowBgAlpha(1) -- 431
														PushStyleColor("PopupBg", panel, function() -- 432
															return PushStyleColor("Border", Color(0xff44464a), function() -- 433
																return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 434
																	return PushStyleVar("WindowBorderSize", 1, function() -- 435
																		return PushStyleVar("WindowRounding", 8, function() -- 436
																			return PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 437
																				return BeginPopupModal("delete-project", { -- 438
																					"NoTitleBar", -- 438
																					"AlwaysAutoResize", -- 438
																					"NoMove" -- 438
																				}, function() -- 438
																					heading("delete", (zh and "删除项目" or "Delete project"), 24, span) -- 439
																					PushTextWrapPos(math.min(480, span - 20), function() -- 440
																						TextWrapped(pendingDelete.name) -- 441
																						PushStyleColor("Text", muted, function() -- 442
																							return TextWrapped(pendingDelete.root) -- 442
																						end) -- 442
																						TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 443
																						if deleteError then -- 444
																							return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 445
																						end -- 444
																					end) -- 440
																					if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 446
																						pendingDelete = nil -- 447
																						CloseCurrentPopup() -- 448
																						return -- 449
																					end -- 446
																					SameLine() -- 450
																					return PushStyleColor("Button", Color(0xffa83438), function() -- 451
																						return PushStyleColor("ButtonHovered", Color(0xffc14449), function() -- 452
																							return PushStyleColor("ButtonActive", Color(0xff8e3035), function() -- 453
																								if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 454
																									if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 455
																										pendingDelete = nil -- 456
																										return CloseCurrentPopup() -- 457
																									else -- 459
																										deleteError = true -- 459
																									end -- 455
																								end -- 454
																							end) -- 453
																						end) -- 452
																					end) -- 451
																				end) -- 438
																			end) -- 437
																		end) -- 436
																	end) -- 435
																end) -- 434
															end) -- 433
														end) -- 432
													end -- 428
													refresh(games) -- 460
													at(pad - 8, y + 3) -- 461
													local empty = #games == 0 -- 462
													heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 30, span) -- 463
													local actions = zh and 456 or 572 -- 464
													local dirWidth = span - actions - (zh and 178 or 282) -- 465
													local stack = dirWidth < 330 -- 466
													if stack then -- 467
														y = y + 44 -- 468
														dirWidth = span -- 469
													end -- 467
													at(pad + (stack and 0 or span - actions - dirWidth - 12), y + 10) -- 470
													local p = GetCursorScreenPos() -- 471
													PushClipRect(p, p + Vec2(dirWidth, 26), true, function() -- 472
														TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 473
														if IsItemHovered() then -- 474
															return SetTooltip(host.config.writablePath) -- 474
														end -- 474
													end) -- 472
													if stack then -- 475
														y = y + 40 -- 475
													end -- 475
													at(pad + math.max(0, span - actions), y) -- 476
													if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 477
														host.choose(function(result) -- 478
															if result.code == "INVALID_WORKSPACE" then -- 479
																notice = zh and "无效的工作目录" or "Invalid workspace" -- 480
															end -- 479
														end) -- 478
													end -- 477
													if span >= (zh and 300 or 404) then -- 481
														SameLine() -- 482
													else -- 484
														y = y + 52 -- 484
														at(pad, y) -- 485
													end -- 481
													if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 486
														open(host.config.writablePath) -- 487
													end -- 486
													if span >= actions then -- 488
														SameLine() -- 489
													else -- 491
														y = y + 52 -- 491
														at(pad, y) -- 492
													end -- 488
													local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 493
													local cols = small and 1 or width <= 960 and 2 or 3 -- 494
													local w = math.floor((span + 22) / cols - 22) -- 495
													if empty then -- 496
														for i, name in ipairs(types) do -- 497
															local x, row = pad + (i - 1) % cols * (w + 22), y + 69 + math.floor((i - 1) / cols) * 210 -- 498
															at(x, row) -- 499
															if Button("##template" .. i, Vec2(w, 188)) then -- 500
																language, newProject = i, true -- 501
															end -- 500
															at(x + 20, row + 84) -- 502
															TextColored(gold, name) -- 503
															at(x + w / 2, row) -- 504
															ImageTexture(covers[({ -- 505
																2, -- 505
																4, -- 505
																5, -- 505
																1, -- 505
																3, -- 505
																2, -- 505
																2, -- 505
																4 -- 505
															})[i]], Vec2(w / 2, 188)) -- 505
														end -- 497
													elseif newProject then -- 506
														language = 1 -- 507
													end -- 496
													if newProject then -- 508
														projectName.text = "" -- 509
														prompt.text = "" -- 510
														useAgent = true -- 511
														notice = "" -- 512
														OpenPopup("new-project") -- 513
													end -- 508
													createDialog(zh, width, height, newProject) -- 514
													if empty then -- 515
														return -- 515
													end -- 515
													y = y + 69 -- 516
													if resume then -- 517
														at(pad, y) -- 518
														local h = small and 230 or 276 -- 519
														PushStyleColor("ChildBg", dark, function() -- 520
															return BeginChild("resume", Vec2(span, h), { }, { -- 521
																"NoScrollbar", -- 521
																"NoScrollWithMouse" -- 521
															}, function() -- 521
																local x = small and 14 or 38 -- 522
																local left = span * 0.3 -- 523
																cover(resume, left, 0, span - left, h) -- 524
																at(left, 0) -- 525
																ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 526
																at(x, 32) -- 527
																icon("History", gold) -- 528
																SameLine() -- 529
																TextColored(gold, zh and "继续开发" or "Continue Development") -- 530
																at(x - 10, 66) -- 531
																heading("resume", resume.name, (small and 30 or 40), span * 0.62) -- 532
																at(x, 122) -- 533
																metadata(resume, zh) -- 534
																at(x, h - (small and 64 or 97)) -- 535
																if primary((zh and "打开项目" or "Open project"), (zh and 126 or 154), true) then -- 536
																	open(resume.root) -- 537
																end -- 536
																SameLine() -- 538
																if command("play", "Play", (span >= 400 and (zh and "运行游戏" or "Run game") or nil), (span >= 400 and 122 or 40)) then -- 539
																	play(resume.root) -- 540
																end -- 539
																SameLine() -- 541
																return more(resume, zh, 40) -- 542
															end) -- 521
														end) -- 520
														y = y + (h + 32) -- 543
													end -- 517
													at(pad - 7, y + 6) -- 544
													heading("all", (zh and "所有项目" or "All projects"), 25, span) -- 545
													if small then -- 546
														y = y + 44 -- 546
													end -- 546
													at(pad + math.max(0, span - 404), y) -- 547
													return PushStyleColor("Border", Color(0xff424448), function() -- 548
														return PushStyleVar("FrameBorderSize", 1, function() -- 549
															SetNextItemWidth(math.min(236, span - 168)) -- 550
															InputText("##search", query) -- 551
															if query.text == "" and not IsItemActive() then -- 552
																at(pad + math.max(0, span - 404) + 12, y + 10) -- 553
																icon("Search", muted) -- 554
																SameLine() -- 555
																TextColored(muted, zh and "搜索项目" or "Search projects") -- 556
															end -- 552
															at(pad + span - 156, y) -- 557
															SetNextItemWidth(156) -- 558
															do -- 559
																local changed, index = Combo("##order", order, _anon_func_3(zh)) -- 559
																if changed then -- 559
																	order = index -- 560
																	host.config.workbenchOrder = order -- 561
																end -- 559
															end -- 559
															y = y + 66 -- 562
															if #list == 0 then -- 563
																at(pad, y) -- 564
																TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 565
																y = y + 56 -- 566
															end -- 563
															for i, item in ipairs(list) do -- 567
																at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 568
																local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 569
																PushStyleColor("ChildBg", panel, function() -- 570
																	return PushStyleVar("FrameBorderSize", 0, function() -- 571
																		return PushStyleColor("Border", (hover and gold or panel), function() -- 572
																			return PushStyleVar("ChildBorderSize", 1, function() -- 573
																				return BeginChild(item.root, Vec2(w, 248), { -- 574
																					"Borders" -- 574
																				}, { -- 574
																					"NoScrollbar", -- 574
																					"NoScrollWithMouse" -- 574
																				}, function() -- 574
																					cover(item, 0, 0, w, 160) -- 575
																					at(11, 177) -- 576
																					p = GetCursorScreenPos() -- 577
																					PushClipRect(p, p + Vec2(w - 104, 65), true, function() -- 578
																						heading(item, item.name, 21, w - 111) -- 579
																						at(18, 210) -- 580
																						return metadata(item, zh) -- 581
																					end) -- 578
																					at(0, 0) -- 582
																					if InvisibleButton("open", Vec2(w, 160)) then -- 583
																						open(item.root) -- 584
																					end -- 583
																					at(0, 160) -- 585
																					if InvisibleButton("name", Vec2(w - 96, 88)) then -- 586
																						open(item.root) -- 587
																					end -- 586
																					if IsItemHovered() then -- 588
																						SetTooltip(item.name) -- 588
																					end -- 588
																					at(w - 84, 186) -- 589
																					if command("play", "Play", nil, 36, 36, nil, (zh and "运行游戏" or "Run game")) then -- 590
																						play(item.root) -- 591
																					end -- 590
																					at(w - 48, 186) -- 592
																					return more(item, zh) -- 593
																				end) -- 574
																			end) -- 573
																		end) -- 572
																	end) -- 571
																end) -- 570
															end -- 567
															at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 594
															if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 595
																host.refresh() -- 596
																lastList = nil -- 597
															end -- 595
														end) -- 549
													end) -- 548
												end) -- 336
											end) -- 335
										end) -- 334
									end) -- 333
								end) -- 332
							end) -- 331
						end) -- 330
					end) -- 329
				end) -- 328
			end) -- 327
		end) -- 326
	end -- 315
end -- 5
