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
local OpenPopup <const> = OpenPopup -- 3
local BeginPopup <const> = BeginPopup -- 3
local MenuItem <const> = MenuItem -- 3
local Separator <const> = Separator -- 3
local DrawNode <const> = DrawNode -- 3
local SetNextWindowPosCenter <const> = SetNextWindowPosCenter -- 3
local SetNextWindowSizeConstraints <const> = SetNextWindowSizeConstraints -- 3
local PushStyleVar <const> = PushStyleVar -- 3
local BeginPopupModal <const> = BeginPopupModal -- 3
local BeginChild <const> = BeginChild -- 3
local CloseCurrentPopup <const> = CloseCurrentPopup -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local SetNextItemWidth <const> = SetNextItemWidth -- 3
local SetKeyboardFocusHere <const> = SetKeyboardFocusHere -- 3
local InputText <const> = InputText -- 3
local InputTextMultiline <const> = InputTextMultiline -- 3
local IsItemActive <const> = IsItemActive -- 3
local SameLine <const> = SameLine -- 3
local emit <const> = emit -- 3
local App <const> = App -- 3
local SetNextWindowPos <const> = SetNextWindowPos -- 3
local SetNextWindowSize <const> = SetNextWindowSize -- 3
local Begin <const> = Begin -- 3
local SetScrollY <const> = SetScrollY -- 3
local SeparatorText <const> = SeparatorText -- 3
local PushTextWrapPos <const> = PushTextWrapPos -- 3
local TextWrapped <const> = TextWrapped -- 3
local Combo <const> = Combo -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(gold, i, muted, page) -- 290
	if page == i then -- 290
		return gold -- 290
	else -- 290
		return muted -- 290
	end -- 290
end -- 290
local _anon_func_1 = function(server) -- 308
	if server ~= nil then -- 308
		return server.url -- 308
	end -- 308
	return nil -- 308
end -- 308
local _anon_func_2 = function(zh) -- 460
	if zh then -- 460
		return { -- 460
			"最近打开", -- 460
			"名称升序", -- 460
			"名称降序" -- 460
		} -- 460
	else -- 460
		return { -- 460
			"Recent", -- 460
			"Name A-Z", -- 460
			"Name Z-A" -- 460
		} -- 460
	end -- 460
end -- 460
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
	command = function(id, symbol, label, w, h) -- 66
		if h == nil then -- 66
			h = 40 -- 66
		end -- 66
		local x, y = GetCursorPosX(), GetCursorPosY() -- 67
		local clicked = Button("##" .. id, Vec2(w, h)) -- 68
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 69
		icon(symbol) -- 70
		if label then -- 71
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 72
			Text(label) -- 73
		end -- 71
		at(x, y) -- 74
		Dummy(Vec2(w, h)) -- 75
		return clicked -- 76
	end -- 66
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 77
	local titles = { } -- 79
	local heading -- 80
	heading = function(key, text, size, limit, tint) -- 80
		local cache = type(key) == "table" and key or titles -- 81
		local slot = cache == titles and key or "heading" -- 82
		local entry = cache[slot] -- 83
		if not (entry and entry.text == text and entry.size == size) then -- 84
			entry = { -- 85
				text = text, -- 85
				size = size -- 85
			} -- 85
			cache[slot] = entry -- 86
			Director.systemScheduler:schedule(function() -- 88
				do -- 89
					local label = Label("sarasa-mono-sc-regular", size, true) -- 89
					if label then -- 89
						label.outlineColor = Color(0xffffffff) -- 90
						label.outlineWidth = 0.07 -- 91
						label.text = text -- 92
						entry.w, entry.h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 93
						label.position = Vec2(entry.w / 2, entry.h / 2) -- 94
						entry.target = RenderTarget(entry.w, entry.h) -- 95
						entry.target:renderWithClear(label, transparent) -- 96
					end -- 89
				end -- 89
				return true -- 97
			end) -- 88
		end -- 84
		local p = GetCursorScreenPos() -- 98
		if not entry.target then -- 99
			PushClipRect(p, p + Vec2(limit, size + 4), true, function() -- 100
				return Text(text) -- 100
			end) -- 100
			return -- 101
		end -- 99
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 102
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h), transparent, tint or Color(0xffffffff)) -- 103
		end) -- 102
	end -- 80
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 104
	local artwork -- 105
	artwork = function(tex, x, y, w, h) -- 105
		if not tex then -- 106
			return -- 106
		end -- 106
		local scale = math.max(w / tex.width, h / tex.height) -- 107
		local tw, th = tex.width * scale, tex.height * scale -- 108
		at(x, y) -- 109
		local p = GetCursorScreenPos() -- 110
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 111
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 112
			return ImageTexture(tex, Vec2(tw, th)) -- 113
		end) -- 111
	end -- 105
	local cover -- 114
	cover = function(item, x, y, w, h) -- 114
		return artwork((item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover], x, y, w, h) -- 115
	end -- 114
	local languages = { -- 116
		ts = "TypeScript", -- 116
		tsx = "TypeScript", -- 116
		lua = "Lua", -- 116
		yue = "YueScript", -- 116
		tl = "Teal" -- 116
	} -- 116
	local metadata -- 117
	metadata = function(item, zh) -- 117
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 118
		if item.time > 0 then -- 119
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 120
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 121
			if mins >= 1440 then -- 122
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 123
			elseif mins >= 60 then -- 124
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 125
			end -- 122
			if name ~= "" then -- 126
				name = name .. "  ·  " -- 126
			end -- 126
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 127
		end -- 119
		return TextColored(muted, name) -- 128
	end -- 117
	local pendingDelete -- 129
	local deleteError = false -- 130
	local more -- 131
	more = function(item, zh, size) -- 131
		if size == nil then -- 131
			size = 36 -- 131
		end -- 131
		if command("more", "Ellipsis", nil, size, size) then -- 132
			OpenPopup("actions") -- 133
		end -- 132
		return BeginPopup("actions", function() -- 134
			if MenuItem(zh and "打开项目" or "Open project") then -- 135
				host.open(item.root) -- 136
			end -- 135
			if MenuItem(zh and "运行游戏" or "Run game") then -- 137
				host.open(item.root, nil, "run") -- 138
			end -- 137
			Separator() -- 139
			return PushStyleColor("Text", Color(0xffff897e), function() -- 140
				if MenuItem(zh and "删除项目…" or "Delete project…") then -- 141
					pendingDelete = item -- 142
					deleteError = false -- 143
				end -- 141
			end) -- 140
		end) -- 134
	end -- 131
	local fade = RenderTarget(256, 2) -- 146
	local draw = DrawNode() -- 147
	local dark = Color(0xff1a1d20) -- 148
	draw:drawVertices({ -- 150
		{ -- 150
			Vec2(0, 0), -- 150
			dark -- 150
		}, -- 150
		{ -- 150
			Vec2(256, 0), -- 150
			transparent -- 150
		}, -- 150
		{ -- 151
			Vec2(256, 2), -- 151
			transparent -- 151
		}, -- 151
		{ -- 151
			Vec2(0, 2), -- 151
			dark -- 151
		} -- 151
	}) -- 149
	fade:renderWithClear(draw, transparent) -- 153
	local templateWidths = { -- 154
		106, -- 154
		51, -- 154
		58, -- 154
		50, -- 154
		96, -- 154
		44, -- 154
		87, -- 154
		87 -- 154
	} -- 154
	local createDialog -- 155
	createDialog = function(zh, width, height, opened) -- 155
		local window = math.min(892, width - 36) -- 156
		local margin = window < 720 and 16 or 28 -- 157
		local body = window - 2 * margin -- 158
		local short = height < 580 -- 159
		SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 160
		SetNextWindowSizeConstraints(Vec2(window, 0), Vec2(window, height - 20)) -- 161
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 162
			return PushStyleVar("WindowRounding", 14, function() -- 163
				return PushStyleVar("WindowBorderSize", 1, function() -- 164
					return PushStyleColor("PopupBg", panel, function() -- 165
						return PushStyleColor("Border", Color(0xff564b40), function() -- 166
							return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 167
								return BeginPopupModal("new-project", { -- 168
									"NoTitleBar", -- 168
									"AlwaysAutoResize", -- 168
									"NoMove" -- 168
								}, function() -- 168
									local header = short and 76 or 108 -- 169
									BeginChild("art", Vec2(window, header), { }, { -- 170
										"NoScrollbar", -- 170
										"NoScrollWithMouse" -- 170
									}, function() -- 170
										local left = zh and 344 or 392 -- 171
										if window - left >= 220 then -- 172
											local step = (window - left) / #covers -- 173
											for i, index in ipairs({ -- 174
												5, -- 174
												2, -- 174
												3, -- 174
												4, -- 174
												1 -- 174
											}) do -- 174
												artwork(covers[index], left + (i - 1) * step, 0, step - 5, header) -- 175
											end -- 174
											at(left, 0) -- 176
											ImageTexture(fade.texture, Vec2(step, header)) -- 177
										end -- 172
										at(margin - 6, short and 6 or 32) -- 178
										heading("create", (zh and "新建项目" or "New project"), 27, body) -- 179
										at(margin, header - 30) -- 180
										TextColored(muted, zh and "描述游戏想法，或跳过 AI 直接创建。" or "Describe your game or skip AI.") -- 181
										at(window - 50, 12) -- 182
										return PushStyleColor("Button", Color(0xe51a1b1d), function() -- 183
											if Button("×", Vec2(34, 34)) then -- 184
												notice = "" -- 185
												CloseCurrentPopup() -- 186
											end -- 184
											if IsItemHovered() then -- 187
												return SetTooltip((zh and "取消" or "Cancel")) -- 187
											end -- 187
										end) -- 183
									end) -- 170
									local x, y = 0, header + 30 -- 188
									PushStyleVar("FrameRounding", 17, function() -- 189
										return PushStyleVar("FramePadding", Vec2(4, 6), function() -- 190
											return PushStyleVar("FrameBorderSize", 1, function() -- 191
												for i, label in ipairs(types) do -- 192
													local w = templateWidths[i] -- 193
													if x + w > body then -- 194
														x, y = 0, y + 42 -- 195
													end -- 194
													at(margin + x, y) -- 196
													local selected = language == i -- 197
													PushStyleColor("Button", (selected and Color(0xff493724) or panel), function() -- 198
														return PushStyleColor("Border", (selected and Color(0xffb78130) or Color(0xff404246)), function() -- 199
															return PushStyleColor("Text", (selected and gold or muted), function() -- 200
																if Button(label, Vec2(w, 34)) then -- 201
																	language = i -- 201
																end -- 201
															end) -- 200
														end) -- 199
													end) -- 198
													x = x + (w + 7) -- 202
												end -- 192
											end) -- 191
										end) -- 190
									end) -- 189
									if body - x < 156 or y > header + 30 then -- 203
										x, y = 0, y + 66 -- 204
									end -- 203
									at(margin + x, y - 3) -- 205
									PushStyleVar("FrameBorderSize", 1, function() -- 206
										return PushStyleColor("FrameBg", ink, function() -- 207
											return PushStyleColor("Border", Color(0xff86817b), function() -- 208
												SetNextItemWidth(body - x) -- 209
												if opened then -- 210
													SetKeyboardFocusHere() -- 210
												end -- 210
												return InputText("##project-name", projectName) -- 211
											end) -- 208
										end) -- 207
									end) -- 206
									at(margin + x + 4, y - 26) -- 212
									TextColored(muted, zh and "项目名称" or "Project name") -- 213
									y = y + (short and 52 or 60) -- 214
									if useAgent then -- 215
										at(margin, y) -- 216
										local h = short and 86 or 148 -- 217
										PushStyleColor("FrameBg", Color(0xff2b2827), function() -- 218
											return PushStyleVar("FrameBorderSize", 1, function() -- 219
												return InputTextMultiline("##prompt", prompt, Vec2(body, h)) -- 220
											end) -- 219
										end) -- 218
										if prompt.text == "" and not IsItemActive() then -- 221
											at(margin + 14, y + 10) -- 222
											TextColored(muted, zh and "描述你想做的游戏，比如玩法、画风和操作方式…" or "Describe your game, art style and controls…") -- 223
										end -- 221
										y = y + (h + 14) -- 224
									end -- 215
									if notice ~= "" then -- 225
										at(margin, y) -- 226
										TextColored(gold, notice) -- 227
										y = y + 32 -- 228
									end -- 225
									at(margin, y) -- 229
									PushStyleColor("Button", transparent, function() -- 230
										if Button((useAgent and (zh and "跳过 AI 创建" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 231
											useAgent = not useAgent -- 232
											notice = "" -- 233
										end -- 231
										SameLine() -- 234
										if Button(zh and "从仓库导入" or "Import Git") then -- 235
											CloseCurrentPopup() -- 236
											return emit("RepositoryImport", nil) -- 237
										end -- 235
									end) -- 230
									if body < 420 then -- 238
										y = y + 48 -- 238
									end -- 238
									at(margin + body - 146, y) -- 239
									if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 146) then -- 240
										local name = projectName.text:match("^%s*(.-)%s*$") -- 241
										local root = host.config.writablePath -- 242
										if name == "" or name:find('[\\/:*?"<>|]') or name == "." or name == ".." then -- 243
											notice = zh and "请输入有效项目名称" or "Invalid project name" -- 244
										elseif Content:exist(Path(root, name)) then -- 245
											notice = zh and "项目已经存在" or "Project already exists" -- 246
										elseif useAgent and not prompt.text:find("%S") then -- 247
											notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 248
										else -- 250
											CloseCurrentPopup() -- 250
											host.open(root, { -- 251
												name = name, -- 251
												projectType = types[language], -- 251
												prompt = useAgent and prompt.text or nil -- 251
											}) -- 251
										end -- 243
									end -- 240
									at(margin, y + 40) -- 252
									return Dummy(Vec2(body, margin)) -- 253
								end) -- 168
							end) -- 167
						end) -- 166
					end) -- 165
				end) -- 164
			end) -- 163
		end) -- 162
	end -- 155
	return function(games, tools, server, logo, requestedPage) -- 254
		page = requestedPage or page -- 255
		local zh = (App.locale:match("^zh") ~= nil) -- 256
		if requestedPage == 4 then -- 257
			settings(server, zh, 0, true) -- 257
		end -- 257
		local width, height = App.visualSize.width, App.visualSize.height -- 258
		local small = width <= 720 -- 259
		local pad = math.max((small and 28 or width <= 960 and 32 or 48), (width - 1184) / 2) -- 260
		local span = width - pad * 2 -- 261
		local labels -- 262
		if zh then -- 262
			labels = { -- 262
				"项目", -- 262
				"社区", -- 262
				"工具", -- 262
				"设置" -- 262
			} -- 262
		else -- 262
			labels = { -- 262
				"Projects", -- 262
				"Community", -- 262
				"Tools", -- 262
				"Settings" -- 262
			} -- 262
		end -- 262
		SetNextWindowPos(Vec2.zero) -- 263
		SetNextWindowSize(Vec2(width, height)) -- 264
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 265
			return PushStyleVar("FrameRounding", 7, function() -- 266
				return PushStyleVar("ChildRounding", 8, function() -- 267
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 268
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 269
							return PushStyleColor("WindowBg", ink, function() -- 270
								return PushStyleColor("Button", Color(0xff242528), function() -- 271
									return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 272
										return PushStyleColor("FrameBg", Color(0xff242528), function() -- 273
											return Begin("Dora SSR##Workbench", host.flags, function() -- 274
												local top = small and 111 or 68 -- 275
												PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 276
													return BeginChild("header", Vec2(width, top), function() -- 277
														at(pad + 7, 16) -- 278
														if logo then -- 279
															Image(host.icon, Vec2(36, 36)) -- 279
														end -- 279
														at(pad + 47, 20) -- 280
														heading("brand", "Dora", 24, 62, gold) -- 281
														at(pad + 105, 20) -- 282
														heading("brandSSR", "SSR", 24, 48) -- 283
														local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 284
														local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 285
														for i, label in ipairs(labels) do -- 286
															local x = nav + (i - 1) * step -- 287
															at(x, small and 66 or 12) -- 288
															PushStyleColor("Button", transparent, function() -- 289
																return PushStyleColor("Text", (_anon_func_0(gold, i, muted, page)), function() -- 290
																	if Button(label, Vec2(step - 4, 42)) then -- 291
																		notice = "" -- 292
																		page = i -- 293
																		return SetScrollY(0) -- 294
																	end -- 291
																end) -- 290
															end) -- 289
															if i == page then -- 295
																at(x + step * 0.5 - 18, top - 4) -- 296
																PushStyleColor("ChildBg", gold, function() -- 297
																	return BeginChild("active", Vec2(34, 3), function() -- 298
																		return nil -- 298
																	end) -- 298
																end) -- 297
															end -- 295
														end -- 286
														at(width - pad - (zh and 134 or 166), 23) -- 299
														TextColored(Color(0xff74d8a6), "●") -- 300
														at(width - pad - (zh and 118 or 150), 12) -- 301
														PushStyleColor("Button", transparent, function() -- 302
															if Button((zh and "浏览器访问   " or "Browser access   "), Vec2((zh and 118 or 150), 42)) then -- 303
																return OpenPopup("browser-access") -- 304
															end -- 303
														end) -- 302
														at(width - pad - 21, 24) -- 305
														icon("ArrowUpRight", muted) -- 306
														return BeginPopup("browser-access", function() -- 307
															Text(_anon_func_1(server) or "localhost:8866") -- 308
															TextColored(gold, host.code()) -- 309
															if Button(zh and "在浏览器打开" or "Open in browser") then -- 310
																return App:openURL("http://localhost:8866") -- 311
															end -- 310
														end) -- 307
													end) -- 277
												end) -- 276
												local y = top + (small and 18 or 35) -- 312
												if page == 2 then -- 313
													catalog = catalog or host.community() -- 314
													catalog:update(pad, top, span, height - top) -- 315
													return -- 316
												end -- 313
												if page == 4 or page == 3 then -- 317
													local body = math.min(span, page == 4 and 1080 or 960) -- 318
													at((width - body) / 2, y) -- 319
													BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 320
														if page == 4 then -- 321
															settings(server, zh, body) -- 322
															return -- 323
														end -- 321
														heading("tools", (zh and "工具" or "Tools"), 27, body) -- 324
														at(body - 118, 0) -- 325
														if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 326
															host.refresh() -- 327
														end -- 326
														at(0, 48) -- 328
														TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 329
														local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 330
														local cell = math.floor((body - 24 * (n - 1)) / n) -- 331
														for i, tool in ipairs(tools) do -- 332
															local x, row = (i - 1) % n * (cell + 24), 102 + math.floor((i - 1) / n) * 100 -- 333
															at(x, row) -- 334
															if Button("##tool" .. i, Vec2(cell, 76)) then -- 335
																host.run(tool) -- 336
															end -- 335
															at(x + 22, row + 29) -- 337
															icon("Wrench", gold) -- 338
															at(x + 56, row + 28) -- 339
															Text(host.title(tool)) -- 340
														end -- 332
													end) -- 320
													return -- 341
												end -- 317
												if pendingDelete then -- 342
													OpenPopup("delete-project") -- 343
													SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 344
													PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 345
														return BeginPopupModal("delete-project", { -- 345
															"NoTitleBar", -- 345
															"AlwaysAutoResize" -- 345
														}, function() -- 345
															SeparatorText(zh and "删除项目" or "Delete project") -- 346
															PushTextWrapPos(math.min(480, span - 20), function() -- 347
																TextWrapped(pendingDelete.name) -- 348
																TextWrapped(pendingDelete.root) -- 349
																TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 350
																if deleteError then -- 351
																	return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 352
																end -- 351
															end) -- 347
															if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 353
																pendingDelete = nil -- 354
																CloseCurrentPopup() -- 355
																return -- 356
															end -- 353
															SameLine() -- 357
															return PushStyleColor("Button", Color(0xffa83438), function() -- 358
																if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 359
																	if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 360
																		pendingDelete = nil -- 361
																		return CloseCurrentPopup() -- 362
																	else -- 364
																		deleteError = true -- 364
																	end -- 360
																end -- 359
															end) -- 358
														end) -- 345
													end) -- 345
												end -- 342
												refresh(games) -- 365
												at(pad - 8, y + 3) -- 366
												local empty = #games == 0 -- 367
												heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 30, span) -- 368
												local actions = zh and 456 or 572 -- 369
												local dirWidth = span - actions - (zh and 178 or 282) -- 370
												local stack = dirWidth < 330 -- 371
												if stack then -- 372
													y = y + 44 -- 373
													dirWidth = span -- 374
												end -- 372
												at(pad + (stack and 0 or span - actions - dirWidth - 12), y + 10) -- 375
												local p = GetCursorScreenPos() -- 376
												PushClipRect(p, p + Vec2(dirWidth, 26), true, function() -- 377
													TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 378
													if IsItemHovered() then -- 379
														return SetTooltip(host.config.writablePath) -- 379
													end -- 379
												end) -- 377
												if stack then -- 380
													y = y + 40 -- 380
												end -- 380
												at(pad + math.max(0, span - actions), y) -- 381
												if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 382
													host.choose(function(result) -- 383
														if result.code == "INVALID_WORKSPACE" then -- 384
															notice = zh and "无效的工作目录" or "Invalid workspace" -- 385
														end -- 384
													end) -- 383
												end -- 382
												SameLine() -- 386
												if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 387
													host.open(host.config.writablePath) -- 388
												end -- 387
												if span >= actions then -- 389
													SameLine() -- 390
												else -- 392
													y = y + 52 -- 392
													at(pad, y) -- 393
												end -- 389
												local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 394
												local cols = small and 1 or width <= 960 and 2 or 3 -- 395
												local w = math.floor((span + 22) / cols - 22) -- 396
												if empty then -- 397
													for i, name in ipairs(types) do -- 398
														local x, row = pad + (i - 1) % cols * (w + 22), y + 69 + math.floor((i - 1) / cols) * 210 -- 399
														at(x, row) -- 400
														if Button("##template" .. i, Vec2(w, 188)) then -- 401
															language, newProject = i, true -- 402
														end -- 401
														at(x + 20, row + 84) -- 403
														TextColored(gold, name) -- 404
														at(x + w / 2, row) -- 405
														ImageTexture(covers[({ -- 406
															2, -- 406
															4, -- 406
															5, -- 406
															1, -- 406
															3, -- 406
															2, -- 406
															2, -- 406
															4 -- 406
														})[i]], Vec2(w / 2, 188)) -- 406
													end -- 398
												elseif newProject then -- 407
													language = 1 -- 408
												end -- 397
												if newProject then -- 409
													projectName.text = "" -- 410
													prompt.text = "" -- 411
													useAgent = true -- 412
													notice = "" -- 413
													OpenPopup("new-project") -- 414
												end -- 409
												createDialog(zh, width, height, newProject) -- 415
												if empty then -- 416
													return -- 416
												end -- 416
												y = y + 69 -- 417
												if resume then -- 418
													at(pad, y) -- 419
													local h = small and 230 or 276 -- 420
													PushStyleColor("ChildBg", dark, function() -- 421
														return BeginChild("resume", Vec2(span, h), { }, { -- 422
															"NoScrollbar", -- 422
															"NoScrollWithMouse" -- 422
														}, function() -- 422
															local x = small and 14 or 38 -- 423
															local left = span * 0.3 -- 424
															cover(resume, left, 0, span - left, h) -- 425
															at(left, 0) -- 426
															ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 427
															at(x, 32) -- 428
															icon("History", gold) -- 429
															SameLine() -- 430
															TextColored(gold, zh and "继续开发" or "Continue Development") -- 431
															at(x - 10, 66) -- 432
															heading("resume", resume.name, (small and 30 or 40), span * 0.62) -- 433
															at(x, 122) -- 434
															metadata(resume, zh) -- 435
															at(x, h - (small and 64 or 97)) -- 436
															if primary((zh and "打开项目" or "Open project"), (zh and 126 or 154), true) then -- 437
																host.open(resume.root) -- 438
															end -- 437
															SameLine() -- 439
															if command("play", "Play", (span >= 400 and (zh and "运行游戏" or "Run game") or nil), (span >= 400 and 122 or 40)) then -- 440
																host.open(resume.root, nil, "run") -- 441
															end -- 440
															SameLine() -- 442
															return more(resume, zh, 40) -- 443
														end) -- 422
													end) -- 421
													y = y + (h + 32) -- 444
												end -- 418
												at(pad - 7, y + 6) -- 445
												heading("all", (zh and "所有项目" or "All projects"), 25, span) -- 446
												if small then -- 447
													y = y + 44 -- 447
												end -- 447
												at(pad + math.max(0, span - 404), y) -- 448
												return PushStyleColor("Border", Color(0xff424448), function() -- 449
													return PushStyleVar("FrameBorderSize", 1, function() -- 450
														SetNextItemWidth(math.min(236, span - 168)) -- 451
														InputText("##search", query) -- 452
														if query.text == "" and not IsItemActive() then -- 453
															at(pad + math.max(0, span - 404) + 12, y + 10) -- 454
															icon("Search", muted) -- 455
															SameLine() -- 456
															TextColored(muted, zh and "搜索项目" or "Search projects") -- 457
														end -- 453
														at(pad + span - 156, y) -- 458
														SetNextItemWidth(156) -- 459
														do -- 460
															local changed, index = Combo("##order", order, _anon_func_2(zh)) -- 460
															if changed then -- 460
																order = index -- 461
																host.config.workbenchOrder = order -- 462
															end -- 460
														end -- 460
														y = y + 66 -- 463
														if #list == 0 then -- 464
															at(pad, y) -- 465
															TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 466
															y = y + 56 -- 467
														end -- 464
														for i, item in ipairs(list) do -- 468
															at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 469
															local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 470
															PushStyleColor("ChildBg", panel, function() -- 471
																return PushStyleVar("FrameBorderSize", 0, function() -- 472
																	return PushStyleColor("Border", (hover and gold or panel), function() -- 473
																		return PushStyleVar("ChildBorderSize", 1, function() -- 474
																			return BeginChild(item.root, Vec2(w, 248), { -- 475
																				"Borders" -- 475
																			}, { -- 475
																				"NoScrollbar", -- 475
																				"NoScrollWithMouse" -- 475
																			}, function() -- 475
																				cover(item, 0, 0, w, 160) -- 476
																				at(11, 177) -- 477
																				p = GetCursorScreenPos() -- 478
																				PushClipRect(p, p + Vec2(w - 104, 65), true, function() -- 479
																					heading(item, item.name, 21, w - 111) -- 480
																					at(18, 210) -- 481
																					return metadata(item, zh) -- 482
																				end) -- 479
																				at(0, 0) -- 483
																				if InvisibleButton("open", Vec2(w, 160)) then -- 484
																					host.open(item.root) -- 485
																				end -- 484
																				at(0, 160) -- 486
																				if InvisibleButton("name", Vec2(w - 96, 88)) then -- 487
																					host.open(item.root) -- 488
																				end -- 487
																				if IsItemHovered() then -- 489
																					SetTooltip(item.name) -- 489
																				end -- 489
																				at(w - 84, 186) -- 490
																				if command("play", "Play", nil, 36, 36) then -- 491
																					host.open(item.root, nil, "run") -- 492
																				end -- 491
																				at(w - 48, 186) -- 493
																				return more(item, zh) -- 494
																			end) -- 475
																		end) -- 474
																	end) -- 473
																end) -- 472
															end) -- 471
														end -- 468
														at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 495
														if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 496
															host.refresh() -- 497
															lastList = nil -- 498
														end -- 496
													end) -- 450
												end) -- 449
											end) -- 274
										end) -- 273
									end) -- 272
								end) -- 271
							end) -- 270
						end) -- 269
					end) -- 268
				end) -- 267
			end) -- 266
		end) -- 265
	end -- 254
end -- 5
