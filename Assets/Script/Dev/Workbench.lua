-- [yue]: Script\Dev\Workbench.yue
local _ENV = Dora(Dora.ImGui) -- 2
local Buffer <const> = Buffer -- 3
local math <const> = math -- 3
local Color <const> = Color -- 3
local GetCursorPosX <const> = GetCursorPosX -- 3
local GetCursorPosY <const> = GetCursorPosY -- 3
local PushStyleColor <const> = PushStyleColor -- 3
local Button <const> = Button -- 3
local Vec2 <const> = Vec2 -- 3
local SetCursorPos <const> = SetCursorPos -- 3
local Image <const> = Image -- 3
local Path <const> = Path -- 3
local Content <const> = Content -- 3
local Dummy <const> = Dummy -- 3
local Texture2D <const> = Texture2D -- 3
local json <const> = json -- 3
local ipairs <const> = ipairs -- 3
local table <const> = table -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local GetTextLineHeight <const> = GetTextLineHeight -- 3
local Text <const> = Text -- 3
local type <const> = type -- 3
local Director <const> = Director -- 3
local Label <const> = Label -- 3
local RenderTarget <const> = RenderTarget -- 3
local GetCursorScreenPos <const> = GetCursorScreenPos -- 3
local PushClipRect <const> = PushClipRect -- 3
local ImageTexture <const> = ImageTexture -- 3
local require <const> = require -- 3
local os <const> = os -- 3
local TextColored <const> = TextColored -- 3
local SetNextWindowBgAlpha <const> = SetNextWindowBgAlpha -- 3
local PushStyleVar <const> = PushStyleVar -- 3
local BeginPopup <const> = BeginPopup -- 3
local OpenPopup <const> = OpenPopup -- 3
local App <const> = App -- 3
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
local SetNextWindowSize <const> = SetNextWindowSize -- 3
local Begin <const> = Begin -- 3
local SetScrollY <const> = SetScrollY -- 3
local PushTextWrapPos <const> = PushTextWrapPos -- 3
local TextWrapped <const> = TextWrapped -- 3
local Combo <const> = Combo -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(gold, i, muted, page) -- 314
	if page == i then -- 314
		return gold -- 314
	else -- 314
		return muted -- 314
	end -- 314
end -- 314
local _anon_func_1 = function(server) -- 332
	if server ~= nil then -- 332
		return server.url -- 332
	end -- 332
	return nil -- 332
end -- 332
local _anon_func_2 = function(zh) -- 493
	if zh then -- 493
		return { -- 493
			"最近打开", -- 493
			"名称升序", -- 493
			"名称降序" -- 493
		} -- 493
	else -- 493
		return { -- 493
			"Recent", -- 493
			"Name A-Z", -- 493
			"Name Z-A" -- 493
		} -- 493
	end -- 493
end -- 493
return function(host) -- 5
	local page = 1 -- 6
	local query = Buffer(128) -- 7
	local projectName = Buffer(128) -- 8
	local language, order = 1, math.tointeger(host.config.workbenchOrder) or 1 -- 10
	if not (1 <= order and order <= 3) then -- 11
		order = 1 -- 11
	end -- 11
	local notice = "" -- 12
	local gold = Color(0xffffce67) -- 13
	local muted = Color(0xffaeb4bf) -- 14
	local panel = Color(0xff202224) -- 15
	local ink = Color(0xff141516) -- 16
	local catalog = nil -- 17
	local prompt = Buffer(8192) -- 18
	local useAgent = true -- 19
	local types = { -- 20
		"TypeScript", -- 20
		"TSX", -- 20
		"Teal", -- 20
		"Lua", -- 20
		"YueScript", -- 20
		"Wa", -- 20
		"Godot 2D", -- 20
		"Godot 3D" -- 20
	} -- 20
	local primary -- 21
	primary = function(label, width, arrow) -- 21
		if arrow == nil then -- 21
			arrow = false -- 21
		end -- 21
		local x, y = GetCursorPosX(), GetCursorPosY() -- 22
		local clicked = false -- 23
		PushStyleColor("Button", gold, function() -- 24
			return PushStyleColor("ButtonHovered", Color(0xffffdc8c), function() -- 25
				return PushStyleColor("ButtonActive", Color(0xffebb14e), function() -- 26
					return PushStyleColor("Text", ink, function() -- 27
						clicked = Button((arrow and label .. "   " or label), Vec2(width, 40)) -- 28
						if arrow then -- 29
							SetCursorPos(Vec2(x + width - 30, y + 11)) -- 30
							Image(Path(Content.assetPath, "www", "workbench", "ArrowUpRight.png"), Vec2(18, 18), Color(0), ink) -- 31
							SetCursorPos(Vec2(x, y)) -- 32
							return Dummy(Vec2(width, 40)) -- 33
						end -- 29
					end) -- 27
				end) -- 26
			end) -- 25
		end) -- 24
		return clicked -- 34
	end -- 21
	local art = { -- 35
		"project-3", -- 35
		"template-ts", -- 35
		"project-1", -- 35
		"template-tsx", -- 35
		"project-2" -- 35
	} -- 35
	local covers -- 36
	do -- 36
		local _accum_0 = { } -- 36
		local _len_0 = 1 -- 36
		for _index_0 = 1, #art do -- 36
			local name = art[_index_0] -- 36
			_accum_0[_len_0] = Texture2D(Path(Content.assetPath, "www", "workbench", name .. ".png")) -- 36
			_len_0 = _len_0 + 1 -- 36
		end -- 36
		covers = _accum_0 -- 36
	end -- 36
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 37
	local list, resume = { }, nil -- 38
	local refresh -- 39
	refresh = function(games) -- 39
		local history = host.config.webIDERecentProjects -- 40
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 41
			return -- 41
		end -- 41
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 42
		local recents = { } -- 43
		local _list_0 = (json.decode(history or "[]") or { }) -- 44
		for _index_0 = 1, #_list_0 do -- 44
			local item = _list_0[_index_0] -- 44
			recents[item.projectRoot] = item.lastOpenedAt -- 45
		end -- 44
		list, resume = { }, nil -- 46
		local needle = query.text:lower() -- 47
		for i, game in ipairs(games) do -- 48
			local name = host.title(game) -- 49
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 50
			local item = { -- 51
				cover = (i - 1) % #art + 1, -- 51
				game = game, -- 51
				root = root, -- 51
				name = name, -- 51
				time = recents[root] or 0 -- 51
			} -- 51
			if item.time > 0 and (not resume or resume.time < item.time) then -- 52
				resume = item -- 53
			end -- 52
			if name:lower():find(needle, 1, true) then -- 54
				list[#list + 1] = item -- 54
			end -- 54
		end -- 48
		return table.sort(list, function(a, b) -- 55
			if order == 1 and a.time ~= b.time then -- 56
				return a.time > b.time -- 57
			end -- 56
			if order == 3 then -- 58
				return a.name > b.name -- 59
			end -- 58
			return a.name < b.name -- 60
		end) -- 55
	end -- 39
	local transparent = Color(0x00000000) -- 62
	local at -- 63
	at = function(x, y) -- 63
		return SetCursorPos(Vec2(x, y)) -- 63
	end -- 63
	local icon -- 64
	icon = function(name, tint) -- 64
		return Image(Path(Content.assetPath, "www", "workbench", name .. ".png"), Vec2(18, 18), transparent, tint or Color(0xffffffff)) -- 65
	end -- 64
	local command -- 66
	command = function(id, symbol, label, w, h, tint, tip) -- 66
		if h == nil then -- 66
			h = 40 -- 66
		end -- 66
		if tint == nil then -- 66
			tint = nil -- 66
		end -- 66
		if tip == nil then -- 66
			tip = nil -- 66
		end -- 66
		local x, y = GetCursorPosX(), GetCursorPosY() -- 67
		local clicked = Button("##" .. id, Vec2(w, h)) -- 68
		if tip and IsItemHovered() and not clicked then -- 69
			SetTooltip(tip) -- 69
		end -- 69
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 70
		icon(symbol, tint) -- 71
		if label then -- 72
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 73
			Text(label) -- 74
		end -- 72
		at(x, y) -- 75
		Dummy(Vec2(w, h)) -- 76
		return clicked -- 77
	end -- 66
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 78
	local titles = { } -- 80
	local heading -- 81
	heading = function(key, text, size, limit, tint) -- 81
		local cache = type(key) == "table" and key or titles -- 82
		local slot = cache == titles and key or "heading" -- 83
		local entry = cache[slot] -- 84
		if not (entry and entry.text == text and entry.size == size) then -- 85
			entry = { -- 86
				text = text, -- 86
				size = size -- 86
			} -- 86
			cache[slot] = entry -- 87
			Director.systemScheduler:schedule(function() -- 89
				do -- 90
					local label = Label("sarasa-mono-sc-regular", size, true) -- 90
					if label then -- 90
						label.outlineColor = Color(0xffffffff) -- 91
						label.outlineWidth = 0.07 -- 92
						label.text = text -- 93
						entry.w, entry.h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 94
						label.position = Vec2(entry.w / 2, entry.h / 2) -- 95
						entry.target = RenderTarget(entry.w, entry.h) -- 96
						entry.target:renderWithClear(label, transparent) -- 97
					end -- 90
				end -- 90
				return true -- 98
			end) -- 89
		end -- 85
		local p = GetCursorScreenPos() -- 99
		if not entry.target then -- 100
			PushClipRect(p, p + Vec2(limit, size + 4), true, function() -- 101
				return Text(text) -- 101
			end) -- 101
			return -- 102
		end -- 100
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 103
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h), transparent, tint or Color(0xffffffff)) -- 104
		end) -- 103
	end -- 81
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 105
	local artwork -- 106
	artwork = function(tex, x, y, w, h) -- 106
		if not tex then -- 107
			return -- 107
		end -- 107
		local scale = math.max(w / tex.width, h / tex.height) -- 108
		local tw, th = tex.width * scale, tex.height * scale -- 109
		at(x, y) -- 110
		local p = GetCursorScreenPos() -- 111
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 112
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 113
			return ImageTexture(tex, Vec2(tw, th)) -- 114
		end) -- 112
	end -- 106
	local cover -- 115
	cover = function(item, x, y, w, h) -- 115
		return artwork((item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover], x, y, w, h) -- 116
	end -- 115
	local languages = { -- 117
		ts = "TypeScript", -- 117
		tsx = "TypeScript", -- 117
		lua = "Lua", -- 117
		yue = "YueScript", -- 117
		tl = "Teal" -- 117
	} -- 117
	local metadata -- 118
	metadata = function(item, zh) -- 118
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 119
		if item.time > 0 then -- 120
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 121
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 122
			if mins >= 1440 then -- 123
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 124
			elseif mins >= 60 then -- 125
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 126
			end -- 123
			if name ~= "" then -- 127
				name = name .. "  ·  " -- 127
			end -- 127
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 128
		end -- 120
		return TextColored(muted, name) -- 129
	end -- 118
	local pendingDelete -- 130
	local deleteError = false -- 131
	local popup -- 132
	popup = function(id, inside) -- 132
		SetNextWindowBgAlpha(1) -- 133
		return PushStyleVar("WindowPadding", Vec2(8, 8), function() -- 134
			return PushStyleVar("PopupRounding", 8, function() -- 135
				return PushStyleVar("PopupBorderSize", 1, function() -- 136
					return PushStyleVar("ItemSpacing", Vec2(6, 4), function() -- 137
						return PushStyleColor("Border", Color(0xff44464a), function() -- 138
							return BeginPopup(id, inside) -- 139
						end) -- 138
					end) -- 137
				end) -- 136
			end) -- 135
		end) -- 134
	end -- 132
	local more -- 140
	more = function(item, zh, size) -- 140
		if size == nil then -- 140
			size = 36 -- 140
		end -- 140
		local anchor = GetCursorScreenPos() -- 141
		if command("more", "Ellipsis", nil, size, size, nil, (zh and "更多操作" or "More actions")) then -- 142
			OpenPopup("actions") -- 143
		end -- 142
		local w = zh and 158 or 190 -- 144
		local above = anchor.y + size + 156 > App.visualSize.height -- 145
		local x = math.max(w + 24, anchor.x + size) -- 146
		SetNextWindowPos(Vec2(x, above and anchor.y - 6 or anchor.y + size + 6), "Always", Vec2(1, above and 1 or 0)) -- 147
		return popup("actions", function() -- 148
			return PushStyleColor("Button", transparent, function() -- 149
				return PushStyleColor("ButtonHovered", Color(0xff383b40), function() -- 150
					return PushStyleColor("ButtonActive", Color(0xff474a50), function() -- 151
						if command("open", "FolderOpen", (zh and "打开项目" or "Open project"), w, 38, muted) then -- 152
							CloseCurrentPopup() -- 153
							host.open(item.root) -- 154
						end -- 152
						if command("run", "Play", (zh and "运行游戏" or "Run game"), w, 38, muted) then -- 155
							CloseCurrentPopup() -- 156
							host.open(item.root, nil, "run") -- 157
						end -- 155
						Separator() -- 158
						local danger = Color(0xffff897e) -- 159
						return PushStyleColor("Text", danger, function() -- 160
							return PushStyleColor("ButtonHovered", Color(0xff482c2c), function() -- 161
								if command("delete", "Trash2", (zh and "删除项目…" or "Delete project…"), w, 38, danger) then -- 162
									CloseCurrentPopup() -- 163
									pendingDelete = item -- 164
									deleteError = false -- 165
								end -- 162
							end) -- 161
						end) -- 160
					end) -- 151
				end) -- 150
			end) -- 149
		end) -- 148
	end -- 140
	local fade = RenderTarget(256, 2) -- 168
	local draw = DrawNode() -- 169
	local dark = Color(0xff1a1d20) -- 170
	draw:drawVertices({ -- 172
		{ -- 172
			Vec2(0, 0), -- 172
			dark -- 172
		}, -- 172
		{ -- 172
			Vec2(256, 0), -- 172
			transparent -- 172
		}, -- 172
		{ -- 173
			Vec2(256, 2), -- 173
			transparent -- 173
		}, -- 173
		{ -- 173
			Vec2(0, 2), -- 173
			dark -- 173
		} -- 173
	}) -- 171
	fade:renderWithClear(draw, transparent) -- 175
	local templateWidths = { -- 176
		106, -- 176
		51, -- 176
		58, -- 176
		50, -- 176
		96, -- 176
		44, -- 176
		87, -- 176
		87 -- 176
	} -- 176
	local createDialog -- 177
	createDialog = function(zh, width, height, opened) -- 177
		local window = math.min(892, width - 36) -- 178
		local margin = window < 720 and 16 or 28 -- 179
		local body = window - 2 * margin -- 180
		local short = height < 580 -- 181
		SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 182
		SetNextWindowSizeConstraints(Vec2(window, 0), Vec2(window, height - 20)) -- 183
		SetNextWindowBgAlpha(1) -- 184
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 185
			return PushStyleVar("WindowRounding", 14, function() -- 186
				return PushStyleVar("WindowBorderSize", 1, function() -- 187
					return PushStyleColor("PopupBg", panel, function() -- 188
						return PushStyleColor("Border", Color(0xff564b40), function() -- 189
							return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 190
								return BeginPopupModal("new-project", { -- 191
									"NoTitleBar", -- 191
									"AlwaysAutoResize", -- 191
									"NoMove" -- 191
								}, function() -- 191
									local header = short and 76 or 108 -- 192
									BeginChild("art", Vec2(window, header), { }, { -- 193
										"NoScrollbar", -- 193
										"NoScrollWithMouse" -- 193
									}, function() -- 193
										local left = zh and 344 or 392 -- 194
										if window - left >= 220 then -- 195
											local step = (window - left) / #covers -- 196
											for i, index in ipairs({ -- 197
												5, -- 197
												2, -- 197
												3, -- 197
												4, -- 197
												1 -- 197
											}) do -- 197
												artwork(covers[index], left + (i - 1) * step, 0, step - 5, header) -- 198
											end -- 197
											at(left, 0) -- 199
											ImageTexture(fade.texture, Vec2(step, header)) -- 200
										end -- 195
										at(margin - 6, short and 6 or 32) -- 201
										heading("create", (zh and "新建项目" or "New project"), 27, body) -- 202
										at(margin, header - 30) -- 203
										TextColored(muted, zh and "描述游戏想法，或跳过 AI 直接创建。" or "Describe your game or skip AI.") -- 204
										at(window - 50, 12) -- 205
										return PushStyleColor("Button", Color(0xe51a1b1d), function() -- 206
											if Button("×", Vec2(34, 34)) then -- 207
												notice = "" -- 208
												CloseCurrentPopup() -- 209
											end -- 207
											if IsItemHovered() then -- 210
												return SetTooltip((zh and "取消" or "Cancel")) -- 210
											end -- 210
										end) -- 206
									end) -- 193
									local x, y = 0, header + 30 -- 211
									PushStyleVar("FrameRounding", 17, function() -- 212
										return PushStyleVar("FramePadding", Vec2(4, 6), function() -- 213
											return PushStyleVar("FrameBorderSize", 1, function() -- 214
												for i, label in ipairs(types) do -- 215
													local w = templateWidths[i] -- 216
													if x + w > body then -- 217
														x, y = 0, y + 42 -- 218
													end -- 217
													at(margin + x, y) -- 219
													local selected = language == i -- 220
													PushStyleColor("Button", (selected and Color(0xff493724) or panel), function() -- 221
														return PushStyleColor("Border", (selected and Color(0xffb78130) or Color(0xff404246)), function() -- 222
															return PushStyleColor("Text", (selected and gold or muted), function() -- 223
																if Button(label, Vec2(w, 34)) then -- 224
																	language = i -- 224
																end -- 224
															end) -- 223
														end) -- 222
													end) -- 221
													x = x + (w + 7) -- 225
												end -- 215
											end) -- 214
										end) -- 213
									end) -- 212
									if body - x < 156 or y > header + 30 then -- 226
										x, y = 0, y + 66 -- 227
									end -- 226
									at(margin + x, y - 3) -- 228
									PushStyleVar("FrameBorderSize", 1, function() -- 229
										return PushStyleColor("FrameBg", ink, function() -- 230
											return PushStyleColor("Border", Color(0xff86817b), function() -- 231
												SetNextItemWidth(body - x) -- 232
												if opened then -- 233
													SetKeyboardFocusHere() -- 233
												end -- 233
												return InputText("##project-name", projectName) -- 234
											end) -- 231
										end) -- 230
									end) -- 229
									at(margin + x + 4, y - 26) -- 235
									TextColored(muted, zh and "项目名称" or "Project name") -- 236
									y = y + (short and 52 or 60) -- 237
									if useAgent then -- 238
										at(margin, y) -- 239
										local h = short and 86 or 148 -- 240
										PushStyleColor("FrameBg", Color(0xff2b2827), function() -- 241
											return PushStyleVar("FrameBorderSize", 1, function() -- 242
												return InputTextMultiline("##prompt", prompt, Vec2(body, h)) -- 243
											end) -- 242
										end) -- 241
										if prompt.text == "" and not IsItemActive() then -- 244
											at(margin + 14, y + 10) -- 245
											TextColored(muted, zh and "描述你想做的游戏，比如玩法、画风和操作方式…" or "Describe your game, art style and controls…") -- 246
										end -- 244
										y = y + (h + 14) -- 247
									end -- 238
									if notice ~= "" then -- 248
										at(margin, y) -- 249
										TextColored(gold, notice) -- 250
										y = y + 32 -- 251
									end -- 248
									at(margin, y) -- 252
									PushStyleColor("Button", transparent, function() -- 253
										if Button((useAgent and (zh and "跳过 AI 创建" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 254
											useAgent = not useAgent -- 255
											notice = "" -- 256
										end -- 254
										SameLine() -- 257
										if Button(zh and "从仓库导入" or "Import Git") then -- 258
											CloseCurrentPopup() -- 259
											return emit("RepositoryImport", nil) -- 260
										end -- 258
									end) -- 253
									if body < 420 then -- 261
										y = y + 48 -- 261
									end -- 261
									at(margin + body - 146, y) -- 262
									if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 146) then -- 263
										local name = projectName.text:match("^%s*(.-)%s*$") -- 264
										local root = host.config.writablePath -- 265
										if name == "" or name:find('[\\/:*?"<>|]') or name == "." or name == ".." then -- 266
											notice = zh and "请输入有效项目名称" or "Invalid project name" -- 267
										elseif Content:exist(Path(root, name)) then -- 268
											notice = zh and "项目已经存在" or "Project already exists" -- 269
										elseif useAgent and not prompt.text:find("%S") then -- 270
											notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 271
										else -- 273
											CloseCurrentPopup() -- 273
											host.open(root, { -- 274
												name = name, -- 274
												projectType = types[language], -- 274
												prompt = useAgent and prompt.text or nil -- 274
											}) -- 274
										end -- 266
									end -- 263
									at(margin, y + 40) -- 275
									return Dummy(Vec2(body, margin)) -- 276
								end) -- 191
							end) -- 190
						end) -- 189
					end) -- 188
				end) -- 187
			end) -- 186
		end) -- 185
	end -- 177
	return function(games, tools, server, logo, requestedPage) -- 277
		page = requestedPage or page -- 278
		local zh = (App.locale:match("^zh") ~= nil) -- 279
		if requestedPage == 4 then -- 280
			settings(server, zh, 0, true) -- 280
		end -- 280
		local width, height = App.visualSize.width, App.visualSize.height -- 281
		local small = width <= 720 -- 282
		local pad = math.max((small and 28 or width <= 960 and 32 or 48), (width - 1184) / 2) -- 283
		local span = width - pad * 2 -- 284
		local labels -- 285
		if zh then -- 285
			labels = { -- 285
				"项目", -- 285
				"社区", -- 285
				"工具", -- 285
				"设置" -- 285
			} -- 285
		else -- 285
			labels = { -- 285
				"Projects", -- 285
				"Community", -- 285
				"Tools", -- 285
				"Settings" -- 285
			} -- 285
		end -- 285
		SetNextWindowPos(Vec2.zero) -- 286
		SetNextWindowSize(Vec2(width, height)) -- 287
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 288
			return PushStyleVar("FrameRounding", 7, function() -- 289
				return PushStyleVar("ChildRounding", 8, function() -- 290
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 291
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 292
							return PushStyleColor("WindowBg", ink, function() -- 293
								return PushStyleColor("PopupBg", Color(0xff242629), function() -- 294
									return PushStyleColor("Button", Color(0xff242528), function() -- 295
										return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 296
											return PushStyleColor("FrameBg", Color(0xff242528), function() -- 297
												return Begin("Dora SSR##Workbench", host.flags, function() -- 298
													local top = small and 111 or 68 -- 299
													PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 300
														return BeginChild("header", Vec2(width, top), function() -- 301
															at(pad + 7, 16) -- 302
															if logo then -- 303
																Image(host.icon, Vec2(36, 36)) -- 303
															end -- 303
															at(pad + 47, 20) -- 304
															heading("brand", "Dora", 24, 62, gold) -- 305
															at(pad + 105, 20) -- 306
															heading("brandSSR", "SSR", 24, 48) -- 307
															local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 308
															local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 309
															for i, label in ipairs(labels) do -- 310
																local x = nav + (i - 1) * step -- 311
																at(x, small and 66 or 12) -- 312
																PushStyleColor("Button", transparent, function() -- 313
																	return PushStyleColor("Text", (_anon_func_0(gold, i, muted, page)), function() -- 314
																		if Button(label, Vec2(step - 4, 42)) then -- 315
																			notice = "" -- 316
																			page = i -- 317
																			return SetScrollY(0) -- 318
																		end -- 315
																	end) -- 314
																end) -- 313
																if i == page then -- 319
																	at(x + step * 0.5 - 18, top - 4) -- 320
																	PushStyleColor("ChildBg", gold, function() -- 321
																		return BeginChild("active", Vec2(34, 3), function() -- 322
																			return nil -- 322
																		end) -- 322
																	end) -- 321
																end -- 319
															end -- 310
															at(width - pad - (zh and 134 or 166), 23) -- 323
															TextColored(Color(0xff74d8a6), "●") -- 324
															at(width - pad - (zh and 118 or 150), 12) -- 325
															PushStyleColor("Button", transparent, function() -- 326
																if Button((zh and "浏览器访问   " or "Browser access   "), Vec2((zh and 118 or 150), 42)) then -- 327
																	return OpenPopup("browser-access") -- 328
																end -- 327
															end) -- 326
															at(width - pad - 21, 24) -- 329
															icon("ArrowUpRight", muted) -- 330
															return popup("browser-access", function() -- 331
																Text(_anon_func_1(server) or "localhost:8866") -- 332
																TextColored(gold, host.code()) -- 333
																if Button(zh and "在浏览器打开" or "Open in browser") then -- 334
																	return App:openURL("http://localhost:8866") -- 335
																end -- 334
															end) -- 331
														end) -- 301
													end) -- 300
													local y = top + (small and 18 or 35) -- 336
													if page == 2 then -- 337
														catalog = catalog or host.community() -- 338
														catalog:update(pad, top, span, height - top) -- 339
														return -- 340
													end -- 337
													if page == 4 or page == 3 then -- 341
														local body = math.min(span, page == 4 and 1080 or 960) -- 342
														at((width - body) / 2, y) -- 343
														BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 344
															if page == 4 then -- 345
																settings(server, zh, body) -- 346
																return -- 347
															end -- 345
															heading("tools", (zh and "工具" or "Tools"), 27, body) -- 348
															at(body - 118, 0) -- 349
															if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 350
																host.refresh() -- 351
															end -- 350
															at(0, 48) -- 352
															TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 353
															local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 354
															local cell = math.floor((body - 24 * (n - 1)) / n) -- 355
															for i, tool in ipairs(tools) do -- 356
																local x, row = (i - 1) % n * (cell + 24), 102 + math.floor((i - 1) / n) * 100 -- 357
																at(x, row) -- 358
																if Button("##tool" .. i, Vec2(cell, 76)) then -- 359
																	host.run(tool) -- 360
																end -- 359
																at(x + 22, row + 29) -- 361
																icon("Wrench", gold) -- 362
																at(x + 56, row + 28) -- 363
																Text(host.title(tool)) -- 364
															end -- 356
														end) -- 344
														return -- 365
													end -- 341
													if pendingDelete then -- 366
														OpenPopup("delete-project") -- 367
														SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 368
														SetNextWindowBgAlpha(1) -- 369
														PushStyleColor("PopupBg", panel, function() -- 370
															return PushStyleColor("Border", Color(0xff44464a), function() -- 371
																return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 372
																	return PushStyleVar("WindowBorderSize", 1, function() -- 373
																		return PushStyleVar("WindowRounding", 8, function() -- 374
																			return PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 375
																				return BeginPopupModal("delete-project", { -- 376
																					"NoTitleBar", -- 376
																					"AlwaysAutoResize", -- 376
																					"NoMove" -- 376
																				}, function() -- 376
																					heading("delete", (zh and "删除项目" or "Delete project"), 24, span) -- 377
																					PushTextWrapPos(math.min(480, span - 20), function() -- 378
																						TextWrapped(pendingDelete.name) -- 379
																						PushStyleColor("Text", muted, function() -- 380
																							return TextWrapped(pendingDelete.root) -- 380
																						end) -- 380
																						TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 381
																						if deleteError then -- 382
																							return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 383
																						end -- 382
																					end) -- 378
																					if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 384
																						pendingDelete = nil -- 385
																						CloseCurrentPopup() -- 386
																						return -- 387
																					end -- 384
																					SameLine() -- 388
																					return PushStyleColor("Button", Color(0xffa83438), function() -- 389
																						return PushStyleColor("ButtonHovered", Color(0xffc14449), function() -- 390
																							return PushStyleColor("ButtonActive", Color(0xff8e3035), function() -- 391
																								if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 392
																									if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 393
																										pendingDelete = nil -- 394
																										return CloseCurrentPopup() -- 395
																									else -- 397
																										deleteError = true -- 397
																									end -- 393
																								end -- 392
																							end) -- 391
																						end) -- 390
																					end) -- 389
																				end) -- 376
																			end) -- 375
																		end) -- 374
																	end) -- 373
																end) -- 372
															end) -- 371
														end) -- 370
													end -- 366
													refresh(games) -- 398
													at(pad - 8, y + 3) -- 399
													local empty = #games == 0 -- 400
													heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 30, span) -- 401
													local actions = zh and 456 or 572 -- 402
													local dirWidth = span - actions - (zh and 178 or 282) -- 403
													local stack = dirWidth < 330 -- 404
													if stack then -- 405
														y = y + 44 -- 406
														dirWidth = span -- 407
													end -- 405
													at(pad + (stack and 0 or span - actions - dirWidth - 12), y + 10) -- 408
													local p = GetCursorScreenPos() -- 409
													PushClipRect(p, p + Vec2(dirWidth, 26), true, function() -- 410
														TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 411
														if IsItemHovered() then -- 412
															return SetTooltip(host.config.writablePath) -- 412
														end -- 412
													end) -- 410
													if stack then -- 413
														y = y + 40 -- 413
													end -- 413
													at(pad + math.max(0, span - actions), y) -- 414
													if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 415
														host.choose(function(result) -- 416
															if result.code == "INVALID_WORKSPACE" then -- 417
																notice = zh and "无效的工作目录" or "Invalid workspace" -- 418
															end -- 417
														end) -- 416
													end -- 415
													SameLine() -- 419
													if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 420
														host.open(host.config.writablePath) -- 421
													end -- 420
													if span >= actions then -- 422
														SameLine() -- 423
													else -- 425
														y = y + 52 -- 425
														at(pad, y) -- 426
													end -- 422
													local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 427
													local cols = small and 1 or width <= 960 and 2 or 3 -- 428
													local w = math.floor((span + 22) / cols - 22) -- 429
													if empty then -- 430
														for i, name in ipairs(types) do -- 431
															local x, row = pad + (i - 1) % cols * (w + 22), y + 69 + math.floor((i - 1) / cols) * 210 -- 432
															at(x, row) -- 433
															if Button("##template" .. i, Vec2(w, 188)) then -- 434
																language, newProject = i, true -- 435
															end -- 434
															at(x + 20, row + 84) -- 436
															TextColored(gold, name) -- 437
															at(x + w / 2, row) -- 438
															ImageTexture(covers[({ -- 439
																2, -- 439
																4, -- 439
																5, -- 439
																1, -- 439
																3, -- 439
																2, -- 439
																2, -- 439
																4 -- 439
															})[i]], Vec2(w / 2, 188)) -- 439
														end -- 431
													elseif newProject then -- 440
														language = 1 -- 441
													end -- 430
													if newProject then -- 442
														projectName.text = "" -- 443
														prompt.text = "" -- 444
														useAgent = true -- 445
														notice = "" -- 446
														OpenPopup("new-project") -- 447
													end -- 442
													createDialog(zh, width, height, newProject) -- 448
													if empty then -- 449
														return -- 449
													end -- 449
													y = y + 69 -- 450
													if resume then -- 451
														at(pad, y) -- 452
														local h = small and 230 or 276 -- 453
														PushStyleColor("ChildBg", dark, function() -- 454
															return BeginChild("resume", Vec2(span, h), { }, { -- 455
																"NoScrollbar", -- 455
																"NoScrollWithMouse" -- 455
															}, function() -- 455
																local x = small and 14 or 38 -- 456
																local left = span * 0.3 -- 457
																cover(resume, left, 0, span - left, h) -- 458
																at(left, 0) -- 459
																ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 460
																at(x, 32) -- 461
																icon("History", gold) -- 462
																SameLine() -- 463
																TextColored(gold, zh and "继续开发" or "Continue Development") -- 464
																at(x - 10, 66) -- 465
																heading("resume", resume.name, (small and 30 or 40), span * 0.62) -- 466
																at(x, 122) -- 467
																metadata(resume, zh) -- 468
																at(x, h - (small and 64 or 97)) -- 469
																if primary((zh and "打开项目" or "Open project"), (zh and 126 or 154), true) then -- 470
																	host.open(resume.root) -- 471
																end -- 470
																SameLine() -- 472
																if command("play", "Play", (span >= 400 and (zh and "运行游戏" or "Run game") or nil), (span >= 400 and 122 or 40)) then -- 473
																	host.open(resume.root, nil, "run") -- 474
																end -- 473
																SameLine() -- 475
																return more(resume, zh, 40) -- 476
															end) -- 455
														end) -- 454
														y = y + (h + 32) -- 477
													end -- 451
													at(pad - 7, y + 6) -- 478
													heading("all", (zh and "所有项目" or "All projects"), 25, span) -- 479
													if small then -- 480
														y = y + 44 -- 480
													end -- 480
													at(pad + math.max(0, span - 404), y) -- 481
													return PushStyleColor("Border", Color(0xff424448), function() -- 482
														return PushStyleVar("FrameBorderSize", 1, function() -- 483
															SetNextItemWidth(math.min(236, span - 168)) -- 484
															InputText("##search", query) -- 485
															if query.text == "" and not IsItemActive() then -- 486
																at(pad + math.max(0, span - 404) + 12, y + 10) -- 487
																icon("Search", muted) -- 488
																SameLine() -- 489
																TextColored(muted, zh and "搜索项目" or "Search projects") -- 490
															end -- 486
															at(pad + span - 156, y) -- 491
															SetNextItemWidth(156) -- 492
															do -- 493
																local changed, index = Combo("##order", order, _anon_func_2(zh)) -- 493
																if changed then -- 493
																	order = index -- 494
																	host.config.workbenchOrder = order -- 495
																end -- 493
															end -- 493
															y = y + 66 -- 496
															if #list == 0 then -- 497
																at(pad, y) -- 498
																TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 499
																y = y + 56 -- 500
															end -- 497
															for i, item in ipairs(list) do -- 501
																at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 502
																local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 503
																PushStyleColor("ChildBg", panel, function() -- 504
																	return PushStyleVar("FrameBorderSize", 0, function() -- 505
																		return PushStyleColor("Border", (hover and gold or panel), function() -- 506
																			return PushStyleVar("ChildBorderSize", 1, function() -- 507
																				return BeginChild(item.root, Vec2(w, 248), { -- 508
																					"Borders" -- 508
																				}, { -- 508
																					"NoScrollbar", -- 508
																					"NoScrollWithMouse" -- 508
																				}, function() -- 508
																					cover(item, 0, 0, w, 160) -- 509
																					at(11, 177) -- 510
																					p = GetCursorScreenPos() -- 511
																					PushClipRect(p, p + Vec2(w - 104, 65), true, function() -- 512
																						heading(item, item.name, 21, w - 111) -- 513
																						at(18, 210) -- 514
																						return metadata(item, zh) -- 515
																					end) -- 512
																					at(0, 0) -- 516
																					if InvisibleButton("open", Vec2(w, 160)) then -- 517
																						host.open(item.root) -- 518
																					end -- 517
																					at(0, 160) -- 519
																					if InvisibleButton("name", Vec2(w - 96, 88)) then -- 520
																						host.open(item.root) -- 521
																					end -- 520
																					if IsItemHovered() then -- 522
																						SetTooltip(item.name) -- 522
																					end -- 522
																					at(w - 84, 186) -- 523
																					if command("play", "Play", nil, 36, 36, nil, (zh and "运行游戏" or "Run game")) then -- 524
																						host.open(item.root, nil, "run") -- 525
																					end -- 524
																					at(w - 48, 186) -- 526
																					return more(item, zh) -- 527
																				end) -- 508
																			end) -- 507
																		end) -- 506
																	end) -- 505
																end) -- 504
															end -- 501
															at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 528
															if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 529
																host.refresh() -- 530
																lastList = nil -- 531
															end -- 529
														end) -- 483
													end) -- 482
												end) -- 298
											end) -- 297
										end) -- 296
									end) -- 295
								end) -- 294
							end) -- 293
						end) -- 292
					end) -- 291
				end) -- 290
			end) -- 289
		end) -- 288
	end -- 277
end -- 5
