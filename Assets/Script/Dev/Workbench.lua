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
local Separator <const> = Separator -- 3
local DrawNode <const> = DrawNode -- 3
local App <const> = App -- 3
local SetNextWindowPos <const> = SetNextWindowPos -- 3
local SetNextWindowSize <const> = SetNextWindowSize -- 3
local PushStyleVar <const> = PushStyleVar -- 3
local Begin <const> = Begin -- 3
local BeginChild <const> = BeginChild -- 3
local SameLine <const> = SameLine -- 3
local SetScrollY <const> = SetScrollY -- 3
local SetNextWindowPosCenter <const> = SetNextWindowPosCenter -- 3
local BeginPopupModal <const> = BeginPopupModal -- 3
local SeparatorText <const> = SeparatorText -- 3
local PushTextWrapPos <const> = PushTextWrapPos -- 3
local TextWrapped <const> = TextWrapped -- 3
local CloseCurrentPopup <const> = CloseCurrentPopup -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local SetNextItemWidth <const> = SetNextItemWidth -- 3
local InputText <const> = InputText -- 3
local Combo <const> = Combo -- 3
local InputTextMultiline <const> = InputTextMultiline -- 3
local emit <const> = emit -- 3
local IsItemActive <const> = IsItemActive -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(gold, i, muted, page) -- 174
	if page == i then -- 174
		return gold -- 174
	else -- 174
		return muted -- 174
	end -- 174
end -- 174
local _anon_func_1 = function(server) -- 190
	if server ~= nil then -- 190
		return server.url -- 190
	end -- 190
	return nil -- 190
end -- 190
local _anon_func_2 = function(zh) -- 371
	if zh then -- 371
		return { -- 371
			"最近打开", -- 371
			"名称升序", -- 371
			"名称降序" -- 371
		} -- 371
	else -- 371
		return { -- 371
			"Recent", -- 371
			"Name A-Z", -- 371
			"Name Z-A" -- 371
		} -- 371
	end -- 371
end -- 371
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
	local pendingDelete -- 113
	local deleteError = false -- 114
	local more -- 115
	more = function(item, zh) -- 115
		if command("more", "Ellipsis", nil, 36, 36) then -- 116
			OpenPopup("actions") -- 117
		end -- 116
		return BeginPopup("actions", function() -- 118
			if MenuItem(zh and "打开项目" or "Open project") then -- 119
				host.open(item.root) -- 120
			end -- 119
			if MenuItem(zh and "运行游戏" or "Run game") then -- 121
				host.open(item.root, nil, "run") -- 122
			end -- 121
			Separator() -- 123
			return PushStyleColor("Text", Color(0xffff897e), function() -- 124
				if MenuItem(zh and "删除项目…" or "Delete project…") then -- 125
					pendingDelete = item -- 126
					deleteError = false -- 127
				end -- 125
			end) -- 124
		end) -- 118
	end -- 115
	local fade = RenderTarget(256, 2) -- 130
	local draw = DrawNode() -- 131
	local dark = Color(0xff1a1d20) -- 132
	draw:drawVertices({ -- 134
		{ -- 134
			Vec2(0, 0), -- 134
			dark -- 134
		}, -- 134
		{ -- 134
			Vec2(256, 0), -- 134
			transparent -- 134
		}, -- 134
		{ -- 134
			Vec2(0, 2), -- 134
			dark -- 134
		}, -- 134
		{ -- 135
			Vec2(256, 0), -- 135
			transparent -- 135
		}, -- 135
		{ -- 135
			Vec2(256, 2), -- 135
			transparent -- 135
		}, -- 135
		{ -- 135
			Vec2(0, 2), -- 135
			dark -- 135
		} -- 135
	}) -- 133
	fade:renderWithClear(draw, transparent) -- 137
	return function(games, tools, server, logo, requestedPage) -- 138
		page = requestedPage or page -- 139
		local zh = (App.locale:match("^zh") ~= nil) -- 140
		if requestedPage == 4 then -- 141
			settings(server, zh, 0, true) -- 141
		end -- 141
		local width, height = App.visualSize.width, App.visualSize.height -- 142
		local small = width <= 720 -- 143
		local pad = math.max((small and 16 or width <= 960 and 24 or 48), (width - 1184) / 2) -- 144
		local span = width - pad * 2 -- 145
		local labels -- 146
		if zh then -- 146
			labels = { -- 146
				"项目", -- 146
				"社区", -- 146
				"工具", -- 146
				"设置" -- 146
			} -- 146
		else -- 146
			labels = { -- 146
				"Projects", -- 146
				"Community", -- 146
				"Tools", -- 146
				"Settings" -- 146
			} -- 146
		end -- 146
		SetNextWindowPos(Vec2.zero) -- 147
		SetNextWindowSize(Vec2(width, height)) -- 148
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 149
			return PushStyleVar("FrameRounding", 7, function() -- 150
				return PushStyleVar("ChildRounding", 8, function() -- 151
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 152
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 153
							return PushStyleColor("WindowBg", ink, function() -- 154
								return PushStyleColor("Button", Color(0xff242528), function() -- 155
									return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 156
										return PushStyleColor("FrameBg", Color(0xff242528), function() -- 157
											return Begin("Dora SSR##Workbench", host.flags, function() -- 158
												local top = small and 111 or 68 -- 159
												PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 160
													return BeginChild("header", Vec2(width, top), function() -- 161
														at(pad + 7, 16) -- 162
														if logo then -- 163
															Image(host.icon, Vec2(36, 36)) -- 163
														end -- 163
														at(pad + 54, 24) -- 164
														TextColored(gold, "Dora") -- 165
														SameLine() -- 166
														Text("SSR") -- 167
														local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 168
														local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 169
														for i, label in ipairs(labels) do -- 170
															local x = nav + (i - 1) * step -- 171
															at(x, small and 66 or 12) -- 172
															PushStyleColor("Button", transparent, function() -- 173
																return PushStyleColor("Text", (_anon_func_0(gold, i, muted, page)), function() -- 174
																	if Button(label, Vec2(step - 4, 42)) then -- 175
																		notice = "" -- 176
																		page = i -- 177
																		return SetScrollY(0) -- 178
																	end -- 175
																end) -- 174
															end) -- 173
															if i == page then -- 179
																at(x + step * 0.2, top - 4) -- 180
																PushStyleColor("ChildBg", gold, function() -- 181
																	return BeginChild("active", Vec2(step * 0.6, 3), function() -- 182
																		return nil -- 182
																	end) -- 182
																end) -- 181
															end -- 179
														end -- 170
														at(width - pad - 166, 23) -- 183
														TextColored(Color(0xff74d8a6), "●") -- 184
														at(width - pad - 150, 12) -- 185
														PushStyleColor("Button", transparent, function() -- 186
															if command("browser", "ArrowUpRight", (zh and "浏览器访问" or "Browser access"), 148, 42) then -- 187
																return OpenPopup("browser-access") -- 188
															end -- 187
														end) -- 186
														return BeginPopup("browser-access", function() -- 189
															Text(_anon_func_1(server) or "localhost:8866") -- 190
															TextColored(gold, host.code()) -- 191
															if Button(zh and "在浏览器打开" or "Open in browser") then -- 192
																return App:openURL("http://localhost:8866") -- 193
															end -- 192
														end) -- 189
													end) -- 161
												end) -- 160
												local y = top + (small and 18 or 35) -- 194
												if page == 2 then -- 195
													catalog = catalog or host.community() -- 196
													catalog:update(pad, top, span, height - top) -- 197
													return -- 198
												end -- 195
												if page == 4 or page == 3 then -- 199
													local body = math.min(span, page == 4 and 1080 or 960) -- 200
													at((width - body) / 2, y) -- 201
													BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 202
														if page == 4 then -- 203
															settings(server, zh, body) -- 204
															return -- 205
														end -- 203
														heading("tools", (zh and "工具" or "Tools"), 27, body) -- 206
														at(body - 118, 0) -- 207
														if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 208
															host.refresh() -- 209
														end -- 208
														at(0, 48) -- 210
														TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 211
														local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 212
														local cell = math.floor((body - 24 * (n - 1)) / n) -- 213
														for i, tool in ipairs(tools) do -- 214
															local x, row = (i - 1) % n * (cell + 24), 102 + math.floor((i - 1) / n) * 100 -- 215
															at(x, row) -- 216
															if Button("##tool" .. i, Vec2(cell, 76)) then -- 217
																host.run(tool) -- 218
															end -- 217
															at(x + 22, row + 29) -- 219
															icon("Wrench", gold) -- 220
															at(x + 56, row + 28) -- 221
															Text(host.title(tool)) -- 222
														end -- 214
													end) -- 202
													return -- 223
												end -- 199
												if pendingDelete then -- 224
													OpenPopup("delete-project") -- 225
													SetNextWindowPosCenter() -- 226
													PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 227
														return BeginPopupModal("delete-project", { -- 227
															"NoTitleBar", -- 227
															"AlwaysAutoResize" -- 227
														}, function() -- 227
															SeparatorText(zh and "删除项目" or "Delete project") -- 228
															PushTextWrapPos(math.min(480, span - 20), function() -- 229
																TextWrapped(pendingDelete.name) -- 230
																TextWrapped(pendingDelete.root) -- 231
																TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 232
																if deleteError then -- 233
																	return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 234
																end -- 233
															end) -- 229
															if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 235
																pendingDelete = nil -- 236
																CloseCurrentPopup() -- 237
																return -- 238
															end -- 235
															SameLine() -- 239
															return PushStyleColor("Button", Color(0xffa83438), function() -- 240
																if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 241
																	if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 242
																		pendingDelete = nil -- 243
																		return CloseCurrentPopup() -- 244
																	else -- 246
																		deleteError = true -- 246
																	end -- 242
																end -- 241
															end) -- 240
														end) -- 227
													end) -- 227
												end -- 224
												refresh(games) -- 247
												at(pad, y) -- 248
												local empty = #games == 0 -- 249
												heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 27, span) -- 250
												local actions = zh and 456 or 572 -- 251
												if span < actions + 450 then -- 252
													y = y + 46 -- 253
												end -- 252
												at(pad + math.max(0, span - actions - 398), y + 10) -- 254
												local p = GetCursorScreenPos() -- 255
												PushClipRect(p, p + Vec2((span < actions + 425 and span or 380), 26), true, function() -- 256
													TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 257
													if IsItemHovered() then -- 258
														return SetTooltip(host.config.writablePath) -- 258
													end -- 258
												end) -- 256
												if span < actions + 425 then -- 259
													y = y + 36 -- 259
												end -- 259
												at(pad + math.max(0, span - actions), y) -- 260
												if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 261
													host.choose(function(result) -- 262
														if result.code == "INVALID_WORKSPACE" then -- 263
															notice = zh and "无效的工作目录" or "Invalid workspace" -- 264
														end -- 263
													end) -- 262
												end -- 261
												SameLine() -- 265
												if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 266
													host.open(host.config.writablePath) -- 267
												end -- 266
												if span >= actions then -- 268
													SameLine() -- 269
												else -- 271
													y = y + 52 -- 271
													at(pad, y) -- 272
												end -- 268
												local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 273
												local cols = small and 1 or width <= 960 and 2 or 3 -- 274
												local w = math.floor((span + 22) / cols - 22) -- 275
												if empty then -- 276
													for i, name in ipairs(types) do -- 277
														local x, row = pad + (i - 1) % cols * (w + 22), y + 69 + math.floor((i - 1) / cols) * 210 -- 278
														at(x, row) -- 279
														if Button("##template" .. i, Vec2(w, 188)) then -- 280
															language, newProject = i, true -- 281
														end -- 280
														at(x + 20, row + 84) -- 282
														TextColored(gold, name) -- 283
														at(x + w / 2, row) -- 284
														ImageTexture(covers[({ -- 285
															2, -- 285
															4, -- 285
															5, -- 285
															1, -- 285
															3, -- 285
															2, -- 285
															2, -- 285
															4 -- 285
														})[i]], Vec2(w / 2, 188)) -- 285
													end -- 277
												elseif newProject then -- 286
													language = 1 -- 287
												end -- 276
												if newProject then -- 288
													projectName.text = "" -- 289
													prompt.text = "" -- 290
													useAgent = true -- 291
													notice = "" -- 292
													OpenPopup("new-project") -- 293
												end -- 288
												SetNextWindowPosCenter() -- 294
												PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 295
													return BeginPopupModal("new-project", { -- 295
														"NoTitleBar", -- 295
														"AlwaysAutoResize" -- 295
													}, function() -- 295
														SeparatorText(zh and "新建项目" or "New project") -- 296
														local formWidth = math.min(460, span - 110) -- 297
														SetNextItemWidth(formWidth) -- 298
														InputText((zh and "项目名称" or "Name"), projectName) -- 299
														SetNextItemWidth(formWidth) -- 300
														local _ -- 301
														_, language = Combo((zh and "项目类型" or "Type"), language, types) -- 301
														if useAgent then -- 302
															TextColored(muted, zh and "描述你想做的游戏" or "Describe your game") -- 303
															InputTextMultiline("##prompt", prompt, Vec2(formWidth, 130)) -- 304
														end -- 302
														if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 145) then -- 305
															local name = projectName.text:match("^%s*(.-)%s*$") -- 306
															local root = host.config.writablePath -- 307
															if name == "" or name:find('[\\/:*?"<>|]') or name == "." or name == ".." then -- 308
																notice = zh and "请输入有效项目名称" or "Invalid project name" -- 309
															elseif Content:exist(Path(root, name)) then -- 310
																notice = zh and "项目已经存在" or "Project already exists" -- 311
															elseif useAgent and not prompt.text:find("%S") then -- 312
																notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 313
															else -- 315
																CloseCurrentPopup() -- 315
																host.open(root, { -- 316
																	name = name, -- 316
																	projectType = types[language], -- 316
																	prompt = useAgent and prompt.text or nil -- 316
																}) -- 316
															end -- 308
														end -- 305
														SameLine() -- 317
														if Button((useAgent and (zh and "跳过 AI" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 318
															useAgent = not useAgent -- 319
															notice = "" -- 320
														end -- 318
														SameLine() -- 321
														if Button(zh and "取消" or "Cancel") then -- 322
															notice = "" -- 323
															CloseCurrentPopup() -- 324
														end -- 322
														if notice ~= "" then -- 325
															TextColored(gold, notice) -- 325
														end -- 325
														if Button(zh and "从仓库导入" or "Import Git") then -- 326
															CloseCurrentPopup() -- 327
															return emit("RepositoryImport", nil) -- 328
														end -- 326
													end) -- 295
												end) -- 295
												if empty then -- 329
													return -- 329
												end -- 329
												y = y + 69 -- 330
												if resume then -- 331
													at(pad, y) -- 332
													local h = small and 230 or 276 -- 333
													PushStyleColor("ChildBg", dark, function() -- 334
														return BeginChild("resume", Vec2(span, h), { }, { -- 335
															"NoScrollbar", -- 335
															"NoScrollWithMouse" -- 335
														}, function() -- 335
															local x = small and 14 or 38 -- 336
															local left = span * 0.3 -- 337
															cover(resume, left, 0, span - left, h) -- 338
															at(left, 0) -- 339
															ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 340
															at(x, 32) -- 341
															icon("History", gold) -- 342
															SameLine() -- 343
															TextColored(gold, zh and "继续开发" or "Continue Development") -- 344
															at(x, 65) -- 345
															heading("resume", resume.name, (small and 28 or 36), span * 0.62) -- 346
															at(x, 122) -- 347
															metadata(resume, zh) -- 348
															at(x, h - 78) -- 349
															if primary((zh and "打开项目" or "Open project"), (zh and 116 or 144)) then -- 350
																host.open(resume.root) -- 351
															end -- 350
															SameLine() -- 352
															if command("play", "Play", (zh and "运行游戏" or "Run game"), 122) then -- 353
																host.open(resume.root, nil, "run") -- 354
															end -- 353
															SameLine() -- 355
															return more(resume, zh) -- 356
														end) -- 335
													end) -- 334
													y = y + (h + 32) -- 357
												end -- 331
												at(pad, y) -- 358
												heading("all", (zh and "所有项目" or "All projects"), 22, span) -- 359
												if small then -- 360
													y = y + 44 -- 360
												end -- 360
												at(pad + math.max(0, span - 404), y) -- 361
												SetNextItemWidth(math.min(236, span - 168)) -- 362
												InputText("##search", query) -- 363
												if query.text == "" and not IsItemActive() then -- 364
													at(pad + math.max(0, span - 404) + 12, y + 10) -- 365
													icon("Search", muted) -- 366
													SameLine() -- 367
													TextColored(muted, zh and "搜索项目" or "Search projects") -- 368
												end -- 364
												at(pad + span - 156, y) -- 369
												SetNextItemWidth(156) -- 370
												do -- 371
													local changed, index = Combo("##order", order, _anon_func_2(zh)) -- 371
													if changed then -- 371
														order = index -- 372
														host.config.workbenchOrder = order -- 373
													end -- 371
												end -- 371
												y = y + 66 -- 374
												if #list == 0 then -- 375
													at(pad, y) -- 376
													TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 377
													y = y + 56 -- 378
												end -- 375
												for i, item in ipairs(list) do -- 379
													at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 380
													local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 381
													PushStyleColor("ChildBg", (hover and Color(0xff36312a) or panel), function() -- 382
														return BeginChild(item.root, Vec2(w, 248), { }, { -- 383
															"NoScrollbar", -- 383
															"NoScrollWithMouse" -- 383
														}, function() -- 383
															cover(item, 0, 0, w, 160) -- 384
															at(18, 180) -- 385
															p = GetCursorScreenPos() -- 386
															PushClipRect(p, p + Vec2(w - 111, 65), true, function() -- 387
																Text(item.name) -- 388
																at(18, 210) -- 389
																return metadata(item, zh) -- 390
															end) -- 387
															at(0, 0) -- 391
															if InvisibleButton("open", Vec2(w, 160)) then -- 392
																host.open(item.root) -- 393
															end -- 392
															at(0, 160) -- 394
															if InvisibleButton("name", Vec2(w - 96, 88)) then -- 395
																host.open(item.root) -- 396
															end -- 395
															if IsItemHovered() then -- 397
																SetTooltip(item.name) -- 397
															end -- 397
															at(w - 96, 186) -- 398
															if command("play", "Play", nil, 36, 36) then -- 399
																host.open(item.root, nil, "run") -- 400
															end -- 399
															at(w - 48, 186) -- 401
															return more(item, zh) -- 402
														end) -- 383
													end) -- 382
												end -- 379
												at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 403
												if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 404
													host.refresh() -- 405
													lastList = nil -- 406
												end -- 404
											end) -- 158
										end) -- 157
									end) -- 156
								end) -- 155
							end) -- 154
						end) -- 153
					end) -- 152
				end) -- 151
			end) -- 150
		end) -- 149
	end -- 138
end -- 5
