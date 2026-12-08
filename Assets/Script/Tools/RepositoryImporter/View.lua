-- [tsx]: View.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local toNode = ____DoraX.toNode -- 2
local ____Dora = require("Dora") -- 3
local App = ____Dora.App -- 3
local Color3 = ____Dora.Color3 -- 3
local Director = ____Dora.Director -- 3
local Label = ____Dora.Label -- 3
local Node = ____Dora.Node -- 3
local Path = ____Dora.Path -- 3
local Size = ____Dora.Size -- 3
local Vec2 = ____Dora.Vec2 -- 3
local emit = ____Dora.emit -- 3
local ____Controls = require("Tools.RepositoryImporter.Controls") -- 4
local MobileButton = ____Controls.MobileButton -- 4
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 4
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 5
local ____TextInput = require("Dev.Mobile.TextInput") -- 6
local createTextInput = ____TextInput.createTextInput -- 6
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 7
local attachGamepad = ____Gamepad.attachGamepad -- 7
local ____ImportIDE = require("Dev.ImportIDE") -- 8
local getTargets = ____ImportIDE.getTargets -- 8
local openProject = ____ImportIDE.openProject -- 8
local ____Import = require("Tools.RepositoryImporter.Import") -- 9
local importRepository = ____Import.importRepository -- 9
local normalizeRepository = ____Import.normalizeRepository -- 9
function ____exports.start(repository) -- 11
	local begin, render -- 11
	local host = Node() -- 12
	host.tag = "repository-importer" -- 12
	host.renderGroup = false -- 12
	host.order = 16000 -- 12
	host.renderOrder = 16000 -- 12
	host:addTo(Director.entry) -- 12
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 13
	local url = repository or "" -- 14
	local phase = "input" -- 15
	local message = "" -- 16
	local project -- 16
	local operation -- 17
	local disposed = false -- 18
	local details = false -- 18
	local targetKey = "" -- 18
	local shownBytes -- 19
	local function getCloneBytes() -- 20
		local ____opt_0 = operation and operation.status -- 20
		local bytes = ____opt_0 and ____opt_0.transferredBytes -- 21
		return (operation and operation.phase) == "clone" and bytes and bytes > 0 and string.format("%.1f", bytes / 1048576) .. " MiB" or nil -- 22
	end -- 20
	local shownGitMessage -- 26
	local lastRefresh = 0 -- 27
	local shownPhase = "" -- 27
	local scroll -- 29
	local function finish() -- 30
		return emit("RepositoryImportDone") -- 30
	end -- 30
	local input = createTextInput({ -- 31
		fontSize = 14, -- 31
		singleLine = true, -- 31
		nativeSurface = true, -- 31
		getText = function() return url end, -- 31
		setText = function(value) -- 31
			url = value -- 31
		end, -- 31
		getPlaceholder = function() return "https://github.com/owner/project" end, -- 32
		isEnabled = function() return not disposed and phase == "input" end, -- 32
		onReturn = function() -- 33
			begin() -- 33
			return true -- 33
		end -- 33
	}) -- 33
	begin = function() -- 34
		local normalized = normalizeRepository(url) -- 35
		if not normalized then -- 35
			message = zh and "请输入 GitHub、AtomGit、Gitee 或 GitCode 的公开 HTTPS 仓库地址。" or "Enter a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode." -- 36
			render() -- 36
			return -- 36
		end -- 36
		input.blur() -- 37
		url = normalized -- 37
		phase = "busy" -- 37
		message = "" -- 37
		project = nil -- 37
		local current = {canceled = false, phase = "clone"} -- 38
		operation = current -- 38
		render() -- 39
		local ____self_6 = importRepository(url, current) -- 39
		____self_6["then"]( -- 40
			____self_6, -- 40
			function(____, result) -- 40
				if disposed or current.canceled then -- 40
					return -- 41
				end -- 41
				project = result -- 42
				phase = "ready" -- 42
				emit("RepositoryImported", result.entry) -- 42
				render() -- 42
			end -- 40
		):catch(function(____, ____error) -- 40
			if disposed or current.canceled then -- 40
				return -- 44
			end -- 44
			phase = "error" -- 45
			message = tostring(____error) -- 45
			render() -- 45
		end) -- 43
	end -- 34
	local function open(target) -- 48
		if not project or phase ~= "ready" then -- 48
			return -- 49
		end -- 49
		phase = "opening" -- 50
		message = "" -- 50
		render() -- 50
		local ____self_7 = openProject(target, project.root, project.entry) -- 50
		____self_7["then"]( -- 50
			____self_7, -- 50
			function(____, success) -- 51
				if disposed then -- 51
					return -- 52
				end -- 52
				phase = "ready" -- 53
				if not success then -- 53
					message = zh and "IDE 未响应，请重试或重新连接 IDE。" or "The IDE did not respond. Retry or reconnect it." -- 54
					render() -- 54
					return -- 54
				end -- 54
				if target.embedded then -- 54
					finish() -- 55
					emit("AppWebView", "/ide/show", true) -- 55
				else -- 55
					message = zh and "已在浏览器 IDE 中打开，请切换到浏览器。" or "Opened in the browser IDE. Switch to your browser." -- 56
					render() -- 56
				end -- 56
			end -- 51
		) -- 51
	end -- 48
	render = function() -- 59
		if disposed then -- 59
			return -- 60
		end -- 60
		local offset = scroll and scroll.offset.y or 0 -- 61
		input.unmount() -- 62
		host:removeAllChildren() -- 62
		host.scaleX = App.devicePixelRatio -- 63
		host.scaleY = App.devicePixelRatio -- 63
		local safe = App.safeArea -- 64
		local width = math.max( -- 64
			160, -- 64
			math.min(540, safe.width - 24) -- 64
		) -- 64
		local availableHeight = math.max(180, safe.height - 64) -- 65
		local height = math.max( -- 66
			180, -- 66
			math.min(480, availableHeight - 24) -- 66
		) -- 66
		local left = safe.left + (safe.width - width) / 2 - App.visualSize.width / 2 -- 67
		local bottom = safe.bottom + 64 + (availableHeight - height) / 2 - App.visualSize.height / 2 -- 68
		local targets = getTargets() -- 69
		targetKey = table.concat( -- 70
			__TS__ArrayMap( -- 70
				targets, -- 70
				function(____, target) return target.id end -- 70
			), -- 70
			"," -- 70
		) -- 70
		shownPhase = operation and operation.phase or "" -- 70
		local title = phase == "ready" and (project and project.existing and (zh and "项目已在本地" or "Already imported") or (zh and "项目已导入" or "Project imported")) or (phase == "error" and (zh and "导入未完成" or "Import failed") or (phase == "opening" and (zh and "正在打开项目…" or "Opening project…") or (phase == "busy" and ((operation and operation.phase) == "verify" and (zh and "正在校验项目…" or "Verifying project…") or (zh and "正在下载项目…" or "Cloning project…")) or (zh and "从仓库导入" or "Import repository")))) -- 71
		local buttonWidth = (width - 60) / 2 -- 74
		local contentWidth = width - 66 -- 74
		local hasFooterPrimary = phase == "input" or phase == "error" or phase == "ready" and #targets == 0 -- 75
		local name = url ~= "" and Path:getFilename(url) or (zh and "公开开源仓库" or "Public repository") -- 76
		shownBytes = getCloneBytes() -- 77
		local ____opt_16 = operation and operation.status -- 77
		shownGitMessage = ____opt_16 and ____opt_16.message -- 78
		local items = {} -- 79
		local top = 0 -- 80
		local function add(node, height) -- 81
			if node then -- 81
				items[#items + 1] = {node = node, top = top, label = false} -- 81
				top = top + (height + 12) -- 81
			end -- 81
		end -- 81
		local function text(value, size, color) -- 82
			if size == nil then -- 82
				size = 14 -- 82
			end -- 82
			if color == nil then -- 82
				color = 11055037 -- 82
			end -- 82
			local node = Label("sarasa-mono-sc-regular", size, true) -- 83
			node.textWidth = contentWidth -- 84
			node.alignment = "Left" -- 84
			node.anchor = Vec2(0, 1) -- 84
			node.text = value -- 85
			node.color3 = Color3(color) -- 85
			items[#items + 1] = {node = node, top = top, label = true} -- 86
			top = top + (node.height + 14) -- 86
		end -- 82
		text(name, 20, 4294954035) -- 88
		if phase == "input" then -- 88
			local field = Node() -- 90
			field.tag = "repository-input" -- 90
			field.anchor = Vec2.zero -- 90
			field.size = Size(contentWidth, 44) -- 90
			input.mount(field) -- 90
			add(field, 44) -- 90
			add( -- 91
				toNode(React.createElement( -- 91
					MobileButton, -- 91
					{ -- 91
						tag = "import-paste", -- 91
						x = 0, -- 91
						y = 0, -- 91
						width = contentWidth, -- 91
						height = 36, -- 91
						text = zh and "粘贴仓库地址" or "Paste repository URL", -- 91
						fontSize = 13, -- 91
						onTapped = function() -- 91
							input.pasteFromClipboard(true) -- 91
						end -- 91
					} -- 91
				)), -- 91
				36 -- 91
			) -- 91
			text(zh and "支持 GitHub、AtomGit、Gitee 和 GitCode 的公开 HTTPS 仓库。" or "Public HTTPS repositories on GitHub, AtomGit, Gitee and GitCode.", 12) -- 92
		else -- 92
			text(url, 12) -- 93
		end -- 93
		if phase == "busy" then -- 93
			if (operation and operation.phase) == "verify" then -- 93
				text(zh and "✓ 下载完成" or "✓ Download complete", 14, 10280374) -- 96
				text(zh and "正在校验项目" or "Verifying project", 27, 10279679) -- 97
				text(zh and "正在检查仓库内容，通过后将导入工作区。" or "Checking repository contents before adding the project to the workspace.") -- 98
			else -- 98
				if operation and operation.retrying then -- 98
					text(zh and "连接中断，正在重新下载…" or "Connection interrupted. Retrying download…", 14) -- 100
				end -- 100
				if shownBytes then -- 100
					text(zh and "已传输" or "Transferred", 14) -- 102
					text(shownBytes, 32, 16768875) -- 103
				else -- 103
					text(zh and "等待 Git 传输数据" or "Waiting for Git data", 23, 16768875) -- 105
				end -- 105
				if shownGitMessage then -- 105
					text(shownGitMessage, 14) -- 107
				end -- 107
			end -- 107
		end -- 107
		if phase == "ready" then -- 107
			text(zh and "源码已就绪，选择下一步。" or "Source is ready. Choose what to do next.", 13) -- 111
			if #targets > 1 then -- 111
				text(zh and "选择打开位置" or "Choose an IDE", 12) -- 112
			end -- 112
			do -- 112
				local i = 0 -- 113
				while i < #targets do -- 113
					local target = targets[i + 1] -- 114
					local caption = target.embedded and (zh and "在内置 IDE 中打开" or "Open in embedded IDE") or (zh and "在浏览器 IDE 中打开" or "Open in browser IDE") .. (#__TS__ArrayFilter( -- 115
						targets, -- 115
						function(____, t) return not t.embedded end -- 115
					) > 1 and (" (" .. string.sub(target.id, -4)) .. ")" or "") -- 115
					add( -- 116
						toNode(React.createElement( -- 116
							MobileButton, -- 116
							{ -- 116
								tag = "import-ide-" .. tostring(i), -- 116
								x = 0, -- 116
								y = 0, -- 116
								width = contentWidth, -- 116
								height = 42, -- 116
								fontSize = 14, -- 116
								primary = i == 0, -- 116
								text = caption, -- 116
								onTapped = function() return open(target) end -- 116
							} -- 116
						)), -- 116
						42 -- 116
					) -- 116
					i = i + 1 -- 113
				end -- 113
			end -- 113
		end -- 113
		if message ~= "" then -- 113
			text( -- 119
				details and message or __TS__StringSubstring(message, 0, 130), -- 119
				12, -- 119
				phase == "error" and 16745861 or 11055037 -- 119
			) -- 119
		end -- 119
		if phase == "error" then -- 119
			add( -- 120
				toNode(React.createElement( -- 120
					MobileButton, -- 120
					{ -- 120
						tag = "import-details", -- 120
						x = 0, -- 120
						y = 0, -- 120
						width = contentWidth, -- 120
						height = 32, -- 120
						fontSize = 12, -- 120
						text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 120
						onTapped = function() -- 120
							details = not details -- 120
							render() -- 120
						end -- 120
					} -- 120
				)), -- 120
				32 -- 120
			) -- 120
		end -- 120
		local viewHeight = height - 154 -- 121
		local contentHeight = math.max(viewHeight, top) -- 121
		scroll = ScrollArea({ -- 122
			width = width - 48, -- 122
			height = viewHeight, -- 122
			viewWidth = width - 48, -- 122
			viewHeight = contentHeight, -- 122
			paddingX = 0, -- 122
			paddingY = 0, -- 122
			scrollBar = true -- 122
		}) -- 122
		scroll.offset = Vec2( -- 123
			0, -- 123
			math.min( -- 123
				offset, -- 123
				math.max(0, contentHeight - viewHeight) -- 123
			) -- 123
		) -- 123
		local body = Node() -- 124
		body.anchor = Vec2.zero -- 124
		body.size = Size(contentWidth, contentHeight) -- 124
		body.y = viewHeight - contentHeight -- 124
		for ____, item in ipairs(items) do -- 125
			item.node.y = contentHeight - item.top - (item.label and 0 or item.node.height) -- 125
			body:addChild(item.node) -- 125
		end -- 125
		body:addTo(scroll.view) -- 126
		local ____toNode_30 = toNode -- 127
		local ____React_createElement_29 = React.createElement -- 127
		local ____React_createElement_result_28 = React.createElement( -- 127
			"draw-node", -- 127
			nil, -- 127
			React.createElement("rect-shape", {width = App.visualSize.width, height = App.visualSize.height, fillColor = 4279506198}) -- 127
		) -- 127
		local ____React_createElement_27 = React.createElement -- 127
		local ____array_26 = __TS__SparseArrayNew( -- 127
			"node", -- 127
			{ -- 127
				x = left, -- 127
				y = bottom, -- 127
				width = width, -- 127
				height = height, -- 127
				anchorX = 0, -- 127
				anchorY = 0 -- 127
			}, -- 127
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 127
			React.createElement("label", { -- 127
				x = 24, -- 127
				y = height - 24, -- 127
				anchorX = 0, -- 127
				anchorY = 1, -- 127
				fontName = "sarasa-mono-sc-regular", -- 127
				fontSize = 22, -- 127
				text = title, -- 127
				color3 = 16052712 -- 127
			}), -- 127
			React.createElement( -- 127
				"custom-node", -- 127
				{ -- 127
					x = width / 2, -- 127
					y = 86 + viewHeight / 2, -- 127
					onCreate = function() return scroll end -- 127
				} -- 127
			), -- 127
			React.createElement(MobileButton, { -- 127
				tag = "import-close", -- 127
				x = 24, -- 127
				y = 24, -- 127
				width = hasFooterPrimary and buttonWidth or width - 48, -- 127
				text = (phase == "busy" or phase == "opening") and (zh and "取消" or "Cancel") or (zh and "完成" or "Done"), -- 127
				fontSize = 14, -- 127
				onTapped = finish -- 127
			}) -- 127
		) -- 127
		local ____temp_24 -- 134
		if phase == "input" or phase == "error" then -- 134
			____temp_24 = React.createElement(MobileButton, { -- 134
				tag = "import-primary", -- 134
				x = 36 + buttonWidth, -- 134
				y = 24, -- 134
				width = buttonWidth, -- 134
				primary = true, -- 134
				text = phase == "error" and (zh and "重试" or "Retry") or (zh and "导入项目" or "Import"), -- 134
				fontSize = 14, -- 134
				onTapped = begin -- 134
			}) -- 134
		else -- 134
			____temp_24 = nil -- 134
		end -- 134
		__TS__SparseArrayPush(____array_26, ____temp_24) -- 134
		local ____temp_25 -- 135
		if phase == "ready" and #targets == 0 then -- 135
			____temp_25 = React.createElement( -- 135
				MobileButton, -- 135
				{ -- 135
					tag = "import-primary", -- 135
					x = 36 + buttonWidth, -- 135
					y = 24, -- 135
					width = buttonWidth, -- 135
					primary = true, -- 135
					text = zh and "查看项目" or "View project", -- 135
					fontSize = 14, -- 135
					onTapped = function() -- 135
						emit("RepositoryImportReveal", project.entry) -- 135
					end -- 135
				} -- 135
			) -- 135
		else -- 135
			____temp_25 = nil -- 135
		end -- 135
		__TS__SparseArrayPush(____array_26, ____temp_25) -- 135
		local scene = ____toNode_30(____React_createElement_29( -- 127
			"node", -- 127
			nil, -- 127
			____React_createElement_result_28, -- 127
			____React_createElement_27(__TS__SparseArraySpread(____array_26)) -- 127
		)) -- 127
		if scene ~= nil then -- 127
			scene:addTo(host) -- 138
		end -- 138
	end -- 59
	host:onCleanup(function() -- 140
		disposed = true -- 140
		if operation then -- 140
			operation.canceled = true -- 140
		end -- 140
		input.unmount() -- 140
	end) -- 140
	host:onAppChange(function(setting) -- 141
		if setting == "Size" then -- 141
			render() -- 141
		end -- 141
	end) -- 141
	host:onAppEvent(function(event) -- 142
		if event == "BackButton" then -- 142
			finish() -- 142
		end -- 142
	end) -- 142
	host:schedule(function() -- 143
		if App.runningTime - lastRefresh < 0.15 then -- 143
			return false -- 144
		end -- 144
		lastRefresh = App.runningTime -- 145
		local ____temp_41 = phase == "busy" -- 146
		if ____temp_41 then -- 146
			local ____temp_40 = shownPhase ~= (operation and operation.phase) or shownBytes ~= getCloneBytes() -- 146
			if not ____temp_40 then -- 146
				local ____shownGitMessage_39 = shownGitMessage -- 146
				local ____opt_35 = operation and operation.status -- 146
				____temp_40 = ____shownGitMessage_39 ~= (____opt_35 and ____opt_35.message) -- 146
			end -- 146
			____temp_41 = ____temp_40 -- 146
		end -- 146
		if ____temp_41 or phase == "ready" and targetKey ~= table.concat( -- 146
			__TS__ArrayMap( -- 146
				getTargets(), -- 146
				function(____, t) return t.id end -- 146
			), -- 146
			"," -- 146
		) then -- 146
			render() -- 146
		end -- 146
		return false -- 147
	end) -- 143
	attachGamepad( -- 149
		host, -- 149
		{ -- 149
			initialTag = "import-primary", -- 149
			onBack = finish, -- 149
			onScroll = function(amount) -- 149
				if scroll then -- 149
					scroll.offset = Vec2( -- 149
						0, -- 149
						math.max( -- 149
							0, -- 149
							math.min(scroll.view.height - scroll.height, scroll.offset.y + amount) -- 149
						) -- 149
					) -- 149
				end -- 149
			end -- 149
		} -- 149
	) -- 149
	render() -- 150
	if repository then -- 150
		begin() -- 150
	end -- 150
end -- 11
return ____exports -- 11