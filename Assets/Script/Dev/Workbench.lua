-- [yue]: Script\Dev\Workbench.yue
local _ENV = Dora(Dora.ImGui) -- 2
local Buffer <const> = Buffer -- 3
local math <const> = math -- 3
local Color <const> = Color -- 3
local PushStyleColor <const> = PushStyleColor -- 3
local Button <const> = Button -- 3
local Vec2 <const> = Vec2 -- 3
local Texture2D <const> = Texture2D -- 3
local Path <const> = Path -- 3
local Content <const> = Content -- 3
local json <const> = json -- 3
local ipairs <const> = ipairs -- 3
local table <const> = table -- 3
local SetCursorPos <const> = SetCursorPos -- 3
local Image <const> = Image -- 3
local GetCursorPosX <const> = GetCursorPosX -- 3
local GetCursorPosY <const> = GetCursorPosY -- 3
local GetTextLineHeight <const> = GetTextLineHeight -- 3
local Text <const> = Text -- 3
local Dummy <const> = Dummy -- 3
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
local DrawNode <const> = DrawNode -- 3
local App <const> = App -- 3
local SetNextWindowPos <const> = SetNextWindowPos -- 3
local SetNextWindowSize <const> = SetNextWindowSize -- 3
local PushStyleVar <const> = PushStyleVar -- 3
local Begin <const> = Begin -- 3
local BeginChild <const> = BeginChild -- 3
local SameLine <const> = SameLine -- 3
local SetScrollY <const> = SetScrollY -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local SetNextWindowPosCenter <const> = SetNextWindowPosCenter -- 3
local BeginPopupModal <const> = BeginPopupModal -- 3
local SeparatorText <const> = SeparatorText -- 3
local SetNextItemWidth <const> = SetNextItemWidth -- 3
local InputText <const> = InputText -- 3
local Combo <const> = Combo -- 3
local InputTextMultiline <const> = InputTextMultiline -- 3
local CloseCurrentPopup <const> = CloseCurrentPopup -- 3
local emit <const> = emit -- 3
local IsItemActive <const> = IsItemActive -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(gold, i, muted, page) -- 167
	if page == i then -- 167
		return gold -- 167
	else -- 167
		return muted -- 167
	end -- 167
end -- 167
local _anon_func_1 = function(server) -- 183
	if server ~= nil then -- 183
		return server.url -- 183
	end -- 183
	return nil -- 183
end -- 183
local _anon_func_2 = function(zh) -- 341
	if zh then -- 341
		return { -- 341
			"最近打开", -- 341
			"名称升序", -- 341
			"名称降序" -- 341
		} -- 341
	else -- 341
		return { -- 341
			"Recent", -- 341
			"Name A-Z", -- 341
			"Name Z-A" -- 341
		} -- 341
	end -- 341
end -- 341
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
	primary = function(label, width) -- 21
		local clicked = false -- 22
		PushStyleColor("Button", gold, function() -- 23
			return PushStyleColor("Text", ink, function() -- 24
				clicked = Button(label, Vec2(width, 40)) -- 25
			end) -- 24
		end) -- 23
		return clicked -- 26
	end -- 21
	local art = { -- 27
		"project-3", -- 27
		"template-ts", -- 27
		"project-1", -- 27
		"template-tsx", -- 27
		"project-2" -- 27
	} -- 27
	local covers -- 28
	do -- 28
		local _accum_0 = { } -- 28
		local _len_0 = 1 -- 28
		for _index_0 = 1, #art do -- 28
			local name = art[_index_0] -- 28
			_accum_0[_len_0] = Texture2D(Path(Content.assetPath, "www", "workbench", name .. ".png")) -- 28
			_len_0 = _len_0 + 1 -- 28
		end -- 28
		covers = _accum_0 -- 28
	end -- 28
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 29
	local list, resume = { }, nil -- 30
	local refresh -- 31
	refresh = function(games) -- 31
		local history = host.config.webIDERecentProjects -- 32
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 33
			return -- 33
		end -- 33
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 34
		local recents = { } -- 35
		local _list_0 = (json.decode(history or "[]") or { }) -- 36
		for _index_0 = 1, #_list_0 do -- 36
			local item = _list_0[_index_0] -- 36
			recents[item.projectRoot] = item.lastOpenedAt -- 37
		end -- 36
		list, resume = { }, nil -- 38
		local needle = query.text:lower() -- 39
		for i, game in ipairs(games) do -- 40
			local name = host.title(game) -- 41
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 42
			local item = { -- 43
				cover = (i - 1) % #art + 1, -- 43
				game = game, -- 43
				root = root, -- 43
				name = name, -- 43
				time = recents[root] or 0 -- 43
			} -- 43
			if item.time > 0 and (not resume or resume.time < item.time) then -- 44
				resume = item -- 45
			end -- 44
			if name:lower():find(needle, 1, true) then -- 46
				list[#list + 1] = item -- 46
			end -- 46
		end -- 40
		return table.sort(list, function(a, b) -- 47
			if order == 1 and a.time ~= b.time then -- 48
				return a.time > b.time -- 49
			end -- 48
			if order == 3 then -- 50
				return a.name > b.name -- 51
			end -- 50
			return a.name < b.name -- 52
		end) -- 47
	end -- 31
	local transparent = Color(0x00000000) -- 54
	local at -- 55
	at = function(x, y) -- 55
		return SetCursorPos(Vec2(x, y)) -- 55
	end -- 55
	local icon -- 56
	icon = function(name, tint) -- 56
		return Image(Path(Content.assetPath, "www", "workbench", name .. ".png"), Vec2(18, 18), transparent, tint or Color(0xffffffff)) -- 57
	end -- 56
	local command -- 58
	command = function(id, symbol, label, w, h) -- 58
		if h == nil then -- 58
			h = 40 -- 58
		end -- 58
		local x, y = GetCursorPosX(), GetCursorPosY() -- 59
		local clicked = Button("##" .. id, Vec2(w, h)) -- 60
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 61
		icon(symbol) -- 62
		if label then -- 63
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 64
			Text(label) -- 65
		end -- 63
		at(x, y) -- 66
		Dummy(Vec2(w, h)) -- 67
		return clicked -- 68
	end -- 58
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 69
	local titles = { } -- 71
	local heading -- 72
	heading = function(key, text, size, limit) -- 72
		local entry = titles[key] -- 73
		if not (entry and entry.text == text and entry.size == size) then -- 74
			local label = Label("sarasa-mono-sc-regular", size) -- 75
			if not label then -- 76
				Text(text) -- 77
				return -- 78
			end -- 76
			label.text = text -- 79
			local w, h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 80
			label.position = Vec2(w / 2, h / 2) -- 81
			local target = RenderTarget(w, h) -- 82
			target:renderWithClear(label, transparent) -- 83
			entry = { -- 84
				text = text, -- 84
				size = size, -- 84
				target = target, -- 84
				w = w, -- 84
				h = h -- 84
			} -- 84
			titles[key] = entry -- 85
		end -- 74
		local p = GetCursorScreenPos() -- 86
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 87
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h)) -- 88
		end) -- 87
	end -- 72
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 89
	local cover -- 90
	cover = function(item, x, y, w, h) -- 90
		local tex = (item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover] -- 91
		if not tex then -- 92
			return -- 92
		end -- 92
		local scale = math.max(w / tex.width, h / tex.height) -- 93
		local tw, th = tex.width * scale, tex.height * scale -- 94
		at(x, y) -- 95
		local p = GetCursorScreenPos() -- 96
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 97
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 98
			return ImageTexture(tex, Vec2(tw, th)) -- 99
		end) -- 97
	end -- 90
	local languages = { -- 100
		ts = "TypeScript", -- 100
		tsx = "TypeScript", -- 100
		lua = "Lua", -- 100
		yue = "YueScript", -- 100
		tl = "Teal" -- 100
	} -- 100
	local metadata -- 101
	metadata = function(item, zh) -- 101
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 102
		if item.time > 0 then -- 103
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 104
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 105
			if mins >= 1440 then -- 106
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 107
			elseif mins >= 60 then -- 108
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 109
			end -- 106
			if name ~= "" then -- 110
				name = name .. "  ·  " -- 110
			end -- 110
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 111
		end -- 103
		return TextColored(muted, name) -- 112
	end -- 101
	local more -- 113
	more = function(item, zh) -- 113
		if command("more", "Ellipsis", nil, 36, 36) then -- 114
			OpenPopup("actions") -- 115
		end -- 114
		return BeginPopup("actions", function() -- 116
			if MenuItem(zh and "打开项目" or "Open project") then -- 117
				host.open(item.root) -- 118
			end -- 117
			if MenuItem(zh and "运行游戏" or "Run game") then -- 119
				return host.open(item.root, nil, "run") -- 120
			end -- 119
		end) -- 116
	end -- 113
	local fade = RenderTarget(256, 2) -- 123
	local draw = DrawNode() -- 124
	local dark = Color(0xff1a1d20) -- 125
	draw:drawVertices({ -- 127
		{ -- 127
			Vec2(0, 0), -- 127
			dark -- 127
		}, -- 127
		{ -- 127
			Vec2(256, 0), -- 127
			transparent -- 127
		}, -- 127
		{ -- 127
			Vec2(0, 2), -- 127
			dark -- 127
		}, -- 127
		{ -- 128
			Vec2(256, 0), -- 128
			transparent -- 128
		}, -- 128
		{ -- 128
			Vec2(256, 2), -- 128
			transparent -- 128
		}, -- 128
		{ -- 128
			Vec2(0, 2), -- 128
			dark -- 128
		} -- 128
	}) -- 126
	fade:renderWithClear(draw, transparent) -- 130
	return function(games, tools, server, logo, requestedPage) -- 131
		page = requestedPage or page -- 132
		local zh = (App.locale:match("^zh") ~= nil) -- 133
		if requestedPage == 4 then -- 134
			settings(server, zh, 0, true) -- 134
		end -- 134
		local width, height = App.visualSize.width, App.visualSize.height -- 135
		local small = width <= 720 -- 136
		local pad = math.max((small and 16 or width <= 960 and 24 or 48), (width - 1184) / 2) -- 137
		local span = width - pad * 2 -- 138
		local labels -- 139
		if zh then -- 139
			labels = { -- 139
				"项目", -- 139
				"社区", -- 139
				"工具", -- 139
				"设置" -- 139
			} -- 139
		else -- 139
			labels = { -- 139
				"Projects", -- 139
				"Community", -- 139
				"Tools", -- 139
				"Settings" -- 139
			} -- 139
		end -- 139
		SetNextWindowPos(Vec2.zero) -- 140
		SetNextWindowSize(Vec2(width, height)) -- 141
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 142
			return PushStyleVar("FrameRounding", 7, function() -- 143
				return PushStyleVar("ChildRounding", 8, function() -- 144
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 145
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 146
							return PushStyleColor("WindowBg", ink, function() -- 147
								return PushStyleColor("Button", Color(0xff242528), function() -- 148
									return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 149
										return PushStyleColor("FrameBg", Color(0xff242528), function() -- 150
											return Begin("Dora SSR##Workbench", host.flags, function() -- 151
												local top = small and 111 or 68 -- 152
												PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 153
													return BeginChild("header", Vec2(width, top), function() -- 154
														at(pad + 7, 16) -- 155
														if logo then -- 156
															Image(host.icon, Vec2(36, 36)) -- 156
														end -- 156
														at(pad + 54, 24) -- 157
														TextColored(gold, "Dora") -- 158
														SameLine() -- 159
														Text("SSR") -- 160
														local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 161
														local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 162
														for i, label in ipairs(labels) do -- 163
															local x = nav + (i - 1) * step -- 164
															at(x, small and 66 or 12) -- 165
															PushStyleColor("Button", transparent, function() -- 166
																return PushStyleColor("Text", (_anon_func_0(gold, i, muted, page)), function() -- 167
																	if Button(label, Vec2(step - 4, 42)) then -- 168
																		notice = "" -- 169
																		page = i -- 170
																		return SetScrollY(0) -- 171
																	end -- 168
																end) -- 167
															end) -- 166
															if i == page then -- 172
																at(x + step * 0.2, top - 4) -- 173
																PushStyleColor("ChildBg", gold, function() -- 174
																	return BeginChild("active", Vec2(step * 0.6, 3), function() -- 175
																		return nil -- 175
																	end) -- 175
																end) -- 174
															end -- 172
														end -- 163
														at(width - pad - 166, 23) -- 176
														TextColored(Color(0xff74d8a6), "●") -- 177
														at(width - pad - 150, 12) -- 178
														PushStyleColor("Button", transparent, function() -- 179
															if command("browser", "ArrowUpRight", (zh and "浏览器访问" or "Browser access"), 148, 42) then -- 180
																return OpenPopup("browser-access") -- 181
															end -- 180
														end) -- 179
														return BeginPopup("browser-access", function() -- 182
															Text(_anon_func_1(server) or "localhost:8866") -- 183
															TextColored(gold, host.code()) -- 184
															if Button(zh and "在浏览器打开" or "Open in browser") then -- 185
																return App:openURL("http://localhost:8866") -- 186
															end -- 185
														end) -- 182
													end) -- 154
												end) -- 153
												local y = top + (small and 18 or 35) -- 187
												if page == 2 then -- 188
													catalog = catalog or host.community() -- 189
													catalog:update(pad, top, span, height - top) -- 190
													return -- 191
												end -- 188
												if page == 4 or page == 3 then -- 192
													local body = math.min(span, page == 4 and 1080 or 960) -- 193
													at((width - body) / 2, y) -- 194
													BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 195
														if page == 4 then -- 196
															settings(server, zh, body) -- 197
															return -- 198
														end -- 196
														heading("tools", (zh and "工具" or "Tools"), 27, body) -- 199
														at(body - 118, 0) -- 200
														if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 201
															host.refresh() -- 202
														end -- 201
														at(0, 48) -- 203
														TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 204
														local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 205
														local cell = math.floor((body - 24 * (n - 1)) / n) -- 206
														for i, tool in ipairs(tools) do -- 207
															local x, row = (i - 1) % n * (cell + 24), 102 + math.floor((i - 1) / n) * 100 -- 208
															at(x, row) -- 209
															if Button("##tool" .. i, Vec2(cell, 76)) then -- 210
																host.run(tool) -- 211
															end -- 210
															at(x + 22, row + 29) -- 212
															icon("Wrench", gold) -- 213
															at(x + 56, row + 28) -- 214
															Text(host.title(tool)) -- 215
														end -- 207
													end) -- 195
													return -- 216
												end -- 192
												refresh(games) -- 217
												at(pad, y) -- 218
												local empty = #games == 0 -- 219
												heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 27, span) -- 220
												local actions = zh and 456 or 572 -- 221
												if span < actions + 450 then -- 222
													y = y + 46 -- 223
												end -- 222
												at(pad + math.max(0, span - actions - 398), y + 10) -- 224
												local p = GetCursorScreenPos() -- 225
												PushClipRect(p, p + Vec2((span < actions + 425 and span or 380), 26), true, function() -- 226
													TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 227
													if IsItemHovered() then -- 228
														return SetTooltip(host.config.writablePath) -- 228
													end -- 228
												end) -- 226
												if span < actions + 425 then -- 229
													y = y + 36 -- 229
												end -- 229
												at(pad + math.max(0, span - actions), y) -- 230
												if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 231
													host.choose(function(result) -- 232
														if result.code == "INVALID_WORKSPACE" then -- 233
															notice = zh and "无效的工作目录" or "Invalid workspace" -- 234
														end -- 233
													end) -- 232
												end -- 231
												SameLine() -- 235
												if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 236
													host.open(host.config.writablePath) -- 237
												end -- 236
												if span >= actions then -- 238
													SameLine() -- 239
												else -- 241
													y = y + 52 -- 241
													at(pad, y) -- 242
												end -- 238
												local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 243
												local cols = small and 1 or width <= 960 and 2 or 3 -- 244
												local w = math.floor((span + 22) / cols - 22) -- 245
												if empty then -- 246
													for i, name in ipairs(types) do -- 247
														local x, row = pad + (i - 1) % cols * (w + 22), y + 69 + math.floor((i - 1) / cols) * 210 -- 248
														at(x, row) -- 249
														if Button("##template" .. i, Vec2(w, 188)) then -- 250
															language, newProject = i, true -- 251
														end -- 250
														at(x + 20, row + 84) -- 252
														TextColored(gold, name) -- 253
														at(x + w / 2, row) -- 254
														ImageTexture(covers[({ -- 255
															2, -- 255
															4, -- 255
															5, -- 255
															1, -- 255
															3, -- 255
															2, -- 255
															2, -- 255
															4 -- 255
														})[i]], Vec2(w / 2, 188)) -- 255
													end -- 247
												elseif newProject then -- 256
													language = 1 -- 257
												end -- 246
												if newProject then -- 258
													projectName.text = "" -- 259
													prompt.text = "" -- 260
													useAgent = true -- 261
													notice = "" -- 262
													OpenPopup("new-project") -- 263
												end -- 258
												SetNextWindowPosCenter() -- 264
												PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 265
													return BeginPopupModal("new-project", { -- 265
														"NoTitleBar", -- 265
														"AlwaysAutoResize" -- 265
													}, function() -- 265
														SeparatorText(zh and "新建项目" or "New project") -- 266
														local formWidth = math.min(460, span - 110) -- 267
														SetNextItemWidth(formWidth) -- 268
														InputText((zh and "项目名称" or "Name"), projectName) -- 269
														SetNextItemWidth(formWidth) -- 270
														local _ -- 271
														_, language = Combo((zh and "项目类型" or "Type"), language, types) -- 271
														if useAgent then -- 272
															TextColored(muted, zh and "描述你想做的游戏" or "Describe your game") -- 273
															InputTextMultiline("##prompt", prompt, Vec2(formWidth, 130)) -- 274
														end -- 272
														if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 145) then -- 275
															local name = projectName.text:match("^%s*(.-)%s*$") -- 276
															local root = host.config.writablePath -- 277
															if name == "" or name:find('[\\/:*?"<>|]') or name == "." or name == ".." then -- 278
																notice = zh and "请输入有效项目名称" or "Invalid project name" -- 279
															elseif Content:exist(Path(root, name)) then -- 280
																notice = zh and "项目已经存在" or "Project already exists" -- 281
															elseif useAgent and not prompt.text:find("%S") then -- 282
																notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 283
															else -- 285
																CloseCurrentPopup() -- 285
																host.open(root, { -- 286
																	name = name, -- 286
																	projectType = types[language], -- 286
																	prompt = useAgent and prompt.text or nil -- 286
																}) -- 286
															end -- 278
														end -- 275
														SameLine() -- 287
														if Button((useAgent and (zh and "跳过 AI" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 288
															useAgent = not useAgent -- 289
															notice = "" -- 290
														end -- 288
														SameLine() -- 291
														if Button(zh and "取消" or "Cancel") then -- 292
															notice = "" -- 293
															CloseCurrentPopup() -- 294
														end -- 292
														if notice ~= "" then -- 295
															TextColored(gold, notice) -- 295
														end -- 295
														if Button(zh and "从仓库导入" or "Import Git") then -- 296
															CloseCurrentPopup() -- 297
															return emit("RepositoryImport", nil) -- 298
														end -- 296
													end) -- 265
												end) -- 265
												if empty then -- 299
													return -- 299
												end -- 299
												y = y + 69 -- 300
												if resume then -- 301
													at(pad, y) -- 302
													local h = small and 230 or 276 -- 303
													PushStyleColor("ChildBg", dark, function() -- 304
														return BeginChild("resume", Vec2(span, h), { }, { -- 305
															"NoScrollbar", -- 305
															"NoScrollWithMouse" -- 305
														}, function() -- 305
															local x = small and 14 or 38 -- 306
															local left = span * 0.3 -- 307
															cover(resume, left, 0, span - left, h) -- 308
															at(left, 0) -- 309
															ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 310
															at(x, 32) -- 311
															icon("History", gold) -- 312
															SameLine() -- 313
															TextColored(gold, zh and "继续开发" or "Continue Development") -- 314
															at(x, 65) -- 315
															heading("resume", resume.name, (small and 28 or 36), span * 0.62) -- 316
															at(x, 122) -- 317
															metadata(resume, zh) -- 318
															at(x, h - 78) -- 319
															if primary((zh and "打开项目" or "Open project"), (zh and 116 or 144)) then -- 320
																host.open(resume.root) -- 321
															end -- 320
															SameLine() -- 322
															if command("play", "Play", (zh and "运行游戏" or "Run game"), 122) then -- 323
																host.open(resume.root, nil, "run") -- 324
															end -- 323
															SameLine() -- 325
															return more(resume, zh) -- 326
														end) -- 305
													end) -- 304
													y = y + (h + 32) -- 327
												end -- 301
												at(pad, y) -- 328
												heading("all", (zh and "所有项目" or "All projects"), 22, span) -- 329
												if small then -- 330
													y = y + 44 -- 330
												end -- 330
												at(pad + math.max(0, span - 404), y) -- 331
												SetNextItemWidth(math.min(236, span - 168)) -- 332
												InputText("##search", query) -- 333
												if query.text == "" and not IsItemActive() then -- 334
													at(pad + math.max(0, span - 404) + 12, y + 10) -- 335
													icon("Search", muted) -- 336
													SameLine() -- 337
													TextColored(muted, zh and "搜索项目" or "Search projects") -- 338
												end -- 334
												at(pad + span - 156, y) -- 339
												SetNextItemWidth(156) -- 340
												do -- 341
													local changed, index = Combo("##order", order, _anon_func_2(zh)) -- 341
													if changed then -- 341
														order = index -- 342
														host.config.workbenchOrder = order -- 343
													end -- 341
												end -- 341
												y = y + 66 -- 344
												if #list == 0 then -- 345
													at(pad, y) -- 346
													TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 347
													y = y + 56 -- 348
												end -- 345
												for i, item in ipairs(list) do -- 349
													at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 350
													local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 351
													PushStyleColor("ChildBg", (hover and Color(0xff36312a) or panel), function() -- 352
														return BeginChild(item.root, Vec2(w, 248), { }, { -- 353
															"NoScrollbar", -- 353
															"NoScrollWithMouse" -- 353
														}, function() -- 353
															cover(item, 0, 0, w, 160) -- 354
															at(18, 180) -- 355
															p = GetCursorScreenPos() -- 356
															PushClipRect(p, p + Vec2(w - 111, 65), true, function() -- 357
																Text(item.name) -- 358
																at(18, 210) -- 359
																return metadata(item, zh) -- 360
															end) -- 357
															at(0, 0) -- 361
															if InvisibleButton("open", Vec2(w, 160)) then -- 362
																host.open(item.root) -- 363
															end -- 362
															at(0, 160) -- 364
															if InvisibleButton("name", Vec2(w - 96, 88)) then -- 365
																host.open(item.root) -- 366
															end -- 365
															if IsItemHovered() then -- 367
																SetTooltip(item.name) -- 367
															end -- 367
															at(w - 96, 186) -- 368
															if command("play", "Play", nil, 36, 36) then -- 369
																host.open(item.root, nil, "run") -- 370
															end -- 369
															at(w - 48, 186) -- 371
															return more(item, zh) -- 372
														end) -- 353
													end) -- 352
												end -- 349
												at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 373
												if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 374
													host.refresh() -- 375
													lastList = nil -- 376
												end -- 374
											end) -- 151
										end) -- 150
									end) -- 149
								end) -- 148
							end) -- 147
						end) -- 146
					end) -- 145
				end) -- 144
			end) -- 143
		end) -- 142
	end -- 131
end -- 5
