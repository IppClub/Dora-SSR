-- [tsx]: PackagePanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____Controls = require("Dev.Mobile.Controls") -- 1
local PackageButton = ____Controls.MobileButton -- 1
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 1
local ____Theme = require("Dev.Mobile.Theme") -- 2
local goTheme = ____Theme.goTheme -- 2
local ____DoraX = require("DoraX") -- 3
local React = ____DoraX.React -- 3
local reference = ____DoraX.reference -- 3
local toNode = ____DoraX.toNode -- 3
local ____Dora = require("Dora") -- 4
local App = ____Dora.App -- 4
local Content = ____Dora.Content -- 4
local Director = ____Dora.Director -- 4
local HttpServer = ____Dora.HttpServer -- 4
local Label = ____Dora.Label -- 4
local Node = ____Dora.Node -- 4
local Path = ____Dora.Path -- 4
local thread = ____Dora.thread -- 4
local wait = ____Dora.wait -- 4
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 5
local attachGamepad = ____Gamepad.attachGamepad -- 5
local ____Package = require("Dev.Mobile.Package") -- 6
local discardPackage = ____Package.discardPackage -- 6
local exportPackage = ____Package.exportPackage -- 6
local exportPlayable = ____Package.exportPlayable -- 6
local inspectPackage = ____Package.inspectPackage -- 6
local installPackage = ____Package.installPackage -- 6
local ____UpdateSync = require("Script.Tools.SelfUpdater.UpdateSync") -- 8
local updateSourcesForLocale = ____UpdateSync.updateSourcesForLocale -- 8
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 9
local function DownloadProgress(props) -- 11
	local filled = props.width * math.max( -- 12
		0, -- 12
		math.min(1, props.progress) -- 12
	) -- 12
	local ____React_createElement_3 = React.createElement -- 12
	local ____temp_1 = {x = props.x, y = props.y} -- 12
	local ____React_createElement_result_2 = React.createElement("rect-shape", {centerX = props.width / 2, width = props.width, height = 6, fillColor = goTheme.border}) -- 12
	local ____temp_0 -- 15
	if filled > 0 then -- 15
		____temp_0 = React.createElement("rect-shape", {centerX = filled / 2, width = filled, height = 6, fillColor = goTheme.brand}) -- 15
	else -- 15
		____temp_0 = nil -- 15
	end -- 15
	return ____React_createElement_3("draw-node", ____temp_1, ____React_createElement_result_2, ____temp_0) -- 13
end -- 11
function ____exports.startPackagePanel(options) -- 19
	local render -- 19
	local host = Node() -- 28
	host.tag = "mobile-package-panel" -- 29
	host.order = 20000 -- 30
	host.renderGroup = true -- 31
	host:addTo(Director.systemUI) -- 32
	local active = true -- 33
	local preparingShare = options.mode == "share" and options.entry ~= nil -- 34
	local busy = false -- 35
	local preview -- 36
	local exported -- 37
	local playable -- 38
	local template -- 39
	local detailRef = reference() -- 40
	local failed = false -- 41
	local zh = __TS__StringStartsWith( -- 42
		string.lower(App.locale), -- 42
		"zh" -- 42
	) -- 42
	local shareHint = zh and "接收者导入后可以试玩，也可以继续改编。" or "Recipients can import, play, and Remix this game." -- 43
	local desktop = App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux" -- 44
	local message = options.mode == "share" and shareHint or "" -- 45
	local function choosingSource() -- 46
		return template ~= nil and template.source == nil and not template.canceled -- 46
	end -- 46
	local function enabled() -- 47
		return active and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 and not busy -- 47
	end -- 47
	local function cancelTemplate() -- 48
		if choosingSource() and template then -- 48
			template.canceled = true -- 48
		end -- 48
	end -- 48
	local function close() -- 49
		if choosingSource() then -- 49
			cancelTemplate() -- 50
			return -- 50
		end -- 50
		if busy or not active then -- 50
			return -- 51
		end -- 51
		if playable then -- 51
			playable = nil -- 52
			failed = false -- 52
			message = shareHint -- 52
			render() -- 52
			return -- 52
		end -- 52
		active = false -- 53
		if preview then -- 53
			discardPackage(preview) -- 54
		end -- 54
		preview = nil -- 55
		host:removeFromParent(true) -- 56
		options.onClosed() -- 57
	end -- 49
	local function receive(path) -- 59
		if not active then -- 59
			return -- 60
		end -- 60
		busy = true -- 61
		failed = false -- 61
		message = zh and "正在检查作品包…" or "Checking game package…" -- 62
		render() -- 63
		thread(function() -- 64
			do -- 64
				local function ____catch(e) -- 64
					failed = true -- 70
					message = (string.match( -- 70
						tostring(e), -- 70
						":%d+: (.*)$" -- 70
					)) or tostring(e) -- 70
				end -- 70
				local ____try, ____hasReturned, ____returnValue = pcall(function() -- 70
					local result = inspectPackage(path) -- 66
					if not active or not host.parent then -- 66
						discardPackage(result) -- 67
						return true -- 67
					end -- 67
					preview = result -- 68
					message = zh and "包含代码与素材，导入后可试玩和 Remix。" or "Includes code and assets. Import to play or Remix." -- 69
				end) -- 69
				if not ____try then -- 69
					____hasReturned, ____returnValue = ____catch(____hasReturned) -- 69
				end -- 69
				do -- 69
					busy = false -- 72
					render() -- 72
				end -- 72
				if ____hasReturned then -- 72
					return ____returnValue -- 65
				end -- 65
			end -- 65
		end) -- 64
	end -- 59
	local function pick() -- 76
		if not enabled() then -- 76
			return -- 77
		end -- 77
		busy = true -- 78
		message = zh and "请选择 ZIP 作品包" or "Choose a ZIP game package" -- 78
		render() -- 78
		App:openFileDialog( -- 79
			false, -- 79
			function(path) -- 79
				busy = false -- 80
				if not active or not host.parent then -- 80
					return -- 81
				end -- 81
				if path ~= "" then -- 81
					receive(path) -- 82
				else -- 82
					message = "" -- 83
					render() -- 83
				end -- 83
			end, -- 79
			"zip" -- 84
		) -- 84
	end -- 76
	local function install(play) -- 86
		if not enabled() or not preview then -- 86
			return -- 87
		end -- 87
		do -- 87
			local function ____catch(e) -- 87
				failed = true -- 93
				message = (string.match( -- 93
					tostring(e), -- 93
					":%d+: (.*)$" -- 93
				)) or tostring(e) -- 93
				render() -- 93
			end -- 93
			local ____try, ____hasReturned = pcall(function() -- 93
				local entry = installPackage(preview) -- 89
				preview = nil -- 90
				close() -- 91
				local ____opt_4 = options.onImported -- 91
				if ____opt_4 ~= nil then -- 91
					____opt_4(entry, play) -- 92
				end -- 92
			end) -- 92
			if not ____try then -- 92
				____catch(____hasReturned) -- 92
			end -- 92
		end -- 92
	end -- 86
	local function savePackage() -- 95
		local file = playable or exported and exported.path -- 96
		if not enabled() or not file then -- 96
			return -- 97
		end -- 97
		if desktop then -- 97
			App:openFileDialog( -- 99
				true, -- 99
				function(folder) -- 99
					if folder == "" or not enabled() then -- 99
						return -- 100
					end -- 100
					local output = Path( -- 101
						folder, -- 101
						Path:getFilename(file) -- 101
					) -- 101
					if Content:exist(output) then -- 101
						failed = true -- 103
						message = zh and "目标文件已存在，请选择其他目录。" or "This file already exists. Choose another folder." -- 104
						render() -- 105
						return -- 106
					end -- 106
					busy = true -- 108
					thread(function() -- 109
						local saved = Content:copyAsync(file, output) -- 110
						busy = false -- 111
						failed = not saved -- 112
						message = saved and (zh and "游戏包已保存。" or "Package saved.") or (zh and "无法保存游戏包" or "Could not save the package") -- 113
						render() -- 114
					end) -- 109
				end -- 99
			) -- 99
		elseif not App:saveFileDialog(file) then -- 99
			failed = true -- 118
			message = zh and "无法打开保存面板" or "Could not open save dialog" -- 119
			render() -- 120
		end -- 120
	end -- 95
	local function publish(format) -- 123
		local ____temp_8 = options.entry or ({}) -- 124
		local workDir = ____temp_8.workDir -- 124
		local fileName = ____temp_8.fileName -- 124
		local title = ____temp_8.title -- 124
		if not enabled() or not workDir or not fileName or not title then -- 124
			return -- 125
		end -- 125
		busy = true -- 126
		failed = false -- 127
		message = zh and "正在准备游戏文件…" or "Preparing game files…" -- 128
		render() -- 129
		thread(function() -- 130
			if preparingShare then -- 130
				wait(function() return not preparingShare or not active end) -- 132
			end -- 132
			if not active then -- 132
				return -- 133
			end -- 133
			local canceled = false -- 134
			local ok, result = pcall(function() return exportPlayable( -- 135
				format, -- 135
				workDir, -- 135
				fileName, -- 135
				title, -- 135
				{ -- 135
					chooseSource = function(target, errorMessage) -- 136
						local state = {target = target, errorMessage = errorMessage, progress = 0} -- 137
						template = state -- 138
						render() -- 139
						wait(function() return state.source ~= nil or state.canceled == true or not active or HttpServer.wsConnectionCount > 0 end) -- 140
						canceled = state.source == nil -- 141
						return state.source -- 142
					end, -- 136
					onProgress = function(status) -- 144
						if not template then -- 144
							return -- 145
						end -- 145
						if status.progress >= 1 then -- 145
							template = nil -- 146
							render() -- 146
							return -- 146
						end -- 146
						local percent = math.floor(status.progress * 100) -- 147
						if percent == template.progress then -- 147
							return -- 148
						end -- 148
						template.progress = percent -- 149
						render() -- 150
					end -- 144
				} -- 144
			) end) -- 144
			if not active then -- 144
				return -- 153
			end -- 153
			busy = false -- 154
			template = nil -- 155
			if ok and type(result) == "string" then -- 155
				playable = result -- 156
			end -- 156
			failed = not ok and not canceled -- 157
			message = failed and tostring(result) or (playable and (zh and "游戏包已就绪。" or "Your game package is ready.") or shareHint) -- 158
			render() -- 159
		end) -- 130
	end -- 123
	render = function() -- 162
		if not active or not host.parent then -- 162
			return -- 163
		end -- 163
		host:removeAllChildren() -- 164
		host.scaleX = App.devicePixelRatio -- 165
		host.scaleY = App.devicePixelRatio -- 165
		local safe = App.safeArea -- 166
		local width = math.min(template and safe.width - 24 or safe.width, template and 460 or 540) -- 167
		local templateTitle = (template and template.target) == "android" and "Android" or "Windows" -- 168
		local title = template and (zh and ("下载 " .. templateTitle) .. " 导出模板" or ("Download " .. templateTitle) .. " export template") or (playable and (zh and "导出完成" or "Export complete") or (preview and preview.title or (options.mode == "share" and (zh and "分享作品" or "Share game") or (zh and "添加作品" or "Add game")))) -- 169
		local ____template_16 -- 171
		if template then -- 171
			____template_16 = ("Dora " .. App.version) .. (template.source and " · " .. (template.source == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)") or "") -- 171
		else -- 171
			local ____playable_15 -- 171
			if playable then -- 171
				____playable_15 = Path:getFilename(playable) -- 171
			else -- 171
				local ____preview_14 -- 171
				if preview then -- 171
					____preview_14 = (preview.author and preview.author .. " · " or "") .. string.format("%.1f MB", preview.bytes / 1048576) -- 171
				else -- 171
					local ____temp_13 -- 172
					if options.mode == "share" then -- 172
						local ____opt_11 = options.entry -- 172
						____temp_13 = ((____opt_11 and ____opt_11.title or "") .. " · ") .. (exported and string.format("%.1f MB", exported.bytes / 1048576) or (zh and "打包中…" or "Packaging…")) -- 172
					else -- 172
						____temp_13 = "" -- 172
					end -- 172
					____preview_14 = ____temp_13 -- 172
				end -- 172
				____playable_15 = ____preview_14 -- 171
			end -- 171
			____template_16 = ____playable_15 -- 171
		end -- 171
		local detail = ____template_16 -- 171
		local templateError = template and template.errorMessage -- 173
		local status = template and (template.source and (template.progress >= 95 and (zh and "正在解压模板…" or "Extracting template…") or (template.progress >= 90 and (zh and "正在校验模板…" or "Verifying template…") or (((zh and "正在下载模板…" or "Downloading template…") .. " ") .. tostring(template.progress)) .. "%")) or (templateError and (templateError .. "\n") .. (zh and "请选择下载源重试。" or "Choose a source to retry.") or (zh and "请选择模板下载源。" or "Choose a download source."))) or message -- 174
		local function textHeight(text, fontSize, textWidth) -- 180
			if textWidth == nil then -- 180
				textWidth = width - 40 -- 180
			end -- 180
			if text == "" then -- 180
				return 0 -- 181
			end -- 181
			local label = Label(fontSize == 22 and goTheme.headingFont or goTheme.font, fontSize, true) -- 182
			label.textWidth = textWidth -- 183
			label.text = text -- 184
			local height = math.max( -- 185
				fontSize, -- 185
				math.ceil(label.height) -- 185
			) -- 185
			label:cleanup() -- 187
			return height -- 188
		end -- 180
		local titleTop = 20 -- 190
		local detailTop = titleTop + textHeight(title, 22) + 12 -- 191
		local ____temp_25 -- 193
		if options.mode == "share" and not template and not playable then -- 193
			local ____math_max_24 = math.max -- 194
			local ____opt_19 = options.entry -- 194
			local ____textHeight_result_23 = textHeight(((____opt_19 and ____opt_19.title or "") .. " · ") .. (zh and "打包中…" or "Packaging…"), 14) -- 194
			local ____opt_21 = options.entry -- 194
			____temp_25 = ____math_max_24( -- 194
				____textHeight_result_23, -- 194
				textHeight((____opt_21 and ____opt_21.title or "") .. " · 256.0 MB", 14) -- 194
			) -- 194
		else -- 194
			____temp_25 = textHeight(detail, 14) -- 195
		end -- 195
		local detailHeight = ____temp_25 -- 193
		local messageTop = detail ~= "" and detailTop + detailHeight + 10 or detailTop -- 196
		local statusHeight = textHeight(status, 14) -- 197
		local contentBottom = status ~= "" and messageTop + statusHeight + (template and template.source and 10 or 0) or (detail ~= "" and detailTop + detailHeight or detailTop - 12) -- 198
		local hasActions = options.mode == "share" or not busy -- 200
		local ____temp_30 = options.mode == "share" and not playable and App.platform ~= "Web" -- 201
		if ____temp_30 then -- 201
			local ____opt_28 = options.entry -- 201
			____temp_30 = ____opt_28 and ____opt_28.workDir -- 201
		end -- 201
		local formats = ____temp_30 and options.entry.fileName -- 201
		local buttonHeight = safe.height < 390 and 36 or 48 -- 202
		local rowGap = safe.height < 390 and 6 or 12 -- 203
		local closeY = 18 -- 204
		local actionY = closeY + buttonHeight + rowGap -- 205
		local windowsY = actionY + buttonHeight + rowGap -- 206
		local shareY = formats and windowsY + buttonHeight + rowGap or actionY -- 207
		local footerTop = (template and (choosingSource() and actionY or 0) or (hasActions and shareY or closeY)) + buttonHeight -- 208
		local height = math.min(safe.height - 16, contentBottom + 20 + footerTop) -- 209
		local statusRoom = math.max(1, height - messageTop - footerTop - 20) -- 210
		local actionWidth = (width - 52) / 2 -- 211
		local function statusLabel(x, y, textWidth) -- 212
			return React.createElement("label", { -- 212
				tag = "mobile-package-status", -- 212
				x = x, -- 212
				y = y, -- 212
				anchorX = 0, -- 212
				anchorY = 1, -- 212
				fontName = goTheme.font, -- 212
				fontSize = 14, -- 212
				text = status, -- 212
				color3 = ((failed or templateError) and goTheme.danger or goTheme.muted) % 16777216, -- 212
				textWidth = textWidth, -- 212
				alignment = "Left" -- 212
			}) -- 212
		end -- 212
		local ____toNode_58 = toNode -- 213
		local ____React_createElement_57 = React.createElement -- 213
		local ____temp_55 = { -- 213
			x = -App.visualSize.width / 2, -- 213
			y = -App.visualSize.height / 2, -- 213
			anchorX = 0, -- 213
			anchorY = 0, -- 213
			width = App.visualSize.width, -- 213
			height = App.visualSize.height, -- 213
			touchEnabled = true, -- 213
			swallowTouches = true -- 213
		} -- 213
		local ____React_createElement_result_56 = React.createElement( -- 213
			"draw-node", -- 213
			nil, -- 213
			React.createElement("rect-shape", { -- 213
				centerX = App.visualSize.width / 2, -- 213
				centerY = App.visualSize.height / 2, -- 213
				width = App.visualSize.width, -- 213
				height = App.visualSize.height, -- 213
				fillColor = 1342177280 -- 213
			}) -- 213
		) -- 213
		local ____React_createElement_54 = React.createElement -- 213
		local ____array_53 = __TS__SparseArrayNew( -- 213
			"node", -- 213
			{ -- 213
				tag = "mobile-package-sheet", -- 213
				x = safe.left + (safe.width - width) / 2, -- 213
				y = safe.bottom + (template and (safe.height - height) / 2 or 8), -- 213
				width = width, -- 213
				height = height, -- 213
				anchorX = 0, -- 213
				anchorY = 0 -- 213
			}, -- 213
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 213
			React.createElement("label", { -- 213
				x = 20, -- 213
				y = height - titleTop, -- 213
				anchorX = 0, -- 213
				anchorY = 1, -- 213
				fontName = goTheme.headingFont, -- 213
				fontSize = 22, -- 213
				color3 = goTheme.text % 16777216, -- 213
				text = title, -- 213
				textWidth = width - 40, -- 213
				alignment = "Left" -- 213
			}) -- 213
		) -- 213
		local ____temp_31 -- 218
		if detail == "" then -- 218
			____temp_31 = nil -- 218
		else -- 218
			____temp_31 = React.createElement("label", { -- 218
				tag = "mobile-package-detail", -- 218
				ref = detailRef, -- 218
				x = 20, -- 218
				y = height - detailTop, -- 218
				anchorX = 0, -- 218
				anchorY = 1, -- 218
				fontName = goTheme.font, -- 218
				fontSize = 14, -- 218
				text = detail, -- 218
				color3 = goTheme.muted % 16777216, -- 218
				textWidth = width - 40, -- 218
				alignment = "Left" -- 218
			}) -- 218
		end -- 218
		__TS__SparseArrayPush(____array_53, ____temp_31) -- 218
		local ____temp_34 -- 219
		if statusHeight > statusRoom then -- 219
			____temp_34 = React.createElement( -- 219
				"custom-node", -- 219
				{ -- 219
					x = width / 2, -- 219
					y = height - messageTop - statusRoom / 2, -- 219
					onCreate = function() -- 219
						local viewportWidth = width - 40 -- 220
						local textWidth = viewportWidth - 16 -- 221
						local area = ScrollArea({ -- 222
							width = viewportWidth, -- 222
							height = statusRoom, -- 222
							viewWidth = viewportWidth, -- 222
							viewHeight = textHeight(status, 14, textWidth), -- 222
							paddingX = 0, -- 222
							paddingY = 0 -- 222
						}) -- 222
						local ____opt_32 = toNode(statusLabel(0, statusRoom, textWidth)) -- 222
						if ____opt_32 ~= nil then -- 222
							____opt_32:addTo(area.view) -- 223
						end -- 223
						return area -- 224
					end -- 219
				} -- 219
			) -- 219
		else -- 219
			____temp_34 = statusLabel(20, height - messageTop, width - 40) -- 225
		end -- 225
		__TS__SparseArrayPush(____array_53, ____temp_34) -- 225
		local ____template_51 -- 226
		if template then -- 226
			____template_51 = React.createElement( -- 226
				"node", -- 226
				nil, -- 226
				choosingSource() and __TS__ArrayMap( -- 227
					updateSourcesForLocale(App.locale), -- 227
					function(____, source, index) return React.createElement( -- 227
						PackageButton, -- 227
						{ -- 227
							tag = "mobile-template-" .. source, -- 227
							x = 20 + index * (actionWidth + 12), -- 227
							y = actionY, -- 227
							width = actionWidth, -- 227
							height = buttonHeight, -- 227
							text = source == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)", -- 227
							fontSize = 13, -- 227
							primary = index == 0, -- 227
							onTapped = function() -- 227
								if active and host.visible and choosingSource() and template then -- 227
									template.source = source -- 228
									template.errorMessage = nil -- 228
									render() -- 228
								end -- 228
							end -- 227
						} -- 227
					) end -- 227
				) or React.createElement(DownloadProgress, {x = 20, y = height - contentBottom, width = width - 40, progress = template.progress / 100}) -- 227
			) -- 227
		else -- 227
			local ____temp_50 -- 230
			if not busy and preview then -- 230
				____temp_50 = React.createElement( -- 230
					"node", -- 230
					nil, -- 230
					React.createElement( -- 230
						PackageButton, -- 231
						{ -- 231
							tag = "mobile-package-import-play", -- 231
							x = 20, -- 231
							y = actionY, -- 231
							width = actionWidth, -- 231
							height = buttonHeight, -- 231
							text = zh and "导入并试玩" or "Import & play", -- 231
							fontSize = 15, -- 231
							primary = true, -- 231
							onTapped = function() return install(true) end -- 231
						} -- 231
					), -- 231
					React.createElement( -- 231
						PackageButton, -- 232
						{ -- 232
							tag = "mobile-package-import", -- 232
							x = 32 + actionWidth, -- 232
							y = actionY, -- 232
							width = actionWidth, -- 232
							height = buttonHeight, -- 232
							text = zh and "仅导入" or "Import", -- 232
							fontSize = 15, -- 232
							onTapped = function() return install(false) end -- 232
						} -- 232
					) -- 232
				) -- 232
			else -- 232
				local ____temp_49 -- 233
				if options.mode == "share" then -- 233
					local ____React_createElement_43 = React.createElement -- 233
					local ____temp_37 -- 234
					if not desktop then -- 234
						____temp_37 = React.createElement( -- 234
							PackageButton, -- 234
							{ -- 234
								tag = "mobile-package-share", -- 234
								x = 20, -- 234
								y = shareY, -- 234
								width = actionWidth, -- 234
								height = buttonHeight, -- 234
								text = playable and (zh and "分享游戏包" or "Share package") or (zh and "分享作品" or "Share game"), -- 234
								fontSize = 15, -- 234
								primary = true, -- 234
								onTapped = function() -- 234
									local path = playable or exported and exported.path -- 234
									if enabled() and path and not App:shareFile(path) then -- 234
										failed = true -- 234
										message = zh and "无法打开分享面板" or "Could not open share sheet" -- 234
										render() -- 234
									end -- 234
								end -- 234
							} -- 234
						) -- 234
					else -- 234
						____temp_37 = nil -- 234
					end -- 234
					local ____React_createElement_result_42 = React.createElement(PackageButton, { -- 234
						tag = "mobile-package-save", -- 234
						x = desktop and 20 or 32 + actionWidth, -- 234
						y = shareY, -- 234
						width = desktop and width - 40 or actionWidth, -- 234
						height = buttonHeight, -- 234
						text = desktop and (zh and "保存到文件夹" or "Save to folder") or (zh and "保存作品包" or "Save package"), -- 234
						fontSize = 15, -- 234
						primary = desktop, -- 234
						onTapped = savePackage -- 234
					}) -- 234
					local ____formats_41 -- 236
					if formats then -- 236
						local ____React_createElement_40 = React.createElement -- 236
						local ____React_createElement_result_39 = React.createElement( -- 236
							PackageButton, -- 237
							{ -- 237
								tag = "mobile-package-windows", -- 237
								x = 20, -- 237
								y = windowsY, -- 237
								width = App.platform == "Android" and actionWidth or width - 40, -- 237
								height = buttonHeight, -- 237
								text = zh and "导出 Windows ZIP" or "Export Windows ZIP", -- 237
								fontSize = 13, -- 237
								onTapped = function() return publish("windows") end -- 237
							} -- 237
						) -- 237
						local ____temp_38 -- 238
						if App.platform == "Android" then -- 238
							____temp_38 = React.createElement( -- 238
								PackageButton, -- 238
								{ -- 238
									tag = "mobile-package-apk", -- 238
									x = 32 + actionWidth, -- 238
									y = windowsY, -- 238
									width = actionWidth, -- 238
									height = buttonHeight, -- 238
									text = zh and "导出 Android APK" or "Export Android APK", -- 238
									fontSize = 13, -- 238
									onTapped = function() return publish("android") end -- 238
								} -- 238
							) -- 238
						else -- 238
							____temp_38 = nil -- 238
						end -- 238
						____formats_41 = ____React_createElement_40( -- 238
							"node", -- 238
							nil, -- 238
							____React_createElement_result_39, -- 238
							____temp_38, -- 238
							React.createElement( -- 238
								PackageButton, -- 239
								{ -- 239
									tag = "mobile-package-html", -- 239
									x = 20, -- 239
									y = actionY, -- 239
									width = actionWidth, -- 239
									height = buttonHeight, -- 239
									text = zh and "导出 HTML" or "Export HTML", -- 239
									fontSize = 13, -- 239
									onTapped = function() return publish("html") end -- 239
								} -- 239
							), -- 239
							React.createElement( -- 239
								PackageButton, -- 240
								{ -- 240
									tag = "mobile-package-http", -- 240
									x = 32 + actionWidth, -- 240
									y = actionY, -- 240
									width = actionWidth, -- 240
									height = buttonHeight, -- 240
									text = zh and "导出 Server 版 HTML" or "Export server HTML", -- 240
									fontSize = 13, -- 240
									onTapped = function() return publish("http") end -- 240
								} -- 240
							) -- 240
						) -- 240
					else -- 240
						____formats_41 = nil -- 241
					end -- 241
					____temp_49 = ____React_createElement_43( -- 241
						"node", -- 241
						nil, -- 241
						____temp_37, -- 241
						____React_createElement_result_42, -- 241
						____formats_41 -- 241
					) -- 241
				else -- 241
					local ____temp_48 -- 242
					if not busy then -- 242
						local ____React_createElement_47 = React.createElement -- 242
						local ____options_onNew_46 -- 243
						if options.onNew then -- 243
							____options_onNew_46 = React.createElement( -- 243
								PackageButton, -- 243
								{ -- 243
									tag = "mobile-package-new", -- 243
									x = 20, -- 243
									y = actionY, -- 243
									width = actionWidth, -- 243
									height = buttonHeight, -- 243
									text = zh and "新建作品" or "New game", -- 243
									fontSize = 15, -- 243
									onTapped = function() -- 243
										if enabled() then -- 243
											close() -- 243
											local ____opt_44 = options.onNew -- 243
											if ____opt_44 ~= nil then -- 243
												____opt_44() -- 243
											end -- 243
										end -- 243
									end -- 243
								} -- 243
							) -- 243
						else -- 243
							____options_onNew_46 = nil -- 243
						end -- 243
						____temp_48 = ____React_createElement_47( -- 243
							"node", -- 243
							nil, -- 243
							____options_onNew_46, -- 243
							React.createElement(PackageButton, { -- 243
								tag = "mobile-package-pick", -- 243
								x = options.onNew and 32 + actionWidth or 20, -- 243
								y = actionY, -- 243
								width = options.onNew and actionWidth or width - 40, -- 243
								height = buttonHeight, -- 243
								text = zh and "导入作品包" or "Import package", -- 243
								fontSize = 15, -- 243
								primary = true, -- 243
								onTapped = pick -- 243
							}) -- 243
						) -- 243
					else -- 243
						____temp_48 = nil -- 245
					end -- 245
					____temp_49 = ____temp_48 -- 242
				end -- 242
				____temp_50 = ____temp_49 -- 233
			end -- 233
			____template_51 = ____temp_50 -- 230
		end -- 230
		__TS__SparseArrayPush(____array_53, ____template_51) -- 230
		local ____temp_52 -- 246
		if not template or choosingSource() then -- 246
			____temp_52 = React.createElement(PackageButton, { -- 246
				tag = "mobile-package-close", -- 246
				x = 20, -- 246
				y = closeY, -- 246
				width = width - 40, -- 246
				height = buttonHeight, -- 246
				text = template and (zh and "取消" or "Cancel") or (playable and (zh and "返回" or "Back") or (zh and "关闭" or "Close")), -- 246
				onTapped = close -- 246
			}) -- 246
		else -- 246
			____temp_52 = nil -- 246
		end -- 246
		__TS__SparseArrayPush(____array_53, ____temp_52) -- 246
		local node = ____toNode_58(____React_createElement_57( -- 213
			"node", -- 213
			____temp_55, -- 213
			____React_createElement_result_56, -- 213
			____React_createElement_54(__TS__SparseArraySpread(____array_53)) -- 213
		)) -- 213
		if node then -- 213
			host:addChild(node) -- 249
		end -- 249
	end -- 162
	attachGamepad( -- 251
		host, -- 251
		{ -- 251
			initialTag = "mobile-package-close", -- 251
			isEnabled = function() return enabled() or host.visible and choosingSource() end, -- 251
			onBack = close -- 251
		} -- 251
	) -- 251
	host:onAppChange(function(setting) -- 252
		if setting == "Size" then -- 252
			render() -- 252
		end -- 252
	end) -- 252
	host:onAppEvent(function(event) -- 253
		if event == "BackButton" and (enabled() or choosingSource()) then -- 253
			close() -- 253
		end -- 253
	end) -- 253
	host:onCleanup(function() -- 254
		active = false -- 254
		if preview then -- 254
			discardPackage(preview) -- 254
		end -- 254
		preview = nil -- 254
	end) -- 254
	host:schedule(function() -- 255
		host.visible = HttpServer.wsConnectionCount == 0 -- 255
		return false -- 255
	end) -- 255
	render() -- 256
	if options.mode == "add" and options.pickOnOpen then -- 256
		pick() -- 257
	end -- 257
	if options.mode == "receive" and options.path then -- 257
		receive(options.path) -- 258
	end -- 258
	if options.mode == "share" and options.entry then -- 258
		thread(function() -- 260
			do -- 260
				local function ____catch(e) -- 260
					if not busy then -- 260
						failed = true -- 269
						message = (string.match( -- 270
							tostring(e), -- 270
							":%d+: (.*)$" -- 270
						)) or tostring(e) -- 270
						render() -- 271
					end -- 271
				end -- 271
				local ____try, ____hasReturned = pcall(function() -- 271
					exported = exportPackage(options.entry) -- 262
					if active and host.parent and detailRef.current then -- 262
						detailRef.current.text = (options.entry.title .. " · ") .. string.format("%.1f MB", exported.bytes / 1048576) -- 265
					end -- 265
				end) -- 265
				if not ____try then -- 265
					____catch(____hasReturned) -- 265
				end -- 265
				do -- 265
					preparingShare = false -- 274
				end -- 274
			end -- 274
		end) -- 260
	end -- 260
	return host -- 278
end -- 19
return ____exports -- 19