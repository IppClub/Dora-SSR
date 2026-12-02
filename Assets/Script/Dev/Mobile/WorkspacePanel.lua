-- [tsx]: WorkspacePanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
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
function ____exports.startWorkspacePanel(options) -- 50
	local render -- 50
	local host = Node() -- 62
	host.tag = "go-workspace-panel" -- 63
	host.scaleX = App.devicePixelRatio -- 64
	host.scaleY = App.devicePixelRatio -- 65
	host:addTo(Director.systemUI, 2000) -- 66
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 67
	local panel = options.panel -- 68
	local path = "" -- 69
	local draft = options.panel == "rename" and options.entry.title or "" -- 70
	local notice = "" -- 71
	local disposed = false -- 72
	local closing = false -- 73
	local saving = false -- 74
	local conflict = false -- 75
	local scrollContent -- 76
	local reviewedChanges -- 77
	local function busy() -- 78
		return saving or options.isBusy() or HttpServer.wsConnectionCount > 0 -- 78
	end -- 78
	local ____options_state_0 = options.state -- 79
	local drafts = ____options_state_0.drafts -- 79
	local bases = ____options_state_0.bases -- 79
	local function makeEditor() -- 80
		return createTextInput({ -- 80
			fontSize = 13, -- 81
			fontName = panel == "rename" and goTheme.font or goTheme.monoFont, -- 82
			singleLine = panel == "rename", -- 83
			getText = function() return draft end, -- 84
			setText = function(text) -- 85
				draft = text -- 86
				if panel == "code" then -- 86
					drafts[path] = text -- 87
				end -- 87
			end, -- 85
			getPlaceholder = function() return "" end, -- 89
			isEnabled = function() return not disposed and not closing and not busy() and host.visible end -- 90
		}) -- 90
	end -- 80
	local editor = makeEditor() -- 92
	local function close() -- 93
		if closing or disposed or saving then -- 93
			return -- 94
		end -- 94
		closing = true -- 95
		editor.blur() -- 96
		host:stopAllActions() -- 97
		host:perform(Spawn( -- 98
			Opacity(0.18, host.opacity, 0), -- 100
			Move( -- 101
				App.reducedMotion and 0 or 0.18, -- 101
				host.position, -- 101
				App.reducedMotion and Vec2.zero or Vec2(0, -36), -- 101
				Ease.OutCubic -- 101
			) -- 101
		)) -- 101
		thread(function() -- 104
			sleep(App.reducedMotion and 0 or 0.18) -- 105
			if not disposed then -- 105
				host:removeFromParent(true) -- 107
				options.onClose() -- 108
			end -- 108
		end) -- 104
	end -- 93
	local function switchTo(next) -- 112
		editor.blur() -- 113
		editor.unmount() -- 114
		panel = next -- 115
		editor = makeEditor() -- 116
		notice = "" -- 117
		conflict = false -- 118
		render() -- 119
	end -- 112
	local function agentTaskId() -- 121
		local detail = options.getDetail() -- 122
		return detail.success and (detail.session.currentTaskId or 0) or 0 -- 123
	end -- 121
	local function taskId() -- 125
		return options.state.manualTaskId > 0 and agentTaskId() == options.state.agentTaskAtEdit and options.state.manualTaskId or agentTaskId() -- 126
	end -- 125
	local workspace = options.entry.workDir or "" -- 127
	local function checkBuild(target) -- 128
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 128
			local result -- 129
			local ____try = __TS__AsyncAwaiter(function() -- 129
				result = __TS__Await(build({ -- 131
					workDir = workspace, -- 131
					path = target, -- 131
					isCancelled = function() return disposed end -- 131
				})) -- 131
			end) -- 131
			____try = ____try.catch( -- 131
				____try, -- 131
				function(____, e) -- 131
					return __TS__AsyncAwaiter(function() -- 131
						result = { -- 133
							success = false, -- 133
							message = tostring(e) -- 133
						} -- 133
					end) -- 133
				end -- 133
			) -- 133
			__TS__Await(____try) -- 130
			if not disposed then -- 130
				if not result.success then -- 130
					options.state.failedBuilds[target] = true -- 136
				elseif target == "." then -- 136
					options.state.failedBuilds = {} -- 137
				else -- 137
					__TS__Delete(options.state.failedBuilds, target) -- 138
				end -- 138
			end -- 138
			return ____awaiter_resolve(nil, result) -- 138
		end) -- 138
	end -- 128
	local function save() -- 142
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 142
			if busy() or editor.isComposing() then -- 142
				return ____awaiter_resolve(nil) -- 142
			end -- 142
			if panel == "rename" then -- 142
				local title = (string.match((string.gsub(draft, "[%c]+", " ")), "^%s*(.-)%s*$")) or "" -- 145
				if title == "" then -- 145
					notice = zh and "请输入项目名称" or "Enter a project name" -- 147
					render() -- 148
					return ____awaiter_resolve(nil) -- 148
				end -- 148
				if workspace == "" or saveProjectDisplayName(workspace, title) then -- 148
					options.entry.title = title -- 152
					options.onChanged() -- 153
					if options.panel == "rename" then -- 153
						close() -- 154
					else -- 154
						switchTo("settings") -- 155
					end -- 155
				else -- 155
					notice = zh and "保存名称失败" or "Could not save name" -- 157
					render() -- 158
				end -- 158
				return ____awaiter_resolve(nil) -- 158
			end -- 158
			local fullPath = resolveWorkspaceFilePath(workspace, path) -- 162
			if not fullPath then -- 162
				return ____awaiter_resolve(nil) -- 162
			end -- 162
			if Content:load(fullPath) ~= bases[path] then -- 162
				conflict = true -- 165
				notice = zh and "磁盘文件已更新。保留草稿，或载入磁盘版本。" or "File changed. Keep this draft or reload from disk." -- 166
				render() -- 167
				return ____awaiter_resolve(nil) -- 167
			end -- 167
			local created = createTask(zh and "手动编辑项目文件" or "Edit project file") -- 170
			if not created.success then -- 170
				notice = created.message -- 172
				render() -- 173
				return ____awaiter_resolve(nil) -- 173
			end -- 173
			local result = applyFileChanges(created.taskId, workspace, {{path = path, op = "write", content = draft}}, {summary = "Go editor"}) -- 176
			setTaskStatus(created.taskId, result.success and "DONE" or "FAILED") -- 177
			if not result.success then -- 177
				notice = result.message -- 179
				render() -- 180
				return ____awaiter_resolve(nil) -- 180
			end -- 180
			options.state.manualTaskId = created.taskId -- 183
			options.state.agentTaskAtEdit = agentTaskId() -- 184
			bases[path] = draft -- 185
			__TS__Delete(drafts, path) -- 186
			saving = true -- 187
			notice = zh and "正在检查并构建…" or "Checking and building…" -- 188
			render() -- 189
			local checked = needsBuild(path) and __TS__Await(checkBuild(options.state.failedBuilds["."] and "." or path)) or ({success = true, message = ""}) -- 190
			saving = false -- 191
			if disposed then -- 191
				return ____awaiter_resolve(nil) -- 191
			end -- 191
			notice = checked.success and (zh and "已保存" or "Saved") or (zh and "已保存，构建失败：" or "Saved; build failed: ") .. checked.message -- 193
			local ____options_onChanged_2 = options.onChanged -- 194
			local ____checked_success_1 -- 194
			if checked.success then -- 194
				____checked_success_1 = nil -- 194
			else -- 194
				____checked_success_1 = notice -- 194
			end -- 194
			____options_onChanged_2(____checked_success_1) -- 194
			render() -- 195
		end) -- 195
	end -- 142
	local function restoreChanges() -- 197
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 197
			if busy() then -- 197
				return ____awaiter_resolve(nil) -- 197
			end -- 197
			local review = reviewedChanges -- 199
			reviewedChanges = nil -- 200
			panel = "changes" -- 201
			if not review or taskId() ~= review.taskId then -- 201
				notice = zh and "当前任务已更改，请重新查看修改。" or "The current task changed. Review its changes again." -- 203
				render() -- 204
				return ____awaiter_resolve(nil) -- 204
			end -- 204
			local restored = restoreReviewedTaskChanges(review, workspace) -- 207
			if not restored.success then -- 207
				notice = zh and restored.changedFile and "磁盘文件已更改，已取消回退：" .. restored.changedFile or restored.message -- 209
				render() -- 210
				return ____awaiter_resolve(nil) -- 210
			end -- 210
			notice = zh and "已回退" or "Restored" -- 213
			local buildError -- 214
			if __TS__ArraySome( -- 214
				review.files, -- 215
				function(____, file) return needsBuild(file.path) end -- 215
			) then -- 215
				saving = true -- 216
				render() -- 217
				local result = __TS__Await(checkBuild(".")) -- 218
				saving = false -- 219
				if disposed then -- 219
					return ____awaiter_resolve(nil) -- 219
				end -- 219
				if not result.success then -- 219
					buildError = result.message -- 222
					notice = buildError -- 223
				end -- 223
			end -- 223
			options.onChanged(buildError) -- 226
			render() -- 227
		end) -- 227
	end -- 197
	local function files() -- 229
		local result = {} -- 230
		local visit -- 231
		visit = function(folder, depth) -- 231
			if depth > 8 or #result >= 250 then -- 231
				return -- 232
			end -- 232
			for ____, file in ipairs(Content:getFiles(Path(workspace, folder))) do -- 233
				if #result >= 250 then -- 233
					break -- 234
				end -- 234
				if __TS__ArrayIndexOf( -- 234
					{ -- 235
						"ts", -- 235
						"tsx", -- 235
						"lua", -- 235
						"yue", -- 235
						"json", -- 235
						"md", -- 235
						"txt", -- 235
						"tl", -- 235
						"xml", -- 235
						"wa" -- 235
					}, -- 235
					Path:getExt(file) -- 235
				) >= 0 then -- 235
					result[#result + 1] = folder == "" and file or (folder .. "/") .. file -- 236
				end -- 236
			end -- 236
			for ____, dir in ipairs(Content:getDirs(Path(workspace, folder))) do -- 238
				if string.sub(dir, 1, 1) ~= "." and dir ~= "node_modules" and dir ~= "build" then -- 238
					visit(folder == "" and dir or (folder .. "/") .. dir, depth + 1) -- 239
				end -- 239
			end -- 239
		end -- 231
		if workspace ~= "" and Content:isdir(workspace) then -- 231
			visit("", 0) -- 241
		end -- 241
		return result -- 242
	end -- 229
	render = function() -- 244
		if disposed then -- 244
			return -- 245
		end -- 245
		scrollContent = nil -- 246
		local focused = editor.isFocused() -- 247
		editor.unmount() -- 248
		host:removeAllChildren() -- 249
		local safe = App.safeArea -- 250
		local ____App_visualSize_3 = App.visualSize -- 251
		local width = ____App_visualSize_3.width -- 251
		local height = ____App_visualSize_3.height -- 251
		local w = math.min(safe.width, 620) -- 252
		local h = math.min(safe.height - 20, panel == "rename" and 208 or (panel == "settings" and 260 or safe.height * 0.82)) -- 253
		local left = safe.left + (safe.width - w) / 2 -- 254
		local bottom = safe.bottom -- 255
		local title = panel == "code" and path or (zh and ({ -- 256
			files = "项目文件", -- 261
			changes = "修改记录", -- 262
			logs = "运行日志", -- 263
			settings = "项目设置", -- 264
			rename = "项目名称", -- 265
			rollback = "回退本轮修改" -- 266
		})[panel] or panel) -- 266
		local shell = toNode(React.createElement( -- 269
			"node", -- 269
			{ -- 269
				x = -width / 2, -- 269
				y = -height / 2, -- 269
				width = width, -- 269
				height = height, -- 269
				anchorX = 0, -- 269
				anchorY = 0, -- 269
				touchEnabled = true, -- 269
				swallowTouches = true -- 269
			}, -- 269
			React.createElement( -- 269
				"node", -- 269
				{ -- 269
					width = width, -- 269
					height = height, -- 269
					anchorX = 0, -- 269
					anchorY = 0, -- 269
					touchEnabled = true, -- 269
					swallowTouches = true, -- 269
					onTapped = close -- 269
				}, -- 269
				React.createElement( -- 269
					"draw-node", -- 269
					{x = width / 2, y = height / 2}, -- 269
					React.createElement("rect-shape", {width = width, height = height, fillColor = goTheme.scrim}) -- 269
				) -- 269
			), -- 269
			React.createElement( -- 269
				"node", -- 269
				{ -- 269
					tag = "workspace-sheet", -- 269
					x = left, -- 269
					y = bottom, -- 269
					width = w, -- 269
					height = h, -- 269
					anchorX = 0, -- 269
					anchorY = 0, -- 269
					touchEnabled = true, -- 269
					swallowTouches = true -- 269
				}, -- 269
				React.createElement(MobilePanelSurface, {width = w, height = h}), -- 269
				React.createElement(SceneSurface, { -- 269
					x = w / 2 - 17, -- 269
					y = h - 10, -- 269
					width = 34, -- 269
					height = 3, -- 269
					radius = 1.5, -- 269
					fillColor = goTheme.border -- 269
				}), -- 269
				React.createElement("label", { -- 269
					x = 22, -- 269
					y = h - 36, -- 269
					anchorX = 0, -- 269
					fontName = goTheme.font, -- 269
					fontSize = 16, -- 269
					text = title, -- 269
					textWidth = w - 85, -- 269
					alignment = "Left", -- 269
					color3 = goTheme.text -- 269
				}), -- 269
				React.createElement( -- 269
					"node", -- 269
					{ -- 269
						tag = "workspace-close", -- 269
						x = w - 54, -- 269
						y = h - 54, -- 269
						width = 36, -- 269
						height = 36, -- 269
						anchorX = 0, -- 269
						anchorY = 0, -- 269
						touchEnabled = true, -- 269
						swallowTouches = true, -- 269
						onMount = pressFeedback, -- 269
						onTapped = close -- 269
					}, -- 269
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 269
				) -- 269
			) -- 269
		)) -- 269
		host:addChild(shell) -- 318
		local sheet = shell:getChildByTag("workspace-sheet") -- 319
		local function add(node) -- 320
			if node then -- 320
				sheet:addChild(node) -- 321
			end -- 321
		end -- 320
		if panel == "code" or panel == "rename" then -- 320
			local area = Node() -- 324
			area.tag = "workspace-editor" -- 325
			area.anchor = Vec2.zero -- 326
			area.position = Vec2(20, 80) -- 327
			area.width = w - 40 -- 328
			area.height = panel == "rename" and 48 or h - 155 -- 329
			sheet:addChild(area) -- 330
			editor.mount(area) -- 331
			add(toNode(React.createElement( -- 332
				MobileButton, -- 334
				{ -- 334
					tag = "workspace-save", -- 334
					x = w - 110, -- 334
					y = 24, -- 334
					width = 90, -- 334
					height = 36, -- 334
					text = saving and (zh and "构建中" or "Building") or (zh and "保存" or "Save"), -- 334
					primary = true, -- 334
					disabled = busy(), -- 334
					onTapped = function() -- 334
						save() -- 344
					end -- 343
				} -- 343
			))) -- 343
			add(toNode(React.createElement( -- 349
				MobileButton, -- 351
				{ -- 351
					tag = "workspace-editor-back", -- 351
					x = 20, -- 351
					y = 24, -- 351
					width = 76, -- 351
					height = 36, -- 351
					text = options.panel == "rename" and (zh and "取消" or "Cancel") or (zh and "返回" or "Back"), -- 351
					disabled = saving, -- 351
					onTapped = function() -- 351
						local ____temp_4 -- 359
						if options.panel == "rename" then -- 359
							____temp_4 = close() -- 359
						else -- 359
							____temp_4 = switchTo(panel == "rename" and "settings" or "files") -- 359
						end -- 359
						return ____temp_4 -- 359
					end -- 359
				} -- 359
			))) -- 359
		elseif panel == "settings" then -- 359
			local labels = zh and ({"项目名称", "模型配置", "导出项目快照"}) or ({"Project name", "Model", "Export project"}) -- 364
			__TS__ArrayForEach( -- 365
				__TS__ArraySlice( -- 365
					labels, -- 365
					0, -- 365
					(workspace == "" or App.platform == "Web" or not options.canExport()) and 2 or 3 -- 365
				), -- 365
				function(____, text, i) return add(toNode(React.createElement( -- 365
					"node", -- 365
					{ -- 365
						onMount = pressFeedback, -- 365
						tag = "workspace-setting-" .. tostring(i), -- 365
						x = 20, -- 365
						y = h - 115 - i * 52, -- 365
						width = w - 40, -- 365
						height = 44, -- 365
						anchorX = 0, -- 365
						anchorY = 0, -- 365
						touchEnabled = true, -- 365
						swallowTouches = true, -- 365
						onTapped = function() -- 365
							if i == 0 then -- 365
								draft = options.entry.title -- 381
								switchTo("rename") -- 382
							else -- 382
								close() -- 384
								thread(function() -- 385
									sleep(0.2) -- 386
									if i == 1 then -- 386
										options.onModel() -- 387
									else -- 387
										options.onExport() -- 388
									end -- 388
								end) -- 385
							end -- 385
						end -- 379
					}, -- 379
					React.createElement("label", { -- 379
						x = 0, -- 379
						y = 22, -- 379
						anchorX = 0, -- 379
						fontName = goTheme.font, -- 379
						fontSize = 13, -- 379
						text = text, -- 379
						color3 = goTheme.buttonText, -- 379
						alignment = "Left" -- 379
					}) -- 379
				))) end -- 379
			) -- 379
		elseif panel == "rollback" then -- 379
			add(toNode(React.createElement("label", { -- 408
				x = 22, -- 408
				y = h - 98, -- 408
				anchorX = 0, -- 408
				anchorY = 1, -- 408
				fontName = goTheme.font, -- 408
				fontSize = 14, -- 408
				text = zh and "恢复本轮修改前的文件，对话记录会保留。" or "Restore files before this task. Chat history stays.", -- 408
				textWidth = w - 44, -- 408
				alignment = "Left", -- 408
				color3 = goTheme.buttonText -- 408
			}))) -- 408
			add(toNode(React.createElement( -- 424
				MobileButton, -- 426
				{ -- 426
					tag = "workspace-rollback-confirm", -- 426
					x = w - 140, -- 426
					y = 30, -- 426
					width = 120, -- 426
					text = zh and "确认回退" or "Restore", -- 426
					disabled = busy(), -- 426
					onTapped = function() -- 426
						restoreChanges() -- 433
					end -- 433
				} -- 433
			))) -- 433
		else -- 433
			local scroll = ScrollArea({width = w - 40, height = h - 145, paddingY = 0, scrollBar = false}) -- 438
			scroll.tag = "workspace-scroll" -- 439
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2) -- 440
			sheet:addChild(scroll) -- 441
			local y = h - 145 -- 442
			local function text(value, color) -- 443
				if color == nil then -- 443
					color = goTheme.buttonText -- 443
				end -- 443
				local label = Label(goTheme.font, 13, true) -- 444
				if not label then -- 444
					return -- 445
				end -- 445
				label.anchor = Vec2(0, 1) -- 446
				label.position = Vec2(0, y) -- 447
				label.textWidth = w - 48 -- 448
				label.alignment = "Left" -- 449
				label.color3 = Color3(color) -- 450
				label.text = value -- 451
				scroll.view:addChild(label) -- 452
				y = y - (label.height + 14) -- 453
			end -- 443
			if panel == "files" then -- 443
				local list = files() -- 456
				if #list == 0 then -- 456
					text(zh and "还没有项目文件" or "No project files yet") -- 457
				end -- 457
				__TS__ArrayForEach( -- 458
					list, -- 458
					function(____, file) -- 458
						local node = toNode(React.createElement( -- 459
							"node", -- 459
							{ -- 459
								onMount = pressFeedback, -- 459
								tag = "workspace-file-" .. file, -- 459
								x = 0, -- 459
								y = y - 40, -- 459
								width = w - 40, -- 459
								height = 40, -- 459
								anchorX = 0, -- 459
								anchorY = 0, -- 459
								touchEnabled = true, -- 459
								swallowTouches = true, -- 459
								onTapped = function() -- 459
									local resolved = resolveWorkspaceFilePath(workspace, file) -- 472
									if not resolved then -- 472
										return -- 473
									end -- 473
									local content = Content:load(resolved) -- 474
									if content == nil then -- 474
										notice = zh and "无法读取文件" or "Cannot read file" -- 476
										render() -- 477
										return -- 478
									end -- 478
									if #content > 128000 then -- 478
										notice = zh and "文件过大，请在 Web IDE 打开" or "Open large files in Web IDE" -- 481
										render() -- 482
										return -- 483
									end -- 483
									path = file -- 485
									if drafts[file] == nil then -- 485
										bases[file] = content -- 486
									end -- 486
									draft = drafts[file] or content -- 487
									switchTo("code") -- 488
								end -- 471
							}, -- 471
							React.createElement("label", { -- 471
								x = 4, -- 471
								y = 20, -- 471
								anchorX = 0, -- 471
								fontName = goTheme.font, -- 471
								fontSize = 12, -- 471
								text = file, -- 471
								textWidth = w - 55, -- 471
								alignment = "Left", -- 471
								color3 = goTheme.buttonText -- 471
							}) -- 471
						)) -- 471
						if node then -- 471
							scroll.view:addChild(node) -- 504
						end -- 504
						y = y - 44 -- 505
					end -- 458
				) -- 458
			elseif panel == "changes" then -- 458
				local id = taskId() -- 508
				local ____temp_5 -- 509
				if id > 0 then -- 509
					____temp_5 = reviewAppliedTaskChanges(id) -- 509
				else -- 509
					____temp_5 = nil -- 509
				end -- 509
				local review = ____temp_5 -- 509
				if review and #review.files > 0 then -- 509
					__TS__ArrayForEach( -- 511
						review.files, -- 511
						function(____, f) -- 511
							text(f.path, goTheme.text) -- 512
							text( -- 513
								"− " .. string.sub(f.beforeContent, 1, 2000), -- 513
								goTheme.danger -- 513
							) -- 513
							text( -- 514
								"+ " .. string.sub(f.afterContent, 1, 2000), -- 514
								goTheme.info -- 514
							) -- 514
						end -- 511
					) -- 511
					add(toNode(React.createElement( -- 516
						MobileButton, -- 518
						{ -- 518
							tag = "workspace-rollback", -- 518
							x = 20, -- 518
							y = 20, -- 518
							width = 150, -- 518
							height = 36, -- 518
							text = zh and "回退本轮修改" or "Restore task", -- 518
							disabled = busy(), -- 518
							onTapped = function() -- 518
								reviewedChanges = review -- 527
								switchTo("rollback") -- 528
							end -- 526
						} -- 526
					))) -- 526
				else -- 526
					text(zh and "当前没有待查看的修改" or "No changes to review") -- 533
				end -- 533
			else -- 533
				local detail = options.getDetail() -- 535
				if detail.success and #detail.steps > 0 then -- 535
					__TS__ArrayForEach( -- 537
						detail.steps, -- 537
						function(____, step) return text((((step.status .. " · ") .. step.tool) .. "\n") .. step.reason) end -- 537
					) -- 537
				else -- 537
					text(zh and "暂无运行记录" or "No activity yet") -- 538
				end -- 538
			end -- 538
			local maxOffset = math.max(0, -y) -- 540
			scrollContent = function(amount) -- 541
				scroll.offset = Vec2( -- 542
					0, -- 542
					math.max( -- 542
						0, -- 542
						math.min(maxOffset, scroll.offset.y + amount) -- 542
					) -- 542
				) -- 542
				scroll.view:moveAndCullItems(Vec2.zero) -- 543
			end -- 541
			scroll:resetSize( -- 545
				w - 40, -- 546
				h - 145, -- 547
				w - 40, -- 548
				math.max(h - 145, h - 145 - y) -- 549
			) -- 549
		end -- 549
		if conflict and panel == "code" then -- 549
			add(toNode(React.createElement( -- 553
				MobileButton, -- 555
				{ -- 555
					tag = "workspace-reload", -- 555
					x = 110, -- 555
					y = 24, -- 555
					width = 90, -- 555
					height = 36, -- 555
					text = zh and "载入磁盘" or "Reload", -- 555
					onTapped = function() -- 555
						local full = resolveWorkspaceFilePath(workspace, path) -- 563
						if not full then -- 563
							return -- 564
						end -- 564
						local content = Content:load(full) -- 565
						if content == nil then -- 565
							return -- 566
						end -- 566
						draft = content -- 567
						bases[path] = content -- 568
						__TS__Delete(drafts, path) -- 569
						conflict = false -- 570
						notice = "" -- 571
						render() -- 572
					end -- 562
				} -- 562
			))) -- 562
		end -- 562
		if focused and (panel == "code" or panel == "rename") and not busy() then -- 562
			editor.focus(false) -- 577
		end -- 577
		if notice ~= "" then -- 577
			add(toNode(React.createElement("label", { -- 579
				x = 20, -- 579
				y = 64, -- 579
				anchorX = 0, -- 579
				fontName = goTheme.font, -- 579
				fontSize = 12, -- 579
				text = notice, -- 579
				textWidth = w - 40, -- 579
				color3 = goTheme.danger, -- 579
				alignment = "Left" -- 579
			}))) -- 579
		end -- 579
	end -- 244
	local function back() -- 595
		if editor.isFocused() then -- 595
			editor.blur() -- 596
		elseif not saving and panel == "code" then -- 596
			switchTo("files") -- 597
		elseif not saving and panel == "rollback" then -- 597
			switchTo("changes") -- 598
		elseif not saving and panel == "rename" and options.panel ~= "rename" then -- 598
			switchTo("settings") -- 599
		else -- 599
			close() -- 600
		end -- 600
	end -- 595
	attachGamepad( -- 602
		host, -- 602
		{ -- 602
			initialTag = "workspace-close", -- 603
			isEnabled = function() return not closing and not disposed end, -- 604
			onBack = back, -- 605
			onScroll = function(amount) return scrollContent and scrollContent(amount) end, -- 606
			onActivate = function(target) -- 607
				if target.tag == "workspace-editor" then -- 607
					target:emit("GamepadActivate") -- 608
				elseif editor.isComposing() then -- 608
					editor.blur() -- 609
				else -- 609
					editor.blur() -- 611
					target:emit("Tapped") -- 612
				end -- 612
			end -- 607
		} -- 607
	) -- 607
	host:slot("CloseWorkspace", back) -- 616
	host:slot("SuspendLocalUI", editor.blur) -- 617
	host:onAppEvent(function(event) -- 618
		if event == "WillEnterBackground" or event == "DidEnterBackground" then -- 618
			editor.blur() -- 619
		end -- 619
	end) -- 618
	host:onCleanup(function() -- 621
		disposed = true -- 622
		editor.unmount() -- 623
	end) -- 621
	host:onAppChange(function(setting) -- 625
		if setting == "Size" then -- 625
			render() -- 626
		end -- 626
	end) -- 625
	render() -- 628
	host.position = Vec2(0, App.reducedMotion and 0 or -24) -- 629
	host:perform(Spawn( -- 630
		Opacity(0.18, 0, 1), -- 630
		Move(App.reducedMotion and 0 or 0.28, host.position, Vec2.zero, Ease.OutCubic) -- 630
	)) -- 630
	return host -- 631
end -- 50
return ____exports -- 50