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
local InvisibleButton <const> = InvisibleButton -- 3
local SetScrollY <const> = SetScrollY -- 3
local BeginGroup <const> = BeginGroup -- 3
local GetItemRectSize <const> = GetItemRectSize -- 3
local PushTextWrapPos <const> = PushTextWrapPos -- 3
local Combo <const> = Combo -- 3
local IsMouseHoveringRect <const> = IsMouseHoveringRect -- 3
local _anon_func_0 = function(entries) -- 26
	local _obj_0 = entries[1] -- 26
	if _obj_0 ~= nil then -- 26
		return _obj_0.projectPath -- 26
	end -- 26
	return nil -- 26
end -- 26
local _anon_func_1 = function(gold, i, muted, page) -- 394
	if page == i then -- 394
		return gold -- 394
	else -- 394
		return muted -- 394
	end -- 394
end -- 394
local _anon_func_2 = function(accessRow, accessWidth, pad, span, width) -- 403
	if accessRow then -- 403
		return pad -- 403
	else -- 403
		return width - pad - math.min(accessWidth, span - 160) -- 403
	end -- 403
end -- 403
local _anon_func_3 = function(zh) -- 574
	if zh then -- 574
		return { -- 574
			"最近打开", -- 574
			"名称升序", -- 574
			"名称降序" -- 574
		} -- 574
	else -- 574
		return { -- 574
			"Recent", -- 574
			"Name A-Z", -- 574
			"Name Z-A" -- 574
		} -- 574
	end -- 574
end -- 574
return function(host) -- 5
	local page = 1 -- 6
	local message, choices -- 7
	local accessWidth = 300 -- 8
	local creating = false -- 9
	local open -- 10
	open = function(root, prompt, intent) -- 10
		if App.webIDEEnabled then -- 11
			return host.open(root, prompt, intent) -- 12
		else -- 14
			message = App.locale:match("^zh") and "内嵌 Web IDE 已停用，请使用浏览器访问。" or "Embedded IDE disabled. Open the browser IDE." -- 14
		end -- 11
	end -- 10
	local play -- 15
	play = function(root) -- 15
		local project = Director:findProjectEntry(root, false) -- 16
		if project then -- 16
			return host.runProject(project) -- 17
		else -- 19
			message = App.locale:match("^zh") and "没有可运行的入口，请先在编辑器中构建项目。" or "No runnable entry. Build the project in the editor first." -- 19
		end -- 16
	end -- 15
	local community -- 20
	community = function(root, run) -- 20
		if not run then -- 21
			return open(root, nil, "communityOpen") -- 21
		end -- 21
		local entries = host.scan(root) -- 22
		if #entries > 1 then -- 23
			choices = entries -- 24
		else -- 26
			return play(_anon_func_0(entries) or root) -- 26
		end -- 23
	end -- 20
	local query = Buffer(128) -- 27
	local projectName = Buffer(128) -- 28
	local language, order = 1, math.tointeger(host.config.workbenchOrder) or 1 -- 30
	if not (1 <= order and order <= 3) then -- 31
		order = 1 -- 31
	end -- 31
	local notice = "" -- 32
	local gold = Color(0xffffce67) -- 33
	local muted = Color(0xffaeb4bf) -- 34
	local panel = Color(0xff202224) -- 35
	local ink = Color(0xff141516) -- 36
	local catalog = nil -- 37
	local prompt = Buffer(8192) -- 38
	local useAgent, tutorial = true, false -- 39
	local types = require("Script.Dev.ProjectTemplates").folderProjectTypes -- 40
	local projects = require("Script.Dev.ProjectCreate") -- 41
	local recentsStore = require("Script.Dev.RecentProjects") -- 42
	local gridPosition -- 43
	gridPosition = function(index, columns, dx, dy) -- 43
		return (index - 1) % columns * dx, math.floor((index - 1) / columns) * dy -- 44
	end -- 43
	local textures = { } -- 46
	local texture -- 47
	texture = function(name) -- 47
		textures[name] = textures[name] or Texture2D(Path(Content.assetPath, "Image", "Workbench", name .. ".png")) -- 48
		return textures[name] -- 49
	end -- 47
	local transparent = Color(0x00000000) -- 50
	local icon -- 51
	icon = function(name, tint) -- 51
		local tex = texture(name) -- 52
		if tex then -- 52
			return ImageTexture(tex, Vec2(18, 18), transparent, tint or Color(0xffffffff)) -- 53
		end -- 52
	end -- 51
	local primary -- 54
	primary = function(label, width, arrow) -- 54
		if arrow == nil then -- 54
			arrow = false -- 54
		end -- 54
		local x, y = GetCursorPosX(), GetCursorPosY() -- 55
		local clicked = false -- 56
		PushStyleColor("Button", gold, function() -- 57
			return PushStyleColor("ButtonHovered", Color(0xffffdc8c), function() -- 58
				return PushStyleColor("ButtonActive", Color(0xffebb14e), function() -- 59
					return PushStyleColor("Text", ink, function() -- 60
						clicked = Button((arrow and label .. "   " or label), Vec2(width, 40)) -- 61
						if arrow then -- 62
							SetCursorPos(Vec2(x + width - 30, y + 11)) -- 63
							icon("ArrowUpRight", ink) -- 64
							SetCursorPos(Vec2(x, y)) -- 65
							return Dummy(Vec2(width, 40)) -- 66
						end -- 62
					end) -- 60
				end) -- 59
			end) -- 58
		end) -- 57
		return clicked -- 67
	end -- 54
	local art = { -- 68
		"project-3", -- 68
		"template-ts", -- 68
		"project-1", -- 68
		"template-tsx", -- 68
		"project-2" -- 68
	} -- 68
	local covers -- 69
	do -- 69
		local _accum_0 = { } -- 69
		local _len_0 = 1 -- 69
		for _index_0 = 1, #art do -- 69
			local name = art[_index_0] -- 69
			_accum_0[_len_0] = texture(name) -- 69
			_len_0 = _len_0 + 1 -- 69
		end -- 69
		covers = _accum_0 -- 69
	end -- 69
	local lastList, lastHistory, lastQuery, lastOrder = nil, nil, nil, nil -- 70
	local list, resume = { }, nil -- 71
	local refresh -- 72
	refresh = function(games) -- 72
		local history = host.config.webIDERecentProjects -- 73
		if lastList == games and lastHistory == history and lastQuery == query.text and lastOrder == order then -- 74
			return -- 74
		end -- 74
		lastList, lastHistory, lastQuery, lastOrder = games, history, query.text, order -- 75
		local recents = { } -- 76
		local _list_0 = recentsStore.parse(history) -- 77
		for _index_0 = 1, #_list_0 do -- 77
			local item = _list_0[_index_0] -- 77
			recents[item.projectRoot] = item.lastOpenedAt -- 78
		end -- 77
		list, resume = { }, nil -- 79
		local needle = query.text:lower() -- 80
		for i, game in ipairs(games) do -- 81
			local name = host.title(game) -- 82
			local root = game.projectPath or game.workDir or Path:getPath(game.fileName) -- 83
			local item = { -- 84
				cover = (i - 1) % #art + 1, -- 84
				game = game, -- 84
				root = root, -- 84
				name = name, -- 84
				time = recents[root] or 0 -- 84
			} -- 84
			if item.time > 0 and (not resume or resume.time < item.time) then -- 85
				resume = item -- 86
			end -- 85
			if name:lower():find(needle, 1, true) then -- 87
				list[#list + 1] = item -- 87
			end -- 87
		end -- 81
		return table.sort(list, function(a, b) -- 88
			if order == 1 and a.time ~= b.time then -- 89
				return a.time > b.time -- 90
			end -- 89
			if order == 3 then -- 91
				return a.name > b.name -- 92
			end -- 91
			return a.name < b.name -- 93
		end) -- 88
	end -- 72
	local at -- 95
	at = function(x, y) -- 95
		return SetCursorPos(Vec2(x, y)) -- 95
	end -- 95
	local command -- 96
	command = function(id, symbol, label, w, h, tint, tip) -- 96
		if h == nil then -- 96
			h = 40 -- 96
		end -- 96
		if tint == nil then -- 96
			tint = nil -- 96
		end -- 96
		if tip == nil then -- 96
			tip = nil -- 96
		end -- 96
		local x, y = GetCursorPosX(), GetCursorPosY() -- 97
		local clicked = Button("##" .. id, Vec2(w, h)) -- 98
		if tip and IsItemHovered() and not clicked then -- 99
			SetTooltip(tip) -- 99
		end -- 99
		at(x + (label and 12 or (w - 18) / 2), y + (h - 18) / 2) -- 100
		icon(symbol, tint) -- 101
		if label then -- 102
			at(x + 37, y + (h - GetTextLineHeight()) / 2) -- 103
			Text(label) -- 104
		end -- 102
		at(x, y) -- 105
		Dummy(Vec2(w, h)) -- 106
		return clicked -- 107
	end -- 96
	local placeholder = Path(Content.assetPath, "Image", "banner.jpg") -- 108
	local titles = { } -- 110
	local heading -- 111
	heading = function(key, text, size, limit, tint) -- 111
		local cache = type(key) == "table" and key or titles -- 112
		local slot = cache == titles and key or "heading" -- 113
		local entry = cache[slot] -- 114
		if not (entry and entry.text == text and entry.size == size) then -- 115
			entry = { -- 116
				text = text, -- 116
				size = size -- 116
			} -- 116
			cache[slot] = entry -- 117
			Director.systemScheduler:schedule(function() -- 119
				do -- 120
					local label = Label("sarasa-mono-sc-regular", size, true) -- 120
					if label then -- 120
						label.outlineColor = Color(0xffffffff) -- 121
						label.outlineWidth = 0.07 -- 122
						label.text = text -- 123
						entry.w, entry.h = math.ceil(label.width + 4), math.ceil(label.height + 4) -- 124
						label.position = Vec2(entry.w / 2, entry.h / 2) -- 125
						entry.target = RenderTarget(entry.w, entry.h) -- 126
						entry.target:renderWithClear(label, transparent) -- 127
					end -- 120
				end -- 120
				return true -- 128
			end) -- 119
		end -- 115
		local p = GetCursorScreenPos() -- 129
		if not entry.target then -- 130
			PushClipRect(p, p + Vec2(limit, size + 4), true, function() -- 131
				return Text(text) -- 131
			end) -- 131
			return -- 132
		end -- 130
		return PushClipRect(p, p + Vec2(limit, entry.h), true, function() -- 133
			return ImageTexture(entry.target.texture, Vec2(entry.w, entry.h), transparent, tint or Color(0xffffffff)) -- 134
		end) -- 133
	end -- 111
	local settings = require("Script.Dev.WorkbenchSettings")(host, heading, primary) -- 135
	local artwork -- 136
	artwork = function(tex, x, y, w, h) -- 136
		if not tex then -- 137
			return -- 137
		end -- 137
		local scale = math.max(w / tex.width, h / tex.height) -- 138
		local tw, th = tex.width * scale, tex.height * scale -- 139
		at(x, y) -- 140
		local p = GetCursorScreenPos() -- 141
		return PushClipRect(p, p + Vec2(w, h), true, function() -- 142
			at(x + (w - tw) / 2, y + (h - th) / 2) -- 143
			return ImageTexture(tex, Vec2(tw, th)) -- 144
		end) -- 142
	end -- 136
	local cover -- 145
	cover = function(item, x, y, w, h) -- 145
		return artwork((item.game.bannerFile ~= placeholder and item.game.bannerTex) or covers[item.cover], x, y, w, h) -- 146
	end -- 145
	local languages = { -- 147
		ts = "TypeScript", -- 147
		tsx = "TypeScript", -- 147
		lua = "Lua", -- 147
		yue = "YueScript", -- 147
		tl = "Teal" -- 147
	} -- 147
	local metadata -- 148
	metadata = function(item, zh) -- 148
		local name = languages[Path:getExt(item.game.fileName)] or "" -- 149
		if item.time > 0 then -- 150
			local mins = math.max(0, math.floor((os.time() - item.time / 1000) / 60)) -- 151
			local amount, unit = mins, zh and "分钟前" or "m ago" -- 152
			if mins >= 1440 then -- 153
				amount, unit = math.floor(mins / 1440), zh and "天前" or "d ago" -- 154
			elseif mins >= 60 then -- 155
				amount, unit = math.floor(mins / 60), zh and "小时前" or "h ago" -- 156
			end -- 153
			if name ~= "" then -- 157
				name = name .. "  ·  " -- 157
			end -- 157
			name = name .. ((zh and "上次打开 " or "Opened ") .. amount .. unit) -- 158
		end -- 150
		return TextColored(muted, name) -- 159
	end -- 148
	local pendingDelete -- 160
	local deleteError = false -- 161
	local popup -- 162
	popup = function(id, inside) -- 162
		SetNextWindowBgAlpha(1) -- 163
		return PushStyleVar("WindowPadding", Vec2(8, 8), function() -- 164
			return PushStyleVar("PopupRounding", 8, function() -- 165
				return PushStyleVar("PopupBorderSize", 1, function() -- 166
					return PushStyleVar("ItemSpacing", Vec2(6, 4), function() -- 167
						return PushStyleColor("Border", Color(0xff44464a), function() -- 168
							return BeginPopup(id, inside) -- 169
						end) -- 168
					end) -- 167
				end) -- 166
			end) -- 165
		end) -- 164
	end -- 162
	local more -- 170
	more = function(item, zh, size) -- 170
		if size == nil then -- 170
			size = 36 -- 170
		end -- 170
		local anchor = GetCursorScreenPos() -- 171
		if command("more", "Ellipsis", nil, size, size, nil, (zh and "更多操作" or "More actions")) then -- 172
			OpenPopup("actions") -- 173
		end -- 172
		local w = zh and 158 or 190 -- 174
		local above = anchor.y + size + 156 > App.visualSize.height -- 175
		local x = math.max(w + 24, anchor.x + size) -- 176
		SetNextWindowPos(Vec2(x, above and anchor.y - 6 or anchor.y + size + 6), "Always", Vec2(1, above and 1 or 0)) -- 177
		return popup("actions", function() -- 178
			return PushStyleColor("Button", transparent, function() -- 179
				return PushStyleColor("ButtonHovered", Color(0xff383b40), function() -- 180
					return PushStyleColor("ButtonActive", Color(0xff474a50), function() -- 181
						if command("open", "FolderOpen", (zh and "打开项目" or "Open project"), w, 38, muted) then -- 182
							CloseCurrentPopup() -- 183
							open(item.root) -- 184
						end -- 182
						if command("run", "Play", (zh and "运行游戏" or "Run game"), w, 38, muted) then -- 185
							CloseCurrentPopup() -- 186
							play(item.root) -- 187
						end -- 185
						Separator() -- 188
						local danger = Color(0xffff897e) -- 189
						return PushStyleColor("Text", danger, function() -- 190
							return PushStyleColor("ButtonHovered", Color(0xff482c2c), function() -- 191
								if command("delete", "Trash2", (zh and "删除项目…" or "Delete project…"), w, 38, danger) then -- 192
									CloseCurrentPopup() -- 193
									pendingDelete = item -- 194
									deleteError = false -- 195
								end -- 192
							end) -- 191
						end) -- 190
					end) -- 181
				end) -- 180
			end) -- 179
		end) -- 178
	end -- 170
	local fade = RenderTarget(256, 2) -- 198
	local draw = DrawNode() -- 199
	local dark = Color(0xff1a1d20) -- 200
	draw:drawVertices({ -- 202
		{ -- 202
			Vec2(0, 0), -- 202
			dark -- 202
		}, -- 202
		{ -- 202
			Vec2(256, 0), -- 202
			transparent -- 202
		}, -- 202
		{ -- 203
			Vec2(256, 2), -- 203
			transparent -- 203
		}, -- 203
		{ -- 203
			Vec2(0, 2), -- 203
			dark -- 203
		} -- 203
	}) -- 201
	fade:renderWithClear(draw, transparent) -- 205
	local templateWidths = { -- 206
		106, -- 206
		51, -- 206
		58, -- 206
		50, -- 206
		96, -- 206
		44, -- 206
		87, -- 206
		87 -- 206
	} -- 206
	local createDialog -- 207
	createDialog = function(zh, width, height, opened) -- 207
		local window = math.min(892, width - 36) -- 208
		local margin = window < 720 and 16 or 28 -- 209
		local body = window - 2 * margin -- 210
		local short = height < 580 -- 211
		SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 212
		SetNextWindowSizeConstraints(Vec2(window, 0), Vec2(window, height - 20)) -- 213
		SetNextWindowBgAlpha(1) -- 214
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 215
			return PushStyleVar("WindowRounding", 14, function() -- 216
				return PushStyleVar("WindowBorderSize", 1, function() -- 217
					return PushStyleColor("PopupBg", panel, function() -- 218
						return PushStyleColor("Border", Color(0xff564b40), function() -- 219
							return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 220
								return BeginPopupModal("new-project", { -- 221
									"NoTitleBar", -- 221
									"AlwaysAutoResize", -- 221
									"NoMove" -- 221
								}, function() -- 221
									local header = short and 76 or 108 -- 222
									BeginChild("art", Vec2(window, header), { }, { -- 223
										"NoScrollbar", -- 223
										"NoScrollWithMouse" -- 223
									}, function() -- 223
										local left = zh and 344 or 392 -- 224
										if window - left >= 220 then -- 225
											local step = (window - left) / #covers -- 226
											for i, index in ipairs({ -- 227
												5, -- 227
												2, -- 227
												3, -- 227
												4, -- 227
												1 -- 227
											}) do -- 227
												artwork(covers[index], left + (i - 1) * step, 0, step - 5, header) -- 228
											end -- 227
											at(left, 0) -- 229
											ImageTexture(fade.texture, Vec2(step, header)) -- 230
										end -- 225
										at(margin - 6, short and 6 or 32) -- 231
										heading("create", (zh and "新建项目" or "New project"), 27, body) -- 232
										at(margin, header - 30) -- 233
										TextColored(muted, zh and "描述游戏想法，或跳过 AI 直接创建。" or "Describe your game or skip AI.") -- 234
										at(window - 50, 12) -- 235
										return PushStyleColor("Button", Color(0xe51a1b1d), function() -- 236
											if Button("×", Vec2(34, 34)) then -- 237
												notice = "" -- 238
												CloseCurrentPopup() -- 239
											end -- 237
											if IsItemHovered() then -- 240
												return SetTooltip((zh and "取消" or "Cancel")) -- 240
											end -- 240
										end) -- 236
									end) -- 223
									local x, y = 0, header + 30 -- 241
									PushStyleVar("FrameRounding", 17, function() -- 242
										return PushStyleVar("FramePadding", Vec2(4, 6), function() -- 243
											return PushStyleVar("FrameBorderSize", 1, function() -- 244
												for i, label in ipairs(types) do -- 245
													local w = templateWidths[i] -- 246
													if x + w > body then -- 247
														x, y = 0, y + 42 -- 248
													end -- 247
													at(margin + x, y) -- 249
													local selected = language == i -- 250
													PushStyleColor("Button", (selected and Color(0xff493724) or panel), function() -- 251
														return PushStyleColor("Border", (selected and Color(0xffb78130) or Color(0xff404246)), function() -- 252
															return PushStyleColor("Text", (selected and gold or muted), function() -- 253
																if Button(label, Vec2(w, 34)) then -- 254
																	language = i -- 255
																	if i ~= 1 then -- 256
																		tutorial = false -- 256
																	end -- 256
																end -- 254
															end) -- 253
														end) -- 252
													end) -- 251
													x = x + (w + 7) -- 257
												end -- 245
											end) -- 244
										end) -- 243
									end) -- 242
									if body - x < 156 or y > header + 30 then -- 258
										x, y = 0, y + 66 -- 259
									end -- 258
									at(margin + x, y - 3) -- 260
									PushStyleVar("FrameBorderSize", 1, function() -- 261
										return PushStyleColor("FrameBg", ink, function() -- 262
											return PushStyleColor("Border", Color(0xff86817b), function() -- 263
												SetNextItemWidth(body - x) -- 264
												if opened then -- 265
													SetKeyboardFocusHere() -- 265
												end -- 265
												return InputText("##project-name", projectName) -- 266
											end) -- 263
										end) -- 262
									end) -- 261
									at(margin + x + 4, y - 26) -- 267
									TextColored(muted, zh and "项目名称" or "Project name") -- 268
									y = y + (short and 52 or 60) -- 269
									if useAgent then -- 270
										at(margin, y) -- 271
										local h = short and 86 or 148 -- 272
										PushStyleColor("FrameBg", Color(0xff2b2827), function() -- 273
											return PushStyleVar("FrameBorderSize", 1, function() -- 274
												return InputTextMultiline("##prompt", prompt, Vec2(body, h)) -- 275
											end) -- 274
										end) -- 273
										if prompt.text == "" and not IsItemActive() then -- 276
											at(margin + 14, y + 10) -- 277
											TextColored(muted, zh and "描述你想做的游戏，比如玩法、画风和操作方式…" or "Describe your game, art style and controls…") -- 278
										end -- 276
										y = y + (h + 14) -- 279
									end -- 270
									if notice ~= "" then -- 280
										at(margin, y) -- 281
										TextColored(gold, notice) -- 282
										y = y + 32 -- 283
									end -- 280
									at(margin, y) -- 284
									PushStyleColor("Button", transparent, function() -- 285
										if Button((useAgent and (zh and "跳过 AI 创建" or "Skip AI") or (zh and "返回 AI" or "Back to AI"))) then -- 286
											useAgent, tutorial = not useAgent, false -- 287
											notice = "" -- 288
										end -- 286
										SameLine() -- 289
										if Button(zh and "从仓库导入" or "Import Git") then -- 290
											CloseCurrentPopup() -- 291
											emit("RepositoryImport", nil) -- 292
										end -- 290
										if App.webIDEEnabled then -- 293
											if body >= 390 then -- 294
												SameLine() -- 294
											end -- 294
											if Button((tutorial and (zh and "退出教学" or "Exit tutorial") or (zh and "新手教学" or "Tutorial"))) then -- 295
												tutorial = not tutorial -- 296
												if tutorial then -- 297
													language, useAgent = 1, false -- 297
												end -- 297
												notice = "" -- 298
											end -- 295
										end -- 293
									end) -- 285
									if body < (zh and 510 or 565) then -- 299
										y = y + 48 -- 299
									end -- 299
									if body < 390 then -- 300
										y = y + 48 -- 300
									end -- 300
									at(margin + body - 146, y) -- 301
									if primary((useAgent and (zh and "开始生成" or "Start with AI") or (zh and "创建项目" or "Create")), 146) then -- 302
										local name = projectName.text:match("^%s*(.-)%s*$") -- 303
										local root = host.config.writablePath -- 304
										local errorCode = projects.validate(root, name) -- 305
										if errorCode == "InvalidName" then -- 306
											notice = zh and "请输入有效项目名称" or "Invalid project name" -- 307
										elseif errorCode == "TargetExisted" then -- 308
											notice = zh and "项目已经存在" or "Project already exists" -- 309
										elseif useAgent and not prompt.text:find("%S") then -- 310
											notice = zh and "请填写需求或跳过 AI" or "Enter a prompt or skip AI" -- 311
										elseif not creating then -- 312
											creating = true -- 313
											local kind, initial = types[language], useAgent and prompt.text or nil -- 314
											local intent = tutorial and "tutorial" or "created" -- 315
											CloseCurrentPopup() -- 316
											thread(function() -- 317
												local result = projects.create(root, name, kind) -- 318
												creating = false -- 319
												if not result.success then -- 320
													message = result.message or (zh and "创建项目失败" or "Failed to create project") -- 321
													return -- 322
												end -- 320
												host.refresh() -- 323
												if result.message and result.message ~= "" then -- 324
													message = result.message -- 325
												elseif App.webIDEEnabled then -- 326
													return open(result.root, initial, intent) -- 327
												end -- 324
											end) -- 317
										end -- 306
									end -- 302
									at(margin, y + 40) -- 328
									return Dummy(Vec2(body, margin)) -- 329
								end) -- 221
							end) -- 220
						end) -- 219
					end) -- 218
				end) -- 217
			end) -- 216
		end) -- 215
	end -- 207
	return function(games, tools, server, requestedPage) -- 330
		page = requestedPage or page -- 331
		local zh = (App.locale:match("^zh") ~= nil) -- 332
		if requestedPage == 4 then -- 333
			settings(server, zh, 0, true) -- 333
		end -- 333
		local width, height = App.visualSize.width, App.visualSize.height -- 334
		local small = width <= (zh and 720 or 810) -- 335
		local pad = math.max((small and 28 or width <= 960 and 32 or 48), (width - 1184) / 2) -- 336
		local span = width - pad * 2 -- 337
		local labels -- 338
		if zh then -- 338
			labels = { -- 338
				"项目", -- 338
				"社区", -- 338
				"工具", -- 338
				"设置" -- 338
			} -- 338
		else -- 338
			labels = { -- 338
				"Projects", -- 338
				"Community", -- 338
				"Tools", -- 338
				"Settings" -- 338
			} -- 338
		end -- 338
		SetNextWindowPos(Vec2.zero) -- 339
		SetNextWindowSize(Vec2(width, height)) -- 340
		return PushStyleVar("WindowPadding", Vec2.zero, function() -- 341
			return PushStyleVar("FrameRounding", 7, function() -- 342
				return PushStyleVar("ChildRounding", 8, function() -- 343
					return PushStyleVar("FramePadding", Vec2(10, 10), function() -- 344
						return PushStyleVar("ItemSpacing", Vec2(12, 12), function() -- 345
							return PushStyleColor("WindowBg", ink, function() -- 346
								return PushStyleColor("PopupBg", Color(0xff242629), function() -- 347
									return PushStyleColor("Button", Color(0xff242528), function() -- 348
										return PushStyleColor("ButtonHovered", Color(0xff343538), function() -- 349
											return PushStyleColor("FrameBg", Color(0xff242528), function() -- 350
												return Begin("Dora SSR##Workbench", host.flags, function() -- 351
													if choices or message then -- 352
														OpenPopup("workbench-action") -- 353
														BeginPopup("workbench-action", function() -- 354
															if choices then -- 355
																for _index_0 = 1, #choices do -- 356
																	local entry = choices[_index_0] -- 356
																	if Button(entry.projectPath) then -- 357
																		choices = nil -- 358
																		play(entry.projectPath) -- 359
																		CloseCurrentPopup() -- 360
																		break -- 361
																	end -- 357
																end -- 356
															else -- 363
																TextWrapped(message) -- 363
															end -- 355
															if Button((zh and "关闭" or "Close"), Vec2(100, 36)) then -- 364
																message, choices = nil, nil -- 365
																return CloseCurrentPopup() -- 366
															end -- 364
														end) -- 354
													end -- 352
													local navOffset = width <= 960 and 170 or 202 -- 367
													local navWidth = zh and 82 or width <= 960 and 102 or 126 -- 368
													local stackNav = small or span < navOffset + navWidth * #labels + 320 -- 369
													local accessRow = span < 470 -- 370
													local navY = accessRow and 106 or stackNav and 66 or 12 -- 371
													local top = accessRow and 151 or stackNav and 111 or 68 -- 372
													PushStyleColor("ChildBg", Color(0xff1a1b1d), function() -- 373
														return BeginChild("header", Vec2(width, top), function() -- 374
															at(pad + 7, 15) -- 376
															ImageTexture(texture("DoraSSR"), Vec2(117, 38)) -- 377
															if host.updateAvailable() then -- 378
																at(pad, 10) -- 379
																ImageTexture(texture("Update"), Vec2(20, 20)) -- 380
																at(pad, 10) -- 381
																if InvisibleButton("openUpdater", Vec2(126, 46)) then -- 382
																	for _index_0 = 1, #tools do -- 383
																		local tool = tools[_index_0] -- 383
																		if tool.builtin and tool.entryName == "SelfUpdater" then -- 384
																			host.run(tool) -- 385
																			break -- 386
																		end -- 384
																	end -- 383
																end -- 382
																if IsItemHovered() then -- 387
																	SetTooltip((zh and "更新可用" or "Update available")) -- 387
																end -- 387
															end -- 378
															local nav = stackNav and pad or pad + navOffset -- 388
															local step = stackNav and span / #labels or navWidth -- 389
															for i, label in ipairs(labels) do -- 390
																local x = nav + (i - 1) * step -- 391
																at(x, navY) -- 392
																PushStyleColor("Button", transparent, function() -- 393
																	return PushStyleColor("Text", (_anon_func_1(gold, i, muted, page)), function() -- 394
																		if Button(label, Vec2(step - 4, 42)) then -- 395
																			notice = "" -- 396
																			page = i -- 397
																			return SetScrollY(0) -- 398
																		end -- 395
																	end) -- 394
																end) -- 393
																if i == page then -- 399
																	at(x + step * 0.5 - 18, top - 4) -- 400
																	PushStyleColor("ChildBg", gold, function() -- 401
																		return BeginChild("active", Vec2(34, 3), function() -- 402
																			return nil -- 402
																		end) -- 402
																	end) -- 401
																end -- 399
															end -- 390
															at((_anon_func_2(accessRow, accessWidth, pad, span, width)), (accessRow and 63 or 19)) -- 403
															return PushStyleVar("FramePadding", Vec2(5, 5), function() -- 404
																return PushStyleVar("ItemSpacing", Vec2(10, 10), function() -- 405
																	BeginGroup(function() -- 406
																		return host.drawWebAccess(zh, true) -- 406
																	end) -- 406
																	accessWidth = GetItemRectSize().x -- 407
																end) -- 405
															end) -- 404
														end) -- 374
													end) -- 373
													local y = top + (small and 18 or 35) -- 408
													if page == 2 then -- 409
														catalog = catalog or host.community(community) -- 410
														catalog:update(pad, top, span, height - top) -- 411
														return -- 412
													end -- 409
													if page == 4 or page == 3 then -- 413
														local body = math.min(span, page == 4 and 1080 or 960) -- 414
														at((width - body) / 2, y) -- 415
														BeginChild((page == 4 and "settings" or "tools"), Vec2(body, height - y), function() -- 416
															if page == 4 then -- 417
																settings(server, zh, body) -- 418
																return -- 419
															end -- 417
															heading("tools", (zh and "工具" or "Tools"), 27, body) -- 420
															at(body - 118, 0) -- 421
															if command("refresh", "RefreshCw", (zh and "刷新" or "Refresh"), 110) then -- 422
																host.refresh() -- 423
															end -- 422
															at(0, 48) -- 424
															TextColored(muted, zh and "启动当前连接引擎中的可用工具。" or "Launch tools available in the connected engine.") -- 425
															local n = width >= 900 and 3 or width >= 600 and 2 or 1 -- 426
															local cell = math.floor((body - 24 * (n - 1)) / n) -- 427
															local i = 0 -- 428
															for _index_0 = 1, #tools do -- 429
																local tool = tools[_index_0] -- 429
																if tool.builtin and tool.entryName == "ResourceDownloader" then -- 430
																	goto _continue_0 -- 430
																end -- 430
																i = i + 1 -- 431
																local x, row = gridPosition(i, n, cell + 24, 100) -- 432
																row = row + 102 -- 433
																at(x, row) -- 434
																if Button("##tool" .. i, Vec2(cell, 76)) then -- 435
																	host.run(tool) -- 436
																end -- 435
																at(x + 22, row + 29) -- 437
																icon("Wrench", gold) -- 438
																at(x + 56, row + 28) -- 439
																Text(host.title(tool)) -- 440
																::_continue_0:: -- 430
															end -- 429
														end) -- 416
														return -- 441
													end -- 413
													if pendingDelete then -- 442
														OpenPopup("delete-project") -- 443
														SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 444
														SetNextWindowBgAlpha(1) -- 445
														PushStyleColor("PopupBg", panel, function() -- 446
															return PushStyleColor("Border", Color(0xff44464a), function() -- 447
																return PushStyleColor("ModalWindowDimBg", Color(0xb3000000), function() -- 448
																	return PushStyleVar("WindowBorderSize", 1, function() -- 449
																		return PushStyleVar("WindowRounding", 8, function() -- 450
																			return PushStyleVar("WindowPadding", Vec2(24, 22), function() -- 451
																				return BeginPopupModal("delete-project", { -- 452
																					"NoTitleBar", -- 452
																					"AlwaysAutoResize", -- 452
																					"NoMove" -- 452
																				}, function() -- 452
																					heading("delete", (zh and "删除项目" or "Delete project"), 24, span) -- 453
																					PushTextWrapPos(math.min(480, span - 20), function() -- 454
																						TextWrapped(pendingDelete.name) -- 455
																						PushStyleColor("Text", muted, function() -- 456
																							return TextWrapped(pendingDelete.root) -- 456
																						end) -- 456
																						TextWrapped(zh and "整个项目将移至工作目录的 .trash 文件夹。可从该文件夹移回恢复。" or "The entire project will move to .trash in the workspace. Move it back to restore it.") -- 457
																						if deleteError then -- 458
																							return TextColored(Color(0xffff897e), zh and "移动失败，请检查项目路径或文件占用。" or "Move failed. Check the path and open files.") -- 459
																						end -- 458
																					end) -- 454
																					if Button((zh and "取消" or "Cancel"), Vec2(104, 38)) then -- 460
																						pendingDelete = nil -- 461
																						CloseCurrentPopup() -- 462
																						return -- 463
																					end -- 460
																					SameLine() -- 464
																					return PushStyleColor("Button", Color(0xffa83438), function() -- 465
																						return PushStyleColor("ButtonHovered", Color(0xffc14449), function() -- 466
																							return PushStyleColor("ButtonActive", Color(0xff8e3035), function() -- 467
																								if Button((zh and "移至回收站" or "Move to trash"), Vec2(152, 38)) then -- 468
																									if host.trashProject(pendingDelete.root, pendingDelete.game.fileName) then -- 469
																										pendingDelete = nil -- 470
																										return CloseCurrentPopup() -- 471
																									else -- 473
																										deleteError = true -- 473
																									end -- 469
																								end -- 468
																							end) -- 467
																						end) -- 466
																					end) -- 465
																				end) -- 452
																			end) -- 451
																		end) -- 450
																	end) -- 449
																end) -- 448
															end) -- 447
														end) -- 446
													end -- 442
													refresh(games) -- 474
													at(pad - 8, y + 3) -- 475
													local empty = #games == 0 -- 476
													heading("title", (empty and (zh and "新建项目" or "New project") or (zh and "项目工作台" or "Project Workbench")), 30, span) -- 477
													local actions = zh and 456 or 572 -- 478
													local dirWidth = span - actions - (zh and 178 or 282) -- 479
													local stack = dirWidth < 330 -- 480
													if stack then -- 481
														y = y + 44 -- 482
														dirWidth = span -- 483
													end -- 481
													at(pad + (stack and 0 or span - actions - dirWidth - 12), y + 10) -- 484
													local p = GetCursorScreenPos() -- 485
													PushClipRect(p, p + Vec2(dirWidth, 26), true, function() -- 486
														TextColored(muted, (zh and "当前工作目录  " or "Current directory  ") .. host.config.writablePath) -- 487
														if IsItemHovered() then -- 488
															return SetTooltip(host.config.writablePath) -- 488
														end -- 488
													end) -- 486
													if stack then -- 489
														y = y + 40 -- 489
													end -- 489
													at(pad + math.max(0, span - actions), y) -- 490
													if command("external", "FolderOpen", (zh and "打开外部项目" or "External project"), (zh and 144 or 190)) then -- 491
														host.choose(function(result) -- 492
															if result.code == "INVALID_WORKSPACE" then -- 493
																notice = zh and "无效的工作目录" or "Invalid workspace" -- 494
															end -- 493
														end) -- 492
													end -- 491
													if span >= (zh and 300 or 404) then -- 495
														SameLine() -- 496
													else -- 498
														y = y + 52 -- 498
														at(pad, y) -- 499
													end -- 495
													if command("workspace", "FolderOpen", (zh and "进入工作目录" or "Open workspace"), (zh and 144 or 202)) then -- 500
														open(host.config.writablePath) -- 501
													end -- 500
													if span >= actions then -- 502
														SameLine() -- 503
													else -- 505
														y = y + 52 -- 505
														at(pad, y) -- 506
													end -- 502
													local newProject = command("create", "Plus", (zh and "新建项目" or "New project"), (zh and 144 or 156)) -- 507
													local cols = small and 1 or width <= 960 and 2 or 3 -- 508
													local w = math.floor((span + 22) / cols - 22) -- 509
													if empty then -- 510
														for i, name in ipairs(types) do -- 511
															local x, row = gridPosition(i, cols, w + 22, 210) -- 512
															x, row = pad + x, y + 69 + row -- 513
															at(x, row) -- 514
															if Button("##template" .. i, Vec2(w, 188)) then -- 515
																language, newProject = i, true -- 516
															end -- 515
															at(x + 20, row + 84) -- 517
															TextColored(gold, name) -- 518
															at(x + w / 2, row) -- 519
															ImageTexture(covers[({ -- 520
																2, -- 520
																4, -- 520
																5, -- 520
																1, -- 520
																3, -- 520
																2, -- 520
																2, -- 520
																4 -- 520
															})[i]], Vec2(w / 2, 188)) -- 520
														end -- 511
													elseif newProject then -- 521
														language = 1 -- 522
													end -- 510
													if newProject then -- 523
														projectName.text = "" -- 524
														prompt.text = "" -- 525
														useAgent, tutorial = true, false -- 526
														notice = "" -- 527
														OpenPopup("new-project") -- 528
													end -- 523
													createDialog(zh, width, height, newProject) -- 529
													if empty then -- 530
														return -- 530
													end -- 530
													y = y + 69 -- 531
													if resume then -- 532
														at(pad, y) -- 533
														local h = small and 230 or 276 -- 534
														PushStyleColor("ChildBg", dark, function() -- 535
															return BeginChild("resume", Vec2(span, h), { }, { -- 536
																"NoScrollbar", -- 536
																"NoScrollWithMouse" -- 536
															}, function() -- 536
																local x = small and 14 or 38 -- 537
																local left = span * 0.3 -- 538
																cover(resume, left, 0, span - left, h) -- 539
																at(left, 0) -- 540
																ImageTexture(fade.texture, Vec2(span * 0.5, h)) -- 541
																at(x, 32) -- 542
																icon("History", gold) -- 543
																SameLine() -- 544
																TextColored(gold, zh and "继续开发" or "Continue Development") -- 545
																at(x - 10, 66) -- 546
																heading("resume", resume.name, (small and 30 or 40), span * 0.62) -- 547
																at(x, 122) -- 548
																metadata(resume, zh) -- 549
																at(x, h - (small and 64 or 97)) -- 550
																if primary((zh and "打开项目" or "Open project"), (zh and 126 or 154), true) then -- 551
																	open(resume.root) -- 552
																end -- 551
																SameLine() -- 553
																if command("play", "Play", (span >= 400 and (zh and "运行游戏" or "Run game") or nil), (span >= 400 and 122 or 40)) then -- 554
																	play(resume.root) -- 555
																end -- 554
																SameLine() -- 556
																return more(resume, zh, 40) -- 557
															end) -- 536
														end) -- 535
														y = y + (h + 32) -- 558
													end -- 532
													at(pad - 7, y + 6) -- 559
													heading("all", (zh and "所有项目" or "All projects"), 25, span) -- 560
													if small then -- 561
														y = y + 44 -- 561
													end -- 561
													at(pad + math.max(0, span - 404), y) -- 562
													return PushStyleColor("Border", Color(0xff424448), function() -- 563
														return PushStyleVar("FrameBorderSize", 1, function() -- 564
															SetNextItemWidth(math.min(236, span - 168)) -- 565
															InputText("##search", query) -- 566
															if query.text == "" and not IsItemActive() then -- 567
																at(pad + math.max(0, span - 404) + 12, y + 10) -- 568
																icon("Search", muted) -- 569
																SameLine() -- 570
																TextColored(muted, zh and "搜索项目" or "Search projects") -- 571
															end -- 567
															at(pad + span - 156, y) -- 572
															SetNextItemWidth(156) -- 573
															do -- 574
																local changed, index = Combo("##order", order, _anon_func_3(zh)) -- 574
																if changed then -- 574
																	order = index -- 575
																	host.config.workbenchOrder = order -- 576
																end -- 574
															end -- 574
															y = y + 66 -- 577
															if #list == 0 then -- 578
																at(pad, y) -- 579
																TextColored(muted, zh and "没有匹配的项目" or "No matching projects") -- 580
																y = y + 56 -- 581
															end -- 578
															for i, item in ipairs(list) do -- 582
																local x, row = gridPosition(i, cols, w + 22, 270) -- 583
																at(pad + x, y + row) -- 584
																local hover = IsMouseHoveringRect(GetCursorScreenPos(), GetCursorScreenPos() + Vec2(w, 248)) -- 585
																PushStyleColor("ChildBg", panel, function() -- 586
																	return PushStyleVar("FrameBorderSize", 0, function() -- 587
																		return PushStyleColor("Border", (hover and gold or panel), function() -- 588
																			return PushStyleVar("ChildBorderSize", 1, function() -- 589
																				return BeginChild(item.root, Vec2(w, 248), { -- 590
																					"Borders" -- 590
																				}, { -- 590
																					"NoScrollbar", -- 590
																					"NoScrollWithMouse" -- 590
																				}, function() -- 590
																					cover(item, 0, 0, w, 160) -- 591
																					at(11, 177) -- 592
																					p = GetCursorScreenPos() -- 593
																					PushClipRect(p, p + Vec2(w - 104, 65), true, function() -- 594
																						heading(item, item.name, 21, w - 111) -- 595
																						at(18, 210) -- 596
																						return metadata(item, zh) -- 597
																					end) -- 594
																					at(0, 0) -- 598
																					if InvisibleButton("open", Vec2(w, 160)) then -- 599
																						open(item.root) -- 600
																					end -- 599
																					at(0, 160) -- 601
																					if InvisibleButton("name", Vec2(w - 96, 88)) then -- 602
																						open(item.root) -- 603
																					end -- 602
																					if IsItemHovered() then -- 604
																						SetTooltip(item.name) -- 604
																					end -- 604
																					at(w - 84, 186) -- 605
																					if command("play", "Play", nil, 36, 36, nil, (zh and "运行游戏" or "Run game")) then -- 606
																						play(item.root) -- 607
																					end -- 606
																					at(w - 48, 186) -- 608
																					return more(item, zh) -- 609
																				end) -- 590
																			end) -- 589
																		end) -- 588
																	end) -- 587
																end) -- 586
															end -- 582
															at(pad + span - 100, y + math.ceil(#list / cols) * 270) -- 610
															if Button((zh and "刷新" or "Refresh"), Vec2(100, 36)) then -- 611
																host.refresh() -- 612
																lastList = nil -- 613
															end -- 611
														end) -- 564
													end) -- 563
												end) -- 351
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
	end -- 330
end -- 5
