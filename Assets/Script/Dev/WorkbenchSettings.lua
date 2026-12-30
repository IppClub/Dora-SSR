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
				"关于" -- 42
			} -- 42
		else -- 42
			labels = { -- 42
				"General", -- 42
				"Agent settings", -- 42
				"Agent storage", -- 42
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
		return BeginChild("details", Vec2.zero, function() -- 58
			local w = GetContentRegionAvail().x -- 59
			heading("section", labels[section], 22, w) -- 60
			if section == 1 then -- 61
				local right -- 62
				right = function(size) -- 62
					SameLine() -- 63
					return SetCursorPosX(math.max(GetCursorPosX(), w - size - 8)) -- 64
				end -- 62
				Text(tr("语言", "Language")) -- 65
				right(165) -- 66
				SetNextItemWidth(165) -- 67
				do -- 68
					local changed, i = Combo("##lang", (zh and 1 or 2), { -- 68
						"简体中文", -- 68
						"English" -- 68
					}) -- 68
					if changed then -- 68
						App.locale = i == 1 and "zh-Hans" or "en" -- 69
					end -- 68
				end -- 68
				host.settings("workspace") -- 70
				SeparatorText(tr("原生窗口", "Window")) -- 71
				Text(tr("窗口置顶", "Always on top")) -- 72
				right(42) -- 73
				do -- 74
					local changed, on = Checkbox("##top", App.alwaysOnTop) -- 74
					if changed then -- 74
						App.alwaysOnTop = on -- 75
						host.config.alwaysOnTop = on -- 76
					end -- 74
				end -- 74
				Separator() -- 77
				Text(tr("全屏", "Full screen")) -- 78
				right(42) -- 79
				do -- 80
					local changed, on = Checkbox("##full", App.fullScreen) -- 80
					if changed then -- 80
						App.fullScreen = on -- 81
					end -- 80
				end -- 80
				Separator() -- 82
				Text(tr("窗口大小", "Window size")) -- 83
				right(165) -- 84
				if Button(tostring(math.floor(App.visualSize.width)) .. " × " .. tostring(math.floor(App.visualSize.height)), Vec2(165, 40)) then -- 85
					OpenPopup("sizes") -- 86
				end -- 85
				BeginPopup("sizes", function() -- 87
					local _list_0 = { -- 88
						{ -- 88
							640, -- 88
							480 -- 88
						}, -- 88
						{ -- 88
							720, -- 88
							480 -- 88
						}, -- 88
						{ -- 88
							1280, -- 88
							720 -- 88
						}, -- 88
						{ -- 88
							1920, -- 88
							1080 -- 88
						}, -- 88
						{ -- 88
							2560, -- 88
							1440 -- 88
						}, -- 88
						{ -- 88
							4096, -- 88
							2160 -- 88
						} -- 88
					} -- 88
					for _index_0 = 1, #_list_0 do -- 88
						local _des_0 = _list_0[_index_0] -- 88
						local x, y = _des_0[1], _des_0[2] -- 88
						if MenuItem(tostring(x) .. " × " .. tostring(y)) then -- 89
							local ratio = App.winSize.width / App.visualSize.width -- 90
							App.winSize = Size(x * ratio, y * ratio) -- 91
						end -- 89
					end -- 88
				end) -- 87
				return -- 92
			end -- 61
			if section == 3 then -- 93
				host.settings("storage") -- 94
				return -- 95
			end -- 93
			if section == 4 then -- 96
				Text("Dora SSR  " .. App.version) -- 97
				host.settings("about") -- 98
				return -- 99
			end -- 96
			for i, label in ipairs({ -- 100
				tr("大模型 API", "Model API"), -- 100
				tr("本地 Agent", "Local Agent") -- 100
			}) do -- 100
				if i == 2 then -- 101
					SameLine() -- 101
				end -- 101
				if choice(label, tab == i, 130) then -- 102
					tab = i -- 103
					clear() -- 104
				end -- 102
			end -- 100
			local api, agent = server.llm, server.localAgent -- 105
			if draft then -- 106
				SeparatorText(editing and tr("编辑配置", "Edit configuration") or tr("新建配置", "New configuration")) -- 107
				local field -- 108
				field = function(key, label) -- 108
					TextColored(muted, label) -- 109
					SetNextItemWidth(-1) -- 110
					return InputText("##" .. key, draft[key], (key == "key" and { -- 111
						"Password" -- 111
					} or { })) -- 111
				end -- 108
				if tab == 1 then -- 112
					if not editing then -- 113
						if choice(tr("简洁模式", "Simple"), not advanced, 124) then -- 114
							advanced = false -- 115
						end -- 114
						SameLine() -- 116
						if choice(tr("开发者模式", "Developer"), advanced, 124) then -- 117
							advanced = true -- 118
						end -- 117
					end -- 113
					if advanced then -- 119
						field("name", tr("名称", "Name")) -- 120
						field("url", "URL") -- 121
					else -- 123
						SetNextItemWidth(-1) -- 123
						local changed, index = Combo("##provider", selected, names) -- 124
						if changed then -- 124
							selected = index -- 125
							start(presets[index]) -- 126
						end -- 124
					end -- 119
					field("model", tr("模型", "Model")) -- 127
					field("key", "API Key") -- 128
					if advanced then -- 129
						Columns((w > 550 and 3 or 1), false) -- 130
						local _list_0 = { -- 131
							{ -- 131
								"contextWindow", -- 131
								tr("上下文窗口", "Context") -- 131
							}, -- 131
							{ -- 131
								"temperature", -- 131
								tr("温度", "Temperature") -- 131
							}, -- 131
							{ -- 131
								"maxTokens", -- 131
								"Max tokens" -- 131
							} -- 131
						} -- 131
						for _index_0 = 1, #_list_0 do -- 131
							local _des_0 = _list_0[_index_0] -- 131
							local key, label = _des_0[1], _des_0[2] -- 131
							field(key, label) -- 132
							NextColumn() -- 133
						end -- 131
						Columns(1, false) -- 134
						field("reasoningEffort", tr("推理强度", "Reasoning effort")) -- 135
						TextColored(muted, tr("自定义选项 (JSON)", "Custom options (JSON)")) -- 136
						InputTextMultiline("##options", draft.customOptions, Vec2(-1, 80)) -- 137
					end -- 129
				else -- 139
					field("name", tr("名称", "Name")) -- 139
					field("executable", tr("可执行文件", "Executable")) -- 140
				end -- 112
				if Button(tr("取消", "Cancel")) then -- 141
					clear() -- 142
					return -- 143
				end -- 141
				SameLine() -- 144
				if primary(tr("保存", "Save"), 100) then -- 145
					local body = { -- 146
						id = editing, -- 146
						name = draft.name.text -- 146
					} -- 146
					local result -- 147
					if tab == 1 then -- 148
						local _list_0 = { -- 149
							"url", -- 149
							"model", -- 149
							"key", -- 149
							"reasoningEffort", -- 149
							"customOptions" -- 149
						} -- 149
						for _index_0 = 1, #_list_0 do -- 149
							local k = _list_0[_index_0] -- 149
							body[k] = draft[k].text -- 150
						end -- 149
						local _list_1 = { -- 151
							"contextWindow", -- 151
							"temperature", -- 151
							"maxTokens" -- 151
						} -- 151
						for _index_0 = 1, #_list_1 do -- 151
							local k = _list_1[_index_0] -- 151
							body[k] = tonumber(draft[k].text) -- 152
						end -- 151
						if body.url == "" or body.model == "" or body.key == "" or not (body.temperature and body.maxTokens and body.contextWindow) then -- 153
							message = tr("请检查模型配置", "Check the model settings") -- 154
						else -- 156
							local save = editing and api.update or api.create -- 156
							result = save({ -- 157
								body = body -- 157
							}) -- 157
						end -- 153
					else -- 159
						body.provider, body.executable, body.extraArgs = draft.provider, draft.executable.text, draft.extraArgs -- 159
						result = agent.saveConfig(body) -- 160
					end -- 148
					if result then -- 161
						if result.success then -- 162
							clear() -- 163
						else -- 165
							message = result.message or tr("保存失败", "Save failed") -- 165
						end -- 162
					end -- 161
				end -- 145
			else -- 167
				if tab == 1 then -- 167
					rows = rows or (api.list().items or { }) -- 168
					if primary(tr("+ 新建", "+ New"), 110) then -- 169
						start(presets[selected]) -- 170
					end -- 169
				else -- 172
					rows = rows or agent.listConfigs() -- 172
					local _list_0 = { -- 173
						{ -- 173
							"opencode", -- 173
							"OpenCode", -- 173
							"opencode" -- 173
						}, -- 173
						{ -- 173
							"codex", -- 173
							"Codex", -- 173
							"codex" -- 173
						}, -- 173
						{ -- 173
							"zcode", -- 173
							"ZCode", -- 173
							"zcode" -- 173
						}, -- 173
						{ -- 173
							"claude-code", -- 173
							"Claude Code", -- 173
							"claude" -- 173
						} -- 173
					} -- 173
					for _index_0 = 1, #_list_0 do -- 173
						local _des_0 = _list_0[_index_0] -- 173
						local provider, name, exe = _des_0[1], _des_0[2], _des_0[3] -- 173
						if Button(name, Vec2(-1, 42)) then -- 174
							start({ -- 175
								provider = provider, -- 175
								name = name, -- 175
								executable = exe -- 175
							}) -- 175
						end -- 174
					end -- 173
				end -- 167
				for _index_0 = 1, #rows do -- 176
					local item = rows[_index_0] -- 176
					PushID(tostring(item.id), function() -- 177
						Separator() -- 178
						Text(item.name) -- 179
						TextColored(muted, item.model or item.executable) -- 180
						if Button(tr("编辑", "Edit")) then -- 181
							start(item) -- 182
						end -- 181
						SameLine() -- 183
						if Button(tr("删除", "Delete")) then -- 184
							pending = item.id -- 185
							OpenPopup("remove") -- 186
						end -- 184
						BeginPopup("remove", function() -- 187
							Text(tr("确认删除此配置？", "Delete this configuration?")) -- 188
							if Button(tr("确认", "Confirm")) then -- 189
								local result -- 190
								if tab == 1 then -- 190
									result = api.delete({ -- 190
										body = { -- 190
											id = pending -- 190
										} -- 190
									}) -- 190
								else -- 190
									result = agent.deleteConfig(pending) -- 190
								end -- 190
								if result.success then -- 191
									clear() -- 192
								else -- 194
									message = result.message or tr("删除失败", "Delete failed") -- 194
								end -- 191
								return CloseCurrentPopup() -- 195
							end -- 189
						end) -- 187
						if tab == 2 then -- 196
							SameLine() -- 197
							if Button(tr("验证", "Verify")) then -- 198
								return thread(function() -- 199
									local result = agent.verifyConfig(item.id) -- 200
									message = result.message or (result.success and "OK" or "Failed") -- 201
									rows = nil -- 202
								end) -- 199
							end -- 198
						end -- 196
					end) -- 177
				end -- 176
			end -- 106
			if message ~= "" then -- 203
				return TextColored(gold, message) -- 203
			end -- 203
		end) -- 58
	end -- 37
end -- 4
