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
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce -- 1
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
local reference = ____DoraX.reference -- 5
local toNode = ____DoraX.toNode -- 5
local ____Dora = require("Dora") -- 6
local App = ____Dora.App -- 7
local Color = ____Dora.Color -- 8
local Color3 = ____Dora.Color3 -- 9
local Content = ____Dora.Content -- 10
local DrawNode = ____Dora.DrawNode -- 11
local HttpServer = ____Dora.HttpServer -- 12
local Director = ____Dora.Director -- 13
local Ease = ____Dora.Ease -- 14
local Label = ____Dora.Label -- 15
local Move = ____Dora.Move -- 16
local Node = ____Dora.Node -- 17
local Path = ____Dora.Path -- 18
local Rect = ____Dora.Rect -- 20
local Vec2 = ____Dora.Vec2 -- 22
local sleep = ____Dora.sleep -- 23
local thread = ____Dora.thread -- 24
local Spawn = ____Dora.Spawn -- 25
local Opacity = ____Dora.Opacity -- 26
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 28
local ____Checkpoint = require("Agent.Tool.Checkpoint") -- 30
local applyFileChanges = ____Checkpoint.applyFileChanges -- 30
local createTask = ____Checkpoint.createTask -- 30
local reviewAppliedTaskChanges = ____Checkpoint.reviewAppliedTaskChanges -- 30
local restoreReviewedTaskChanges = ____Checkpoint.restoreReviewedTaskChanges -- 30
local setTaskStatus = ____Checkpoint.setTaskStatus -- 30
local ____Workspace = require("Agent.Tool.Workspace") -- 31
local resolveWorkspaceFilePath = ____Workspace.resolveWorkspaceFilePath -- 31
local ____Controls = require("Dev.Mobile.Controls") -- 32
local MobileButton = ____Controls.MobileButton -- 32
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 32
local ____Visual = require("Dev.Mobile.Visual") -- 33
local SceneSurface = ____Visual.SceneSurface -- 33
local ____TextInput = require("Dev.Mobile.TextInput") -- 34
local createTextInput = ____TextInput.createTextInput -- 34
local ____ProjectPresentation = require("Dev.Mobile.ProjectPresentation") -- 35
local saveProjectDisplayName = ____ProjectPresentation.saveProjectDisplayName -- 35
local ____Theme = require("Dev.Mobile.Theme") -- 36
local goTheme = ____Theme.goTheme -- 36
local ____WorkspaceDiff = require("Dev.Mobile.WorkspaceDiff") -- 37
local buildWorkspaceDiff = ____WorkspaceDiff.buildWorkspaceDiff -- 37
local function needsBuild(path) -- 47
	local ext = Path:getExt(path) -- 48
	local declaration = (ext == "ts" or ext == "tsx") and Path:getExt(Path:getName(path)) == "d" -- 49
	return not declaration and __TS__ArrayIndexOf({ -- 50
		"ts", -- 50
		"tsx", -- 50
		"lua", -- 50
		"yue", -- 50
		"tl", -- 50
		"xml", -- 50
		"yarn" -- 50
	}, ext) >= 0 -- 50
end -- 47
local function recentLogLines() -- 54
	local folder = Path(Content.writablePath, ".download") -- 55
	Content:mkdir(folder) -- 56
	local file = Path(folder, "go-runtime-log.tmp") -- 57
	if not App:saveLog(file) then -- 57
		return nil -- 58
	end -- 58
	local raw = Content:load(file) -- 59
	Content:remove(file) -- 60
	local ____end = string.len(raw) -- 61
	if string.sub(raw, ____end, ____end) == "\n" then -- 61
		____end = ____end - 1 -- 62
	end -- 62
	local lines = {} -- 63
	local stop = ____end -- 64
	do -- 64
		local i = ____end -- 65
		while i >= 0 and #lines < 100 do -- 65
			if i == 0 or string.byte(raw, i) == 10 then -- 65
				if ____end > 0 then -- 65
					lines[#lines + 1] = string.sub( -- 67
						raw, -- 67
						i + 1, -- 67
						string.sub(raw, stop, stop) == "\r" and stop - 1 or stop -- 67
					) -- 67
				end -- 67
				stop = i - 1 -- 68
			end -- 68
			i = i - 1 -- 65
		end -- 65
	end -- 65
	return __TS__ArrayReverse(lines) -- 71
end -- 54
function ____exports.startWorkspacePanel(options) -- 75
	local render -- 75
	local host = Node() -- 87
	host.tag = "go-workspace-panel" -- 88
	host.scaleX = App.devicePixelRatio -- 89
	host.scaleY = App.devicePixelRatio -- 90
	host:addTo(Director.systemUI, 2000) -- 91
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 92
	local panel = options.panel -- 93
	local path = "" -- 94
	local draft = options.panel == "rename" and options.entry.title or "" -- 95
	local notice = "" -- 96
	local disposed = false -- 97
	local closing = false -- 98
	local saving = false -- 99
	local conflict = false -- 100
	local scrollContent -- 101
	local reviewedChanges -- 102
	local expandedChanges = {} -- 103
	local expandedTaskId = 0 -- 104
	local function busy() -- 105
		return saving or options.isBusy() or HttpServer.wsConnectionCount > 0 -- 105
	end -- 105
	local ____options_state_0 = options.state -- 106
	local drafts = ____options_state_0.drafts -- 106
	local bases = ____options_state_0.bases -- 106
	local function makeEditor() -- 107
		return createTextInput({ -- 107
			fontSize = 13, -- 108
			fontName = panel == "rename" and goTheme.font or goTheme.monoFont, -- 109
			singleLine = panel == "rename", -- 110
			getText = function() return draft end, -- 111
			setText = function(text) -- 112
				draft = text -- 113
				if panel == "code" then -- 113
					drafts[path] = text -- 114
				end -- 114
			end, -- 112
			getPlaceholder = function() return "" end, -- 116
			isEnabled = function() return not disposed and not closing and not busy() and host.visible end -- 117
		}) -- 117
	end -- 107
	local editor = makeEditor() -- 119
	local function close() -- 120
		if closing or disposed or saving then -- 120
			return -- 121
		end -- 121
		closing = true -- 122
		editor.blur() -- 123
		host:stopAllActions() -- 124
		host:perform(Spawn( -- 125
			Opacity(0.18, host.opacity, 0), -- 127
			Move( -- 128
				App.reducedMotion and 0 or 0.18, -- 128
				host.position, -- 128
				App.reducedMotion and Vec2.zero or Vec2(0, -36), -- 128
				Ease.OutCubic -- 128
			) -- 128
		)) -- 128
		thread(function() -- 131
			sleep(App.reducedMotion and 0 or 0.18) -- 132
			if not disposed then -- 132
				host:removeFromParent(true) -- 134
				options.onClose() -- 135
			end -- 135
		end) -- 131
	end -- 120
	local function switchTo(next) -- 139
		editor.blur() -- 140
		editor.unmount() -- 141
		panel = next -- 142
		editor = makeEditor() -- 143
		notice = "" -- 144
		conflict = false -- 145
		render() -- 146
	end -- 139
	local function agentTaskId() -- 148
		local detail = options.getDetail() -- 149
		return detail.success and (detail.session.currentTaskId or 0) or 0 -- 150
	end -- 148
	local function taskId() -- 152
		return options.state.manualTaskId > 0 and agentTaskId() == options.state.agentTaskAtEdit and options.state.manualTaskId or agentTaskId() -- 153
	end -- 152
	local workspace = options.entry.workDir or "" -- 154
	local function checkBuild(target) -- 155
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 155
			local result -- 156
			local ____try = __TS__AsyncAwaiter(function() -- 156
				result = __TS__Await(build({ -- 158
					workDir = workspace, -- 158
					path = target, -- 158
					isCancelled = function() return disposed end -- 158
				})) -- 158
			end) -- 158
			____try = ____try.catch( -- 158
				____try, -- 158
				function(____, e) -- 158
					return __TS__AsyncAwaiter(function() -- 158
						result = { -- 160
							success = false, -- 160
							message = tostring(e) -- 160
						} -- 160
					end) -- 160
				end -- 160
			) -- 160
			__TS__Await(____try) -- 157
			if not disposed then -- 157
				if not result.success then -- 157
					options.state.failedBuilds[target] = true -- 163
				elseif target == "." then -- 163
					options.state.failedBuilds = {} -- 164
				else -- 164
					__TS__Delete(options.state.failedBuilds, target) -- 165
				end -- 165
			end -- 165
			return ____awaiter_resolve(nil, result) -- 165
		end) -- 165
	end -- 155
	local function save() -- 169
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 169
			if busy() or editor.isComposing() then -- 169
				return ____awaiter_resolve(nil) -- 169
			end -- 169
			if panel == "rename" then -- 169
				local title = (string.match((string.gsub(draft, "[%c]+", " ")), "^%s*(.-)%s*$")) or "" -- 172
				if title == "" then -- 172
					notice = zh and "请输入项目名称" or "Enter a project name" -- 174
					render() -- 175
					return ____awaiter_resolve(nil) -- 175
				end -- 175
				if workspace == "" or saveProjectDisplayName(workspace, title) then -- 175
					options.entry.title = title -- 179
					options.onChanged() -- 180
					if options.panel == "rename" then -- 180
						close() -- 181
					else -- 181
						switchTo("settings") -- 182
					end -- 182
				else -- 182
					notice = zh and "保存名称失败" or "Could not save name" -- 184
					render() -- 185
				end -- 185
				return ____awaiter_resolve(nil) -- 185
			end -- 185
			local fullPath = resolveWorkspaceFilePath(workspace, path) -- 189
			if not fullPath then -- 189
				return ____awaiter_resolve(nil) -- 189
			end -- 189
			if Content:load(fullPath) ~= bases[path] then -- 189
				conflict = true -- 192
				notice = zh and "磁盘文件已更新。保留草稿，或载入磁盘版本。" or "File changed. Keep this draft or reload from disk." -- 193
				render() -- 194
				return ____awaiter_resolve(nil) -- 194
			end -- 194
			local created = createTask(zh and "手动编辑项目文件" or "Edit project file") -- 197
			if not created.success then -- 197
				notice = created.message -- 199
				render() -- 200
				return ____awaiter_resolve(nil) -- 200
			end -- 200
			local result = applyFileChanges(created.taskId, workspace, {{path = path, op = "write", content = draft}}, {summary = "Go editor"}) -- 203
			setTaskStatus(created.taskId, result.success and "DONE" or "FAILED") -- 204
			if not result.success then -- 204
				notice = result.message -- 206
				render() -- 207
				return ____awaiter_resolve(nil) -- 207
			end -- 207
			options.state.manualTaskId = created.taskId -- 210
			options.state.agentTaskAtEdit = agentTaskId() -- 211
			bases[path] = draft -- 212
			__TS__Delete(drafts, path) -- 213
			saving = true -- 214
			notice = zh and "正在检查并构建…" or "Checking and building…" -- 215
			render() -- 216
			local checked = needsBuild(path) and __TS__Await(checkBuild(options.state.failedBuilds["."] and "." or path)) or ({success = true, message = ""}) -- 217
			saving = false -- 218
			if disposed then -- 218
				return ____awaiter_resolve(nil) -- 218
			end -- 218
			notice = checked.success and (zh and "已保存" or "Saved") or (zh and "已保存，构建失败：" or "Saved; build failed: ") .. checked.message -- 220
			local ____options_onChanged_2 = options.onChanged -- 221
			local ____checked_success_1 -- 221
			if checked.success then -- 221
				____checked_success_1 = nil -- 221
			else -- 221
				____checked_success_1 = notice -- 221
			end -- 221
			____options_onChanged_2(____checked_success_1) -- 221
			render() -- 222
		end) -- 222
	end -- 169
	local function restoreChanges() -- 224
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 224
			if busy() then -- 224
				return ____awaiter_resolve(nil) -- 224
			end -- 224
			local review = reviewedChanges -- 226
			reviewedChanges = nil -- 227
			panel = "changes" -- 228
			if not review or taskId() ~= review.taskId then -- 228
				notice = zh and "当前任务已更改，请重新查看修改。" or "The current task changed. Review its changes again." -- 230
				render() -- 231
				return ____awaiter_resolve(nil) -- 231
			end -- 231
			local restored = restoreReviewedTaskChanges(review, workspace) -- 234
			if not restored.success then -- 234
				notice = zh and restored.changedFile and "磁盘文件已更改，已取消回退：" .. restored.changedFile or restored.message -- 236
				render() -- 237
				return ____awaiter_resolve(nil) -- 237
			end -- 237
			notice = zh and "已回退" or "Restored" -- 240
			local buildError -- 241
			if __TS__ArraySome( -- 241
				review.files, -- 242
				function(____, file) return needsBuild(file.path) end -- 242
			) then -- 242
				saving = true -- 243
				render() -- 244
				local result = __TS__Await(checkBuild(".")) -- 245
				saving = false -- 246
				if disposed then -- 246
					return ____awaiter_resolve(nil) -- 246
				end -- 246
				if not result.success then -- 246
					buildError = result.message -- 249
					notice = buildError -- 250
				end -- 250
			end -- 250
			options.onChanged(buildError) -- 253
			render() -- 254
		end) -- 254
	end -- 224
	local function files() -- 256
		local result = {} -- 257
		local visit -- 258
		visit = function(folder, depth) -- 258
			if depth > 8 or #result >= 250 then -- 258
				return -- 259
			end -- 259
			for ____, file in ipairs(Content:getFiles(Path(workspace, folder))) do -- 260
				if #result >= 250 then -- 260
					break -- 261
				end -- 261
				if __TS__ArrayIndexOf( -- 261
					{ -- 262
						"ts", -- 262
						"tsx", -- 262
						"lua", -- 262
						"yue", -- 262
						"json", -- 262
						"md", -- 262
						"txt", -- 262
						"tl", -- 262
						"xml", -- 262
						"wa" -- 262
					}, -- 262
					Path:getExt(file) -- 262
				) >= 0 then -- 262
					result[#result + 1] = folder == "" and file or (folder .. "/") .. file -- 263
				end -- 263
			end -- 263
			for ____, dir in ipairs(Content:getDirs(Path(workspace, folder))) do -- 265
				if string.sub(dir, 1, 1) ~= "." and dir ~= "node_modules" and dir ~= "build" then -- 265
					visit(folder == "" and dir or (folder .. "/") .. dir, depth + 1) -- 266
				end -- 266
			end -- 266
		end -- 258
		if workspace ~= "" and Content:isdir(workspace) then -- 258
			visit("", 0) -- 268
		end -- 268
		return result -- 269
	end -- 256
	render = function() -- 271
		if disposed then -- 271
			return -- 272
		end -- 272
		scrollContent = nil -- 273
		local focused = editor.isFocused() -- 274
		editor.unmount() -- 275
		host:removeAllChildren() -- 276
		local safe = App.safeArea -- 277
		local ____App_visualSize_3 = App.visualSize -- 278
		local width = ____App_visualSize_3.width -- 278
		local height = ____App_visualSize_3.height -- 278
		local w = math.min(safe.width, 620) -- 279
		local h = math.min(safe.height - 20, panel == "rename" and 208 or (panel == "settings" and 260 or safe.height * 0.82)) -- 280
		local left = safe.left + (safe.width - w) / 2 -- 281
		local bottom = safe.bottom -- 282
		local title = panel == "code" and path or (zh and ({ -- 283
			files = "项目文件", -- 288
			changes = "修改记录", -- 289
			logs = "日志", -- 290
			settings = "项目设置", -- 291
			rename = "项目名称", -- 292
			rollback = "回退本轮修改" -- 293
		})[panel] or panel) -- 293
		local shell = toNode(React.createElement( -- 296
			"node", -- 296
			{ -- 296
				x = -width / 2, -- 296
				y = -height / 2, -- 296
				width = width, -- 296
				height = height, -- 296
				anchorX = 0, -- 296
				anchorY = 0, -- 296
				touchEnabled = true, -- 296
				swallowTouches = true -- 296
			}, -- 296
			React.createElement( -- 296
				"node", -- 296
				{ -- 296
					width = width, -- 296
					height = height, -- 296
					anchorX = 0, -- 296
					anchorY = 0, -- 296
					touchEnabled = true, -- 296
					swallowTouches = true, -- 296
					onTapped = close -- 296
				}, -- 296
				React.createElement( -- 296
					"draw-node", -- 296
					{x = width / 2, y = height / 2}, -- 296
					React.createElement("rect-shape", {width = width, height = height, fillColor = goTheme.scrim}) -- 296
				) -- 296
			), -- 296
			React.createElement( -- 296
				"node", -- 296
				{ -- 296
					tag = "workspace-sheet", -- 296
					x = left, -- 296
					y = bottom, -- 296
					width = w, -- 296
					height = h, -- 296
					anchorX = 0, -- 296
					anchorY = 0, -- 296
					touchEnabled = true, -- 296
					swallowTouches = true -- 296
				}, -- 296
				React.createElement(MobilePanelSurface, {width = w, height = h}), -- 296
				React.createElement(SceneSurface, { -- 296
					x = w / 2 - 17, -- 296
					y = h - 10, -- 296
					width = 34, -- 296
					height = 3, -- 296
					radius = 1.5, -- 296
					fillColor = goTheme.border -- 296
				}), -- 296
				React.createElement("label", { -- 296
					x = 22, -- 296
					y = h - 36, -- 296
					anchorX = 0, -- 296
					fontName = goTheme.font, -- 296
					fontSize = 16, -- 296
					text = title, -- 296
					textWidth = w - 85, -- 296
					alignment = "Left", -- 296
					color3 = goTheme.text -- 296
				}), -- 296
				React.createElement( -- 296
					"node", -- 296
					{ -- 296
						tag = "workspace-close", -- 296
						x = w - 54, -- 296
						y = h - 54, -- 296
						width = 36, -- 296
						height = 36, -- 296
						anchorX = 0, -- 296
						anchorY = 0, -- 296
						touchEnabled = true, -- 296
						swallowTouches = true, -- 296
						onMount = pressFeedback, -- 296
						onTapped = close -- 296
					}, -- 296
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 296
				) -- 296
			) -- 296
		)) -- 296
		host:addChild(shell) -- 345
		local sheet = shell:getChildByTag("workspace-sheet") -- 346
		local function add(node) -- 347
			if node then -- 347
				sheet:addChild(node) -- 348
			end -- 348
		end -- 347
		if panel == "code" or panel == "rename" then -- 347
			local area = Node() -- 351
			area.tag = "workspace-editor" -- 352
			area.anchor = Vec2.zero -- 353
			area.position = Vec2(20, 80) -- 354
			area.width = w - 40 -- 355
			area.height = panel == "rename" and 48 or h - 155 -- 356
			sheet:addChild(area) -- 357
			editor.mount(area) -- 358
			add(toNode(React.createElement( -- 359
				MobileButton, -- 361
				{ -- 361
					tag = "workspace-save", -- 361
					x = w - 110, -- 361
					y = 24, -- 361
					width = 90, -- 361
					height = 36, -- 361
					text = saving and (zh and "构建中" or "Building") or (zh and "保存" or "Save"), -- 361
					primary = true, -- 361
					disabled = busy(), -- 361
					onTapped = function() -- 361
						save() -- 371
					end -- 370
				} -- 370
			))) -- 370
			add(toNode(React.createElement( -- 376
				MobileButton, -- 378
				{ -- 378
					tag = "workspace-editor-back", -- 378
					x = 20, -- 378
					y = 24, -- 378
					width = 76, -- 378
					height = 36, -- 378
					text = options.panel == "rename" and (zh and "取消" or "Cancel") or (zh and "返回" or "Back"), -- 378
					disabled = saving, -- 378
					onTapped = function() -- 378
						local ____temp_4 -- 386
						if options.panel == "rename" then -- 386
							____temp_4 = close() -- 386
						else -- 386
							____temp_4 = switchTo(panel == "rename" and "settings" or "files") -- 386
						end -- 386
						return ____temp_4 -- 386
					end -- 386
				} -- 386
			))) -- 386
		elseif panel == "settings" then -- 386
			local labels = zh and ({"项目名称", "模型配置", "导出项目快照"}) or ({"Project name", "Model", "Export project"}) -- 391
			__TS__ArrayForEach( -- 392
				__TS__ArraySlice( -- 392
					labels, -- 392
					0, -- 392
					(workspace == "" or App.platform == "Web" or not options.canExport()) and 2 or 3 -- 392
				), -- 392
				function(____, text, i) return add(toNode(React.createElement( -- 392
					"node", -- 392
					{ -- 392
						onMount = pressFeedback, -- 392
						tag = "workspace-setting-" .. tostring(i), -- 392
						x = 20, -- 392
						y = h - 115 - i * 52, -- 392
						width = w - 40, -- 392
						height = 44, -- 392
						anchorX = 0, -- 392
						anchorY = 0, -- 392
						touchEnabled = true, -- 392
						swallowTouches = true, -- 392
						onTapped = function() -- 392
							if i == 0 then -- 392
								draft = options.entry.title -- 408
								switchTo("rename") -- 409
							else -- 409
								close() -- 411
								thread(function() -- 412
									sleep(0.2) -- 413
									if i == 1 then -- 413
										options.onModel() -- 414
									else -- 414
										options.onExport() -- 415
									end -- 415
								end) -- 412
							end -- 412
						end -- 406
					}, -- 406
					React.createElement("label", { -- 406
						x = 0, -- 406
						y = 22, -- 406
						anchorX = 0, -- 406
						fontName = goTheme.font, -- 406
						fontSize = 13, -- 406
						text = text, -- 406
						color3 = goTheme.buttonText, -- 406
						alignment = "Left" -- 406
					}) -- 406
				))) end -- 406
			) -- 406
		elseif panel == "rollback" then -- 406
			add(toNode(React.createElement("label", { -- 435
				x = 22, -- 435
				y = h - 98, -- 435
				anchorX = 0, -- 435
				anchorY = 1, -- 435
				fontName = goTheme.font, -- 435
				fontSize = 14, -- 435
				text = zh and "恢复本轮修改前的文件，对话记录会保留。" or "Restore files before this task. Chat history stays.", -- 435
				textWidth = w - 44, -- 435
				alignment = "Left", -- 435
				color3 = goTheme.buttonText -- 435
			}))) -- 435
			add(toNode(React.createElement( -- 451
				MobileButton, -- 453
				{ -- 453
					tag = "workspace-rollback-confirm", -- 453
					x = w - 140, -- 453
					y = 30, -- 453
					width = 120, -- 453
					text = zh and "确认回退" or "Restore", -- 453
					disabled = busy(), -- 453
					onTapped = function() -- 453
						restoreChanges() -- 460
					end -- 460
				} -- 460
			))) -- 460
		else -- 460
			local scroll = ScrollArea({width = w - 40, height = h - 145, paddingX = 0, scrollBar = false}) -- 465
			scroll.tag = "workspace-scroll" -- 466
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2) -- 467
			sheet:addChild(scroll) -- 468
			local viewWidth = w - 40 -- 469
			local viewHeight = h - 145 -- 470
			local y = viewHeight -- 471
			local maxOffset = 0 -- 472
			scrollContent = function(amount) -- 473
				scroll.offset = Vec2( -- 474
					0, -- 474
					math.max( -- 474
						0, -- 474
						math.min(maxOffset, scroll.offset.y + amount) -- 474
					) -- 474
				) -- 474
				scroll.view:moveAndCullItems(Vec2.zero) -- 475
			end -- 473
			local function resizeList() -- 477
				maxOffset = math.max(0, -y) -- 478
				scroll:resetSize(viewWidth, viewHeight, viewWidth, viewHeight + maxOffset) -- 479
			end -- 477
			local function text(value, color, inset) -- 481
				if color == nil then -- 481
					color = goTheme.buttonText -- 481
				end -- 481
				if inset == nil then -- 481
					inset = 0 -- 481
				end -- 481
				local label = Label(goTheme.font, 13, true) -- 482
				if not label then -- 482
					return -- 483
				end -- 483
				label.anchor = Vec2(0, 1) -- 484
				label.position = Vec2(inset, y) -- 485
				label.textWidth = viewWidth - inset - 8 -- 486
				label.alignment = "Left" -- 487
				label.color3 = Color3(color) -- 488
				label.text = value -- 489
				scroll.view:addChild(label) -- 490
				y = y - (label.height + 14) -- 491
			end -- 481
			local function renderDiff(file, hunks) -- 493
				if not hunks or #hunks == 0 then -- 493
					text(hunks and (zh and "没有文本行变更" or "No changed text lines") or (zh and "请在 Web IDE 查看此文件的完整差异" or "View this file's full diff in Web IDE"), goTheme.muted, 26) -- 495
					return -- 497
				end -- 497
				local block = Node() -- 499
				block.tag = "workspace-change-diff-" .. file -- 500
				block.anchor = Vec2.zero -- 501
				local contentNode = Node() -- 502
				block:addChild(contentNode) -- 503
				local background = DrawNode() -- 504
				background.order = -1 -- 505
				contentNode:addChild(background) -- 506
				local width = viewWidth - 30 -- 507
				local height = 0 -- 508
				local function row(value, tag, foreground, fill) -- 509
					local label = Label(goTheme.monoFont, 12, true) -- 510
					if not label then -- 510
						return -- 511
					end -- 511
					label.tag = tag -- 512
					label.anchor = Vec2(0, 1) -- 513
					label.position = Vec2(7, -height - 3) -- 514
					label.textWidth = width - 14 -- 515
					label.alignment = "Left" -- 516
					label.color3 = Color3(foreground) -- 517
					label.text = value -- 518
					local rowHeight = math.max(20, label.height + 6) -- 519
					background:drawRect( -- 520
						Rect(0, -height - rowHeight, width, rowHeight), -- 520
						Color(fill) -- 520
					) -- 520
					contentNode:addChild(label) -- 521
					height = height + rowHeight -- 522
				end -- 509
				local remaining = 200 -- 524
				for ____, hunk in ipairs(hunks) do -- 525
					row( -- 526
						((((((("@@ -" .. tostring(hunk.oldStart)) .. ",") .. tostring(hunk.oldCount)) .. " +") .. tostring(hunk.newStart)) .. ",") .. tostring(hunk.newCount)) .. " @@", -- 526
						"workspace-diff-hunk", -- 527
						goTheme.muted, -- 527
						goTheme.panelRaised -- 527
					) -- 527
					for ____, line in ipairs(hunk.lines) do -- 528
						if remaining == 0 then -- 528
							break -- 529
						end -- 529
						remaining = remaining - 1 -- 530
						local content = (string.gsub(line.text, "\r?\n$", "")) -- 531
						local ____end = utf8.offset(content, 241) -- 532
						if ____end ~= nil and ____end <= #content then -- 532
							content = string.sub(content, 1, ____end - 1) .. "…" -- 533
						elseif line.kind ~= "context" and string.sub(line.text, -1) ~= "\n" then -- 533
							content = content .. (zh and "  [末尾无换行]" or "  [no final newline]") -- 535
						end -- 535
						if line.kind == "add" then -- 535
							row("+ " .. content, "workspace-diff-add", 4289189019, 4280562983) -- 537
						elseif line.kind == "delete" then -- 537
							row("− " .. content, "workspace-diff-delete", 4294222491, 4282394662) -- 538
						else -- 538
							row("  " .. content, "workspace-diff-context", goTheme.buttonText, goTheme.panel) -- 539
						end -- 539
					end -- 539
					if remaining == 0 then -- 539
						break -- 541
					end -- 541
				end -- 541
				block.width = width -- 543
				block.height = height -- 544
				block.position = Vec2(26, y - height) -- 545
				contentNode.y = height -- 546
				scroll.view:addChild(block) -- 547
				y = y - (height + 8) -- 548
				if remaining == 0 and __TS__ArrayReduce( -- 548
					hunks, -- 549
					function(____, count, hunk) return count + #hunk.lines end, -- 549
					0 -- 549
				) > 200 then -- 549
					text(zh and "其余差异可在 Web IDE 查看" or "View the rest of the diff in Web IDE", goTheme.muted, 26) -- 550
				end -- 550
			end -- 493
			local function fileRow(file, tag, onTapped, expanded) -- 553
				local label = reference() -- 554
				local chevron = reference() -- 555
				local textX = expanded == nil and 4 or 26 -- 556
				local ____toNode_9 = toNode -- 557
				local ____React_createElement_8 = React.createElement -- 557
				local ____temp_6 = { -- 557
					tag = tag, -- 557
					onMount = pressFeedback, -- 557
					width = viewWidth, -- 557
					anchorX = 0, -- 557
					anchorY = 0, -- 557
					touchEnabled = true, -- 557
					swallowTouches = true, -- 557
					onTapped = onTapped -- 557
				} -- 557
				local ____React_createElement_result_7 = React.createElement("label", { -- 557
					ref = label, -- 557
					x = textX, -- 557
					anchorX = 0, -- 557
					fontName = goTheme.font, -- 557
					fontSize = 12, -- 557
					text = file, -- 557
					textWidth = viewWidth - textX - 11, -- 557
					alignment = "Left", -- 557
					color3 = goTheme.buttonText -- 557
				}) -- 557
				local ____temp_5 -- 562
				if expanded == nil then -- 562
					____temp_5 = nil -- 562
				else -- 562
					____temp_5 = React.createElement( -- 562
						"node", -- 562
						{ref = chevron, x = 12, angle = expanded and 0 or 90}, -- 562
						React.createElement(GoIcon, { -- 562
							name = "dropdown", -- 562
							x = -6, -- 562
							y = -6, -- 562
							size = 12, -- 562
							color = expanded and goTheme.brand or goTheme.muted -- 562
						}) -- 562
					) -- 562
				end -- 562
				local row = ____toNode_9(____React_createElement_8("node", ____temp_6, ____React_createElement_result_7, ____temp_5)) -- 557
				local ____math_max_12 = math.max -- 567
				local ____opt_10 = label.current -- 567
				local rowHeight = ____math_max_12(40, (____opt_10 and ____opt_10.height or 0) + 12) -- 567
				if row then -- 567
					row.height = rowHeight -- 569
					row.y = y - rowHeight -- 570
					if label.current then -- 570
						label.current.y = rowHeight / 2 -- 571
					end -- 571
					if chevron.current then -- 571
						chevron.current.y = rowHeight / 2 -- 572
					end -- 572
					scroll.view:addChild(row) -- 573
				end -- 573
				y = y - (rowHeight + 4) -- 575
			end -- 553
			if panel == "files" then -- 553
				local list = files() -- 578
				if #list == 0 then -- 578
					text(zh and "还没有项目文件" or "No project files yet") -- 579
				end -- 579
				__TS__ArrayForEach( -- 580
					list, -- 580
					function(____, file) return fileRow( -- 580
						file, -- 580
						"workspace-file-" .. file, -- 580
						function() -- 580
							local resolved = resolveWorkspaceFilePath(workspace, file) -- 581
							if not resolved then -- 581
								return -- 582
							end -- 582
							local content = Content:load(resolved) -- 583
							if content == nil then -- 583
								notice = zh and "无法读取文件" or "Cannot read file" -- 585
								render() -- 586
								return -- 587
							end -- 587
							if #content > 128000 then -- 587
								notice = zh and "文件过大，请在 Web IDE 打开" or "Open large files in Web IDE" -- 590
								render() -- 591
								return -- 592
							end -- 592
							path = file -- 594
							if drafts[file] == nil then -- 594
								bases[file] = content -- 595
							end -- 595
							draft = drafts[file] or content -- 596
							switchTo("code") -- 597
						end -- 580
					) end -- 580
				) -- 580
			elseif panel == "changes" then -- 580
				local id = taskId() -- 600
				if expandedTaskId ~= id then -- 600
					expandedTaskId = id -- 602
					expandedChanges = {} -- 603
				end -- 603
				local ____temp_13 -- 605
				if id > 0 then -- 605
					____temp_13 = reviewAppliedTaskChanges(id) -- 605
				else -- 605
					____temp_13 = nil -- 605
				end -- 605
				local review = ____temp_13 -- 605
				if review and #review.files > 0 then -- 605
					local diffs = {} -- 607
					local renderRows -- 608
					renderRows = function() -- 608
						for ____, file in ipairs(review.files) do -- 609
							local expanded = expandedChanges[file.path] == true -- 610
							fileRow( -- 611
								file.path, -- 611
								"workspace-change-file-" .. file.path, -- 611
								function() -- 611
									expandedChanges[file.path] = not expanded -- 612
									local offset = scroll.offset.y -- 613
									scroll:unschedule() -- 614
									scroll.offset = Vec2.zero -- 615
									scroll.view:removeAllChildren() -- 616
									y = viewHeight -- 617
									renderRows() -- 618
									resizeList() -- 619
									if scrollContent ~= nil then -- 619
										scrollContent(offset) -- 620
									end -- 620
								end, -- 611
								expanded -- 621
							) -- 621
							if expanded then -- 621
								if diffs[file.path] == nil then -- 621
									diffs[file.path] = buildWorkspaceDiff(file.beforeContent, file.afterContent) or false -- 624
								end -- 624
								local diff = diffs[file.path] -- 626
								renderDiff(file.path, diff or nil) -- 627
							end -- 627
						end -- 627
					end -- 608
					renderRows() -- 631
					add(toNode(React.createElement( -- 632
						MobileButton, -- 634
						{ -- 634
							tag = "workspace-rollback", -- 634
							x = 20, -- 634
							y = 20, -- 634
							width = 150, -- 634
							height = 36, -- 634
							text = zh and "回退本轮修改" or "Restore task", -- 634
							disabled = busy(), -- 634
							onTapped = function() -- 634
								reviewedChanges = review -- 643
								switchTo("rollback") -- 644
							end -- 642
						} -- 642
					))) -- 642
				else -- 642
					text(zh and "当前没有待查看的修改" or "No changes to review") -- 649
				end -- 649
			else -- 649
				local lines = recentLogLines() -- 651
				if not lines then -- 651
					text(zh and "无法读取日志" or "Could not read log") -- 652
				elseif #lines == 0 then -- 652
					text(zh and "暂无日志" or "No logs yet") -- 653
				else -- 653
					for ____, line in ipairs(lines) do -- 654
						text(line) -- 654
					end -- 654
				end -- 654
			end -- 654
			resizeList() -- 656
			if panel == "logs" then -- 656
				scrollContent(maxOffset) -- 657
			end -- 657
		end -- 657
		if conflict and panel == "code" then -- 657
			add(toNode(React.createElement( -- 660
				MobileButton, -- 662
				{ -- 662
					tag = "workspace-reload", -- 662
					x = 110, -- 662
					y = 24, -- 662
					width = 90, -- 662
					height = 36, -- 662
					text = zh and "载入磁盘" or "Reload", -- 662
					onTapped = function() -- 662
						local full = resolveWorkspaceFilePath(workspace, path) -- 670
						if not full then -- 670
							return -- 671
						end -- 671
						local content = Content:load(full) -- 672
						if content == nil then -- 672
							return -- 673
						end -- 673
						draft = content -- 674
						bases[path] = content -- 675
						__TS__Delete(drafts, path) -- 676
						conflict = false -- 677
						notice = "" -- 678
						render() -- 679
					end -- 669
				} -- 669
			))) -- 669
		end -- 669
		if focused and (panel == "code" or panel == "rename") and not busy() then -- 669
			editor.focus(false) -- 684
		end -- 684
		if notice ~= "" then -- 684
			add(toNode(React.createElement("label", { -- 686
				x = 20, -- 686
				y = 64, -- 686
				anchorX = 0, -- 686
				fontName = goTheme.font, -- 686
				fontSize = 12, -- 686
				text = notice, -- 686
				textWidth = w - 40, -- 686
				color3 = goTheme.danger, -- 686
				alignment = "Left" -- 686
			}))) -- 686
		end -- 686
	end -- 271
	local function back() -- 702
		if editor.isFocused() then -- 702
			editor.blur() -- 703
		elseif not saving and panel == "code" then -- 703
			switchTo("files") -- 704
		elseif not saving and panel == "rollback" then -- 704
			switchTo("changes") -- 705
		elseif not saving and panel == "rename" and options.panel ~= "rename" then -- 705
			switchTo("settings") -- 706
		else -- 706
			close() -- 707
		end -- 707
	end -- 702
	attachGamepad( -- 709
		host, -- 709
		{ -- 709
			initialTag = "workspace-close", -- 710
			isEnabled = function() return not closing and not disposed end, -- 711
			onBack = back, -- 712
			onScroll = function(amount) return scrollContent and scrollContent(amount) end, -- 713
			onActivate = function(target) -- 714
				if target.tag == "workspace-editor" then -- 714
					target:emit("GamepadActivate") -- 715
				elseif editor.isComposing() then -- 715
					editor.blur() -- 716
				else -- 716
					editor.blur() -- 718
					target:emit("Tapped") -- 719
				end -- 719
			end -- 714
		} -- 714
	) -- 714
	host:slot("CloseWorkspace", back) -- 723
	host:slot("SuspendLocalUI", editor.blur) -- 724
	host:onAppEvent(function(event) -- 725
		if event == "WillEnterBackground" or event == "DidEnterBackground" then -- 725
			editor.blur() -- 726
		end -- 726
	end) -- 725
	host:onCleanup(function() -- 728
		disposed = true -- 729
		editor.unmount() -- 730
	end) -- 728
	host:onAppChange(function(setting) -- 732
		if setting == "Size" then -- 732
			render() -- 733
		end -- 733
	end) -- 732
	render() -- 735
	host.position = Vec2(0, App.reducedMotion and 0 or -24) -- 736
	host:perform(Spawn( -- 737
		Opacity(0.18, 0, 1), -- 737
		Move(App.reducedMotion and 0 or 0.28, host.position, Vec2.zero, Ease.OutCubic) -- 737
	)) -- 737
	return host -- 738
end -- 75
return ____exports -- 75