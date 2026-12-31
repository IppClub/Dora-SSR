-- [yue]: Script\Dev\WorkbenchSettings.yue
local _ENV = Dora(Dora.ImGui) -- 1
local require <const> = require -- 2
local Color <const> = Color -- 2
local tostring <const> = tostring -- 2
local Buffer <const> = Buffer -- 2
local math <const> = math -- 2
local type <const> = type -- 2
local PushStyleColor <const> = PushStyleColor -- 2
local Button <const> = Button -- 2
local Vec2 <const> = Vec2 -- 2
local Separator <const> = Separator -- 2
local SetNextItemWidth <const> = SetNextItemWidth -- 2
local Combo <const> = Combo -- 2
local BeginChild <const> = BeginChild -- 2
local ipairs <const> = ipairs -- 2
local SameLine <const> = SameLine -- 2
local GetContentRegionAvail <const> = GetContentRegionAvail -- 2
local SetNextWindowPos <const> = SetNextWindowPos -- 2
local GetCursorScreenPos <const> = GetCursorScreenPos -- 2
local SetNextWindowSize <const> = SetNextWindowSize -- 2
local SetNextWindowBgAlpha <const> = SetNextWindowBgAlpha -- 2
local PushStyleVar <const> = PushStyleVar -- 2
local ShowStats <const> = ShowStats -- 2
local SetCursorPosX <const> = SetCursorPosX -- 2
local GetCursorPosX <const> = GetCursorPosX -- 2
local Text <const> = Text -- 2
local App <const> = App -- 2
local SeparatorText <const> = SeparatorText -- 2
local Checkbox <const> = Checkbox -- 2
local OpenPopup <const> = OpenPopup -- 2
local BeginPopup <const> = BeginPopup -- 2
local MenuItem <const> = MenuItem -- 2
local Size <const> = Size -- 2
local TextColored <const> = TextColored -- 2
local InputText <const> = InputText -- 2
local Columns <const> = Columns -- 2
local NextColumn <const> = NextColumn -- 2
local InputTextMultiline <const> = InputTextMultiline -- 2
local tonumber <const> = tonumber -- 2
local PushID <const> = PushID -- 2
local CloseCurrentPopup <const> = CloseCurrentPopup -- 2
local thread <const> = thread -- 2
return function(host, heading, primary) -- 4
	local presets = require("Agent.Config.ProviderPresets").LLM_PROVIDER_PRESETS -- 5
	local names -- 6
	do -- 6
		local _accum_0 = { } -- 6
		local _len_0 = 1 -- 6
		for _index_0 = 1, #presets do -- 6
			local p = presets[_index_0] -- 6
			_accum_0[_len_0] = p.name -- 6
			_len_0 = _len_0 + 1 -- 6
		end -- 6
		names = _accum_0 -- 6
	end -- 6
	local gold, muted = Color(0xffffce67), Color(0xffaeb4bf) -- 7
	local section, tab, selected = 1, 1, 1 -- 8
	local rows, draft, editing, advanced, pending -- 9
	local message = "" -- 10
	local clear -- 11
	clear = function() -- 11
		rows, draft, pending = nil, nil, nil -- 12
		message = "" -- 13
	end -- 11
	local buf -- 14
	buf = function(s) -- 14
		s = tostring(s or "") -- 15
		local b = Buffer(math.max(4096, #s + 256)) -- 16
		b.text = s -- 17
		return b -- 18
	end -- 14
	local start -- 19
	start = function(item) -- 19
		editing = type(item.id) == "number" and item.id or nil -- 20
		advanced = editing ~= nil -- 21
		draft = { } -- 22
		local _list_0 = { -- 23
			"name", -- 23
			"model", -- 23
			"url", -- 23
			"key", -- 23
			"reasoningEffort", -- 23
			"customOptions", -- 23
			"executable" -- 23
		} -- 23
		for _index_0 = 1, #_list_0 do -- 23
			local k = _list_0[_index_0] -- 23
			draft[k] = buf(item[k]) -- 24
		end -- 23
		draft.contextWindow = buf(item.contextWindow or 64000) -- 25
		draft.temperature = buf(item.temperature or 0.1) -- 26
		draft.maxTokens = buf(item.maxTokens or 64000) -- 27
		draft.provider = item.provider -- 28
		draft.extraArgs = item.extraArgs -- 29
		message = "" -- 30
	end -- 19
	local choice -- 31
	choice = function(name, active, w) -- 31
		local click = false -- 32
		PushStyleColor("Button", (active and Color(0xff453522) or Color(0xff202224)), function() -- 33
			return PushStyleColor("Text", (active and gold or Color(0xffededed)), function() -- 34
				click = Button(name, Vec2(w, 40)) -- 35
			end) -- 34
		end) -- 33
		return click -- 36
	end -- 31
	return function(server, zh, width, configure) -- 37
		if configure == nil then -- 37
			configure = false -- 37
		end -- 37
		if configure then -- 38
			section = 2 -- 39
			return -- 40
		end -- 38
		local tr -- 41
		tr = function(cn, en) -- 41
			return zh and cn or en -- 41
		end -- 41
		local labels -- 42
		if zh then -- 42
			labels = { -- 42
				"通用", -- 42
				"Agent 配置", -- 42
				"Agent 存储", -- 42
				"引擎状态", -- 42
				"关于" -- 42
			} -- 42
		else -- 42
			labels = { -- 42
				"General", -- 42
				"Agent settings", -- 42
				"Agent storage", -- 42
				"Engine stats", -- 42
				"About" -- 42
			} -- 42
		end -- 42
		heading("settings", tr("设置", "Settings"), 27, width) -- 43
		Separator() -- 44
		local nav = math.min(184, width * 0.23) -- 45
		if width < 620 then -- 46
			SetNextItemWidth(-1) -- 47
			local changed, index = Combo("##section", section, labels) -- 48
			if changed then -- 48
				section = index -- 49
				clear() -- 50
			end -- 48
		else -- 52
			BeginChild("nav", Vec2(nav, 0), function() -- 52
				for i, label in ipairs(labels) do -- 53
					if choice(label, section == i, -1) then -- 54
						section = i -- 55
						clear() -- 56
					end -- 54
				end -- 53
			end) -- 52
			SameLine() -- 57
		end -- 46
		local flags = section == 4 and { -- 58
			"NoScrollbar", -- 58
			"NoScrollWithMouse" -- 58
		} or { } -- 58
		return BeginChild("details-" .. section, Vec2.zero, { }, flags, function() -- 59
			local w = GetContentRegionAvail().x -- 60
			if width >= 620 then -- 61
				heading("section", labels[section], 22, w) -- 61
			end -- 61
			if section == 4 then -- 62
				SetNextWindowPos(GetCursorScreenPos()) -- 64
				SetNextWindowSize(GetContentRegionAvail()) -- 65
				SetNextWindowBgAlpha(1) -- 66
				PushStyleVar("WindowPadding", Vec2(16, 14), function() -- 67
					return PushStyleVar("WindowRounding", 8, function() -- 68
						return PushStyleVar("FramePadding", Vec2(10, 7), function() -- 69
							return PushStyleVar("ItemSpacing", Vec2(10, 8), function() -- 70
								return PushStyleColor("WindowBg", Color(0xff1a1b1d), function() -- 71
									return PushStyleColor("Header", Color(0xff27292c), function() -- 72
										return PushStyleColor("HeaderHovered", Color(0xff3a3832), function() -- 73
											return PushStyleColor("HeaderActive", Color(0xff453522), function() -- 74
												ShowStats(true, { -- 75
													"NoTitleBar", -- 75
													"NoMove", -- 75
													"NoResize", -- 75
													"NoSavedSettings" -- 75
												}, host.settings) -- 75
												return -- 76
											end) -- 74
										end) -- 73
									end) -- 72
								end) -- 71
							end) -- 70
						end) -- 69
					end) -- 68
				end) -- 67
			end -- 62
			if section == 1 then -- 77
				local right -- 78
				right = function(size) -- 78
					SameLine() -- 79
					return SetCursorPosX(math.max(GetCursorPosX(), w - size - 8)) -- 80
				end -- 78
				Text(tr("语言", "Language")) -- 81
				right(165) -- 82
				SetNextItemWidth(165) -- 83
				do -- 84
					local changed, i = Combo("##lang", (zh and 1 or 2), { -- 84
						"简体中文", -- 84
						"English" -- 84
					}) -- 84
					if changed then -- 84
						App.locale = i == 1 and "zh-Hans" or "en" -- 85
					end -- 84
				end -- 84
				host.settings("workspace") -- 86
				SeparatorText(tr("原生窗口", "Window")) -- 87
				Text(tr("窗口置顶", "Always on top")) -- 88
				right(42) -- 89
				do -- 90
					local changed, on = Checkbox("##top", App.alwaysOnTop) -- 90
					if changed then -- 90
						App.alwaysOnTop = on -- 91
						host.config.alwaysOnTop = on -- 92
					end -- 90
				end -- 90
				Separator() -- 93
				Text(tr("全屏", "Full screen")) -- 94
				right(42) -- 95
				do -- 96
					local changed, on = Checkbox("##full", App.fullScreen) -- 96
					if changed then -- 96
						App.fullScreen = on -- 97
					end -- 96
				end -- 96
				Separator() -- 98
				Text(tr("窗口大小", "Window size")) -- 99
				right(165) -- 100
				if Button(tostring(math.floor(App.visualSize.width)) .. " × " .. tostring(math.floor(App.visualSize.height)), Vec2(165, 40)) then -- 101
					OpenPopup("sizes") -- 102
				end -- 101
				BeginPopup("sizes", function() -- 103
					local _list_0 = { -- 104
						{ -- 104
							640, -- 104
							480 -- 104
						}, -- 104
						{ -- 104
							720, -- 104
							480 -- 104
						}, -- 104
						{ -- 104
							1280, -- 104
							720 -- 104
						}, -- 104
						{ -- 104
							1920, -- 104
							1080 -- 104
						}, -- 104
						{ -- 104
							2560, -- 104
							1440 -- 104
						}, -- 104
						{ -- 104
							4096, -- 104
							2160 -- 104
						} -- 104
					} -- 104
					for _index_0 = 1, #_list_0 do -- 104
						local _des_0 = _list_0[_index_0] -- 104
						local x, y = _des_0[1], _des_0[2] -- 104
						if MenuItem(tostring(x) .. " × " .. tostring(y)) then -- 105
							local ratio = App.winSize.width / App.visualSize.width -- 106
							App.winSize = Size(x * ratio, y * ratio) -- 107
						end -- 105
					end -- 104
				end) -- 103
				return -- 108
			end -- 77
			if section == 3 then -- 109
				host.settings("storage") -- 110
				return -- 111
			end -- 109
			if section == 5 then -- 112
				Text("Dora SSR  " .. App.version) -- 113
				host.settings("about") -- 114
				return -- 115
			end -- 112
			for i, label in ipairs({ -- 116
				tr("大模型 API", "Model API"), -- 116
				tr("本地 Agent", "Local Agent") -- 116
			}) do -- 116
				if i == 2 then -- 117
					SameLine() -- 117
				end -- 117
				if choice(label, tab == i, 130) then -- 118
					tab = i -- 119
					clear() -- 120
				end -- 118
			end -- 116
			local api, agent = server.llm, server.localAgent -- 121
			if draft then -- 122
				SeparatorText(editing and tr("编辑配置", "Edit configuration") or tr("新建配置", "New configuration")) -- 123
				local field -- 124
				field = function(key, label) -- 124
					TextColored(muted, label) -- 125
					SetNextItemWidth(-1) -- 126
					return InputText("##" .. key, draft[key], (key == "key" and { -- 127
						"Password" -- 127
					} or { })) -- 127
				end -- 124
				if tab == 1 then -- 128
					if not editing then -- 129
						if choice(tr("简洁模式", "Simple"), not advanced, 124) then -- 130
							advanced = false -- 131
						end -- 130
						SameLine() -- 132
						if choice(tr("开发者模式", "Developer"), advanced, 124) then -- 133
							advanced = true -- 134
						end -- 133
					end -- 129
					if advanced then -- 135
						field("name", tr("名称", "Name")) -- 136
						field("url", "URL") -- 137
					else -- 139
						SetNextItemWidth(-1) -- 139
						local changed, index = Combo("##provider", selected, names) -- 140
						if changed then -- 140
							selected = index -- 141
							start(presets[index]) -- 142
						end -- 140
					end -- 135
					field("model", tr("模型", "Model")) -- 143
					field("key", "API Key") -- 144
					if advanced then -- 145
						Columns((w > 550 and 3 or 1), false) -- 146
						local _list_0 = { -- 147
							{ -- 147
								"contextWindow", -- 147
								tr("上下文窗口", "Context") -- 147
							}, -- 147
							{ -- 147
								"temperature", -- 147
								tr("温度", "Temperature") -- 147
							}, -- 147
							{ -- 147
								"maxTokens", -- 147
								"Max tokens" -- 147
							} -- 147
						} -- 147
						for _index_0 = 1, #_list_0 do -- 147
							local _des_0 = _list_0[_index_0] -- 147
							local key, label = _des_0[1], _des_0[2] -- 147
							field(key, label) -- 148
							NextColumn() -- 149
						end -- 147
						Columns(1, false) -- 150
						field("reasoningEffort", tr("推理强度", "Reasoning effort")) -- 151
						TextColored(muted, tr("自定义选项 (JSON)", "Custom options (JSON)")) -- 152
						InputTextMultiline("##options", draft.customOptions, Vec2(-1, 80)) -- 153
					end -- 145
				else -- 155
					field("name", tr("名称", "Name")) -- 155
					field("executable", tr("可执行文件", "Executable")) -- 156
				end -- 128
				if Button(tr("取消", "Cancel")) then -- 157
					clear() -- 158
					return -- 159
				end -- 157
				SameLine() -- 160
				if primary(tr("保存", "Save"), 100) then -- 161
					local body = { -- 162
						id = editing, -- 162
						name = draft.name.text -- 162
					} -- 162
					local result -- 163
					if tab == 1 then -- 164
						local _list_0 = { -- 165
							"url", -- 165
							"model", -- 165
							"key", -- 165
							"reasoningEffort", -- 165
							"customOptions" -- 165
						} -- 165
						for _index_0 = 1, #_list_0 do -- 165
							local k = _list_0[_index_0] -- 165
							body[k] = draft[k].text -- 166
						end -- 165
						local _list_1 = { -- 167
							"contextWindow", -- 167
							"temperature", -- 167
							"maxTokens" -- 167
						} -- 167
						for _index_0 = 1, #_list_1 do -- 167
							local k = _list_1[_index_0] -- 167
							body[k] = tonumber(draft[k].text) -- 168
						end -- 167
						if body.url == "" or body.model == "" or body.key == "" or not (body.temperature and body.maxTokens and body.contextWindow) then -- 169
							message = tr("请检查模型配置", "Check the model settings") -- 170
						else -- 172
							local save = editing and api.update or api.create -- 172
							result = save({ -- 173
								body = body -- 173
							}) -- 173
						end -- 169
					else -- 175
						body.provider, body.executable, body.extraArgs = draft.provider, draft.executable.text, draft.extraArgs -- 175
						result = agent.saveConfig(body) -- 176
					end -- 164
					if result then -- 177
						if result.success then -- 178
							clear() -- 179
						else -- 181
							message = result.message or tr("保存失败", "Save failed") -- 181
						end -- 178
					end -- 177
				end -- 161
			else -- 183
				if tab == 1 then -- 183
					rows = rows or (api.list().items or { }) -- 184
					if primary(tr("+ 新建", "+ New"), 110) then -- 185
						start(presets[selected]) -- 186
					end -- 185
				else -- 188
					rows = rows or agent.listConfigs() -- 188
					local _list_0 = { -- 189
						{ -- 189
							"opencode", -- 189
							"OpenCode", -- 189
							"opencode" -- 189
						}, -- 189
						{ -- 189
							"codex", -- 189
							"Codex", -- 189
							"codex" -- 189
						}, -- 189
						{ -- 189
							"zcode", -- 189
							"ZCode", -- 189
							"zcode" -- 189
						}, -- 189
						{ -- 189
							"claude-code", -- 189
							"Claude Code", -- 189
							"claude" -- 189
						} -- 189
					} -- 189
					for _index_0 = 1, #_list_0 do -- 189
						local _des_0 = _list_0[_index_0] -- 189
						local provider, name, exe = _des_0[1], _des_0[2], _des_0[3] -- 189
						if Button(name, Vec2(-1, 42)) then -- 190
							start({ -- 191
								provider = provider, -- 191
								name = name, -- 191
								executable = exe -- 191
							}) -- 191
						end -- 190
					end -- 189
				end -- 183
				for _index_0 = 1, #rows do -- 192
					local item = rows[_index_0] -- 192
					PushID(tostring(item.id), function() -- 193
						Separator() -- 194
						Text(item.name) -- 195
						TextColored(muted, item.model or item.executable) -- 196
						if Button(tr("编辑", "Edit")) then -- 197
							start(item) -- 198
						end -- 197
						SameLine() -- 199
						if Button(tr("删除", "Delete")) then -- 200
							pending = item.id -- 201
							OpenPopup("remove") -- 202
						end -- 200
						BeginPopup("remove", function() -- 203
							Text(tr("确认删除此配置？", "Delete this configuration?")) -- 204
							if Button(tr("确认", "Confirm")) then -- 205
								local result -- 206
								if tab == 1 then -- 206
									result = api.delete({ -- 206
										body = { -- 206
											id = pending -- 206
										} -- 206
									}) -- 206
								else -- 206
									result = agent.deleteConfig(pending) -- 206
								end -- 206
								if result.success then -- 207
									clear() -- 208
								else -- 210
									message = result.message or tr("删除失败", "Delete failed") -- 210
								end -- 207
								return CloseCurrentPopup() -- 211
							end -- 205
						end) -- 203
						if tab == 2 then -- 212
							SameLine() -- 213
							if Button(tr("验证", "Verify")) then -- 214
								return thread(function() -- 215
									local result = agent.verifyConfig(item.id) -- 216
									message = result.message or (result.success and "OK" or "Failed") -- 217
									rows = nil -- 218
								end) -- 215
							end -- 214
						end -- 212
					end) -- 193
				end -- 192
			end -- 122
			if message ~= "" then -- 219
				return TextColored(gold, message) -- 219
			end -- 219
		end) -- 59
	end -- 37
end -- 4
