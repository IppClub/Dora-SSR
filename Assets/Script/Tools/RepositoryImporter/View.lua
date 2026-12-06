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
				if shownBytes then -- 98
					text(zh and "已传输" or "Transferred", 14) -- 101
					text(shownBytes, 32, 16768875) -- 102
				else -- 102
					text(zh and "等待 Git 传输数据" or "Waiting for Git data", 23, 16768875) -- 104
				end -- 104
				if shownGitMessage then -- 104
					text(shownGitMessage, 14) -- 106
				end -- 106
			end -- 106
		end -- 106
		if phase == "ready" then -- 106
			text(zh and "源码已就绪，选择下一步。" or "Source is ready. Choose what to do next.", 13) -- 110
			if #targets > 1 then -- 110
				text(zh and "选择打开位置" or "Choose an IDE", 12) -- 111
			end -- 111
			do -- 111
				local i = 0 -- 112
				while i < #targets do -- 112
					local target = targets[i + 1] -- 113
					local caption = target.embedded and (zh and "在内置 IDE 中打开" or "Open in embedded IDE") or (zh and "在浏览器 IDE 中打开" or "Open in browser IDE") .. (#__TS__ArrayFilter( -- 114
						targets, -- 114
						function(____, t) return not t.embedded end -- 114
					) > 1 and (" (" .. string.sub(target.id, -4)) .. ")" or "") -- 114
					add( -- 115
						toNode(React.createElement( -- 115
							MobileButton, -- 115
							{ -- 115
								tag = "import-ide-" .. tostring(i), -- 115
								x = 0, -- 115
								y = 0, -- 115
								width = contentWidth, -- 115
								height = 42, -- 115
								fontSize = 14, -- 115
								primary = i == 0, -- 115
								text = caption, -- 115
								onTapped = function() return open(target) end -- 115
							} -- 115
						)), -- 115
						42 -- 115
					) -- 115
					i = i + 1 -- 112
				end -- 112
			end -- 112
		end -- 112
		if message ~= "" then -- 112
			text( -- 118
				details and message or __TS__StringSubstring(message, 0, 130), -- 118
				12, -- 118
				phase == "error" and 16745861 or 11055037 -- 118
			) -- 118
		end -- 118
		if phase == "error" then -- 118
			add( -- 119
				toNode(React.createElement( -- 119
					MobileButton, -- 119
					{ -- 119
						tag = "import-details", -- 119
						x = 0, -- 119
						y = 0, -- 119
						width = contentWidth, -- 119
						height = 32, -- 119
						fontSize = 12, -- 119
						text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 119
						onTapped = function() -- 119
							details = not details -- 119
							render() -- 119
						end -- 119
					} -- 119
				)), -- 119
				32 -- 119
			) -- 119
		end -- 119
		local viewHeight = height - 154 -- 120
		local contentHeight = math.max(viewHeight, top) -- 120
		scroll = ScrollArea({ -- 121
			width = width - 48, -- 121
			height = viewHeight, -- 121
			viewWidth = width - 48, -- 121
			viewHeight = contentHeight, -- 121
			paddingX = 0, -- 121
			paddingY = 0, -- 121
			scrollBar = true -- 121
		}) -- 121
		scroll.offset = Vec2( -- 122
			0, -- 122
			math.min( -- 122
				offset, -- 122
				math.max(0, contentHeight - viewHeight) -- 122
			) -- 122
		) -- 122
		local body = Node() -- 123
		body.anchor = Vec2.zero -- 123
		body.size = Size(contentWidth, contentHeight) -- 123
		body.y = viewHeight - contentHeight -- 123
		for ____, item in ipairs(items) do -- 124
			item.node.y = contentHeight - item.top - (item.label and 0 or item.node.height) -- 124
			body:addChild(item.node) -- 124
		end -- 124
		body:addTo(scroll.view) -- 125
		local ____toNode_28 = toNode -- 126
		local ____React_createElement_27 = React.createElement -- 126
		local ____React_createElement_result_26 = React.createElement( -- 126
			"draw-node", -- 126
			nil, -- 126
			React.createElement("rect-shape", {width = App.visualSize.width, height = App.visualSize.height, fillColor = 4279506198}) -- 126
		) -- 126
		local ____React_createElement_25 = React.createElement -- 126
		local ____array_24 = __TS__SparseArrayNew( -- 126
			"node", -- 126
			{ -- 126
				x = left, -- 126
				y = bottom, -- 126
				width = width, -- 126
				height = height, -- 126
				anchorX = 0, -- 126
				anchorY = 0 -- 126
			}, -- 126
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 126
			React.createElement("label", { -- 126
				x = 24, -- 126
				y = height - 24, -- 126
				anchorX = 0, -- 126
				anchorY = 1, -- 126
				fontName = "sarasa-mono-sc-regular", -- 126
				fontSize = 22, -- 126
				text = title, -- 126
				color3 = 16052712 -- 126
			}), -- 126
			React.createElement( -- 126
				"custom-node", -- 126
				{ -- 126
					x = width / 2, -- 126
					y = 86 + viewHeight / 2, -- 126
					onCreate = function() return scroll end -- 126
				} -- 126
			), -- 126
			React.createElement(MobileButton, { -- 126
				tag = "import-close", -- 126
				x = 24, -- 126
				y = 24, -- 126
				width = hasFooterPrimary and buttonWidth or width - 48, -- 126
				text = (phase == "busy" or phase == "opening") and (zh and "取消" or "Cancel") or (zh and "完成" or "Done"), -- 126
				fontSize = 14, -- 126
				onTapped = finish -- 126
			}) -- 126
		) -- 126
		local ____temp_22 -- 133
		if phase == "input" or phase == "error" then -- 133
			____temp_22 = React.createElement(MobileButton, { -- 133
				tag = "import-primary", -- 133
				x = 36 + buttonWidth, -- 133
				y = 24, -- 133
				width = buttonWidth, -- 133
				primary = true, -- 133
				text = phase == "error" and (zh and "重试" or "Retry") or (zh and "导入项目" or "Import"), -- 133
				fontSize = 14, -- 133
				onTapped = begin -- 133
			}) -- 133
		else -- 133
			____temp_22 = nil -- 133
		end -- 133
		__TS__SparseArrayPush(____array_24, ____temp_22) -- 133
		local ____temp_23 -- 134
		if phase == "ready" and #targets == 0 then -- 134
			____temp_23 = React.createElement( -- 134
				MobileButton, -- 134
				{ -- 134
					tag = "import-primary", -- 134
					x = 36 + buttonWidth, -- 134
					y = 24, -- 134
					width = buttonWidth, -- 134
					primary = true, -- 134
					text = zh and "查看项目" or "View project", -- 134
					fontSize = 14, -- 134
					onTapped = function() -- 134
						emit("RepositoryImportReveal", project.entry) -- 134
					end -- 134
				} -- 134
			) -- 134
		else -- 134
			____temp_23 = nil -- 134
		end -- 134
		__TS__SparseArrayPush(____array_24, ____temp_23) -- 134
		local scene = ____toNode_28(____React_createElement_27( -- 126
			"node", -- 126
			nil, -- 126
			____React_createElement_result_26, -- 126
			____React_createElement_25(__TS__SparseArraySpread(____array_24)) -- 126
		)) -- 126
		if scene ~= nil then -- 126
			scene:addTo(host) -- 137
		end -- 137
	end -- 59
	host:onCleanup(function() -- 139
		disposed = true -- 139
		if operation then -- 139
			operation.canceled = true -- 139
		end -- 139
		input.unmount() -- 139
	end) -- 139
	host:onAppChange(function(setting) -- 140
		if setting == "Size" then -- 140
			render() -- 140
		end -- 140
	end) -- 140
	host:onAppEvent(function(event) -- 141
		if event == "BackButton" then -- 141
			finish() -- 141
		end -- 141
	end) -- 141
	host:schedule(function() -- 142
		if App.runningTime - lastRefresh < 0.15 then -- 142
			return false -- 143
		end -- 143
		lastRefresh = App.runningTime -- 144
		local ____temp_39 = phase == "busy" -- 145
		if ____temp_39 then -- 145
			local ____temp_38 = shownPhase ~= (operation and operation.phase) or shownBytes ~= getCloneBytes() -- 145
			if not ____temp_38 then -- 145
				local ____shownGitMessage_37 = shownGitMessage -- 145
				local ____opt_33 = operation and operation.status -- 145
				____temp_38 = ____shownGitMessage_37 ~= (____opt_33 and ____opt_33.message) -- 145
			end -- 145
			____temp_39 = ____temp_38 -- 145
		end -- 145
		if ____temp_39 or phase == "ready" and targetKey ~= table.concat( -- 145
			__TS__ArrayMap( -- 145
				getTargets(), -- 145
				function(____, t) return t.id end -- 145
			), -- 145
			"," -- 145
		) then -- 145
			render() -- 145
		end -- 145
		return false -- 146
	end) -- 142
	attachGamepad( -- 148
		host, -- 148
		{ -- 148
			initialTag = "import-primary", -- 148
			onBack = finish, -- 148
			onScroll = function(amount) -- 148
				if scroll then -- 148
					scroll.offset = Vec2( -- 148
						0, -- 148
						math.max( -- 148
							0, -- 148
							math.min(scroll.view.height - scroll.height, scroll.offset.y + amount) -- 148
						) -- 148
					) -- 148
				end -- 148
			end -- 148
		} -- 148
	) -- 148
	render() -- 149
	if repository then -- 149
		begin() -- 149
	end -- 149
end -- 11
return ____exports -- 11