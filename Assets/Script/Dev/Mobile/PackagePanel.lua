-- [tsx]: PackagePanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local reference = ____DoraX.reference -- 1
local toNode = ____DoraX.toNode -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local HttpServer = ____Dora.HttpServer -- 2
local Label = ____Dora.Label -- 2
local Node = ____Dora.Node -- 2
local Path = ____Dora.Path -- 2
local thread = ____Dora.thread -- 2
local wait = ____Dora.wait -- 2
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 3
local attachGamepad = ____Gamepad.attachGamepad -- 3
local ____Package = require("Dev.Mobile.Package") -- 4
local discardPackage = ____Package.discardPackage -- 4
local exportPackage = ____Package.exportPackage -- 4
local exportPlayable = ____Package.exportPlayable -- 4
local inspectPackage = ____Package.inspectPackage -- 4
local installPackage = ____Package.installPackage -- 4
local ____UpdateSync = require("Tools.SelfUpdater.UpdateSync") -- 6
local updateSourcesForLocale = ____UpdateSync.updateSourcesForLocale -- 6
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 7
local ____NativeControls = require("Dev.Mobile.NativeControls") -- 9
local PackageButton = ____NativeControls.NativeButton -- 9
local NativeDownloadProgress = ____NativeControls.NativeDownloadProgress -- 9
local NativePanelSurface = ____NativeControls.NativePanelSurface -- 9
function ____exports.startPackagePanel(options) -- 11
	local render -- 11
	local host = Node() -- 20
	host.tag = "mobile-package-panel" -- 21
	host.order = 20000 -- 22
	host.renderGroup = true -- 23
	host:addTo(Director.systemUI) -- 24
	local active = true -- 25
	local preparingShare = options.mode == "share" and options.entry ~= nil -- 26
	local busy = false -- 27
	local preview -- 28
	local exported -- 29
	local playable -- 30
	local template -- 31
	local detailRef = reference() -- 32
	local failed = false -- 33
	local zh = __TS__StringStartsWith( -- 34
		string.lower(App.locale), -- 34
		"zh" -- 34
	) -- 34
	local shareHint = zh and "接收者导入后可以试玩，也可以继续改编。" or "Recipients can import, play, and Remix this game." -- 35
	local desktop = App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux" -- 36
	local message = options.mode == "share" and shareHint or "" -- 37
	local function choosingSource() -- 38
		return template ~= nil and template.source == nil and not template.canceled -- 38
	end -- 38
	local function enabled() -- 39
		return active and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 and not busy -- 39
	end -- 39
	local function cancelTemplate() -- 40
		if choosingSource() and template then -- 40
			template.canceled = true -- 40
		end -- 40
	end -- 40
	local function close() -- 41
		if choosingSource() then -- 41
			cancelTemplate() -- 42
			return -- 42
		end -- 42
		if busy or not active then -- 42
			return -- 43
		end -- 43
		if playable then -- 43
			playable = nil -- 44
			failed = false -- 44
			message = shareHint -- 44
			render() -- 44
			return -- 44
		end -- 44
		active = false -- 45
		if preview then -- 45
			discardPackage(preview) -- 46
		end -- 46
		preview = nil -- 47
		host:removeFromParent(true) -- 48
		options.onClosed() -- 49
	end -- 41
	local function receive(path) -- 51
		if not active then -- 51
			return -- 52
		end -- 52
		busy = true -- 53
		failed = false -- 53
		message = zh and "正在检查作品包…" or "Checking game package…" -- 54
		render() -- 55
		thread(function() -- 56
			do -- 56
				local function ____catch(e) -- 56
					failed = true -- 62
					message = (string.match( -- 62
						tostring(e), -- 62
						":%d+: (.*)$" -- 62
					)) or tostring(e) -- 62
				end -- 62
				local ____try, ____hasReturned, ____returnValue = pcall(function() -- 62
					local result = inspectPackage(path) -- 58
					if not active or not host.parent then -- 58
						discardPackage(result) -- 59
						return true -- 59
					end -- 59
					preview = result -- 60
					message = zh and "包含代码与素材，导入后可试玩和 Remix。" or "Includes code and assets. Import to play or Remix." -- 61
				end) -- 61
				if not ____try then -- 61
					____hasReturned, ____returnValue = ____catch(____hasReturned) -- 61
				end -- 61
				do -- 61
					busy = false -- 64
					render() -- 64
				end -- 64
				if ____hasReturned then -- 64
					return ____returnValue -- 57
				end -- 57
			end -- 57
		end) -- 56
	end -- 51
	local function pick() -- 68
		if not enabled() then -- 68
			return -- 69
		end -- 69
		busy = true -- 70
		message = zh and "请选择 ZIP 作品包" or "Choose a ZIP game package" -- 70
		render() -- 70
		App:openFileDialog( -- 71
			false, -- 71
			function(path) -- 71
				busy = false -- 72
				if not active or not host.parent then -- 72
					return -- 73
				end -- 73
				if path ~= "" then -- 73
					receive(path) -- 74
				else -- 74
					message = "" -- 75
					render() -- 75
				end -- 75
			end, -- 71
			"zip" -- 76
		) -- 76
	end -- 68
	local function install(play) -- 78
		if not enabled() or not preview then -- 78
			return -- 79
		end -- 79
		do -- 79
			local function ____catch(e) -- 79
				failed = true -- 85
				message = (string.match( -- 85
					tostring(e), -- 85
					":%d+: (.*)$" -- 85
				)) or tostring(e) -- 85
				render() -- 85
			end -- 85
			local ____try, ____hasReturned = pcall(function() -- 85
				local entry = installPackage(preview) -- 81
				preview = nil -- 82
				close() -- 83
				local ____opt_0 = options.onImported -- 83
				if ____opt_0 ~= nil then -- 83
					____opt_0(entry, play) -- 84
				end -- 84
			end) -- 84
			if not ____try then -- 84
				____catch(____hasReturned) -- 84
			end -- 84
		end -- 84
	end -- 78
	local function savePackage() -- 87
		local file = playable or exported and exported.path -- 88
		if not enabled() or not file then -- 88
			return -- 89
		end -- 89
		if desktop then -- 89
			App:openFileDialog( -- 91
				true, -- 91
				function(folder) -- 91
					if folder == "" or not enabled() then -- 91
						return -- 92
					end -- 92
					local output = Path( -- 93
						folder, -- 93
						Path:getFilename(file) -- 93
					) -- 93
					if Content:exist(output) then -- 93
						failed = true -- 95
						message = zh and "目标文件已存在，请选择其他目录。" or "This file already exists. Choose another folder." -- 96
						render() -- 97
						return -- 98
					end -- 98
					busy = true -- 100
					thread(function() -- 101
						local saved = Content:copyAsync(file, output) -- 102
						busy = false -- 103
						failed = not saved -- 104
						message = saved and (zh and "游戏包已保存。" or "Package saved.") or (zh and "无法保存游戏包" or "Could not save the package") -- 105
						render() -- 106
					end) -- 101
				end -- 91
			) -- 91
		elseif not App:saveFileDialog(file) then -- 91
			failed = true -- 110
			message = zh and "无法打开保存面板" or "Could not open save dialog" -- 111
			render() -- 112
		end -- 112
	end -- 87
	local function publish(format) -- 115
		local ____temp_4 = options.entry or ({}) -- 116
		local workDir = ____temp_4.workDir -- 116
		local fileName = ____temp_4.fileName -- 116
		local title = ____temp_4.title -- 116
		if not enabled() or not workDir or not fileName or not title then -- 116
			return -- 117
		end -- 117
		busy = true -- 118
		failed = false -- 119
		message = zh and "正在准备游戏文件…" or "Preparing game files…" -- 120
		render() -- 121
		thread(function() -- 122
			if preparingShare then -- 122
				wait(function() return not preparingShare or not active end) -- 124
			end -- 124
			if not active then -- 124
				return -- 125
			end -- 125
			local canceled = false -- 126
			local ok, result = pcall(function() return exportPlayable( -- 127
				format, -- 127
				workDir, -- 127
				fileName, -- 127
				title, -- 127
				{ -- 127
					chooseSource = function(target, errorMessage) -- 128
						local state = {target = target, errorMessage = errorMessage, progress = 0} -- 129
						template = state -- 130
						render() -- 131
						wait(function() return state.source ~= nil or state.canceled == true or not active or HttpServer.wsConnectionCount > 0 end) -- 132
						canceled = state.source == nil -- 133
						return state.source -- 134
					end, -- 128
					onProgress = function(status) -- 136
						if not template then -- 136
							return -- 137
						end -- 137
						if status.progress >= 1 then -- 137
							template = nil -- 138
							render() -- 138
							return -- 138
						end -- 138
						local percent = math.floor(status.progress * 100) -- 139
						if percent == template.progress then -- 139
							return -- 140
						end -- 140
						template.progress = percent -- 141
						render() -- 142
					end -- 136
				} -- 136
			) end) -- 136
			if not active then -- 136
				return -- 145
			end -- 145
			busy = false -- 146
			template = nil -- 147
			if ok and type(result) == "string" then -- 147
				playable = result -- 148
			end -- 148
			failed = not ok and not canceled -- 149
			message = failed and tostring(result) or (playable and (zh and "游戏包已就绪。" or "Your game package is ready.") or shareHint) -- 150
			render() -- 151
		end) -- 122
	end -- 115
	render = function() -- 154
		if not active or not host.parent then -- 154
			return -- 155
		end -- 155
		host:removeAllChildren() -- 156
		host.scaleX = App.devicePixelRatio -- 157
		host.scaleY = App.devicePixelRatio -- 157
		local safe = App.safeArea -- 158
		local width = math.min(template and safe.width - 24 or safe.width, template and 460 or 540) -- 159
		local templateTitle = (template and template.target) == "android" and "Android" or "Windows" -- 160
		local title = template and (zh and ("下载 " .. templateTitle) .. " 导出模板" or ("Download " .. templateTitle) .. " export template") or (playable and (zh and "导出完成" or "Export complete") or (preview and preview.title or (options.mode == "share" and (zh and "分享作品" or "Share game") or (zh and "添加作品" or "Add game")))) -- 161
		local ____template_12 -- 163
		if template then -- 163
			____template_12 = ("Dora " .. App.version) .. (template.source and " · " .. (template.source == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)") or "") -- 163
		else -- 163
			local ____playable_11 -- 163
			if playable then -- 163
				____playable_11 = Path:getFilename(playable) -- 163
			else -- 163
				local ____preview_10 -- 163
				if preview then -- 163
					____preview_10 = (preview.author and preview.author .. " · " or "") .. string.format("%.1f MB", preview.bytes / 1048576) -- 163
				else -- 163
					local ____temp_9 -- 164
					if options.mode == "share" then -- 164
						local ____opt_7 = options.entry -- 164
						____temp_9 = ((____opt_7 and ____opt_7.title or "") .. " · ") .. (exported and string.format("%.1f MB", exported.bytes / 1048576) or (zh and "打包中…" or "Packaging…")) -- 164
					else -- 164
						____temp_9 = "" -- 164
					end -- 164
					____preview_10 = ____temp_9 -- 164
				end -- 164
				____playable_11 = ____preview_10 -- 163
			end -- 163
			____template_12 = ____playable_11 -- 163
		end -- 163
		local detail = ____template_12 -- 163
		local templateError = template and template.errorMessage -- 165
		local status = template and (template.source and (template.progress >= 95 and (zh and "正在解压模板…" or "Extracting template…") or (template.progress >= 90 and (zh and "正在校验模板…" or "Verifying template…") or (((zh and "正在下载模板…" or "Downloading template…") .. " ") .. tostring(template.progress)) .. "%")) or (templateError and (templateError .. "\n") .. (zh and "请选择下载源重试。" or "Choose a source to retry.") or (zh and "请选择模板下载源。" or "Choose a download source."))) or message -- 166
		local function textHeight(text, fontSize, textWidth) -- 172
			if textWidth == nil then -- 172
				textWidth = width - 40 -- 172
			end -- 172
			if text == "" then -- 172
				return 0 -- 173
			end -- 173
			local label = Label("sarasa-mono-sc-regular", fontSize) -- 174
			label.textWidth = textWidth -- 175
			label.text = text -- 176
			local height = math.max( -- 177
				fontSize, -- 177
				math.ceil(label.height) -- 177
			) -- 177
			label:cleanup() -- 179
			return height -- 180
		end -- 172
		local titleTop = 20 -- 182
		local detailTop = titleTop + textHeight(title, 22) + 12 -- 183
		local ____temp_21 -- 185
		if options.mode == "share" and not template and not playable then -- 185
			local ____math_max_20 = math.max -- 186
			local ____opt_15 = options.entry -- 186
			local ____textHeight_result_19 = textHeight(((____opt_15 and ____opt_15.title or "") .. " · ") .. (zh and "打包中…" or "Packaging…"), 14) -- 186
			local ____opt_17 = options.entry -- 186
			____temp_21 = ____math_max_20( -- 186
				____textHeight_result_19, -- 186
				textHeight((____opt_17 and ____opt_17.title or "") .. " · 256.0 MB", 14) -- 186
			) -- 186
		else -- 186
			____temp_21 = textHeight(detail, 14) -- 187
		end -- 187
		local detailHeight = ____temp_21 -- 185
		local messageTop = detail ~= "" and detailTop + detailHeight + 10 or detailTop -- 188
		local statusHeight = textHeight(status, 14) -- 189
		local contentBottom = status ~= "" and messageTop + statusHeight + (template and template.source and 10 or 0) or (detail ~= "" and detailTop + detailHeight or detailTop - 12) -- 190
		local hasActions = options.mode == "share" or not busy -- 192
		local ____temp_26 = options.mode == "share" and not playable and App.platform ~= "Web" -- 193
		if ____temp_26 then -- 193
			local ____opt_24 = options.entry -- 193
			____temp_26 = ____opt_24 and ____opt_24.workDir -- 193
		end -- 193
		local formats = ____temp_26 and options.entry.fileName -- 193
		local buttonHeight = safe.height < 390 and 36 or 48 -- 194
		local rowGap = safe.height < 390 and 6 or 12 -- 195
		local closeY = 18 -- 196
		local actionY = closeY + buttonHeight + rowGap -- 197
		local windowsY = actionY + buttonHeight + rowGap -- 198
		local shareY = formats and windowsY + buttonHeight + rowGap or actionY -- 199
		local footerTop = (template and (choosingSource() and actionY or 0) or (hasActions and shareY or closeY)) + buttonHeight -- 200
		local height = math.min(safe.height - 16, contentBottom + 20 + footerTop) -- 201
		local statusRoom = math.max(1, height - messageTop - footerTop - 20) -- 202
		local actionWidth = (width - 52) / 2 -- 203
		local function statusLabel(x, y, textWidth) -- 204
			return React.createElement("label", { -- 204
				tag = "mobile-package-status", -- 204
				x = x, -- 204
				y = y, -- 204
				anchorX = 0, -- 204
				anchorY = 1, -- 204
				fontName = "sarasa-mono-sc-regular", -- 204
				fontSize = 14, -- 204
				text = status, -- 204
				color3 = (failed or templateError) and 16739179 or 11055037, -- 204
				textWidth = textWidth, -- 204
				alignment = "Left" -- 204
			}) -- 204
		end -- 204
		local ____toNode_54 = toNode -- 205
		local ____React_createElement_53 = React.createElement -- 205
		local ____temp_51 = { -- 205
			x = -App.visualSize.width / 2, -- 205
			y = -App.visualSize.height / 2, -- 205
			anchorX = 0, -- 205
			anchorY = 0, -- 205
			width = App.visualSize.width, -- 205
			height = App.visualSize.height, -- 205
			touchEnabled = true, -- 205
			swallowTouches = true -- 205
		} -- 205
		local ____React_createElement_result_52 = React.createElement( -- 205
			"draw-node", -- 205
			nil, -- 205
			React.createElement("rect-shape", { -- 205
				centerX = App.visualSize.width / 2, -- 205
				centerY = App.visualSize.height / 2, -- 205
				width = App.visualSize.width, -- 205
				height = App.visualSize.height, -- 205
				fillColor = 2852126720 -- 205
			}) -- 205
		) -- 205
		local ____React_createElement_50 = React.createElement -- 205
		local ____array_49 = __TS__SparseArrayNew( -- 205
			"node", -- 205
			{ -- 205
				tag = "mobile-package-sheet", -- 205
				x = safe.left + (safe.width - width) / 2, -- 205
				y = safe.bottom + (template and (safe.height - height) / 2 or 8), -- 205
				width = width, -- 205
				height = height, -- 205
				anchorX = 0, -- 205
				anchorY = 0 -- 205
			}, -- 205
			React.createElement(NativePanelSurface, {width = width, height = height}), -- 205
			React.createElement("label", { -- 205
				x = 20, -- 205
				y = height - titleTop, -- 205
				anchorX = 0, -- 205
				anchorY = 1, -- 205
				fontName = "sarasa-mono-sc-regular", -- 205
				fontSize = 22, -- 205
				text = title, -- 205
				textWidth = width - 40, -- 205
				alignment = "Left" -- 205
			}) -- 205
		) -- 205
		local ____temp_27 -- 210
		if detail == "" then -- 210
			____temp_27 = nil -- 210
		else -- 210
			____temp_27 = React.createElement("label", { -- 210
				tag = "mobile-package-detail", -- 210
				ref = detailRef, -- 210
				x = 20, -- 210
				y = height - detailTop, -- 210
				anchorX = 0, -- 210
				anchorY = 1, -- 210
				fontName = "sarasa-mono-sc-regular", -- 210
				fontSize = 14, -- 210
				text = detail, -- 210
				color3 = 11055037, -- 210
				textWidth = width - 40, -- 210
				alignment = "Left" -- 210
			}) -- 210
		end -- 210
		__TS__SparseArrayPush(____array_49, ____temp_27) -- 210
		local ____temp_30 -- 211
		if templateError and statusHeight > statusRoom then -- 211
			____temp_30 = React.createElement( -- 211
				"custom-node", -- 211
				{ -- 211
					x = width / 2, -- 211
					y = height - messageTop - statusRoom / 2, -- 211
					onCreate = function() -- 211
						local viewportWidth = width - 40 -- 212
						local textWidth = viewportWidth - 16 -- 213
						local area = ScrollArea({ -- 214
							width = viewportWidth, -- 214
							height = statusRoom, -- 214
							viewWidth = viewportWidth, -- 214
							viewHeight = textHeight(status, 14, textWidth), -- 214
							paddingX = 0, -- 214
							paddingY = 0 -- 214
						}) -- 214
						local ____opt_28 = toNode(statusLabel(0, statusRoom, textWidth)) -- 214
						if ____opt_28 ~= nil then -- 214
							____opt_28:addTo(area.view) -- 215
						end -- 215
						return area -- 216
					end -- 211
				} -- 211
			) -- 211
		else -- 211
			____temp_30 = statusLabel(20, height - messageTop, width - 40) -- 217
		end -- 217
		__TS__SparseArrayPush(____array_49, ____temp_30) -- 217
		local ____template_47 -- 218
		if template then -- 218
			____template_47 = React.createElement( -- 218
				"node", -- 218
				nil, -- 218
				choosingSource() and __TS__ArrayMap( -- 219
					updateSourcesForLocale(App.locale), -- 219
					function(____, source, index) return React.createElement( -- 219
						PackageButton, -- 219
						{ -- 219
							tag = "mobile-template-" .. source, -- 219
							x = 20 + index * (actionWidth + 12), -- 219
							y = actionY, -- 219
							width = actionWidth, -- 219
							height = buttonHeight, -- 219
							text = source == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)", -- 219
							fontSize = 13, -- 219
							primary = index == 0, -- 219
							onTapped = function() -- 219
								if active and host.visible and choosingSource() and template then -- 219
									template.source = source -- 220
									template.errorMessage = nil -- 220
									render() -- 220
								end -- 220
							end -- 219
						} -- 219
					) end -- 219
				) or React.createElement(NativeDownloadProgress, {x = 20, y = height - contentBottom, width = width - 40, progress = template.progress / 100}) -- 219
			) -- 219
		else -- 219
			local ____temp_46 -- 222
			if not busy and preview then -- 222
				____temp_46 = React.createElement( -- 222
					"node", -- 222
					nil, -- 222
					React.createElement( -- 222
						PackageButton, -- 223
						{ -- 223
							tag = "mobile-package-import-play", -- 223
							x = 20, -- 223
							y = actionY, -- 223
							width = actionWidth, -- 223
							height = buttonHeight, -- 223
							text = zh and "导入并试玩" or "Import & play", -- 223
							fontSize = 15, -- 223
							primary = true, -- 223
							onTapped = function() return install(true) end -- 223
						} -- 223
					), -- 223
					React.createElement( -- 223
						PackageButton, -- 224
						{ -- 224
							tag = "mobile-package-import", -- 224
							x = 32 + actionWidth, -- 224
							y = actionY, -- 224
							width = actionWidth, -- 224
							height = buttonHeight, -- 224
							text = zh and "仅导入" or "Import", -- 224
							fontSize = 15, -- 224
							onTapped = function() return install(false) end -- 224
						} -- 224
					) -- 224
				) -- 224
			else -- 224
				local ____temp_45 -- 225
				if options.mode == "share" then -- 225
					local ____React_createElement_39 = React.createElement -- 225
					local ____temp_33 -- 226
					if not desktop then -- 226
						____temp_33 = React.createElement( -- 226
							PackageButton, -- 226
							{ -- 226
								tag = "mobile-package-share", -- 226
								x = 20, -- 226
								y = shareY, -- 226
								width = actionWidth, -- 226
								height = buttonHeight, -- 226
								text = playable and (zh and "分享游戏包" or "Share package") or (zh and "分享作品" or "Share game"), -- 226
								fontSize = 15, -- 226
								primary = true, -- 226
								onTapped = function() -- 226
									local path = playable or exported and exported.path -- 226
									if enabled() and path and not App:shareFile(path) then -- 226
										failed = true -- 226
										message = zh and "无法打开分享面板" or "Could not open share sheet" -- 226
										render() -- 226
									end -- 226
								end -- 226
							} -- 226
						) -- 226
					else -- 226
						____temp_33 = nil -- 226
					end -- 226
					local ____React_createElement_result_38 = React.createElement(PackageButton, { -- 226
						tag = "mobile-package-save", -- 226
						x = desktop and 20 or 32 + actionWidth, -- 226
						y = shareY, -- 226
						width = desktop and width - 40 or actionWidth, -- 226
						height = buttonHeight, -- 226
						text = desktop and (zh and "保存到文件夹" or "Save to folder") or (zh and "保存作品包" or "Save package"), -- 226
						fontSize = 15, -- 226
						primary = desktop, -- 226
						onTapped = savePackage -- 226
					}) -- 226
					local ____formats_37 -- 228
					if formats then -- 228
						local ____React_createElement_36 = React.createElement -- 228
						local ____React_createElement_result_35 = React.createElement( -- 228
							PackageButton, -- 229
							{ -- 229
								tag = "mobile-package-windows", -- 229
								x = 20, -- 229
								y = windowsY, -- 229
								width = App.platform == "Android" and actionWidth or width - 40, -- 229
								height = buttonHeight, -- 229
								text = zh and "导出 Windows ZIP" or "Export Windows ZIP", -- 229
								fontSize = 13, -- 229
								onTapped = function() return publish("windows") end -- 229
							} -- 229
						) -- 229
						local ____temp_34 -- 230
						if App.platform == "Android" then -- 230
							____temp_34 = React.createElement( -- 230
								PackageButton, -- 230
								{ -- 230
									tag = "mobile-package-apk", -- 230
									x = 32 + actionWidth, -- 230
									y = windowsY, -- 230
									width = actionWidth, -- 230
									height = buttonHeight, -- 230
									text = zh and "导出 Android APK" or "Export Android APK", -- 230
									fontSize = 13, -- 230
									onTapped = function() return publish("android") end -- 230
								} -- 230
							) -- 230
						else -- 230
							____temp_34 = nil -- 230
						end -- 230
						____formats_37 = ____React_createElement_36( -- 230
							"node", -- 230
							nil, -- 230
							____React_createElement_result_35, -- 230
							____temp_34, -- 230
							React.createElement( -- 230
								PackageButton, -- 231
								{ -- 231
									tag = "mobile-package-html", -- 231
									x = 20, -- 231
									y = actionY, -- 231
									width = actionWidth, -- 231
									height = buttonHeight, -- 231
									text = zh and "导出 HTML" or "Export HTML", -- 231
									fontSize = 13, -- 231
									onTapped = function() return publish("html") end -- 231
								} -- 231
							), -- 231
							React.createElement( -- 231
								PackageButton, -- 232
								{ -- 232
									tag = "mobile-package-http", -- 232
									x = 32 + actionWidth, -- 232
									y = actionY, -- 232
									width = actionWidth, -- 232
									height = buttonHeight, -- 232
									text = zh and "导出 Server 版 HTML" or "Export server HTML", -- 232
									fontSize = 13, -- 232
									onTapped = function() return publish("http") end -- 232
								} -- 232
							) -- 232
						) -- 232
					else -- 232
						____formats_37 = nil -- 233
					end -- 233
					____temp_45 = ____React_createElement_39( -- 233
						"node", -- 233
						nil, -- 233
						____temp_33, -- 233
						____React_createElement_result_38, -- 233
						____formats_37 -- 233
					) -- 233
				else -- 233
					local ____temp_44 -- 234
					if not busy then -- 234
						local ____React_createElement_43 = React.createElement -- 234
						local ____options_onNew_42 -- 235
						if options.onNew then -- 235
							____options_onNew_42 = React.createElement( -- 235
								PackageButton, -- 235
								{ -- 235
									tag = "mobile-package-new", -- 235
									x = 20, -- 235
									y = actionY, -- 235
									width = actionWidth, -- 235
									height = buttonHeight, -- 235
									text = zh and "新建作品" or "New game", -- 235
									fontSize = 15, -- 235
									onTapped = function() -- 235
										if enabled() then -- 235
											close() -- 235
											local ____opt_40 = options.onNew -- 235
											if ____opt_40 ~= nil then -- 235
												____opt_40() -- 235
											end -- 235
										end -- 235
									end -- 235
								} -- 235
							) -- 235
						else -- 235
							____options_onNew_42 = nil -- 235
						end -- 235
						____temp_44 = ____React_createElement_43( -- 235
							"node", -- 235
							nil, -- 235
							____options_onNew_42, -- 235
							React.createElement(PackageButton, { -- 235
								tag = "mobile-package-pick", -- 235
								x = options.onNew and 32 + actionWidth or 20, -- 235
								y = actionY, -- 235
								width = options.onNew and actionWidth or width - 40, -- 235
								height = buttonHeight, -- 235
								text = zh and "导入作品包" or "Import package", -- 235
								fontSize = 15, -- 235
								primary = true, -- 235
								onTapped = pick -- 235
							}) -- 235
						) -- 235
					else -- 235
						____temp_44 = nil -- 237
					end -- 237
					____temp_45 = ____temp_44 -- 234
				end -- 234
				____temp_46 = ____temp_45 -- 225
			end -- 225
			____template_47 = ____temp_46 -- 222
		end -- 222
		__TS__SparseArrayPush(____array_49, ____template_47) -- 222
		local ____temp_48 -- 238
		if not template or choosingSource() then -- 238
			____temp_48 = React.createElement(PackageButton, { -- 238
				tag = "mobile-package-close", -- 238
				x = 20, -- 238
				y = closeY, -- 238
				width = width - 40, -- 238
				height = buttonHeight, -- 238
				text = template and (zh and "取消" or "Cancel") or (playable and (zh and "返回" or "Back") or (zh and "关闭" or "Close")), -- 238
				onTapped = close -- 238
			}) -- 238
		else -- 238
			____temp_48 = nil -- 238
		end -- 238
		__TS__SparseArrayPush(____array_49, ____temp_48) -- 238
		local node = ____toNode_54(____React_createElement_53( -- 205
			"node", -- 205
			____temp_51, -- 205
			____React_createElement_result_52, -- 205
			____React_createElement_50(__TS__SparseArraySpread(____array_49)) -- 205
		)) -- 205
		if node then -- 205
			host:addChild(node) -- 241
		end -- 241
	end -- 154
	attachGamepad( -- 243
		host, -- 243
		{ -- 243
			initialTag = "mobile-package-close", -- 243
			isEnabled = function() return enabled() or host.visible and choosingSource() end, -- 243
			onBack = close -- 243
		} -- 243
	) -- 243
	host:onAppChange(function(setting) -- 244
		if setting == "Size" then -- 244
			render() -- 244
		end -- 244
	end) -- 244
	host:onAppEvent(function(event) -- 245
		if event == "BackButton" and (enabled() or choosingSource()) then -- 245
			close() -- 245
		end -- 245
	end) -- 245
	host:onCleanup(function() -- 246
		active = false -- 246
		if preview then -- 246
			discardPackage(preview) -- 246
		end -- 246
		preview = nil -- 246
	end) -- 246
	host:schedule(function() -- 247
		host.visible = HttpServer.wsConnectionCount == 0 -- 247
		return false -- 247
	end) -- 247
	render() -- 248
	if options.mode == "add" and options.pickOnOpen then -- 248
		pick() -- 249
	end -- 249
	if options.mode == "receive" and options.path then -- 249
		receive(options.path) -- 250
	end -- 250
	if options.mode == "share" and options.entry then -- 250
		thread(function() -- 252
			do -- 252
				local function ____catch(e) -- 252
					if not busy then -- 252
						failed = true -- 261
						message = (string.match( -- 262
							tostring(e), -- 262
							":%d+: (.*)$" -- 262
						)) or tostring(e) -- 262
						render() -- 263
					end -- 263
				end -- 263
				local ____try, ____hasReturned = pcall(function() -- 263
					exported = exportPackage(options.entry) -- 254
					if active and host.parent and detailRef.current then -- 254
						detailRef.current.text = (options.entry.title .. " · ") .. string.format("%.1f MB", exported.bytes / 1048576) -- 257
					end -- 257
				end) -- 257
				if not ____try then -- 257
					____catch(____hasReturned) -- 257
				end -- 257
				do -- 257
					preparingShare = false -- 266
				end -- 266
			end -- 266
		end) -- 252
	end -- 252
	return host -- 270
end -- 11
return ____exports -- 11