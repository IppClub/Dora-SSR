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
			touchEnabled = true, -- 18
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
			__TS__ObjectAssign( -- 24
				{}, -- 24
				props, -- 24
				{ -- 24
					height = 40, -- 24
					fontSize = 14, -- 24
					primary = props.selected, -- 24
					onTapped = function() -- 24
						if not props.disabled then -- 24
							props:onTapped() -- 24
						end -- 24
					end -- 24
				} -- 24
			) -- 24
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
			scroll.renderOrder = 0 -- 74
			maxScroll = math.max(0, contentHeight - viewHeight) -- 75
			scroll.offset = Vec2( -- 76
				0, -- 76
				math.min(maxScroll, offset and offset.y or 0) -- 76
			) -- 76
			local top = 180 + messageHeight -- 77
			local notesTop = top -- 78
			if state.releaseUrl then -- 78
				top = top + 48 -- 78
			end -- 78
			local detailTop = top -- 79
			top = top + 46 -- 79
			local ignoreTop = top -- 80
			if state.canIgnore then -- 80
				top = top + 46 -- 80
			end -- 80
			local descriptionTop = top -- 81
			top = top + 120 -- 81
			local graphicsTop = top -- 82
			if state.windows and state.canDownload then -- 82
				top = top + 100 -- 83
			end -- 83
			local repairTop = top -- 84
			local ____toNode_17 = toNode -- 85
			local ____React_createElement_16 = React.createElement -- 85
			local ____array_15 = __TS__SparseArrayNew( -- 85
				"node", -- 85
				{ -- 85
					width = contentWidth, -- 85
					height = contentHeight, -- 85
					anchorX = 0, -- 85
					anchorY = 0, -- 85
					y = viewHeight - contentHeight -- 85
				}, -- 85
				text(title, 0, 15, 16763955), -- 86
				text(state.targetVersion or "—", 30, 24), -- 87
				text(((zh and "当前版本" or "Installed") .. " ") .. state.currentVersion, 70, 12, 11055037), -- 88
				text( -- 89
					state.platform .. (state.packageSize and (" · " .. string.format("%.1f", state.packageSize / 1048576)) .. " MiB" or ""), -- 89
					96, -- 89
					12, -- 89
					11055037 -- 89
				), -- 89
				React.createElement( -- 89
					MobileChoiceButton, -- 90
					{ -- 90
						renderOrder = 0, -- 90
						x = 0, -- 90
						y = contentHeight - 165, -- 90
						width = (contentWidth - 10) / 2, -- 90
						text = "AtomGit", -- 90
						selected = state.source == "AtomGit", -- 90
						disabled = busy or state.prepared, -- 90
						onTapped = click(function() -- 90
							Updater.checkForUpdates("AtomGit") -- 90
						end) -- 90
					} -- 90
				), -- 90
				React.createElement( -- 90
					MobileChoiceButton, -- 91
					{ -- 91
						renderOrder = 0, -- 91
						x = 10 + (contentWidth - 10) / 2, -- 91
						y = contentHeight - 165, -- 91
						width = (contentWidth - 10) / 2, -- 91
						text = "GitHub", -- 91
						selected = state.source == "GitHub", -- 91
						disabled = busy or state.prepared, -- 91
						onTapped = click(function() -- 91
							Updater.checkForUpdates("GitHub") -- 91
						end) -- 91
					} -- 91
				) -- 91
			) -- 91
			local ____temp_8 -- 92
			if messageHeight > 0 then -- 92
				____temp_8 = text(message, 180, 12, 11055037) -- 92
			else -- 92
				____temp_8 = nil -- 92
			end -- 92
			__TS__SparseArrayPush(____array_15, ____temp_8) -- 92
			local ____state_progress_9 -- 93
			if state.progress then -- 93
				____state_progress_9 = React.createElement(NativeDownloadProgress, { -- 93
					x = 0, -- 93
					y = contentHeight - 248, -- 93
					width = contentWidth, -- 93
					progress = state.progress.progress, -- 93
					renderOrder = 0 -- 93
				}) -- 93
			else -- 93
				____state_progress_9 = nil -- 93
			end -- 93
			__TS__SparseArrayPush(____array_15, ____state_progress_9) -- 93
			local ____state_releaseUrl_10 -- 94
			if state.releaseUrl then -- 94
				____state_releaseUrl_10 = React.createElement( -- 94
					MobileButton, -- 94
					{ -- 94
						renderOrder = 0, -- 94
						tag = "engine-update-notes", -- 94
						x = 0, -- 94
						y = contentHeight - notesTop - 36, -- 94
						width = contentWidth, -- 94
						height = 36, -- 94
						fontSize = 13, -- 94
						text = zh and "查看发布说明" or "Release notes", -- 94
						onTapped = function() return App:openURL(state.releaseUrl) end -- 94
					} -- 94
				) -- 94
			else -- 94
				____state_releaseUrl_10 = nil -- 94
			end -- 94
			__TS__SparseArrayPush( -- 94
				____array_15, -- 94
				____state_releaseUrl_10, -- 94
				React.createElement( -- 94
					MobileButton, -- 95
					{ -- 95
						renderOrder = 0, -- 95
						tag = "engine-update-details", -- 95
						x = 0, -- 95
						y = contentHeight - detailTop - 34, -- 95
						width = contentWidth, -- 95
						height = 34, -- 95
						fontSize = 12, -- 95
						text = details and (zh and "收起安装信息" or "Hide installation info") or (zh and "安装选项与校验信息" or "Installation and verification"), -- 95
						onTapped = click(function() -- 95
							details = not details -- 95
						end) -- 95
					} -- 95
				) -- 95
			) -- 95
			local ____state_canIgnore_11 -- 96
			if state.canIgnore then -- 96
				____state_canIgnore_11 = React.createElement( -- 96
					MobileButton, -- 96
					{ -- 96
						renderOrder = 0, -- 96
						tag = "engine-update-ignore", -- 96
						x = 0, -- 96
						y = contentHeight - ignoreTop - 34, -- 96
						width = contentWidth, -- 96
						height = 34, -- 96
						fontSize = 12, -- 96
						text = zh and "忽略此版本" or "Ignore this version", -- 96
						onTapped = function() -- 96
							if Updater.ignoreUpdate() then -- 96
								close() -- 96
							end -- 96
						end -- 96
					} -- 96
				) -- 96
			else -- 96
				____state_canIgnore_11 = nil -- 96
			end -- 96
			__TS__SparseArrayPush(____array_15, ____state_canIgnore_11) -- 96
			local ____details_12 -- 97
			if details then -- 97
				____details_12 = text(state.platform == "Linux" and "sudo apt update\nsudo apt install --only-upgrade dora-ssr" or (zh and "项目和设置保留。安装前校验大小、SHA-256；AtomGit 另验证发布签名。\nmacOS 的 Homebrew 用户也可使用 brew upgrade。" or "Projects and settings are preserved. Package size, SHA-256 and AtomGit signatures are verified.\nHomebrew users can also use brew upgrade."), descriptionTop, 12, 11055037)
			else -- 97
				____details_12 = nil -- 97
			end -- 97
			__TS__SparseArrayPush(____array_15, ____details_12) -- 97
			local ____temp_13 -- 98
			if details and state.windows and state.canDownload and state.packagePlatform then -- 98
				____temp_13 = React.createElement( -- 98
					"node", -- 98
					nil, -- 98
					React.createElement( -- 98
						MobileButton, -- 99
						{ -- 99
							renderOrder = 0, -- 99
							tag = "engine-update-d3d12", -- 99
							x = 0, -- 99
							y = contentHeight - graphicsTop - 40, -- 99
							width = contentWidth, -- 99
							height = 40, -- 99
							fontSize = 13, -- 99
							text = zh and "下载 D3D12 图形版本" or "Download D3D12 backend", -- 99
							onTapped = click(function() -- 99
								Updater.downloadUpdate(windowsUpdatePlatform( -- 99
									"d3d12", -- 99
									__TS__StringEndsWith(state.packagePlatform, "-msi") -- 99
								)) -- 99
							end) -- 99
						} -- 99
					), -- 99
					React.createElement( -- 99
						MobileButton, -- 100
						{ -- 100
							renderOrder = 0, -- 100
							tag = "engine-update-opengl", -- 100
							x = 0, -- 100
							y = contentHeight - graphicsTop - 90, -- 100
							width = contentWidth, -- 100
							height = 40, -- 100
							fontSize = 13, -- 100
							text = zh and "下载 OpenGL 兼容版本" or "Download OpenGL backend", -- 100
							onTapped = click(function() -- 100
								Updater.downloadUpdate(windowsUpdatePlatform( -- 100
									"wgl", -- 100
									__TS__StringEndsWith(state.packagePlatform, "-msi") -- 100
								)) -- 100
							end) -- 100
						} -- 100
					) -- 100
				) -- 100
			else -- 100
				____temp_13 = nil -- 101
			end -- 101
			__TS__SparseArrayPush(____array_15, ____temp_13) -- 101
			local ____temp_14 -- 102
			if details and (state.canDownload and state.comparison == 0 or state.prepared) then -- 102
				____temp_14 = React.createElement( -- 102
					MobileButton, -- 102
					{ -- 102
						renderOrder = 0, -- 102
						tag = "engine-update-repair", -- 102
						x = 0, -- 102
						y = contentHeight - repairTop - 40, -- 102
						width = contentWidth, -- 102
						height = 40, -- 102
						fontSize = 13, -- 102
						text = state.prepared and (zh and "丢弃安装包" or "Discard package") or (zh and "重新下载安装包" or "Redownload package"), -- 102
						onTapped = click(function() -- 102
							if state.prepared then -- 102
								confirm = false -- 102
								Updater.discardPrepared() -- 102
							else -- 102
								Updater.downloadUpdate() -- 102
							end -- 102
						end) -- 102
					} -- 102
				) -- 102
			else -- 102
				____temp_14 = nil -- 102
			end -- 102
			__TS__SparseArrayPush(____array_15, ____temp_14) -- 102
			local body = ____toNode_17(____React_createElement_16(__TS__SparseArraySpread(____array_15))) -- 85
			if body ~= nil then -- 85
				body:addTo(scroll.view) -- 104
			end -- 104
			return scroll -- 105
		end -- 72
		local ____toNode_25 = toNode -- 107
		local ____React_createElement_24 = React.createElement -- 107
		local ____React_createElement_result_23 = React.createElement( -- 107
			"node", -- 107
			{ -- 107
				x = -App.visualSize.width / 2, -- 107
				y = -App.visualSize.height / 2, -- 107
				width = App.visualSize.width, -- 107
				height = App.visualSize.height, -- 107
				anchorX = 0, -- 107
				anchorY = 0, -- 107
				touchEnabled = true, -- 107
				swallowTouches = true -- 107
			}, -- 107
			React.createElement( -- 107
				"draw-node", -- 107
				{renderOrder = 0}, -- 107
				React.createElement("rect-shape", { -- 107
					width = App.visualSize.width, -- 107
					height = App.visualSize.height, -- 107
					centerX = App.visualSize.width / 2, -- 107
					centerY = App.visualSize.height / 2, -- 107
					fillColor = 2953250826 -- 107
				}) -- 107
			) -- 107
		) -- 107
		local ____React_createElement_22 = React.createElement -- 107
		local ____array_21 = __TS__SparseArrayNew( -- 107
			"node", -- 107
			{ -- 107
				x = x, -- 107
				y = y, -- 107
				width = width, -- 107
				height = height, -- 107
				anchorX = 0, -- 107
				anchorY = 0, -- 107
				touchEnabled = true, -- 107
				swallowTouches = true -- 107
			}, -- 107
			React.createElement(MobilePanelSurface, {width = width, height = height, renderOrder = 0}), -- 107
			React.createElement("label", { -- 107
				x = 22, -- 107
				y = height - 20, -- 107
				anchorX = 0, -- 107
				anchorY = 1, -- 107
				fontName = "sarasa-mono-sc-regular", -- 107
				fontSize = 20, -- 107
				renderOrder = 0, -- 107
				text = zh and "引擎更新" or "Engine update", -- 107
				color3 = 16052712 -- 107
			}), -- 107
			React.createElement(MobileButton, { -- 107
				renderOrder = 0, -- 107
				tag = "engine-update-close", -- 107
				x = width - 64, -- 107
				y = height - 62, -- 107
				width = 44, -- 107
				height = 40, -- 107
				text = "×", -- 107
				onTapped = close -- 107
			}), -- 107
			React.createElement("custom-node", {x = width / 2, y = 86 + viewHeight / 2, onCreate = scrollNode}), -- 107
			React.createElement( -- 107
				MobileButton, -- 116
				{ -- 116
					renderOrder = 0, -- 116
					tag = "engine-update-secondary", -- 116
					x = 22, -- 116
					y = 24, -- 116
					width = (width - 56) / 2, -- 116
					height = 48, -- 116
					fontSize = 14, -- 116
					text = confirm and (zh and "返回" or "Back") or (state.prepared and (zh and "稍后安装" or "Later") or (busy and (zh and "取消" or "Cancel") or (zh and "重新检查" or "Check again"))), -- 116
					onTapped = click(function() -- 116
						if confirm then -- 116
							confirm = false -- 116
						elseif state.prepared then -- 116
							close() -- 116
						elseif busy then -- 116
							Updater.cancelOperation() -- 116
						else -- 116
							Updater.checkForUpdates() -- 116
						end -- 116
					end) -- 116
				} -- 116
			) -- 116
		) -- 116
		local ____temp_20 -- 117
		if state.comparison == -1 and state.canDownload or state.phase == "ready" then -- 117
			____temp_20 = React.createElement( -- 117
				MobileButton, -- 117
				{ -- 117
					renderOrder = 0, -- 117
					tag = "engine-update-primary", -- 117
					x = 34 + (width - 56) / 2, -- 117
					y = 24, -- 117
					width = (width - 56) / 2, -- 117
					height = 48, -- 117
					primary = true, -- 117
					fontSize = 14, -- 117
					text = state.prepared and (confirm and (zh and "确认安装" or "Confirm install") or (state.platform == "Android" and (zh and "打开安装器" or "Open installer") or (zh and "安装并重启" or "Install & restart"))) or (zh and "下载更新" or "Download update"), -- 117
					onTapped = click(function() -- 117
						if state.prepared then -- 117
							if confirm then -- 117
								confirm = false -- 117
								Updater.installUpdate(true) -- 117
							else -- 117
								confirm = true -- 117
							end -- 117
						else -- 117
							Updater.downloadUpdate() -- 117
						end -- 117
					end) -- 117
				} -- 117
			) -- 117
		else -- 117
			____temp_20 = nil -- 117
		end -- 117
		__TS__SparseArrayPush(____array_21, ____temp_20) -- 117
		local scene = ____toNode_25(____React_createElement_24( -- 107
			"node", -- 107
			nil, -- 107
			____React_createElement_result_23, -- 107
			____React_createElement_22(__TS__SparseArraySpread(____array_21)) -- 107
		)) -- 107
		if scene ~= nil then -- 107
			scene:addTo(host) -- 120
		end -- 120
	end -- 44
	host:schedule(function() -- 122
		if serial ~= Updater.getState().serial then -- 122
			render() -- 122
		end -- 122
		return false -- 122
	end) -- 122
	attachGamepad( -- 123
		host, -- 123
		{ -- 123
			initialTag = "engine-update-primary", -- 123
			isEnabled = function() return host.parent ~= nil end, -- 123
			onBack = close, -- 123
			onScroll = function(amount) -- 123
				if scroll then -- 123
					scroll.offset = Vec2( -- 123
						0, -- 123
						math.max( -- 123
							0, -- 123
							math.min(maxScroll, scroll.offset.y + amount) -- 123
						) -- 123
					) -- 123
				end -- 123
			end -- 123
		} -- 123
	) -- 123
	host:onAppChange(function(setting) -- 124
		if setting == "Size" then -- 124
			render() -- 124
		end -- 124
	end) -- 124
	host:onAppEvent(function(event) -- 125
		if event == "BackButton" then -- 125
			close() -- 125
		end -- 125
	end) -- 125
	render() -- 126
	return host -- 126
end -- 32
return ____exports -- 32