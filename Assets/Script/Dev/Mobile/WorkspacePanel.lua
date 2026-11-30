-- [tsx]: WorkspacePanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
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
local getTaskChangeSetDiff = ____Checkpoint.getTaskChangeSetDiff -- 27
local rollbackTaskChangeSet = ____Checkpoint.rollbackTaskChangeSet -- 27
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
function ____exports.startWorkspacePanel(options) -- 44
	local render -- 44
	local host = Node() -- 56
	host.tag = "go-workspace-panel" -- 57
	host.scaleX = App.devicePixelRatio -- 58
	host.scaleY = App.devicePixelRatio -- 59
	host:addTo(Director.systemUI, 2000) -- 60
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 61
	local panel = options.panel -- 62
	local path = "" -- 63
	local draft = options.panel == "rename" and options.entry.title or "" -- 64
	local notice = "" -- 65
	local disposed = false -- 66
	local closing = false -- 67
	local saving = false -- 68
	local conflict = false -- 69
	local scrollContent -- 70
	local function busy() -- 71
		return saving or options.isBusy() or HttpServer.wsConnectionCount > 0 -- 71
	end -- 71
	local ____options_state_0 = options.state -- 72
	local drafts = ____options_state_0.drafts -- 72
	local bases = ____options_state_0.bases -- 72
	local function makeEditor() -- 73
		return createTextInput({ -- 73
			fontSize = 13, -- 74
			fontName = panel == "rename" and goTheme.font or goTheme.monoFont, -- 75
			singleLine = panel == "rename", -- 76
			getText = function() return draft end, -- 77
			setText = function(text) -- 78
				draft = text -- 79
				if panel == "code" then -- 79
					drafts[path] = text -- 80
				end -- 80
			end, -- 78
			getPlaceholder = function() return "" end, -- 82
			isEnabled = function() return not disposed and not closing and not busy() and host.visible end -- 83
		}) -- 83
	end -- 73
	local editor = makeEditor() -- 85
	local function close() -- 86
		if closing or disposed or saving then -- 86
			return -- 87
		end -- 87
		closing = true -- 88
		editor.blur() -- 89
		host:stopAllActions() -- 90
		host:perform(Spawn( -- 91
			Opacity(0.18, host.opacity, 0), -- 93
			Move( -- 94
				App.reducedMotion and 0 or 0.18, -- 94
				host.position, -- 94
				App.reducedMotion and Vec2.zero or Vec2(0, -36), -- 94
				Ease.OutCubic -- 94
			) -- 94
		)) -- 94
		thread(function() -- 97
			sleep(App.reducedMotion and 0 or 0.18) -- 98
			if not disposed then -- 98
				host:removeFromParent(true) -- 100
				options.onClose() -- 101
			end -- 101
		end) -- 97
	end -- 86
	local function switchTo(next) -- 105
		editor.blur() -- 106
		editor.unmount() -- 107
		panel = next -- 108
		editor = makeEditor() -- 109
		notice = "" -- 110
		conflict = false -- 111
		render() -- 112
	end -- 105
	local function agentTaskId() -- 114
		local detail = options.getDetail() -- 115
		return detail.success and (detail.session.currentTaskId or 0) or 0 -- 116
	end -- 114
	local function taskId() -- 118
		return options.state.manualTaskId > 0 and agentTaskId() == options.state.agentTaskAtEdit and options.state.manualTaskId or agentTaskId() -- 119
	end -- 118
	local workspace = options.entry.workDir or "" -- 120
	local function checkBuild(target) -- 121
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 121
			local result -- 122
			local ____try = __TS__AsyncAwaiter(function() -- 122
				result = __TS__Await(build({ -- 124
					workDir = workspace, -- 124
					path = target, -- 124
					isCancelled = function() return disposed end -- 124
				})) -- 124
			end) -- 124
			____try = ____try.catch( -- 124
				____try, -- 124
				function(____, e) -- 124
					return __TS__AsyncAwaiter(function() -- 124
						result = { -- 126
							success = false, -- 126
							message = tostring(e) -- 126
						} -- 126
					end) -- 126
				end -- 126
			) -- 126
			__TS__Await(____try) -- 123
			if not disposed then -- 123
				if not result.success then -- 123
					options.state.failedBuilds[target] = true -- 129
				elseif target == "." then -- 129
					options.state.failedBuilds = {} -- 130
				else -- 130
					__TS__Delete(options.state.failedBuilds, target) -- 131
				end -- 131
			end -- 131
			return ____awaiter_resolve(nil, result) -- 131
		end) -- 131
	end -- 121
	local function save() -- 135
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 135
			if busy() or editor.isComposing() then -- 135
				return ____awaiter_resolve(nil) -- 135
			end -- 135
			if panel == "rename" then -- 135
				local title = (string.match((string.gsub(draft, "[%c]+", " ")), "^%s*(.-)%s*$")) or "" -- 138
				if title == "" then -- 138
					notice = zh and "请输入项目名称" or "Enter a project name" -- 140
					render() -- 141
					return ____awaiter_resolve(nil) -- 141
				end -- 141
				if workspace == "" or saveProjectDisplayName(workspace, title) then -- 141
					options.entry.title = title -- 145
					options.onChanged() -- 146
					if options.panel == "rename" then -- 146
						close() -- 147
					else -- 147
						switchTo("settings") -- 148
					end -- 148
				else -- 148
					notice = zh and "保存名称失败" or "Could not save name" -- 150
					render() -- 151
				end -- 151
				return ____awaiter_resolve(nil) -- 151
			end -- 151
			local fullPath = resolveWorkspaceFilePath(workspace, path) -- 155
			if not fullPath then -- 155
				return ____awaiter_resolve(nil) -- 155
			end -- 155
			if Content:load(fullPath) ~= bases[path] then -- 155
				conflict = true -- 158
				notice = zh and "磁盘文件已更新。保留草稿，或载入磁盘版本。" or "File changed. Keep this draft or reload from disk." -- 159
				render() -- 160
				return ____awaiter_resolve(nil) -- 160
			end -- 160
			local created = createTask(zh and "手动编辑项目文件" or "Edit project file") -- 163
			if not created.success then -- 163
				notice = created.message -- 165
				render() -- 166
				return ____awaiter_resolve(nil) -- 166
			end -- 166
			local result = applyFileChanges(created.taskId, workspace, {{path = path, op = "write", content = draft}}, {summary = "Go editor"}) -- 169
			setTaskStatus(created.taskId, result.success and "DONE" or "FAILED") -- 170
			if not result.success then -- 170
				notice = result.message -- 172
				render() -- 173
				return ____awaiter_resolve(nil) -- 173
			end -- 173
			options.state.manualTaskId = created.taskId -- 176
			options.state.agentTaskAtEdit = agentTaskId() -- 177
			bases[path] = draft -- 178
			__TS__Delete(drafts, path) -- 179
			saving = true -- 180
			notice = zh and "正在检查并构建…" or "Checking and building…" -- 181
			render() -- 182
			local compiled = __TS__ArrayIndexOf( -- 183
				{ -- 183
					"ts", -- 183
					"tsx", -- 183
					"lua", -- 183
					"yue", -- 183
					"tl", -- 183
					"xml", -- 183
					"yarn" -- 183
				}, -- 183
				Path:getExt(path) -- 183
			) >= 0 -- 183
			local checked = compiled and __TS__Await(checkBuild(options.state.failedBuilds["."] and "." or path)) or ({success = true, message = ""}) -- 184
			saving = false -- 185
			if disposed then -- 185
				return ____awaiter_resolve(nil) -- 185
			end -- 185
			notice = checked.success and (zh and "已保存" or "Saved") or (zh and "已保存，构建失败：" or "Saved; build failed: ") .. checked.message -- 187
			local ____options_onChanged_2 = options.onChanged -- 188
			local ____checked_success_1 -- 188
			if checked.success then -- 188
				____checked_success_1 = nil -- 188
			else -- 188
				____checked_success_1 = notice -- 188
			end -- 188
			____options_onChanged_2(____checked_success_1) -- 188
			render() -- 189
		end) -- 189
	end -- 135
	local function files() -- 191
		local result = {} -- 192
		local visit -- 193
		visit = function(folder, depth) -- 193
			if depth > 8 or #result >= 250 then -- 193
				return -- 194
			end -- 194
			for ____, file in ipairs(Content:getFiles(Path(workspace, folder))) do -- 195
				if #result >= 250 then -- 195
					break -- 196
				end -- 196
				if __TS__ArrayIndexOf( -- 196
					{ -- 197
						"ts", -- 197
						"tsx", -- 197
						"lua", -- 197
						"yue", -- 197
						"json", -- 197
						"md", -- 197
						"txt", -- 197
						"tl", -- 197
						"xml", -- 197
						"wa" -- 197
					}, -- 197
					Path:getExt(file) -- 197
				) >= 0 then -- 197
					result[#result + 1] = folder == "" and file or (folder .. "/") .. file -- 198
				end -- 198
			end -- 198
			for ____, dir in ipairs(Content:getDirs(Path(workspace, folder))) do -- 200
				if string.sub(dir, 1, 1) ~= "." and dir ~= "node_modules" and dir ~= "build" then -- 200
					visit(folder == "" and dir or (folder .. "/") .. dir, depth + 1) -- 201
				end -- 201
			end -- 201
		end -- 193
		if workspace ~= "" and Content:isdir(workspace) then -- 193
			visit("", 0) -- 203
		end -- 203
		return result -- 204
	end -- 191
	render = function() -- 206
		if disposed then -- 206
			return -- 207
		end -- 207
		scrollContent = nil -- 208
		local focused = editor.isFocused() -- 209
		editor.unmount() -- 210
		host:removeAllChildren() -- 211
		local safe = App.safeArea -- 212
		local ____App_visualSize_3 = App.visualSize -- 213
		local width = ____App_visualSize_3.width -- 213
		local height = ____App_visualSize_3.height -- 213
		local w = math.min(safe.width, 620) -- 214
		local h = math.min(safe.height - 20, panel == "rename" and 208 or (panel == "settings" and 260 or safe.height * 0.82)) -- 215
		local left = safe.left + (safe.width - w) / 2 -- 216
		local bottom = safe.bottom -- 217
		local title = panel == "code" and path or (zh and ({ -- 218
			files = "项目文件", -- 223
			changes = "修改记录", -- 224
			logs = "运行日志", -- 225
			settings = "项目设置", -- 226
			rename = "项目名称", -- 227
			rollback = "回退本轮修改" -- 228
		})[panel] or panel) -- 228
		local shell = toNode(React.createElement( -- 231
			"node", -- 231
			{ -- 231
				x = -width / 2, -- 231
				y = -height / 2, -- 231
				width = width, -- 231
				height = height, -- 231
				anchorX = 0, -- 231
				anchorY = 0, -- 231
				touchEnabled = true, -- 231
				swallowTouches = true -- 231
			}, -- 231
			React.createElement( -- 231
				"node", -- 231
				{ -- 231
					width = width, -- 231
					height = height, -- 231
					anchorX = 0, -- 231
					anchorY = 0, -- 231
					touchEnabled = true, -- 231
					swallowTouches = true, -- 231
					onTapped = close -- 231
				}, -- 231
				React.createElement( -- 231
					"draw-node", -- 231
					{x = width / 2, y = height / 2}, -- 231
					React.createElement("rect-shape", {width = width, height = height, fillColor = 1716607557}) -- 231
				) -- 231
			), -- 231
			React.createElement( -- 231
				"node", -- 231
				{ -- 231
					tag = "workspace-sheet", -- 231
					x = left, -- 231
					y = bottom, -- 231
					width = w, -- 231
					height = h, -- 231
					anchorX = 0, -- 231
					anchorY = 0, -- 231
					touchEnabled = true, -- 231
					swallowTouches = true -- 231
				}, -- 231
				React.createElement(MobilePanelSurface, {width = w, height = h}), -- 231
				React.createElement(SceneSurface, { -- 231
					x = w / 2 - 17, -- 231
					y = h - 10, -- 231
					width = 34, -- 231
					height = 3, -- 231
					radius = 1.5, -- 231
					fillColor = goTheme.border -- 231
				}), -- 231
				React.createElement("label", { -- 231
					x = 22, -- 231
					y = h - 36, -- 231
					anchorX = 0, -- 231
					fontName = goTheme.font, -- 231
					fontSize = 16, -- 231
					text = title, -- 231
					textWidth = w - 85, -- 231
					alignment = "Left", -- 231
					color3 = 3159339 -- 231
				}), -- 231
				React.createElement( -- 231
					"node", -- 231
					{ -- 231
						tag = "workspace-close", -- 231
						x = w - 54, -- 231
						y = h - 54, -- 231
						width = 36, -- 231
						height = 36, -- 231
						anchorX = 0, -- 231
						anchorY = 0, -- 231
						touchEnabled = true, -- 231
						swallowTouches = true, -- 231
						onMount = pressFeedback, -- 231
						onTapped = close -- 231
					}, -- 231
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 231
				) -- 231
			) -- 231
		)) -- 231
		host:addChild(shell) -- 280
		local sheet = shell:getChildByTag("workspace-sheet") -- 281
		local function add(node) -- 282
			if node then -- 282
				sheet:addChild(node) -- 283
			end -- 283
		end -- 282
		if panel == "code" or panel == "rename" then -- 282
			local area = Node() -- 286
			area.tag = "workspace-editor" -- 287
			area.anchor = Vec2.zero -- 288
			area.position = Vec2(20, 80) -- 289
			area.width = w - 40 -- 290
			area.height = panel == "rename" and 48 or h - 155 -- 291
			sheet:addChild(area) -- 292
			editor.mount(area) -- 293
			add(toNode(React.createElement( -- 294
				MobileButton, -- 296
				{ -- 296
					tag = "workspace-save", -- 296
					x = w - 110, -- 296
					y = 24, -- 296
					width = 90, -- 296
					height = 36, -- 296
					text = saving and (zh and "构建中" or "Building") or (zh and "保存" or "Save"), -- 296
					primary = true, -- 296
					disabled = busy(), -- 296
					onTapped = function() -- 296
						save() -- 306
					end -- 305
				} -- 305
			))) -- 305
			add(toNode(React.createElement( -- 311
				MobileButton, -- 313
				{ -- 313
					tag = "workspace-editor-back", -- 313
					x = 20, -- 313
					y = 24, -- 313
					width = 76, -- 313
					height = 36, -- 313
					text = options.panel == "rename" and (zh and "取消" or "Cancel") or (zh and "返回" or "Back"), -- 313
					disabled = saving, -- 313
					onTapped = function() -- 313
						local ____temp_4 -- 321
						if options.panel == "rename" then -- 321
							____temp_4 = close() -- 321
						else -- 321
							____temp_4 = switchTo(panel == "rename" and "settings" or "files") -- 321
						end -- 321
						return ____temp_4 -- 321
					end -- 321
				} -- 321
			))) -- 321
		elseif panel == "settings" then -- 321
			local labels = zh and ({"项目名称", "模型配置", "导出项目快照"}) or ({"Project name", "Model", "Export project"}) -- 326
			__TS__ArrayForEach( -- 327
				__TS__ArraySlice( -- 327
					labels, -- 327
					0, -- 327
					(workspace == "" or App.platform == "Web" or not options.canExport()) and 2 or 3 -- 327
				), -- 327
				function(____, text, i) return add(toNode(React.createElement( -- 327
					"node", -- 327
					{ -- 327
						onMount = pressFeedback, -- 327
						tag = "workspace-setting-" .. tostring(i), -- 327
						x = 20, -- 327
						y = h - 115 - i * 52, -- 327
						width = w - 40, -- 327
						height = 44, -- 327
						anchorX = 0, -- 327
						anchorY = 0, -- 327
						touchEnabled = true, -- 327
						swallowTouches = true, -- 327
						onTapped = function() -- 327
							if i == 0 then -- 327
								draft = options.entry.title -- 343
								switchTo("rename") -- 344
							else -- 344
								close() -- 346
								thread(function() -- 347
									sleep(0.2) -- 348
									if i == 1 then -- 348
										options.onModel() -- 349
									else -- 349
										options.onExport() -- 350
									end -- 350
								end) -- 347
							end -- 347
						end -- 341
					}, -- 341
					React.createElement("label", { -- 341
						x = 0, -- 341
						y = 22, -- 341
						anchorX = 0, -- 341
						fontName = goTheme.font, -- 341
						fontSize = 13, -- 341
						text = text, -- 341
						color3 = 6253120, -- 341
						alignment = "Left" -- 341
					}) -- 341
				))) end -- 341
			) -- 341
		elseif panel == "rollback" then -- 341
			add(toNode(React.createElement("label", { -- 370
				x = 22, -- 370
				y = h - 98, -- 370
				anchorX = 0, -- 370
				anchorY = 1, -- 370
				fontName = goTheme.font, -- 370
				fontSize = 14, -- 370
				text = zh and "恢复本轮修改前的文件，对话记录会保留。" or "Restore files before this task. Chat history stays.", -- 370
				textWidth = w - 44, -- 370
				alignment = "Left", -- 370
				color3 = 6253120 -- 370
			}))) -- 370
			add(toNode(React.createElement( -- 386
				MobileButton, -- 388
				{ -- 388
					tag = "workspace-rollback-confirm", -- 388
					x = w - 140, -- 388
					y = 30, -- 388
					width = 120, -- 388
					text = zh and "确认回退" or "Restore", -- 388
					disabled = busy(), -- 388
					onTapped = function() -- 388
						if busy() then -- 388
							return -- 396
						end -- 396
						local r = rollbackTaskChangeSet( -- 397
							taskId(), -- 397
							workspace -- 397
						) -- 397
						notice = r.success and (zh and "已回退" or "Restored") or r.message -- 398
						if r.success then -- 398
							saving = true -- 400
							local ____self_7 = checkBuild(".") -- 400
							____self_7["then"]( -- 400
								____self_7, -- 400
								function(____, result) -- 401
									saving = false -- 402
									if disposed then -- 402
										return -- 403
									end -- 403
									notice = result.success and (zh and "已回退并重新构建" or "Restored and rebuilt") or result.message -- 404
									local ____options_onChanged_6 = options.onChanged -- 405
									local ____result_success_5 -- 405
									if result.success then -- 405
										____result_success_5 = nil -- 405
									else -- 405
										____result_success_5 = notice -- 405
									end -- 405
									____options_onChanged_6(____result_success_5) -- 405
									panel = "changes" -- 406
									render() -- 407
								end -- 401
							) -- 401
						else -- 401
							render() -- 409
						end -- 409
					end -- 395
				} -- 395
			))) -- 395
		else -- 395
			local scroll = ScrollArea({width = w - 40, height = h - 145, paddingY = 0, scrollBar = false}) -- 415
			scroll.tag = "workspace-scroll" -- 416
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2) -- 417
			sheet:addChild(scroll) -- 418
			local y = h - 145 -- 419
			local function text(value, color) -- 420
				if color == nil then -- 420
					color = 6253120 -- 420
				end -- 420
				local label = Label(goTheme.font, 13, true) -- 421
				if not label then -- 421
					return -- 422
				end -- 422
				label.anchor = Vec2(0, 1) -- 423
				label.position = Vec2(0, y) -- 424
				label.textWidth = w - 48 -- 425
				label.alignment = "Left" -- 426
				label.color3 = Color3(color) -- 427
				label.text = value -- 428
				scroll.view:addChild(label) -- 429
				y = y - (label.height + 14) -- 430
			end -- 420
			if panel == "files" then -- 420
				local list = files() -- 433
				if #list == 0 then -- 433
					text(zh and "还没有项目文件" or "No project files yet") -- 434
				end -- 434
				__TS__ArrayForEach( -- 435
					list, -- 435
					function(____, file) -- 435
						local node = toNode(React.createElement( -- 436
							"node", -- 436
							{ -- 436
								onMount = pressFeedback, -- 436
								tag = "workspace-file-" .. file, -- 436
								x = 0, -- 436
								y = y - 40, -- 436
								width = w - 40, -- 436
								height = 40, -- 436
								anchorX = 0, -- 436
								anchorY = 0, -- 436
								touchEnabled = true, -- 436
								swallowTouches = true, -- 436
								onTapped = function() -- 436
									local resolved = resolveWorkspaceFilePath(workspace, file) -- 449
									if not resolved then -- 449
										return -- 450
									end -- 450
									local content = Content:load(resolved) -- 451
									if content == nil then -- 451
										notice = zh and "无法读取文件" or "Cannot read file" -- 453
										render() -- 454
										return -- 455
									end -- 455
									if #content > 128000 then -- 455
										notice = zh and "文件过大，请在 Web IDE 打开" or "Open large files in Web IDE" -- 458
										render() -- 459
										return -- 460
									end -- 460
									path = file -- 462
									if drafts[file] == nil then -- 462
										bases[file] = content -- 463
									end -- 463
									draft = drafts[file] or content -- 464
									switchTo("code") -- 465
								end -- 448
							}, -- 448
							React.createElement("label", { -- 448
								x = 4, -- 448
								y = 20, -- 448
								anchorX = 0, -- 448
								fontName = goTheme.font, -- 448
								fontSize = 12, -- 448
								text = file, -- 448
								textWidth = w - 55, -- 448
								alignment = "Left", -- 448
								color3 = 6253120 -- 448
							}) -- 448
						)) -- 448
						if node then -- 448
							scroll.view:addChild(node) -- 481
						end -- 481
						y = y - 44 -- 482
					end -- 435
				) -- 435
			elseif panel == "changes" then -- 435
				local id = taskId() -- 485
				local diff = id > 0 and getTaskChangeSetDiff(id) or nil -- 486
				if diff and diff.success and #diff.files > 0 then -- 486
					__TS__ArrayForEach( -- 488
						diff.files, -- 488
						function(____, f) -- 488
							text(f.path, 3159339) -- 489
							text( -- 490
								"− " .. string.sub(f.beforeContent, 1, 2000), -- 490
								11036246 -- 490
							) -- 490
							text( -- 491
								"+ " .. string.sub(f.afterContent, 1, 2000), -- 491
								6062163 -- 491
							) -- 491
						end -- 488
					) -- 488
					add(toNode(React.createElement( -- 493
						MobileButton, -- 495
						{ -- 495
							tag = "workspace-rollback", -- 495
							x = 20, -- 495
							y = 20, -- 495
							width = 150, -- 495
							height = 36, -- 495
							text = zh and "回退本轮修改" or "Restore task", -- 495
							disabled = busy(), -- 495
							onTapped = function() return switchTo("rollback") end -- 495
						} -- 495
					))) -- 495
				else -- 495
					text(zh and "当前没有待查看的修改" or "No changes to review") -- 507
				end -- 507
			else -- 507
				local detail = options.getDetail() -- 509
				if detail.success and #detail.steps > 0 then -- 509
					__TS__ArrayForEach( -- 511
						detail.steps, -- 511
						function(____, step) return text((((step.status .. " · ") .. step.tool) .. "\n") .. step.reason) end -- 511
					) -- 511
				else -- 511
					text(zh and "暂无运行记录" or "No activity yet") -- 512
				end -- 512
			end -- 512
			local maxOffset = math.max(0, -y) -- 514
			scrollContent = function(amount) -- 515
				scroll.offset = Vec2( -- 516
					0, -- 516
					math.max( -- 516
						0, -- 516
						math.min(maxOffset, scroll.offset.y + amount) -- 516
					) -- 516
				) -- 516
				scroll.view:moveAndCullItems(Vec2.zero) -- 517
			end -- 515
			scroll:resetSize( -- 519
				w - 40, -- 520
				h - 145, -- 521
				w - 40, -- 522
				math.max(h - 145, h - 145 - y) -- 523
			) -- 523
		end -- 523
		if conflict and panel == "code" then -- 523
			add(toNode(React.createElement( -- 527
				MobileButton, -- 529
				{ -- 529
					tag = "workspace-reload", -- 529
					x = 110, -- 529
					y = 24, -- 529
					width = 90, -- 529
					height = 36, -- 529
					text = zh and "载入磁盘" or "Reload", -- 529
					onTapped = function() -- 529
						local full = resolveWorkspaceFilePath(workspace, path) -- 537
						if not full then -- 537
							return -- 538
						end -- 538
						local content = Content:load(full) -- 539
						if content == nil then -- 539
							return -- 540
						end -- 540
						draft = content -- 541
						bases[path] = content -- 542
						__TS__Delete(drafts, path) -- 543
						conflict = false -- 544
						notice = "" -- 545
						render() -- 546
					end -- 536
				} -- 536
			))) -- 536
		end -- 536
		if focused and (panel == "code" or panel == "rename") and not busy() then -- 536
			editor.focus(false) -- 551
		end -- 551
		if notice ~= "" then -- 551
			add(toNode(React.createElement("label", { -- 553
				x = 20, -- 553
				y = 64, -- 553
				anchorX = 0, -- 553
				fontName = goTheme.font, -- 553
				fontSize = 12, -- 553
				text = notice, -- 553
				textWidth = w - 40, -- 553
				color3 = 10053197, -- 553
				alignment = "Left" -- 553
			}))) -- 553
		end -- 553
	end -- 206
	local function back() -- 569
		if editor.isFocused() then -- 569
			editor.blur() -- 570
		elseif not saving and panel == "code" then -- 570
			switchTo("files") -- 571
		elseif not saving and panel == "rollback" then -- 571
			switchTo("changes") -- 572
		elseif not saving and panel == "rename" and options.panel ~= "rename" then -- 572
			switchTo("settings") -- 573
		else -- 573
			close() -- 574
		end -- 574
	end -- 569
	attachGamepad( -- 576
		host, -- 576
		{ -- 576
			initialTag = "workspace-close", -- 577
			isEnabled = function() return not closing and not disposed end, -- 578
			onBack = back, -- 579
			onScroll = function(amount) return scrollContent and scrollContent(amount) end, -- 580
			onActivate = function(target) -- 581
				if target.tag == "workspace-editor" then -- 581
					target:emit("GamepadActivate") -- 582
				elseif editor.isComposing() then -- 582
					editor.blur() -- 583
				else -- 583
					editor.blur() -- 585
					target:emit("Tapped") -- 586
				end -- 586
			end -- 581
		} -- 581
	) -- 581
	host:slot("CloseWorkspace", back) -- 590
	host:slot("SuspendLocalUI", editor.blur) -- 591
	host:onAppEvent(function(event) -- 592
		if event == "WillEnterBackground" or event == "DidEnterBackground" then -- 592
			editor.blur() -- 593
		end -- 593
	end) -- 592
	host:onCleanup(function() -- 595
		disposed = true -- 596
		editor.unmount() -- 597
	end) -- 595
	host:onAppChange(function(setting) -- 599
		if setting == "Size" then -- 599
			render() -- 600
		end -- 600
	end) -- 599
	render() -- 602
	host.position = Vec2(0, App.reducedMotion and 0 or -24) -- 603
	host:perform(Spawn( -- 604
		Opacity(0.18, 0, 1), -- 604
		Move(App.reducedMotion and 0 or 0.28, host.position, Vec2.zero, Ease.OutCubic) -- 604
	)) -- 604
	return host -- 605
end -- 44
return ____exports -- 44