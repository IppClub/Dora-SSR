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
			local ext = Path:getExt(path) -- 183
			local declaration = (ext == "ts" or ext == "tsx") and Path:getExt(Path:getName(path)) == "d" -- 184
			local compiled = not declaration and __TS__ArrayIndexOf({ -- 185
				"ts", -- 185
				"tsx", -- 185
				"lua", -- 185
				"yue", -- 185
				"tl", -- 185
				"xml", -- 185
				"yarn" -- 185
			}, ext) >= 0 -- 185
			local checked = compiled and __TS__Await(checkBuild(options.state.failedBuilds["."] and "." or path)) or ({success = true, message = ""}) -- 186
			saving = false -- 187
			if disposed then -- 187
				return ____awaiter_resolve(nil) -- 187
			end -- 187
			notice = checked.success and (zh and "已保存" or "Saved") or (zh and "已保存，构建失败：" or "Saved; build failed: ") .. checked.message -- 189
			local ____options_onChanged_2 = options.onChanged -- 190
			local ____checked_success_1 -- 190
			if checked.success then -- 190
				____checked_success_1 = nil -- 190
			else -- 190
				____checked_success_1 = notice -- 190
			end -- 190
			____options_onChanged_2(____checked_success_1) -- 190
			render() -- 191
		end) -- 191
	end -- 135
	local function files() -- 193
		local result = {} -- 194
		local visit -- 195
		visit = function(folder, depth) -- 195
			if depth > 8 or #result >= 250 then -- 195
				return -- 196
			end -- 196
			for ____, file in ipairs(Content:getFiles(Path(workspace, folder))) do -- 197
				if #result >= 250 then -- 197
					break -- 198
				end -- 198
				if __TS__ArrayIndexOf( -- 198
					{ -- 199
						"ts", -- 199
						"tsx", -- 199
						"lua", -- 199
						"yue", -- 199
						"json", -- 199
						"md", -- 199
						"txt", -- 199
						"tl", -- 199
						"xml", -- 199
						"wa" -- 199
					}, -- 199
					Path:getExt(file) -- 199
				) >= 0 then -- 199
					result[#result + 1] = folder == "" and file or (folder .. "/") .. file -- 200
				end -- 200
			end -- 200
			for ____, dir in ipairs(Content:getDirs(Path(workspace, folder))) do -- 202
				if string.sub(dir, 1, 1) ~= "." and dir ~= "node_modules" and dir ~= "build" then -- 202
					visit(folder == "" and dir or (folder .. "/") .. dir, depth + 1) -- 203
				end -- 203
			end -- 203
		end -- 195
		if workspace ~= "" and Content:isdir(workspace) then -- 195
			visit("", 0) -- 205
		end -- 205
		return result -- 206
	end -- 193
	render = function() -- 208
		if disposed then -- 208
			return -- 209
		end -- 209
		scrollContent = nil -- 210
		local focused = editor.isFocused() -- 211
		editor.unmount() -- 212
		host:removeAllChildren() -- 213
		local safe = App.safeArea -- 214
		local ____App_visualSize_3 = App.visualSize -- 215
		local width = ____App_visualSize_3.width -- 215
		local height = ____App_visualSize_3.height -- 215
		local w = math.min(safe.width, 620) -- 216
		local h = math.min(safe.height - 20, panel == "rename" and 208 or (panel == "settings" and 260 or safe.height * 0.82)) -- 217
		local left = safe.left + (safe.width - w) / 2 -- 218
		local bottom = safe.bottom -- 219
		local title = panel == "code" and path or (zh and ({ -- 220
			files = "项目文件", -- 225
			changes = "修改记录", -- 226
			logs = "运行日志", -- 227
			settings = "项目设置", -- 228
			rename = "项目名称", -- 229
			rollback = "回退本轮修改" -- 230
		})[panel] or panel) -- 230
		local shell = toNode(React.createElement( -- 233
			"node", -- 233
			{ -- 233
				x = -width / 2, -- 233
				y = -height / 2, -- 233
				width = width, -- 233
				height = height, -- 233
				anchorX = 0, -- 233
				anchorY = 0, -- 233
				touchEnabled = true, -- 233
				swallowTouches = true -- 233
			}, -- 233
			React.createElement( -- 233
				"node", -- 233
				{ -- 233
					width = width, -- 233
					height = height, -- 233
					anchorX = 0, -- 233
					anchorY = 0, -- 233
					touchEnabled = true, -- 233
					swallowTouches = true, -- 233
					onTapped = close -- 233
				}, -- 233
				React.createElement( -- 233
					"draw-node", -- 233
					{x = width / 2, y = height / 2}, -- 233
					React.createElement("rect-shape", {width = width, height = height, fillColor = 1716607557}) -- 233
				) -- 233
			), -- 233
			React.createElement( -- 233
				"node", -- 233
				{ -- 233
					tag = "workspace-sheet", -- 233
					x = left, -- 233
					y = bottom, -- 233
					width = w, -- 233
					height = h, -- 233
					anchorX = 0, -- 233
					anchorY = 0, -- 233
					touchEnabled = true, -- 233
					swallowTouches = true -- 233
				}, -- 233
				React.createElement(MobilePanelSurface, {width = w, height = h}), -- 233
				React.createElement(SceneSurface, { -- 233
					x = w / 2 - 17, -- 233
					y = h - 10, -- 233
					width = 34, -- 233
					height = 3, -- 233
					radius = 1.5, -- 233
					fillColor = goTheme.border -- 233
				}), -- 233
				React.createElement("label", { -- 233
					x = 22, -- 233
					y = h - 36, -- 233
					anchorX = 0, -- 233
					fontName = goTheme.font, -- 233
					fontSize = 16, -- 233
					text = title, -- 233
					textWidth = w - 85, -- 233
					alignment = "Left", -- 233
					color3 = 3159339 -- 233
				}), -- 233
				React.createElement( -- 233
					"node", -- 233
					{ -- 233
						tag = "workspace-close", -- 233
						x = w - 54, -- 233
						y = h - 54, -- 233
						width = 36, -- 233
						height = 36, -- 233
						anchorX = 0, -- 233
						anchorY = 0, -- 233
						touchEnabled = true, -- 233
						swallowTouches = true, -- 233
						onMount = pressFeedback, -- 233
						onTapped = close -- 233
					}, -- 233
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 233
				) -- 233
			) -- 233
		)) -- 233
		host:addChild(shell) -- 282
		local sheet = shell:getChildByTag("workspace-sheet") -- 283
		local function add(node) -- 284
			if node then -- 284
				sheet:addChild(node) -- 285
			end -- 285
		end -- 284
		if panel == "code" or panel == "rename" then -- 284
			local area = Node() -- 288
			area.tag = "workspace-editor" -- 289
			area.anchor = Vec2.zero -- 290
			area.position = Vec2(20, 80) -- 291
			area.width = w - 40 -- 292
			area.height = panel == "rename" and 48 or h - 155 -- 293
			sheet:addChild(area) -- 294
			editor.mount(area) -- 295
			add(toNode(React.createElement( -- 296
				MobileButton, -- 298
				{ -- 298
					tag = "workspace-save", -- 298
					x = w - 110, -- 298
					y = 24, -- 298
					width = 90, -- 298
					height = 36, -- 298
					text = saving and (zh and "构建中" or "Building") or (zh and "保存" or "Save"), -- 298
					primary = true, -- 298
					disabled = busy(), -- 298
					onTapped = function() -- 298
						save() -- 308
					end -- 307
				} -- 307
			))) -- 307
			add(toNode(React.createElement( -- 313
				MobileButton, -- 315
				{ -- 315
					tag = "workspace-editor-back", -- 315
					x = 20, -- 315
					y = 24, -- 315
					width = 76, -- 315
					height = 36, -- 315
					text = options.panel == "rename" and (zh and "取消" or "Cancel") or (zh and "返回" or "Back"), -- 315
					disabled = saving, -- 315
					onTapped = function() -- 315
						local ____temp_4 -- 323
						if options.panel == "rename" then -- 323
							____temp_4 = close() -- 323
						else -- 323
							____temp_4 = switchTo(panel == "rename" and "settings" or "files") -- 323
						end -- 323
						return ____temp_4 -- 323
					end -- 323
				} -- 323
			))) -- 323
		elseif panel == "settings" then -- 323
			local labels = zh and ({"项目名称", "模型配置", "导出项目快照"}) or ({"Project name", "Model", "Export project"}) -- 328
			__TS__ArrayForEach( -- 329
				__TS__ArraySlice( -- 329
					labels, -- 329
					0, -- 329
					(workspace == "" or App.platform == "Web" or not options.canExport()) and 2 or 3 -- 329
				), -- 329
				function(____, text, i) return add(toNode(React.createElement( -- 329
					"node", -- 329
					{ -- 329
						onMount = pressFeedback, -- 329
						tag = "workspace-setting-" .. tostring(i), -- 329
						x = 20, -- 329
						y = h - 115 - i * 52, -- 329
						width = w - 40, -- 329
						height = 44, -- 329
						anchorX = 0, -- 329
						anchorY = 0, -- 329
						touchEnabled = true, -- 329
						swallowTouches = true, -- 329
						onTapped = function() -- 329
							if i == 0 then -- 329
								draft = options.entry.title -- 345
								switchTo("rename") -- 346
							else -- 346
								close() -- 348
								thread(function() -- 349
									sleep(0.2) -- 350
									if i == 1 then -- 350
										options.onModel() -- 351
									else -- 351
										options.onExport() -- 352
									end -- 352
								end) -- 349
							end -- 349
						end -- 343
					}, -- 343
					React.createElement("label", { -- 343
						x = 0, -- 343
						y = 22, -- 343
						anchorX = 0, -- 343
						fontName = goTheme.font, -- 343
						fontSize = 13, -- 343
						text = text, -- 343
						color3 = 6253120, -- 343
						alignment = "Left" -- 343
					}) -- 343
				))) end -- 343
			) -- 343
		elseif panel == "rollback" then -- 343
			add(toNode(React.createElement("label", { -- 372
				x = 22, -- 372
				y = h - 98, -- 372
				anchorX = 0, -- 372
				anchorY = 1, -- 372
				fontName = goTheme.font, -- 372
				fontSize = 14, -- 372
				text = zh and "恢复本轮修改前的文件，对话记录会保留。" or "Restore files before this task. Chat history stays.", -- 372
				textWidth = w - 44, -- 372
				alignment = "Left", -- 372
				color3 = 6253120 -- 372
			}))) -- 372
			add(toNode(React.createElement( -- 388
				MobileButton, -- 390
				{ -- 390
					tag = "workspace-rollback-confirm", -- 390
					x = w - 140, -- 390
					y = 30, -- 390
					width = 120, -- 390
					text = zh and "确认回退" or "Restore", -- 390
					disabled = busy(), -- 390
					onTapped = function() -- 390
						if busy() then -- 390
							return -- 398
						end -- 398
						local r = rollbackTaskChangeSet( -- 399
							taskId(), -- 399
							workspace -- 399
						) -- 399
						notice = r.success and (zh and "已回退" or "Restored") or r.message -- 400
						if r.success then -- 400
							saving = true -- 402
							local ____self_7 = checkBuild(".") -- 402
							____self_7["then"]( -- 402
								____self_7, -- 402
								function(____, result) -- 403
									saving = false -- 404
									if disposed then -- 404
										return -- 405
									end -- 405
									notice = result.success and (zh and "已回退并重新构建" or "Restored and rebuilt") or result.message -- 406
									local ____options_onChanged_6 = options.onChanged -- 407
									local ____result_success_5 -- 407
									if result.success then -- 407
										____result_success_5 = nil -- 407
									else -- 407
										____result_success_5 = notice -- 407
									end -- 407
									____options_onChanged_6(____result_success_5) -- 407
									panel = "changes" -- 408
									render() -- 409
								end -- 403
							) -- 403
						else -- 403
							render() -- 411
						end -- 411
					end -- 397
				} -- 397
			))) -- 397
		else -- 397
			local scroll = ScrollArea({width = w - 40, height = h - 145, paddingY = 0, scrollBar = false}) -- 417
			scroll.tag = "workspace-scroll" -- 418
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2) -- 419
			sheet:addChild(scroll) -- 420
			local y = h - 145 -- 421
			local function text(value, color) -- 422
				if color == nil then -- 422
					color = 6253120 -- 422
				end -- 422
				local label = Label(goTheme.font, 13, true) -- 423
				if not label then -- 423
					return -- 424
				end -- 424
				label.anchor = Vec2(0, 1) -- 425
				label.position = Vec2(0, y) -- 426
				label.textWidth = w - 48 -- 427
				label.alignment = "Left" -- 428
				label.color3 = Color3(color) -- 429
				label.text = value -- 430
				scroll.view:addChild(label) -- 431
				y = y - (label.height + 14) -- 432
			end -- 422
			if panel == "files" then -- 422
				local list = files() -- 435
				if #list == 0 then -- 435
					text(zh and "还没有项目文件" or "No project files yet") -- 436
				end -- 436
				__TS__ArrayForEach( -- 437
					list, -- 437
					function(____, file) -- 437
						local node = toNode(React.createElement( -- 438
							"node", -- 438
							{ -- 438
								onMount = pressFeedback, -- 438
								tag = "workspace-file-" .. file, -- 438
								x = 0, -- 438
								y = y - 40, -- 438
								width = w - 40, -- 438
								height = 40, -- 438
								anchorX = 0, -- 438
								anchorY = 0, -- 438
								touchEnabled = true, -- 438
								swallowTouches = true, -- 438
								onTapped = function() -- 438
									local resolved = resolveWorkspaceFilePath(workspace, file) -- 451
									if not resolved then -- 451
										return -- 452
									end -- 452
									local content = Content:load(resolved) -- 453
									if content == nil then -- 453
										notice = zh and "无法读取文件" or "Cannot read file" -- 455
										render() -- 456
										return -- 457
									end -- 457
									if #content > 128000 then -- 457
										notice = zh and "文件过大，请在 Web IDE 打开" or "Open large files in Web IDE" -- 460
										render() -- 461
										return -- 462
									end -- 462
									path = file -- 464
									if drafts[file] == nil then -- 464
										bases[file] = content -- 465
									end -- 465
									draft = drafts[file] or content -- 466
									switchTo("code") -- 467
								end -- 450
							}, -- 450
							React.createElement("label", { -- 450
								x = 4, -- 450
								y = 20, -- 450
								anchorX = 0, -- 450
								fontName = goTheme.font, -- 450
								fontSize = 12, -- 450
								text = file, -- 450
								textWidth = w - 55, -- 450
								alignment = "Left", -- 450
								color3 = 6253120 -- 450
							}) -- 450
						)) -- 450
						if node then -- 450
							scroll.view:addChild(node) -- 483
						end -- 483
						y = y - 44 -- 484
					end -- 437
				) -- 437
			elseif panel == "changes" then -- 437
				local id = taskId() -- 487
				local diff = id > 0 and getTaskChangeSetDiff(id) or nil -- 488
				if diff and diff.success and #diff.files > 0 then -- 488
					__TS__ArrayForEach( -- 490
						diff.files, -- 490
						function(____, f) -- 490
							text(f.path, 3159339) -- 491
							text( -- 492
								"− " .. string.sub(f.beforeContent, 1, 2000), -- 492
								11036246 -- 492
							) -- 492
							text( -- 493
								"+ " .. string.sub(f.afterContent, 1, 2000), -- 493
								6062163 -- 493
							) -- 493
						end -- 490
					) -- 490
					add(toNode(React.createElement( -- 495
						MobileButton, -- 497
						{ -- 497
							tag = "workspace-rollback", -- 497
							x = 20, -- 497
							y = 20, -- 497
							width = 150, -- 497
							height = 36, -- 497
							text = zh and "回退本轮修改" or "Restore task", -- 497
							disabled = busy(), -- 497
							onTapped = function() return switchTo("rollback") end -- 497
						} -- 497
					))) -- 497
				else -- 497
					text(zh and "当前没有待查看的修改" or "No changes to review") -- 509
				end -- 509
			else -- 509
				local detail = options.getDetail() -- 511
				if detail.success and #detail.steps > 0 then -- 511
					__TS__ArrayForEach( -- 513
						detail.steps, -- 513
						function(____, step) return text((((step.status .. " · ") .. step.tool) .. "\n") .. step.reason) end -- 513
					) -- 513
				else -- 513
					text(zh and "暂无运行记录" or "No activity yet") -- 514
				end -- 514
			end -- 514
			local maxOffset = math.max(0, -y) -- 516
			scrollContent = function(amount) -- 517
				scroll.offset = Vec2( -- 518
					0, -- 518
					math.max( -- 518
						0, -- 518
						math.min(maxOffset, scroll.offset.y + amount) -- 518
					) -- 518
				) -- 518
				scroll.view:moveAndCullItems(Vec2.zero) -- 519
			end -- 517
			scroll:resetSize( -- 521
				w - 40, -- 522
				h - 145, -- 523
				w - 40, -- 524
				math.max(h - 145, h - 145 - y) -- 525
			) -- 525
		end -- 525
		if conflict and panel == "code" then -- 525
			add(toNode(React.createElement( -- 529
				MobileButton, -- 531
				{ -- 531
					tag = "workspace-reload", -- 531
					x = 110, -- 531
					y = 24, -- 531
					width = 90, -- 531
					height = 36, -- 531
					text = zh and "载入磁盘" or "Reload", -- 531
					onTapped = function() -- 531
						local full = resolveWorkspaceFilePath(workspace, path) -- 539
						if not full then -- 539
							return -- 540
						end -- 540
						local content = Content:load(full) -- 541
						if content == nil then -- 541
							return -- 542
						end -- 542
						draft = content -- 543
						bases[path] = content -- 544
						__TS__Delete(drafts, path) -- 545
						conflict = false -- 546
						notice = "" -- 547
						render() -- 548
					end -- 538
				} -- 538
			))) -- 538
		end -- 538
		if focused and (panel == "code" or panel == "rename") and not busy() then -- 538
			editor.focus(false) -- 553
		end -- 553
		if notice ~= "" then -- 553
			add(toNode(React.createElement("label", { -- 555
				x = 20, -- 555
				y = 64, -- 555
				anchorX = 0, -- 555
				fontName = goTheme.font, -- 555
				fontSize = 12, -- 555
				text = notice, -- 555
				textWidth = w - 40, -- 555
				color3 = 10053197, -- 555
				alignment = "Left" -- 555
			}))) -- 555
		end -- 555
	end -- 208
	local function back() -- 571
		if editor.isFocused() then -- 571
			editor.blur() -- 572
		elseif not saving and panel == "code" then -- 572
			switchTo("files") -- 573
		elseif not saving and panel == "rollback" then -- 573
			switchTo("changes") -- 574
		elseif not saving and panel == "rename" and options.panel ~= "rename" then -- 574
			switchTo("settings") -- 575
		else -- 575
			close() -- 576
		end -- 576
	end -- 571
	attachGamepad( -- 578
		host, -- 578
		{ -- 578
			initialTag = "workspace-close", -- 579
			isEnabled = function() return not closing and not disposed end, -- 580
			onBack = back, -- 581
			onScroll = function(amount) return scrollContent and scrollContent(amount) end, -- 582
			onActivate = function(target) -- 583
				if target.tag == "workspace-editor" then -- 583
					target:emit("GamepadActivate") -- 584
				elseif editor.isComposing() then -- 584
					editor.blur() -- 585
				else -- 585
					editor.blur() -- 587
					target:emit("Tapped") -- 588
				end -- 588
			end -- 583
		} -- 583
	) -- 583
	host:slot("CloseWorkspace", back) -- 592
	host:slot("SuspendLocalUI", editor.blur) -- 593
	host:onAppEvent(function(event) -- 594
		if event == "WillEnterBackground" or event == "DidEnterBackground" then -- 594
			editor.blur() -- 595
		end -- 595
	end) -- 594
	host:onCleanup(function() -- 597
		disposed = true -- 598
		editor.unmount() -- 599
	end) -- 597
	host:onAppChange(function(setting) -- 601
		if setting == "Size" then -- 601
			render() -- 602
		end -- 602
	end) -- 601
	render() -- 604
	host.position = Vec2(0, App.reducedMotion and 0 or -24) -- 605
	host:perform(Spawn( -- 606
		Opacity(0.18, 0, 1), -- 606
		Move(App.reducedMotion and 0 or 0.28, host.position, Vec2.zero, Ease.OutCubic) -- 606
	)) -- 606
	return host -- 607
end -- 44
return ____exports -- 44