-- [yue]: Script\Dev\Workbench.yue
local _ENV = Dora(Dora.ImGui) -- 2
local Buffer <const> = Buffer -- 3
local Color <const> = Color -- 3
local require <const> = require -- 3
local PushStyleColor <const> = PushStyleColor -- 3
local Button <const> = Button -- 3
local Vec2 <const> = Vec2 -- 3
local json <const> = json -- 3
local ipairs <const> = ipairs -- 3
local Path <const> = Path -- 3
local table <const> = table -- 3
local SetCursorPos <const> = SetCursorPos -- 3
local Texture2D <const> = Texture2D -- 3
local Content <const> = Content -- 3
local tostring <const> = tostring -- 3
local Label <const> = Label -- 3
local Text <const> = Text -- 3
local math <const> = math -- 3
local RenderTarget <const> = RenderTarget -- 3
local GetCursorScreenPos <const> = GetCursorScreenPos -- 3
local PushClipRect <const> = PushClipRect -- 3
local ImageTexture <const> = ImageTexture -- 3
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
local Image <const> = Image -- 3
local SameLine <const> = SameLine -- 3
local SeparatorText <const> = SeparatorText -- 3
local Columns <const> = Columns -- 3
local NextColumn <const> = NextColumn -- 3
local IsItemHovered <const> = IsItemHovered -- 3
local SetTooltip <const> = SetTooltip -- 3
local SetNextItemWidth <const> = SetNextItemWidth -- 3
local InputText <const> = InputText -- 3
local Combo <const> = Combo -- 3
local CloseCurrentPopup <const> = CloseCurrentPopup -- 3
local emit <const> = emit -- 3
local IsItemActive <const> = IsItemActive -- 3
local InvisibleButton <const> = InvisibleButton -- 3
local _anon_func_0 = function(gold, i, muted, page) -- 145
	if page == i then -- 145
		return gold -- 145
	else -- 145
		return muted -- 145
	end -- 145
end -- 145
local _anon_func_1 = function(server) -- 163
	if server ~= nil then -- 163
		return server.url -- 163
	end -- 163
	return nil -- 163
end -- 163
local _anon_func_2 = function(language) -- 216
	if language == 1 then -- 216
		return "typescript" -- 216
	else -- 216
		return "lua" -- 216
	end -- 216
end -- 216
local _anon_func_3 = function(zh) -- 268
	if zh then -- 268
		return { -- 268
			"最近打开", -- 268
			"名称升序", -- 268
			"名称降序" -- 268
		} -- 268
	else -- 268
		return { -- 268
			"Recent", -- 268
			"Name A-Z", -- 268
			"Name Z-A" -- 268
		} -- 268
	end -- 268
end -- 268
return function(host) -- 5
	local page = 1 -- 6
	local query = Buffer(128) -- 7
	local projectName = Buffer(128) -- 8
	local language, order = 1, 1 -- 9
	local notice = "" -- 10
	local gold = Color(0xffffce67) -- 11
	local muted = Color(0xffaeb4bf) -- 12
	local panel = Color(0xff202224) -- 13
	local ink = Color(0xff141516) -- 14
	local create = require("Script.Dev.Mobile.ProjectCreate") -- 15
	local primary -- 16
	primary = function(label, width) -- 16
		local clicked = false -- 17
		PushStyleColor("Button", gold, function() -- 18
			return PushStyleColor("Text", ink, function() -- 19
				clicked = Button(label, Vec2(width, 40)) -- 20
			end) -- 19
		end) -- 18
		return clicked -- 21
	end -- 16
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 22
	local list, resume = { }, nil -- 23
	local refresh -- 24
	refresh = function(games) -- 24
		local history = host.config.webIDERecentProjects -- 25
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 26
			return -- 26
		end -- 26
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 27
		local recents = { } -- 28
		local _list_0 = (json.decode(history or "[]") or { }) -- 29
		for _index_0 = 1, #_list_0 do -- 29
			local item = _list_0[_index_0] -- 29
			recents[item.projectRoot] = item.lastOpenedAt -- 30
		end -- 29
		list, resume = { }, nil -- 31
		local needle = query.text:lower() -- 32
		for i, game in ipairs(games) do -- 33
			local name = host.title(game) -- 34
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 35
			local item = { -- 36
				cover = (i - 1) % 3 + 1, -- 36
				game = game, -- 36
				root = root, -- 36
				name = name, -- 36
				time = recents[root] or 0 -- 36
			} -- 36
			if item.time > 0 and (not resume or resume.time < item.time) then -- 37
				resume = item -- 38
			end -- 37
			if name:lower():find(needle, 1, true) then -- 39
				list[#list + 1] = item -- 39
			end -- 39
		end -- 33
		return table.sort(list, function(a, b) -- 40
			if order == 1 and a.time ~= b.time then -- 41
				return a.time > b.time -- 42
			end -- 41
			if order == 3 then -- 43
				return a.name > b.name -- 44
			end -- 43
			return a.name < b.name -- 45
		end) -- 40
	end -- 24
	local transparent = Color(0x00000000) -- 47
	local at -- 48
	at = function(x, y) -- 48
		return SetCursorPos(Vec2(x, y)) -- 48
	end -- 48
	local covers -- 49
	do -- 49
		local _accum_0 = { } -- 49
		local _len_0 = 1 -- 49
		for i = 1, 3 do -- 49
			_accum_0[_len_0] = Texture2D(Path(Content.assetPath, "www", "workbench", "project-" .. tostring(i) .. ".png")) -- 49
			_len_0 = _len_0 + 1 -- 49
		end -- 49
		covers = _accum_0 -- 49
	end -- 49
	local titles = { } -- 51
	local heading -- 52
	heading = function(key, text, size, limit) -- 52
		local entry = titles[key] -- 53
		if not (entry and entry.text == text and entry.size == size) then -- 54
			local label = Label("sarasa-mono-sc-regular", size) -- 55
			if not label then -- 56
				Text(text) -- 57
				return -- 58
			end -- 56
			label.text = text -- 59
			local w, h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 60
			label.position = Vec2(w / 2, h / 2) -- 61
			local target = RenderTarget(w, h) -- 62
			target:renderWithClear(label, transparent) -- 63
			entry = { -- 64
				text = text, -- 64
				size = size, -- 64
				target = target, -- 64
				w = w, -- 64
				h = h -- 64
			} -- 64
			titles[key] = entry -- 65
		end -- 54
		local p = GetCursorScreenPos() -- 66
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 67
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h)) -- 68
		end) -- 67
	end -- 52
	local cover -- 69
	cover = function(item, x, y, w, h) -- 69
		local tex = item.game.bannerTex or covers[item.cover] -- 70
		if not tex then -- 71
			return -- 71
		end -- 71
		local scale = math.max(w / tex.width, h / tex.height) -- 72
		local tw, th = tex.width * scale, tex.height * scale -- 73
		at(x, y) -- 74
		local p = GetCursorScreenPos() -- 75
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 76
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 77
			return ImageTexture(tex, Vec2(tw, th)) -- 78
		end) -- 76
	end -- 69
	local languages = { -- 79
		ts = "TypeScript", -- 79
		tsx = "TypeScript", -- 79
		lua = "Lua", -- 79
		yue = "YueScript", -- 79
		tl = "Teal" -- 79
	} -- 79
	local metadata -- 80
	metadata = function(item, zh) -- 80
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 81
		if item.time > 0 then -- 82
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 83
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 84
			if mins >= 1440 then -- 85
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 86
			elseif mins >= 60 then -- 87
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 88
			end -- 85
			if name ~= "" then -- 89
				name = name .. "  ·  " -- 89
			end -- 89
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 90
		end -- 82
		return TextColored(muted, name) -- 91
	end -- 80
	local more -- 92
	more = function(item, zh) -- 92
		if Button("...", Vec2(36, 36)) then -- 93
			OpenPopup("actions") -- 94
		end -- 93
		return BeginPopup("actions", function() -- 95
			if MenuItem(zh and "打开项目" or "Open project") then -- 96
				host.open(item.root) -- 97
			end -- 96
			if MenuItem(zh and "运行游戏" or "Run game") then -- 98
				return host.run(item.game) -- 99
			end -- 98
		end) -- 95
	end -- 92
	local fade = RenderTarget(256, 2) -- 102
	local draw = DrawNode() -- 103
	local dark = Color(0xff1a1d20) -- 104
	draw:drawVertices({ -- 106
		{ -- 106
			Vec2(0, 0), -- 106
			dark -- 106
		}, -- 106
		{ -- 106
			Vec2(256, 0), -- 106
			transparent -- 106
		}, -- 106
		{ -- 106
			Vec2(0, 2), -- 106
			dark -- 106
		}, -- 106
		{ -- 107
			Vec2(256, 0), -- 107
			transparent -- 107
		}, -- 107
		{ -- 107
			Vec2(256, 2), -- 107
			transparent -- 107
		}, -- 107
		{ -- 107
			Vec2(0, 2), -- 107
			dark -- 107
		} -- 107
	}) -- 105
	fade:renderWithClear(draw, transparent) -- 109
	return function(games, tools, server, logo, requestedPage) -- 110
		page = requestedPage or page -- 111
		local zh = (App.locale:match("^zh") ~= nil) -- 112
		local width, height = App.visualSize.width, App.visualSize.height -- 113
		local small = width <= 720 -- 114
		local pad = math.max((small and 16 or width <= 960 and 24 or 48), (width - 1184) / 2) -- 115
		local span = width - pad * 2 -- 116
		local labels -- 117
		if zh then -- 117
			labels = { -- 117
				"项目", -- 117
				"社区", -- 117
				"工具", -- 117
				"设置" -- 117
			} -- 117
		else -- 117
			labels = { -- 117
				"Projects", -- 117
				"Community", -- 117
				"Tools", -- 117
				"Settings" -- 117
			} -- 117
		end -- 117
		SetNextWindowPos(Vec2.zero) -- 118
		SetNextWindowSize(Vec2(width, height)) -- 119
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 120
			return PushStyleVar("FrameRounding", 7, function() -- 121
				return PushStyleVar("ChildRounding", 8, function() -- 122
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 123
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 124
							return PushStyleColor("WindowBg", ink, function() -- 125
								return PushStyleColor("Button", Color(0xff242528), function() -- 126
									return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 127
										return PushStyleColor("FrameBg", Color(0xff242528), function() -- 128
											return Begin("Dora SSR##Workbench", host.flags, function() -- 129
												local top = small and 111 or 68 -- 130
												PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 131
													return BeginChild("header", Vec2(width, top), function() -- 132
														at(pad + 7, 16) -- 133
														if logo then -- 134
															Image(host.icon, Vec2(36, 36)) -- 134
														end -- 134
														at(pad + 54, 24) -- 135
														TextColored(gold, "Dora") -- 136
														SameLine() -- 137
														Text("SSR") -- 138
														local nav = small and pad or pad + (width <= 960 and 170 or 202) -- 139
														local step = small and span / 4 or (zh and 82 or width <= 960 and 102 or 126) -- 140
														for i, label in ipairs(labels) do -- 141
															local x = nav + (i - 1) * step -- 142
															at(x, small and 66 or 12) -- 143
															PushStyleColor("Button", transparent, function() -- 144
																return PushStyleColor("Text", (_anon_func_0(gold, i, muted, page)), function() -- 145
																	if Button(label, Vec2(step - 4, 42)) then -- 146
																		notice = "" -- 147
																		if i == 2 then -- 148
																			return host.community() -- 149
																		else -- 151
																			page = i -- 151
																		end -- 148
																	end -- 146
																end) -- 145
															end) -- 144
															if i == page then -- 152
																at(x + step * 0.2, top - 4) -- 153
																PushStyleColor("ChildBg", gold, function() -- 154
																	return BeginChild("active", Vec2(step * 0.6, 3), function() -- 155
																		return nil -- 155
																	end) -- 155
																end) -- 154
															end -- 152
														end -- 141
														at(width - pad - 166, 23) -- 156
														TextColored(Color(0xff74d8a6), "●") -- 157
														at(width - pad - 150, 12) -- 158
														PushStyleColor("Button", transparent, function() -- 159
															if Button((zh and "浏览器访问  ↗" or "Browser access  ↗"), Vec2(148, 42)) then -- 160
																return OpenPopup("browser-access") -- 161
															end -- 160
														end) -- 159
														return BeginPopup("browser-access", function() -- 162
															Text(_anon_func_1(server) or "localhost:8866") -- 163
															TextColored(gold, host.code()) -- 164
															if Button(zh and "在浏览器打开" or "Open in browser") then -- 165
																return App:openURL("http://localhost:8866") -- 166
															end -- 165
														end) -- 162
													end) -- 132
												end) -- 131
												local y = top + (small and 18 or 35) -- 167
												at(pad, y) -- 168
												if page == 4 then -- 169
													host.settings() -- 170
													return -- 171
												end -- 169
												if page == 3 then -- 172
													SeparatorText(zh and "引擎工具" or "Engine tools") -- 173
													Columns(math.max(1, math.floor(span / 260)), false) -- 174
													for _index_0 = 1, #tools do -- 175
														local tool = tools[_index_0] -- 175
														if Button(host.title(tool), Vec2(-1, 52)) then -- 176
															host.run(tool) -- 177
														end -- 176
														NextColumn() -- 178
													end -- 175
													Columns(1, false) -- 179
													return -- 180
												end -- 172
												refresh(games) -- 181
												heading("title", (zh and "项目工作台" or "Project Workbench"), 27, span) -- 182
												local actions = zh and 456 or 572 -- 183
												if span < actions + 450 then -- 184
													y = y + 46 -- 185
												end -- 184
												at(pad + math.max(0, span - actions - 398), y + 10) -- 186
												local p = GetCursorScreenPos() -- 187
												PushClipRect(p, p + Vec2((span < actions + 425 and span or 380), 26), true, function() -- 188
													TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 189
													if IsItemHovered() then -- 190
														return SetTooltip(host.config.writablePath) -- 190
													end -- 190
												end) -- 188
												if span < actions + 425 then -- 191
													y = y + 36 -- 191
												end -- 191
												at(pad + math.max(0, span - actions), y) -- 192
												if Button((zh and "打开外部项目" or "Open external project"), Vec2(zh and 144 or 190, 40)) then -- 193
													host.choose(function(result) -- 194
														if result.code == "INVALID_WORKSPACE" then -- 195
															notice = zh and "无效的工作目录" or "Invalid workspace" -- 196
														end -- 195
													end) -- 194
												end -- 193
												SameLine() -- 197
												if Button((zh and "进入工作目录" or "Enter working directory"), Vec2(zh and 144 or 202, 40)) then -- 198
													host.open(host.config.writablePath) -- 199
												end -- 198
												if span >= actions then -- 200
													SameLine() -- 201
												else -- 203
													y = y + 52 -- 203
													at(pad, y) -- 204
												end -- 200
												if Button((zh and "+  新建项目" or "+  New project"), Vec2(zh and 144 or 156, 40)) then -- 205
													projectName.text = "" -- 206
													notice = "" -- 207
													OpenPopup("new-project") -- 208
												end -- 205
												BeginPopup("new-project", function() -- 209
													SeparatorText(zh and "新建项目" or "New project") -- 210
													SetNextItemWidth(280) -- 211
													InputText((zh and "项目名称" or "Name"), projectName) -- 212
													SetNextItemWidth(280) -- 213
													local _ -- 214
													_, language = Combo((zh and "项目类型" or "Type"), language, { -- 214
														"TypeScript", -- 214
														"Lua" -- 214
													}) -- 214
													if primary((zh and "创建项目" or "Create"), 145) then -- 215
														local result = create.createMobileProject(projectName.text, _anon_func_2(language)) -- 216
														if result.success then -- 217
															CloseCurrentPopup() -- 218
															host.refresh() -- 219
															host.open(result.workDir) -- 220
														else -- 222
															notice = result.error -- 222
														end -- 217
													end -- 215
													SameLine() -- 223
													if Button(zh and "取消" or "Cancel") then -- 224
														notice = "" -- 225
														CloseCurrentPopup() -- 226
													end -- 224
													if notice ~= "" then -- 227
														TextColored(gold, notice) -- 227
													end -- 227
													if Button(zh and "从仓库导入" or "Import Git") then -- 228
														CloseCurrentPopup() -- 229
														return emit("RepositoryImport", nil) -- 230
													end -- 228
												end) -- 209
												y = y + 69 -- 231
												if resume then -- 232
													at(pad, y) -- 233
													local h = small and 230 or 276 -- 234
													PushStyleColor("ChildBg", dark, function() -- 235
														return BeginChild("resume", Vec2(span, h), { }, { -- 236
															"NoScrollbar", -- 236
															"NoScrollWithMouse" -- 236
														}, function() -- 236
															local x = small and 14 or 38 -- 237
															local left = span * 0.3 -- 238
															cover(resume, left, 0, span - left, h) -- 239
															at(left, 0) -- 240
															ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 241
															at(x, 32) -- 242
															TextColored(gold, zh and "继续开发" or "Continue Development") -- 243
															at(x, 65) -- 244
															heading("resume", resume.name, (small and 28 or 36), span * 0.62) -- 245
															at(x, 122) -- 246
															metadata(resume, zh) -- 247
															at(x, h - 78) -- 248
															if primary((zh and "打开项目  ↗" or "Open project  ↗"), (zh and 116 or 144)) then -- 249
																host.open(resume.root) -- 250
															end -- 249
															SameLine() -- 251
															if Button((zh and "▷  运行游戏" or "▷  Run game"), Vec2(122, 40)) then -- 252
																host.run(resume.game) -- 253
															end -- 252
															SameLine() -- 254
															return more(resume, zh) -- 255
														end) -- 236
													end) -- 235
													y = y + (h + 32) -- 256
												end -- 232
												at(pad, y) -- 257
												heading("all", (zh and "所有项目" or "All projects"), 22, span) -- 258
												if small then -- 259
													y = y + 44 -- 259
												end -- 259
												at(pad + math.max(0, span - 404), y) -- 260
												SetNextItemWidth(math.min(236, span - 168)) -- 261
												InputText("##search", query) -- 262
												if query.text == "" and not IsItemActive() then -- 263
													at(pad + math.max(0, span - 404) + 12, y + 10) -- 264
													TextColored(muted, zh and "搜索项目" or "Search projects") -- 265
												end -- 263
												at(pad + span - 156, y) -- 266
												SetNextItemWidth(156) -- 267
												local _ -- 268
												_, order = Combo("##order", order, _anon_func_3(zh)) -- 268
												y = y + 66 -- 269
												if #list == 0 then -- 270
													at(pad, y) -- 271
													TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 272
													y = y + 56 -- 273
												end -- 270
												local cols = small and 1 or width <= 960 and 2 or 3 -- 274
												local w = math.floor((span + 22) / cols - 22) -- 275
												for i, item in ipairs(list) do -- 276
													at(pad + ((i - 1) % cols) * (w + 22), y + math.floor((i - 1) / cols) * 270) -- 277
													PushStyleColor("ChildBg", panel, function() -- 278
														return BeginChild(item.root, Vec2(w, 248), { }, { -- 279
															"NoScrollbar", -- 279
															"NoScrollWithMouse" -- 279
														}, function() -- 279
															cover(item, 0, 0, w, 160) -- 280
															at(18, 180) -- 281
															p = GetCursorScreenPos() -- 282
															PushClipRect(p, p + Vec2(w - 111, 65), true, function() -- 283
																Text(item.name) -- 284
																at(18, 210) -- 285
																return metadata(item, zh) -- 286
															end) -- 283
															at(0, 0) -- 287
															if InvisibleButton("open", Vec2(w, 160)) then -- 288
																host.open(item.root) -- 289
															end -- 288
															at(0, 160) -- 290
															if InvisibleButton("name", Vec2(w - 96, 88)) then -- 291
																host.open(item.root) -- 292
															end -- 291
															if IsItemHovered() then -- 293
																SetTooltip(item.name) -- 293
															end -- 293
															at(w - 96, 186) -- 294
															if Button("▷", Vec2(36, 36)) then -- 295
																host.run(item.game) -- 296
															end -- 295
															if IsItemHovered() then -- 297
																SetTooltip((zh and "运行游戏" or "Run game")) -- 297
															end -- 297
															at(w - 48, 186) -- 298
															return more(item, zh) -- 299
														end) -- 279
													end) -- 278
												end -- 276
												at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 300
												if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 301
													host.refresh() -- 302
													lastList = nil -- 303
												end -- 301
											end) -- 129
										end) -- 128
									end) -- 127
								end) -- 126
							end) -- 125
						end) -- 124
					end) -- 123
				end) -- 122
			end) -- 121
		end) -- 120
	end -- 110
end -- 5
