-- [tsx]: GoPanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local toNode = ____DoraX.toNode -- 2
local ____Dora = require("Dora") -- 3
local App = ____Dora.App -- 3
local Node = ____Dora.Node -- 3
local Vec2 = ____Dora.Vec2 -- 3
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 4
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 26
local attachGamepad = ____Gamepad.attachGamepad -- 26
local ____NativeControls = require("Dev.Mobile.NativeControls") -- 27
local NativeDownloadProgress = ____NativeControls.NativeDownloadProgress -- 27
local ____Manifest = require("Tools.SelfUpdater.Manifest") -- 28
local windowsUpdatePlatform = ____Manifest.windowsUpdatePlatform -- 28
local Updater = require("Tools.SelfUpdater.Service") -- 29
local function vertices(width, height, radius) -- 6
	if radius == nil then -- 6
		radius = 14 -- 6
	end -- 6
	local result = {} -- 7
	for ____, corner in ipairs({{x = width - radius, y = radius, start = -math.pi / 2}, {x = width - radius, y = height - radius, start = 0}, {x = radius, y = height - radius, start = math.pi / 2}, {x = radius, y = radius, start = math.pi}}) do -- 8
		do -- 8
			local i = 0 -- 9
			while i <= 6 do -- 9
				local angle = corner.start + i * math.pi / 12 -- 9
				result[#result + 1] = Vec2( -- 9
					corner.x + math.cos(angle) * radius, -- 9
					corner.y + math.sin(angle) * radius -- 9
				) -- 9
				i = i + 1 -- 9
			end -- 9
		end -- 9
	end -- 9
	return result -- 11
end -- 6
local function MobilePanelSurface(props) -- 13
	return React.createElement( -- 14
		"draw-node", -- 14
		{renderOrder = props.renderOrder}, -- 14
		React.createElement( -- 14
			"polygon-shape", -- 14
			{ -- 14
				verts = vertices(props.width, props.height, 24), -- 14
				fillColor = 4280361509, -- 14
				borderWidth = 1, -- 14
				borderColor = 4283585624 -- 14
			} -- 14
		) -- 14
	) -- 14
end -- 13
local function MobileButton(props) -- 16
	local height = props.height or 48 -- 17
	return React.createElement( -- 18
		"node", -- 18
		{ -- 18
			tag = props.tag, -- 18
			x = props.x, -- 18
			y = props.y, -- 18
			width = props.width, -- 18
			height = height, -- 18
			anchorX = 0, -- 18
			anchorY = 0, -- 18
			touchEnabled = not props.disabled, -- 18
			swallowTouches = true, -- 18
			onTapped = props.onTapped -- 18
		}, -- 18
		React.createElement( -- 18
			"draw-node", -- 18
			{renderOrder = props.renderOrder}, -- 18
			React.createElement( -- 18
				"polygon-shape", -- 18
				{ -- 18
					verts = vertices(props.width, height), -- 18
					fillColor = props.primary and 4294954035 or 4281282868, -- 18
					borderWidth = 1, -- 18
					borderColor = props.primary and 4294958435 or 4283585624 -- 18
				} -- 18
			) -- 18
		), -- 18
		React.createElement("label", { -- 18
			x = props.width / 2, -- 18
			y = height / 2, -- 18
			renderOrder = 0, -- 18
			fontName = "sarasa-mono-sc-regular", -- 18
			fontSize = props.fontSize or 17, -- 18
			text = props.text, -- 18
			color3 = props.primary and 1512202 or 16052712 -- 18
		}) -- 18
	) -- 18
end -- 16
local function MobileChoiceButton(props) -- 23
	return React.createElement( -- 24
		"node", -- 24
		{opacity = props.disabled and 0.45 or 1}, -- 24
		React.createElement( -- 24
			MobileButton, -- 24
			__TS__ObjectAssign({}, props, {height = 40, fontSize = 14, primary = props.selected}) -- 24
		) -- 24
	) -- 24
end -- 23
____exports.createGoUpdaterPanel = function(onClosed) -- 32
	if Updater.getState().phase == "idle" then -- 32
		Updater.checkForUpdates() -- 33
	end -- 33
	local host = Node() -- 34
	host.order = 16000 -- 35
	host.renderOrder = 16000 -- 35
	host.renderGroup = false -- 35
	local serial = -1 -- 36
	local confirm = false -- 37
	local details = false -- 38
	local scroll -- 39
	local maxScroll = 0 -- 40
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 41
	local function close() -- 42
		return host:removeFromParent(true) -- 42
	end -- 42
	host:onCleanup(onClosed) -- 43
	local render -- 44
	render = function() -- 44
		local contentHeight -- 44
		local state = Updater.getState() -- 45
		serial = state.serial -- 46
		local offset = scroll and scroll.offset -- 47
		host:removeAllChildren() -- 48
		host.scaleX = App.devicePixelRatio -- 49
		host.scaleY = App.devicePixelRatio -- 49
		local safe = App.safeArea -- 50
		local width = math.min(460, safe.width - 24) -- 51
		local height = math.min(560, safe.height - 24) -- 52
		local x = safe.left + (safe.width - width) / 2 - App.visualSize.width / 2 -- 53
		local y = safe.bottom + (safe.height - height) / 2 - App.visualSize.height / 2 -- 54
		local busy = state.phase == "checking" or state.phase == "downloading" or state.phase == "canceling" or state.phase == "installing" -- 55
		local viewHeight = math.max(40, height - 160) -- 56
		local viewportWidth = width - 44 -- 57
		local contentWidth = viewportWidth - 18 -- 60
		local title = state.phase == "ready" and (zh and "更新已准备好" or "Update ready") or (state.ignored and (zh and "已忽略此版本" or "This version is ignored") or (state.available and (zh and "有可用更新" or "Update available") or (state.phase == "checking" and (zh and "正在检查更新…" or "Checking for updates…") or (state.comparison == 1 and (zh and "当前版本高于稳定版" or "Newer than stable") or (zh and "引擎更新" or "Engine update"))))) -- 61
		local function text(value, top, size, color) -- 62
			if size == nil then -- 62
				size = 14 -- 62
			end -- 62
			if color == nil then -- 62
				color = 16052712 -- 62
			end -- 62
			return React.createElement("label", { -- 62
				x = 0, -- 62
				y = contentHeight - top, -- 62
				anchorX = 0, -- 62
				anchorY = 1, -- 62
				fontName = "sarasa-mono-sc-regular", -- 62
				fontSize = size, -- 62
				renderOrder = 0, -- 62
				text = value, -- 62
				textWidth = contentWidth, -- 62
				alignment = "Left", -- 62
				color3 = color -- 62
			}) -- 62
		end -- 62
		local function click(action) -- 63
			return function() -- 63
				action() -- 63
				if host.parent then -- 63
					render() -- 63
				end -- 63
			end -- 63
		end -- 63
		local ____confirm_5 -- 64
		if confirm then -- 64
			____confirm_5 = zh and "请先保存作品。确认后安装并重启；Android 将打开系统安装器。" or "Save your work first. Installation restarts the engine or opens the Android installer." -- 64
		else -- 64
			local ____state_usedCache_4 -- 64
			if state.usedCache then -- 64
				____state_usedCache_4 = zh and "当前为离线缓存结果，请联网重新检查。" or "Offline cached result. Check again online." -- 64
			else -- 64
				local ____opt_2 = state.progress -- 64
				____state_usedCache_4 = ____opt_2 and ____opt_2.message or state.message -- 64
			end -- 64
			____confirm_5 = ____state_usedCache_4 -- 64
		end -- 64
		local message = ____confirm_5 -- 64
		local messageHeight = message ~= "" and 100 or 0 -- 66
		contentHeight = 180 + messageHeight -- 67
		if state.releaseUrl then -- 67
			contentHeight = contentHeight + 48 -- 68
		end -- 68
		contentHeight = contentHeight + 46 -- 69
		if state.canIgnore then -- 69
			contentHeight = contentHeight + 46 -- 70
		end -- 70
		if details then -- 70
			contentHeight = contentHeight + (120 + (state.windows and state.canDownload and 100 or 0) + ((state.prepared or state.canDownload) and 50 or 0)) -- 71
		end -- 71
		local function scrollNode() -- 72
			scroll = ScrollArea({ -- 73
				width = viewportWidth, -- 73
				height = viewHeight, -- 73
				viewWidth = viewportWidth, -- 73
				viewHeight = contentHeight, -- 73
				paddingX = 0, -- 73
				paddingY = 0, -- 73
				scrollBar = true -- 73
			}) -- 73
			scroll.tag = "engine-update-scroll" -- 74
			scroll.renderOrder = 0 -- 74
			maxScroll = math.max(0, contentHeight - viewHeight) -- 75
			local top = 180 + messageHeight -- 76
			local notesTop = top -- 77
			if state.releaseUrl then -- 77
				top = top + 48 -- 77
			end -- 77
			local detailTop = top -- 78
			top = top + 46 -- 78
			local ignoreTop = top -- 79
			if state.canIgnore then -- 79
				top = top + 46 -- 79
			end -- 79
			local descriptionTop = top -- 80
			top = top + 120 -- 80
			local graphicsTop = top -- 81
			if state.windows and state.canDownload then -- 81
				top = top + 100 -- 82
			end -- 82
			local repairTop = top -- 83
			local ____toNode_15 = toNode -- 84
			local ____React_createElement_14 = React.createElement -- 84
			local ____array_13 = __TS__SparseArrayNew( -- 84
				"node", -- 84
				{ -- 84
					width = contentWidth, -- 84
					height = contentHeight, -- 84
					anchorX = 0, -- 84
					anchorY = 0, -- 84
					y = viewHeight - contentHeight -- 84
				}, -- 84
				text(title, 0, 15, 16763955), -- 85
				text(state.targetVersion or "—", 30, 24), -- 86
				text(((zh and "当前版本" or "Installed") .. " ") .. state.currentVersion, 70, 12, 11055037), -- 87
				text( -- 88
					state.platform .. (state.packageSize and (" · " .. string.format("%.1f", state.packageSize / 1048576)) .. " MiB" or ""), -- 88
					96, -- 88
					12, -- 88
					11055037 -- 88
				), -- 88
				React.createElement( -- 88
					MobileChoiceButton, -- 89
					{ -- 89
						tag = "engine-update-source-atomgit", -- 89
						renderOrder = 0, -- 89
						x = 0, -- 89
						y = contentHeight - 165, -- 89
						width = (contentWidth - 10) / 2, -- 89
						text = "AtomGit", -- 89
						selected = state.source == "AtomGit", -- 89
						disabled = busy or state.prepared, -- 89
						onTapped = click(function() -- 89
							Updater.checkForUpdates("AtomGit") -- 89
						end) -- 89
					} -- 89
				), -- 89
				React.createElement( -- 89
					MobileChoiceButton, -- 90
					{ -- 90
						tag = "engine-update-source-github", -- 90
						renderOrder = 0, -- 90
						x = 10 + (contentWidth - 10) / 2, -- 90
						y = contentHeight - 165, -- 90
						width = (contentWidth - 10) / 2, -- 90
						text = "GitHub", -- 90
						selected = state.source == "GitHub", -- 90
						disabled = busy or state.prepared, -- 90
						onTapped = click(function() -- 90
							Updater.checkForUpdates("GitHub") -- 90
						end) -- 90
					} -- 90
				) -- 90
			) -- 90
			local ____temp_6 -- 91
			if messageHeight > 0 then -- 91
				____temp_6 = text(message, 180, 12, 11055037) -- 91
			else -- 91
				____temp_6 = nil -- 91
			end -- 91
			__TS__SparseArrayPush(____array_13, ____temp_6) -- 91
			local ____state_progress_7 -- 92
			if state.progress then -- 92
				____state_progress_7 = React.createElement(NativeDownloadProgress, { -- 92
					x = 0, -- 92
					y = contentHeight - 248, -- 92
					width = contentWidth, -- 92
					progress = state.progress.progress, -- 92
					renderOrder = 0 -- 92
				}) -- 92
			else -- 92
				____state_progress_7 = nil -- 92
			end -- 92
			__TS__SparseArrayPush(____array_13, ____state_progress_7) -- 92
			local ____state_releaseUrl_8 -- 93
			if state.releaseUrl then -- 93
				____state_releaseUrl_8 = React.createElement( -- 93
					MobileButton, -- 93
					{ -- 93
						renderOrder = 0, -- 93
						tag = "engine-update-notes", -- 93
						x = 0, -- 93
						y = contentHeight - notesTop - 36, -- 93
						width = contentWidth, -- 93
						height = 36, -- 93
						fontSize = 13, -- 93
						text = zh and "查看发布说明" or "Release notes", -- 93
						onTapped = function() return App:openURL(state.releaseUrl) end -- 93
					} -- 93
				) -- 93
			else -- 93
				____state_releaseUrl_8 = nil -- 93
			end -- 93
			__TS__SparseArrayPush( -- 93
				____array_13, -- 93
				____state_releaseUrl_8, -- 93
				React.createElement( -- 93
					MobileButton, -- 94
					{ -- 94
						renderOrder = 0, -- 94
						tag = "engine-update-details", -- 94
						x = 0, -- 94
						y = contentHeight - detailTop - 34, -- 94
						width = contentWidth, -- 94
						height = 34, -- 94
						fontSize = 12, -- 94
						text = details and (zh and "收起安装信息" or "Hide installation info") or (zh and "安装选项与校验信息" or "Installation and verification"), -- 94
						onTapped = click(function() -- 94
							details = not details -- 94
						end) -- 94
					} -- 94
				) -- 94
			) -- 94
			local ____state_canIgnore_9 -- 95
			if state.canIgnore then -- 95
				____state_canIgnore_9 = React.createElement( -- 95
					MobileButton, -- 95
					{ -- 95
						renderOrder = 0, -- 95
						tag = "engine-update-ignore", -- 95
						x = 0, -- 95
						y = contentHeight - ignoreTop - 34, -- 95
						width = contentWidth, -- 95
						height = 34, -- 95
						fontSize = 12, -- 95
						text = zh and "忽略此版本" or "Ignore this version", -- 95
						onTapped = function() -- 95
							if Updater.ignoreUpdate() then -- 95
								close() -- 95
							end -- 95
						end -- 95
					} -- 95
				) -- 95
			else -- 95
				____state_canIgnore_9 = nil -- 95
			end -- 95
			__TS__SparseArrayPush(____array_13, ____state_canIgnore_9) -- 95
			local ____details_10 -- 96
			if details then -- 96
				____details_10 = text(state.platform == "Linux" and "sudo apt update\nsudo apt install --only-upgrade dora-ssr" or (zh and "项目和设置保留。安装前校验大小、SHA-256；AtomGit 另验证发布签名。\nmacOS 的 Homebrew 用户也可使用 brew upgrade。" or "Projects and settings are preserved. Package size, SHA-256 and AtomGit signatures are verified.\nHomebrew users can also use brew upgrade."), descriptionTop, 12, 11055037)
			else -- 96
				____details_10 = nil -- 96
			end -- 96
			__TS__SparseArrayPush(____array_13, ____details_10) -- 96
			local ____temp_11 -- 97
			if details and state.windows and state.canDownload and state.packagePlatform then -- 97
				____temp_11 = React.createElement( -- 97
					"node", -- 97
					nil, -- 97
					React.createElement( -- 97
						MobileButton, -- 98
						{ -- 98
							renderOrder = 0, -- 98
							tag = "engine-update-d3d12", -- 98
							x = 0, -- 98
							y = contentHeight - graphicsTop - 40, -- 98
							width = contentWidth, -- 98
							height = 40, -- 98
							fontSize = 13, -- 98
							text = zh and "下载 D3D12 图形版本" or "Download D3D12 backend", -- 98
							onTapped = click(function() -- 98
								Updater.downloadUpdate(windowsUpdatePlatform( -- 98
									"d3d12", -- 98
									__TS__StringEndsWith(state.packagePlatform, "-msi") -- 98
								)) -- 98
							end) -- 98
						} -- 98
					), -- 98
					React.createElement( -- 98
						MobileButton, -- 99
						{ -- 99
							renderOrder = 0, -- 99
							tag = "engine-update-opengl", -- 99
							x = 0, -- 99
							y = contentHeight - graphicsTop - 90, -- 99
							width = contentWidth, -- 99
							height = 40, -- 99
							fontSize = 13, -- 99
							text = zh and "下载 OpenGL 兼容版本" or "Download OpenGL backend", -- 99
							onTapped = click(function() -- 99
								Updater.downloadUpdate(windowsUpdatePlatform( -- 99
									"wgl", -- 99
									__TS__StringEndsWith(state.packagePlatform, "-msi") -- 99
								)) -- 99
							end) -- 99
						} -- 99
					) -- 99
				) -- 99
			else -- 99
				____temp_11 = nil -- 100
			end -- 100
			__TS__SparseArrayPush(____array_13, ____temp_11) -- 100
			local ____temp_12 -- 101
			if details and (state.canDownload and state.comparison == 0 or state.prepared) then -- 101
				____temp_12 = React.createElement( -- 101
					MobileButton, -- 101
					{ -- 101
						renderOrder = 0, -- 101
						tag = "engine-update-repair", -- 101
						x = 0, -- 101
						y = contentHeight - repairTop - 40, -- 101
						width = contentWidth, -- 101
						height = 40, -- 101
						fontSize = 13, -- 101
						text = state.prepared and (zh and "丢弃安装包" or "Discard package") or (zh and "重新下载安装包" or "Redownload package"), -- 101
						onTapped = click(function() -- 101
							if state.prepared then -- 101
								confirm = false -- 101
								Updater.discardPrepared() -- 101
							else -- 101
								Updater.downloadUpdate() -- 101
							end -- 101
						end) -- 101
					} -- 101
				) -- 101
			else -- 101
				____temp_12 = nil -- 101
			end -- 101
			__TS__SparseArrayPush(____array_13, ____temp_12) -- 101
			local body = ____toNode_15(____React_createElement_14(__TS__SparseArraySpread(____array_13))) -- 84
			if body ~= nil then -- 84
				body:addTo(scroll.view) -- 103
			end -- 103
			scroll.offset = Vec2( -- 103
				0, -- 103
				math.min(maxScroll, offset and offset.y or 0) -- 103
			) -- 103
			return scroll -- 104
		end -- 72
		local ____toNode_25 = toNode -- 106
		local ____React_createElement_24 = React.createElement -- 106
		local ____React_createElement_result_23 = React.createElement( -- 106
			"node", -- 106
			{ -- 106
				x = -App.visualSize.width / 2, -- 106
				y = -App.visualSize.height / 2, -- 106
				width = App.visualSize.width, -- 106
				height = App.visualSize.height, -- 106
				anchorX = 0, -- 106
				anchorY = 0, -- 106
				touchEnabled = true, -- 106
				swallowTouches = true -- 106
			}, -- 106
			React.createElement( -- 106
				"draw-node", -- 106
				{renderOrder = 0}, -- 106
				React.createElement("rect-shape", { -- 106
					width = App.visualSize.width, -- 106
					height = App.visualSize.height, -- 106
					centerX = App.visualSize.width / 2, -- 106
					centerY = App.visualSize.height / 2, -- 106
					fillColor = 2953250826 -- 106
				}) -- 106
			) -- 106
		) -- 106
		local ____React_createElement_22 = React.createElement -- 106
		local ____array_21 = __TS__SparseArrayNew( -- 106
			"node", -- 106
			{ -- 106
				x = x, -- 106
				y = y, -- 106
				width = width, -- 106
				height = height, -- 106
				anchorX = 0, -- 106
				anchorY = 0, -- 106
				touchEnabled = true, -- 106
				swallowTouches = true -- 106
			}, -- 106
			React.createElement(MobilePanelSurface, {width = width, height = height, renderOrder = 0}), -- 106
			React.createElement("label", { -- 106
				x = 22, -- 106
				y = height - 20, -- 106
				anchorX = 0, -- 106
				anchorY = 1, -- 106
				fontName = "sarasa-mono-sc-regular", -- 106
				fontSize = 20, -- 106
				renderOrder = 0, -- 106
				text = zh and "引擎更新" or "Engine update", -- 106
				color3 = 16052712 -- 106
			}), -- 106
			React.createElement(MobileButton, { -- 106
				renderOrder = 0, -- 106
				tag = "engine-update-close", -- 106
				x = width - 64, -- 106
				y = height - 62, -- 106
				width = 44, -- 106
				height = 40, -- 106
				text = "×", -- 106
				onTapped = close -- 106
			}), -- 106
			React.createElement("custom-node", {x = width / 2, y = 86 + viewHeight / 2, onCreate = scrollNode}), -- 106
			React.createElement( -- 106
				MobileButton, -- 115
				{ -- 115
					renderOrder = 0, -- 115
					tag = "engine-update-secondary", -- 115
					x = 22, -- 115
					y = 24, -- 115
					width = (width - 56) / 2, -- 115
					height = 48, -- 115
					fontSize = 14, -- 115
					text = confirm and (zh and "返回" or "Back") or (state.prepared and (zh and "稍后安装" or "Later") or (busy and (zh and "取消" or "Cancel") or (zh and "重新检查" or "Check again"))), -- 115
					onTapped = click(function() -- 115
						if confirm then -- 115
							confirm = false -- 115
						elseif state.prepared then -- 115
							close() -- 115
						elseif busy then -- 115
							Updater.cancelOperation() -- 115
						else -- 115
							Updater.checkForUpdates() -- 115
						end -- 115
					end) -- 115
				} -- 115
			) -- 115
		) -- 115
		local ____temp_20 -- 116
		if state.comparison == -1 and state.canDownload or state.phase == "ready" then -- 116
			____temp_20 = React.createElement( -- 116
				MobileButton, -- 116
				{ -- 116
					renderOrder = 0, -- 116
					tag = "engine-update-primary", -- 116
					x = 34 + (width - 56) / 2, -- 116
					y = 24, -- 116
					width = (width - 56) / 2, -- 116
					height = 48, -- 116
					primary = true, -- 116
					fontSize = 14, -- 116
					text = state.prepared and (confirm and (zh and "确认安装" or "Confirm install") or (state.platform == "Android" and (zh and "打开安装器" or "Open installer") or (zh and "安装并重启" or "Install & restart"))) or (zh and "下载更新" or "Download update"), -- 116
					onTapped = click(function() -- 116
						if state.prepared then -- 116
							if confirm then -- 116
								confirm = false -- 116
								Updater.installUpdate(true) -- 116
							else -- 116
								confirm = true -- 116
							end -- 116
						else -- 116
							Updater.downloadUpdate() -- 116
						end -- 116
					end) -- 116
				} -- 116
			) -- 116
		else -- 116
			____temp_20 = nil -- 116
		end -- 116
		__TS__SparseArrayPush(____array_21, ____temp_20) -- 116
		local scene = ____toNode_25(____React_createElement_24( -- 106
			"node", -- 106
			nil, -- 106
			____React_createElement_result_23, -- 106
			____React_createElement_22(__TS__SparseArraySpread(____array_21)) -- 106
		)) -- 106
		if scene ~= nil then -- 106
			scene:addTo(host) -- 119
		end -- 119
	end -- 44
	host:schedule(function() -- 121
		if serial ~= Updater.getState().serial then -- 121
			render() -- 121
		end -- 121
		return false -- 121
	end) -- 121
	attachGamepad( -- 122
		host, -- 122
		{ -- 122
			initialTag = "engine-update-primary", -- 122
			isEnabled = function() return host.parent ~= nil end, -- 122
			onBack = close, -- 122
			onScroll = function(amount) -- 122
				if scroll then -- 122
					scroll.offset = Vec2( -- 122
						0, -- 122
						math.max( -- 122
							0, -- 122
							math.min(maxScroll, scroll.offset.y + amount) -- 122
						) -- 122
					) -- 122
				end -- 122
			end -- 122
		} -- 122
	) -- 122
	host:onAppChange(function(setting) -- 123
		if setting == "Size" then -- 123
			render() -- 123
		end -- 123
	end) -- 123
	host:onAppEvent(function(event) -- 124
		if event == "BackButton" then -- 124
			close() -- 124
		end -- 124
	end) -- 124
	render() -- 125
	return host -- 125
end -- 32
return ____exports -- 32