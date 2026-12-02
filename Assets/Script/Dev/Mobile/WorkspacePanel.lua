-- [tsx]: WorkspacePanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayReverse = ____lualib.__TS__ArrayReverse -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach -- 1
local ____exports = {} -- 1
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 1
local attachGamepad = ____Gamepad.attachGamepad -- 1
local ____Build = require("Agent.Tool.Build") -- 2
local build = ____Build.build -- 2
local ____Visual = require("Dev.Mobile.Visual") -- 3
local GoIcon = ____Visual.GoIcon -- 3
local ____Motion = require("Dev.Mobile.Motion") -- 4
local pressFeedback = ____Motion.pressFeedback -- 4
local ____DoraX = require("DoraX") -- 5
local React = ____DoraX.React -- 5
local toNode = ____DoraX.toNode -- 5
local ____Dora = require("Dora") -- 6
local App = ____Dora.App -- 7
local Color3 = ____Dora.Color3 -- 8
local Content = ____Dora.Content -- 9
local HttpServer = ____Dora.HttpServer -- 10
local Director = ____Dora.Director -- 11
local Ease = ____Dora.Ease -- 12
local Label = ____Dora.Label -- 13
local Move = ____Dora.Move -- 14
local Node = ____Dora.Node -- 15
local Path = ____Dora.Path -- 16
local Vec2 = ____Dora.Vec2 -- 19
local sleep = ____Dora.sleep -- 20
local thread = ____Dora.thread -- 21
local Spawn = ____Dora.Spawn -- 22
local Opacity = ____Dora.Opacity -- 23
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 25
local ____Checkpoint = require("Agent.Tool.Checkpoint") -- 27
local applyFileChanges = ____Checkpoint.applyFileChanges -- 27
local createTask = ____Checkpoint.createTask -- 27
local reviewAppliedTaskChanges = ____Checkpoint.reviewAppliedTaskChanges -- 27
local restoreReviewedTaskChanges = ____Checkpoint.restoreReviewedTaskChanges -- 27
local setTaskStatus = ____Checkpoint.setTaskStatus -- 27
local ____Workspace = require("Agent.Tool.Workspace") -- 28
local resolveWorkspaceFilePath = ____Workspace.resolveWorkspaceFilePath -- 28
local ____Controls = require("Dev.Mobile.Controls") -- 29
local MobileButton = ____Controls.MobileButton -- 29
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 29
local ____Visual = require("Dev.Mobile.Visual") -- 30
local SceneSurface = ____Visual.SceneSurface -- 30
local ____TextInput = require("Dev.Mobile.TextInput") -- 31
local createTextInput = ____TextInput.createTextInput -- 31
local ____ProjectPresentation = require("Dev.Mobile.ProjectPresentation") -- 32
local saveProjectDisplayName = ____ProjectPresentation.saveProjectDisplayName -- 32
local ____Theme = require("Dev.Mobile.Theme") -- 33
local goTheme = ____Theme.goTheme -- 33
local function needsBuild(path) -- 43
	local ext = Path:getExt(path) -- 44
	local declaration = (ext == "ts" or ext == "tsx") and Path:getExt(Path:getName(path)) == "d" -- 45
	return not declaration and __TS__ArrayIndexOf({ -- 46
		"ts", -- 46
		"tsx", -- 46
		"lua", -- 46
		"yue", -- 46
		"tl", -- 46
		"xml", -- 46
		"yarn" -- 46
	}, ext) >= 0 -- 46
end -- 43
local function recentLogLines() -- 50
	local folder = Path(Content.writablePath, ".download") -- 51
	Content:mkdir(folder) -- 52
	local file = Path(folder, "go-runtime-log.tmp") -- 53
	if not App:saveLog(file) then -- 53
		return nil -- 54
	end -- 54
	local raw = Content:load(file) -- 55
	Content:remove(file) -- 56
	local ____end = string.len(raw) -- 57
	if string.sub(raw, ____end, ____end) == "\n" then -- 57
		____end = ____end - 1 -- 58
	end -- 58
	local lines = {} -- 59
	local stop = ____end -- 60
	do -- 60
		local i = ____end -- 61
		while i >= 0 and #lines < 100 do -- 61
			if i == 0 or string.byte(raw, i) == 10 then -- 61
				if ____end > 0 then -- 61
					lines[#lines + 1] = string.sub( -- 63
						raw, -- 63
						i + 1, -- 63
						string.sub(raw, stop, stop) == "\r" and stop - 1 or stop -- 63
					) -- 63
				end -- 63
				stop = i - 1 -- 64
			end -- 64
			i = i - 1 -- 61
		end -- 61
	end -- 61
	return __TS__ArrayReverse(lines) -- 67
end -- 50
function ____exports.startWorkspacePanel(options) -- 71
	local render -- 71
	local host = Node() -- 83
	host.tag = "go-workspace-panel" -- 84
	host.scaleX = App.devicePixelRatio -- 85
	host.scaleY = App.devicePixelRatio -- 86
	host:addTo(Director.systemUI, 2000) -- 87
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 88
	local panel = options.panel -- 89
	local path = "" -- 90
	local draft = options.panel == "rename" and options.entry.title or "" -- 91
	local notice = "" -- 92
	local disposed = false -- 93
	local closing = false -- 94
	local saving = false -- 95
	local conflict = false -- 96
	local scrollContent -- 97
	local reviewedChanges -- 98
	local function busy() -- 99
		return saving or options.isBusy() or HttpServer.wsConnectionCount > 0 -- 99
	end -- 99
	local ____options_state_0 = options.state -- 100
	local drafts = ____options_state_0.drafts -- 100
	local bases = ____options_state_0.bases -- 100
	local function makeEditor() -- 101
		return createTextInput({ -- 101
			fontSize = 13, -- 102
			fontName = panel == "rename" and goTheme.font or goTheme.monoFont, -- 103
			singleLine = panel == "rename", -- 104
			getText = function() return draft end, -- 105
			setText = function(text) -- 106
				draft = text -- 107
				if panel == "code" then -- 107
					drafts[path] = text -- 108
				end -- 108
			end, -- 106
			getPlaceholder = function() return "" end, -- 110
			isEnabled = function() return not disposed and not closing and not busy() and host.visible end -- 111
		}) -- 111
	end -- 101
	local editor = makeEditor() -- 113
	local function close() -- 114
		if closing or disposed or saving then -- 114
			return -- 115
		end -- 115
		closing = true -- 116
		editor.blur() -- 117
		host:stopAllActions() -- 118
		host:perform(Spawn( -- 119
			Opacity(0.18, host.opacity, 0), -- 121
			Move( -- 122
				App.reducedMotion and 0 or 0.18, -- 122
				host.position, -- 122
				App.reducedMotion and Vec2.zero or Vec2(0, -36), -- 122
				Ease.OutCubic -- 122
			) -- 122
		)) -- 122
		thread(function() -- 125
			sleep(App.reducedMotion and 0 or 0.18) -- 126
			if not disposed then -- 126
				host:removeFromParent(true) -- 128
				options.onClose() -- 129
			end -- 129
		end) -- 125
	end -- 114
	local function switchTo(next) -- 133
		editor.blur() -- 134
		editor.unmount() -- 135
		panel = next -- 136
		editor = makeEditor() -- 137
		notice = "" -- 138
		conflict = false -- 139
		render() -- 140
	end -- 133
	local function agentTaskId() -- 142
		local detail = options.getDetail() -- 143
		return detail.success and (detail.session.currentTaskId or 0) or 0 -- 144
	end -- 142
	local function taskId() -- 146
		return options.state.manualTaskId > 0 and agentTaskId() == options.state.agentTaskAtEdit and options.state.manualTaskId or agentTaskId() -- 147
	end -- 146
	local workspace = options.entry.workDir or "" -- 148
	local function checkBuild(target) -- 149
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 149
			local result -- 150
			local ____try = __TS__AsyncAwaiter(function() -- 150
				result = __TS__Await(build({ -- 152
					workDir = workspace, -- 152
					path = target, -- 152
					isCancelled = function() return disposed end -- 152
				})) -- 152
			end) -- 152
			____try = ____try.catch( -- 152
				____try, -- 152
				function(____, e) -- 152
					return __TS__AsyncAwaiter(function() -- 152
						result = { -- 154
							success = false, -- 154
							message = tostring(e) -- 154
						} -- 154
					end) -- 154
				end -- 154
			) -- 154
			__TS__Await(____try) -- 151
			if not disposed then -- 151
				if not result.success then -- 151
					options.state.failedBuilds[target] = true -- 157
				elseif target == "." then -- 157
					options.state.failedBuilds = {} -- 158
				else -- 158
					__TS__Delete(options.state.failedBuilds, target) -- 159
				end -- 159
			end -- 159
			return ____awaiter_resolve(nil, result) -- 159
		end) -- 159
	end -- 149
	local function save() -- 163
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 163
			if busy() or editor.isComposing() then -- 163
				return ____awaiter_resolve(nil) -- 163
			end -- 163
			if panel == "rename" then -- 163
				local title = (string.match((string.gsub(draft, "[%c]+", " ")), "^%s*(.-)%s*$")) or "" -- 166
				if title == "" then -- 166
					notice = zh and "请输入项目名称" or "Enter a project name" -- 168
					render() -- 169
					return ____awaiter_resolve(nil) -- 169
				end -- 169
				if workspace == "" or saveProjectDisplayName(workspace, title) then -- 169
					options.entry.title = title -- 173
					options.onChanged() -- 174
					if options.panel == "rename" then -- 174
						close() -- 175
					else -- 175
						switchTo("settings") -- 176
					end -- 176
				else -- 176
					notice = zh and "保存名称失败" or "Could not save name" -- 178
					render() -- 179
				end -- 179
				return ____awaiter_resolve(nil) -- 179
			end -- 179
			local fullPath = resolveWorkspaceFilePath(workspace, path) -- 183
			if not fullPath then -- 183
				return ____awaiter_resolve(nil) -- 183
			end -- 183
			if Content:load(fullPath) ~= bases[path] then -- 183
				conflict = true -- 186
				notice = zh and "磁盘文件已更新。保留草稿，或载入磁盘版本。" or "File changed. Keep this draft or reload from disk." -- 187
				render() -- 188
				return ____awaiter_resolve(nil) -- 188
			end -- 188
			local created = createTask(zh and "手动编辑项目文件" or "Edit project file") -- 191
			if not created.success then -- 191
				notice = created.message -- 193
				render() -- 194
				return ____awaiter_resolve(nil) -- 194
			end -- 194
			local result = applyFileChanges(created.taskId, workspace, {{path = path, op = "write", content = draft}}, {summary = "Go editor"}) -- 197
			setTaskStatus(created.taskId, result.success and "DONE" or "FAILED") -- 198
			if not result.success then -- 198
				notice = result.message -- 200
				render() -- 201
				return ____awaiter_resolve(nil) -- 201
			end -- 201
			options.state.manualTaskId = created.taskId -- 204
			options.state.agentTaskAtEdit = agentTaskId() -- 205
			bases[path] = draft -- 206
			__TS__Delete(drafts, path) -- 207
			saving = true -- 208
			notice = zh and "正在检查并构建…" or "Checking and building…" -- 209
			render() -- 210
			local checked = needsBuild(path) and __TS__Await(checkBuild(options.state.failedBuilds["."] and "." or path)) or ({success = true, message = ""}) -- 211
			saving = false -- 212
			if disposed then -- 212
				return ____awaiter_resolve(nil) -- 212
			end -- 212
			notice = checked.success and (zh and "已保存" or "Saved") or (zh and "已保存，构建失败：" or "Saved; build failed: ") .. checked.message -- 214
			local ____options_onChanged_2 = options.onChanged -- 215
			local ____checked_success_1 -- 215
			if checked.success then -- 215
				____checked_success_1 = nil -- 215
			else -- 215
				____checked_success_1 = notice -- 215
			end -- 215
			____options_onChanged_2(____checked_success_1) -- 215
			render() -- 216
		end) -- 216
	end -- 163
	local function restoreChanges() -- 218
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 218
			if busy() then -- 218
				return ____awaiter_resolve(nil) -- 218
			end -- 218
			local review = reviewedChanges -- 220
			reviewedChanges = nil -- 221
			panel = "changes" -- 222
			if not review or taskId() ~= review.taskId then -- 222
				notice = zh and "当前任务已更改，请重新查看修改。" or "The current task changed. Review its changes again." -- 224
				render() -- 225
				return ____awaiter_resolve(nil) -- 225
			end -- 225
			local restored = restoreReviewedTaskChanges(review, workspace) -- 228
			if not restored.success then -- 228
				notice = zh and restored.changedFile and "磁盘文件已更改，已取消回退：" .. restored.changedFile or restored.message -- 230
				render() -- 231
				return ____awaiter_resolve(nil) -- 231
			end -- 231
			notice = zh and "已回退" or "Restored" -- 234
			local buildError -- 235
			if __TS__ArraySome( -- 235
				review.files, -- 236
				function(____, file) return needsBuild(file.path) end -- 236
			) then -- 236
				saving = true -- 237
				render() -- 238
				local result = __TS__Await(checkBuild(".")) -- 239
				saving = false -- 240
				if disposed then -- 240
					return ____awaiter_resolve(nil) -- 240
				end -- 240
				if not result.success then -- 240
					buildError = result.message -- 243
					notice = buildError -- 244
				end -- 244
			end -- 244
			options.onChanged(buildError) -- 247
			render() -- 248
		end) -- 248
	end -- 218
	local function files() -- 250
		local result = {} -- 251
		local visit -- 252
		visit = function(folder, depth) -- 252
			if depth > 8 or #result >= 250 then -- 252
				return -- 253
			end -- 253
			for ____, file in ipairs(Content:getFiles(Path(workspace, folder))) do -- 254
				if #result >= 250 then -- 254
					break -- 255
				end -- 255
				if __TS__ArrayIndexOf( -- 255
					{ -- 256
						"ts", -- 256
						"tsx", -- 256
						"lua", -- 256
						"yue", -- 256
						"json", -- 256
						"md", -- 256
						"txt", -- 256
						"tl", -- 256
						"xml", -- 256
						"wa" -- 256
					}, -- 256
					Path:getExt(file) -- 256
				) >= 0 then -- 256
					result[#result + 1] = folder == "" and file or (folder .. "/") .. file -- 257
				end -- 257
			end -- 257
			for ____, dir in ipairs(Content:getDirs(Path(workspace, folder))) do -- 259
				if string.sub(dir, 1, 1) ~= "." and dir ~= "node_modules" and dir ~= "build" then -- 259
					visit(folder == "" and dir or (folder .. "/") .. dir, depth + 1) -- 260
				end -- 260
			end -- 260
		end -- 252
		if workspace ~= "" and Content:isdir(workspace) then -- 252
			visit("", 0) -- 262
		end -- 262
		return result -- 263
	end -- 250
	render = function() -- 265
		if disposed then -- 265
			return -- 266
		end -- 266
		scrollContent = nil -- 267
		local focused = editor.isFocused() -- 268
		editor.unmount() -- 269
		host:removeAllChildren() -- 270
		local safe = App.safeArea -- 271
		local ____App_visualSize_3 = App.visualSize -- 272
		local width = ____App_visualSize_3.width -- 272
		local height = ____App_visualSize_3.height -- 272
		local w = math.min(safe.width, 620) -- 273
		local h = math.min(safe.height - 20, panel == "rename" and 208 or (panel == "settings" and 260 or safe.height * 0.82)) -- 274
		local left = safe.left + (safe.width - w) / 2 -- 275
		local bottom = safe.bottom -- 276
		local title = panel == "code" and path or (zh and ({ -- 277
			files = "项目文件", -- 282
			changes = "修改记录", -- 283
			logs = "日志", -- 284
			settings = "项目设置", -- 285
			rename = "项目名称", -- 286
			rollback = "回退本轮修改" -- 287
		})[panel] or panel) -- 287
		local shell = toNode(React.createElement( -- 290
			"node", -- 290
			{ -- 290
				x = -width / 2, -- 290
				y = -height / 2, -- 290
				width = width, -- 290
				height = height, -- 290
				anchorX = 0, -- 290
				anchorY = 0, -- 290
				touchEnabled = true, -- 290
				swallowTouches = true -- 290
			}, -- 290
			React.createElement( -- 290
				"node", -- 290
				{ -- 290
					width = width, -- 290
					height = height, -- 290
					anchorX = 0, -- 290
					anchorY = 0, -- 290
					touchEnabled = true, -- 290
					swallowTouches = true, -- 290
					onTapped = close -- 290
				}, -- 290
				React.createElement( -- 290
					"draw-node", -- 290
					{x = width / 2, y = height / 2}, -- 290
					React.createElement("rect-shape", {width = width, height = height, fillColor = goTheme.scrim}) -- 290
				) -- 290
			), -- 290
			React.createElement( -- 290
				"node", -- 290
				{ -- 290
					tag = "workspace-sheet", -- 290
					x = left, -- 290
					y = bottom, -- 290
					width = w, -- 290
					height = h, -- 290
					anchorX = 0, -- 290
					anchorY = 0, -- 290
					touchEnabled = true, -- 290
					swallowTouches = true -- 290
				}, -- 290
				React.createElement(MobilePanelSurface, {width = w, height = h}), -- 290
				React.createElement(SceneSurface, { -- 290
					x = w / 2 - 17, -- 290
					y = h - 10, -- 290
					width = 34, -- 290
					height = 3, -- 290
					radius = 1.5, -- 290
					fillColor = goTheme.border -- 290
				}), -- 290
				React.createElement("label", { -- 290
					x = 22, -- 290
					y = h - 36, -- 290
					anchorX = 0, -- 290
					fontName = goTheme.font, -- 290
					fontSize = 16, -- 290
					text = title, -- 290
					textWidth = w - 85, -- 290
					alignment = "Left", -- 290
					color3 = goTheme.text -- 290
				}), -- 290
				React.createElement( -- 290
					"node", -- 290
					{ -- 290
						tag = "workspace-close", -- 290
						x = w - 54, -- 290
						y = h - 54, -- 290
						width = 36, -- 290
						height = 36, -- 290
						anchorX = 0, -- 290
						anchorY = 0, -- 290
						touchEnabled = true, -- 290
						swallowTouches = true, -- 290
						onMount = pressFeedback, -- 290
						onTapped = close -- 290
					}, -- 290
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 290
				) -- 290
			) -- 290
		)) -- 290
		host:addChild(shell) -- 339
		local sheet = shell:getChildByTag("workspace-sheet") -- 340
		local function add(node) -- 341
			if node then -- 341
				sheet:addChild(node) -- 342
			end -- 342
		end -- 341
		if panel == "code" or panel == "rename" then -- 341
			local area = Node() -- 345
			area.tag = "workspace-editor" -- 346
			area.anchor = Vec2.zero -- 347
			area.position = Vec2(20, 80) -- 348
			area.width = w - 40 -- 349
			area.height = panel == "rename" and 48 or h - 155 -- 350
			sheet:addChild(area) -- 351
			editor.mount(area) -- 352
			add(toNode(React.createElement( -- 353
				MobileButton, -- 355
				{ -- 355
					tag = "workspace-save", -- 355
					x = w - 110, -- 355
					y = 24, -- 355
					width = 90, -- 355
					height = 36, -- 355
					text = saving and (zh and "构建中" or "Building") or (zh and "保存" or "Save"), -- 355
					primary = true, -- 355
					disabled = busy(), -- 355
					onTapped = function() -- 355
						save() -- 365
					end -- 364
				} -- 364
			))) -- 364
			add(toNode(React.createElement( -- 370
				MobileButton, -- 372
				{ -- 372
					tag = "workspace-editor-back", -- 372
					x = 20, -- 372
					y = 24, -- 372
					width = 76, -- 372
					height = 36, -- 372
					text = options.panel == "rename" and (zh and "取消" or "Cancel") or (zh and "返回" or "Back"), -- 372
					disabled = saving, -- 372
					onTapped = function() -- 372
						local ____temp_4 -- 380
						if options.panel == "rename" then -- 380
							____temp_4 = close() -- 380
						else -- 380
							____temp_4 = switchTo(panel == "rename" and "settings" or "files") -- 380
						end -- 380
						return ____temp_4 -- 380
					end -- 380
				} -- 380
			))) -- 380
		elseif panel == "settings" then -- 380
			local labels = zh and ({"项目名称", "模型配置", "导出项目快照"}) or ({"Project name", "Model", "Export project"}) -- 385
			__TS__ArrayForEach( -- 386
				__TS__ArraySlice( -- 386
					labels, -- 386
					0, -- 386
					(workspace == "" or App.platform == "Web" or not options.canExport()) and 2 or 3 -- 386
				), -- 386
				function(____, text, i) return add(toNode(React.createElement( -- 386
					"node", -- 386
					{ -- 386
						onMount = pressFeedback, -- 386
						tag = "workspace-setting-" .. tostring(i), -- 386
						x = 20, -- 386
						y = h - 115 - i * 52, -- 386
						width = w - 40, -- 386
						height = 44, -- 386
						anchorX = 0, -- 386
						anchorY = 0, -- 386
						touchEnabled = true, -- 386
						swallowTouches = true, -- 386
						onTapped = function() -- 386
							if i == 0 then -- 386
								draft = options.entry.title -- 402
								switchTo("rename") -- 403
							else -- 403
								close() -- 405
								thread(function() -- 406
									sleep(0.2) -- 407
									if i == 1 then -- 407
										options.onModel() -- 408
									else -- 408
										options.onExport() -- 409
									end -- 409
								end) -- 406
							end -- 406
						end -- 400
					}, -- 400
					React.createElement("label", { -- 400
						x = 0, -- 400
						y = 22, -- 400
						anchorX = 0, -- 400
						fontName = goTheme.font, -- 400
						fontSize = 13, -- 400
						text = text, -- 400
						color3 = goTheme.buttonText, -- 400
						alignment = "Left" -- 400
					}) -- 400
				))) end -- 400
			) -- 400
		elseif panel == "rollback" then -- 400
			add(toNode(React.createElement("label", { -- 429
				x = 22, -- 429
				y = h - 98, -- 429
				anchorX = 0, -- 429
				anchorY = 1, -- 429
				fontName = goTheme.font, -- 429
				fontSize = 14, -- 429
				text = zh and "恢复本轮修改前的文件，对话记录会保留。" or "Restore files before this task. Chat history stays.", -- 429
				textWidth = w - 44, -- 429
				alignment = "Left", -- 429
				color3 = goTheme.buttonText -- 429
			}))) -- 429
			add(toNode(React.createElement( -- 445
				MobileButton, -- 447
				{ -- 447
					tag = "workspace-rollback-confirm", -- 447
					x = w - 140, -- 447
					y = 30, -- 447
					width = 120, -- 447
					text = zh and "确认回退" or "Restore", -- 447
					disabled = busy(), -- 447
					onTapped = function() -- 447
						restoreChanges() -- 454
					end -- 454
				} -- 454
			))) -- 454
		else -- 454
			local scroll = ScrollArea({width = w - 40, height = h - 145, paddingY = 0, scrollBar = false}) -- 459
			scroll.tag = "workspace-scroll" -- 460
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2) -- 461
			sheet:addChild(scroll) -- 462
			local y = h - 145 -- 463
			local function text(value, color) -- 464
				if color == nil then -- 464
					color = goTheme.buttonText -- 464
				end -- 464
				local label = Label(goTheme.font, 13, true) -- 465
				if not label then -- 465
					return -- 466
				end -- 466
				label.anchor = Vec2(0, 1) -- 467
				label.position = Vec2(0, y) -- 468
				label.textWidth = w - 48 -- 469
				label.alignment = "Left" -- 470
				label.color3 = Color3(color) -- 471
				label.text = value -- 472
				scroll.view:addChild(label) -- 473
				y = y - (label.height + 14) -- 474
			end -- 464
			if panel == "files" then -- 464
				local list = files() -- 477
				if #list == 0 then -- 477
					text(zh and "还没有项目文件" or "No project files yet") -- 478
				end -- 478
				__TS__ArrayForEach( -- 479
					list, -- 479
					function(____, file) -- 479
						local node = toNode(React.createElement( -- 480
							"node", -- 480
							{ -- 480
								onMount = pressFeedback, -- 480
								tag = "workspace-file-" .. file, -- 480
								x = 0, -- 480
								y = y - 40, -- 480
								width = w - 40, -- 480
								height = 40, -- 480
								anchorX = 0, -- 480
								anchorY = 0, -- 480
								touchEnabled = true, -- 480
								swallowTouches = true, -- 480
								onTapped = function() -- 480
									local resolved = resolveWorkspaceFilePath(workspace, file) -- 493
									if not resolved then -- 493
										return -- 494
									end -- 494
									local content = Content:load(resolved) -- 495
									if content == nil then -- 495
										notice = zh and "无法读取文件" or "Cannot read file" -- 497
										render() -- 498
										return -- 499
									end -- 499
									if #content > 128000 then -- 499
										notice = zh and "文件过大，请在 Web IDE 打开" or "Open large files in Web IDE" -- 502
										render() -- 503
										return -- 504
									end -- 504
									path = file -- 506
									if drafts[file] == nil then -- 506
										bases[file] = content -- 507
									end -- 507
									draft = drafts[file] or content -- 508
									switchTo("code") -- 509
								end -- 492
							}, -- 492
							React.createElement("label", { -- 492
								x = 4, -- 492
								y = 20, -- 492
								anchorX = 0, -- 492
								fontName = goTheme.font, -- 492
								fontSize = 12, -- 492
								text = file, -- 492
								textWidth = w - 55, -- 492
								alignment = "Left", -- 492
								color3 = goTheme.buttonText -- 492
							}) -- 492
						)) -- 492
						if node then -- 492
							scroll.view:addChild(node) -- 525
						end -- 525
						y = y - 44 -- 526
					end -- 479
				) -- 479
			elseif panel == "changes" then -- 479
				local id = taskId() -- 529
				local ____temp_5 -- 530
				if id > 0 then -- 530
					____temp_5 = reviewAppliedTaskChanges(id) -- 530
				else -- 530
					____temp_5 = nil -- 530
				end -- 530
				local review = ____temp_5 -- 530
				if review and #review.files > 0 then -- 530
					__TS__ArrayForEach( -- 532
						review.files, -- 532
						function(____, f) -- 532
							text(f.path, goTheme.text) -- 533
							text( -- 534
								"− " .. string.sub(f.beforeContent, 1, 2000), -- 534
								goTheme.danger -- 534
							) -- 534
							text( -- 535
								"+ " .. string.sub(f.afterContent, 1, 2000), -- 535
								goTheme.info -- 535
							) -- 535
						end -- 532
					) -- 532
					add(toNode(React.createElement( -- 537
						MobileButton, -- 539
						{ -- 539
							tag = "workspace-rollback", -- 539
							x = 20, -- 539
							y = 20, -- 539
							width = 150, -- 539
							height = 36, -- 539
							text = zh and "回退本轮修改" or "Restore task", -- 539
							disabled = busy(), -- 539
							onTapped = function() -- 539
								reviewedChanges = review -- 548
								switchTo("rollback") -- 549
							end -- 547
						} -- 547
					))) -- 547
				else -- 547
					text(zh and "当前没有待查看的修改" or "No changes to review") -- 554
				end -- 554
			else -- 554
				local lines = recentLogLines() -- 556
				if not lines then -- 556
					text(zh and "无法读取日志" or "Could not read log") -- 557
				elseif #lines == 0 then -- 557
					text(zh and "暂无日志" or "No logs yet") -- 558
				else -- 558
					for ____, line in ipairs(lines) do -- 559
						text(line) -- 559
					end -- 559
				end -- 559
			end -- 559
			local maxOffset = math.max(0, -y) -- 561
			scrollContent = function(amount) -- 562
				scroll.offset = Vec2( -- 563
					0, -- 563
					math.max( -- 563
						0, -- 563
						math.min(maxOffset, scroll.offset.y + amount) -- 563
					) -- 563
				) -- 563
				scroll.view:moveAndCullItems(Vec2.zero) -- 564
			end -- 562
			scroll:resetSize( -- 566
				w - 40, -- 567
				h - 145, -- 568
				w - 40, -- 569
				math.max(h - 145, h - 145 - y) -- 570
			) -- 570
			if panel == "logs" then -- 570
				scrollContent(maxOffset) -- 572
			end -- 572
		end -- 572
		if conflict and panel == "code" then -- 572
			add(toNode(React.createElement( -- 575
				MobileButton, -- 577
				{ -- 577
					tag = "workspace-reload", -- 577
					x = 110, -- 577
					y = 24, -- 577
					width = 90, -- 577
					height = 36, -- 577
					text = zh and "载入磁盘" or "Reload", -- 577
					onTapped = function() -- 577
						local full = resolveWorkspaceFilePath(workspace, path) -- 585
						if not full then -- 585
							return -- 586
						end -- 586
						local content = Content:load(full) -- 587
						if content == nil then -- 587
							return -- 588
						end -- 588
						draft = content -- 589
						bases[path] = content -- 590
						__TS__Delete(drafts, path) -- 591
						conflict = false -- 592
						notice = "" -- 593
						render() -- 594
					end -- 584
				} -- 584
			))) -- 584
		end -- 584
		if focused and (panel == "code" or panel == "rename") and not busy() then -- 584
			editor.focus(false) -- 599
		end -- 599
		if notice ~= "" then -- 599
			add(toNode(React.createElement("label", { -- 601
				x = 20, -- 601
				y = 64, -- 601
				anchorX = 0, -- 601
				fontName = goTheme.font, -- 601
				fontSize = 12, -- 601
				text = notice, -- 601
				textWidth = w - 40, -- 601
				color3 = goTheme.danger, -- 601
				alignment = "Left" -- 601
			}))) -- 601
		end -- 601
	end -- 265
	local function back() -- 617
		if editor.isFocused() then -- 617
			editor.blur() -- 618
		elseif not saving and panel == "code" then -- 618
			switchTo("files") -- 619
		elseif not saving and panel == "rollback" then -- 619
			switchTo("changes") -- 620
		elseif not saving and panel == "rename" and options.panel ~= "rename" then -- 620
			switchTo("settings") -- 621
		else -- 621
			close() -- 622
		end -- 622
	end -- 617
	attachGamepad( -- 624
		host, -- 624
		{ -- 624
			initialTag = "workspace-close", -- 625
			isEnabled = function() return not closing and not disposed end, -- 626
			onBack = back, -- 627
			onScroll = function(amount) return scrollContent and scrollContent(amount) end, -- 628
			onActivate = function(target) -- 629
				if target.tag == "workspace-editor" then -- 629
					target:emit("GamepadActivate") -- 630
				elseif editor.isComposing() then -- 630
					editor.blur() -- 631
				else -- 631
					editor.blur() -- 633
					target:emit("Tapped") -- 634
				end -- 634
			end -- 629
		} -- 629
	) -- 629
	host:slot("CloseWorkspace", back) -- 638
	host:slot("SuspendLocalUI", editor.blur) -- 639
	host:onAppEvent(function(event) -- 640
		if event == "WillEnterBackground" or event == "DidEnterBackground" then -- 640
			editor.blur() -- 641
		end -- 641
	end) -- 640
	host:onCleanup(function() -- 643
		disposed = true -- 644
		editor.unmount() -- 645
	end) -- 643
	host:onAppChange(function(setting) -- 647
		if setting == "Size" then -- 647
			render() -- 648
		end -- 648
	end) -- 647
	render() -- 650
	host.position = Vec2(0, App.reducedMotion and 0 or -24) -- 651
	host:perform(Spawn( -- 652
		Opacity(0.18, 0, 1), -- 652
		Move(App.reducedMotion and 0 or 0.28, host.position, Vec2.zero, Ease.OutCubic) -- 652
	)) -- 652
	return host -- 653
end -- 71
return ____exports -- 71