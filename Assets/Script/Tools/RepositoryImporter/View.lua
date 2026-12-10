-- [tsx]: View.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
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
local Content = ____Dora.Content -- 3
local Director = ____Dora.Director -- 3
local HttpServer = ____Dora.HttpServer -- 3
local Label = ____Dora.Label -- 3
local Node = ____Dora.Node -- 3
local Path = ____Dora.Path -- 3
local Size = ____Dora.Size -- 3
local Vec2 = ____Dora.Vec2 -- 3
local emit = ____Dora.emit -- 3
local ____Build = require("Agent.Tool.Build") -- 4
local build = ____Build.build -- 4
local ____Controls = require("Tools.RepositoryImporter.Controls") -- 5
local MobileButton = ____Controls.MobileButton -- 5
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 5
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 6
local ____TextInput = require("Dev.Mobile.TextInput") -- 7
local createTextInput = ____TextInput.createTextInput -- 7
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 8
local attachGamepad = ____Gamepad.attachGamepad -- 8
local ____ImportIDE = require("Dev.ImportIDE") -- 9
local getTargets = ____ImportIDE.getTargets -- 9
local openProject = ____ImportIDE.openProject -- 9
local ____Import = require("Tools.RepositoryImporter.Import") -- 10
local importRepository = ____Import.importRepository -- 10
local parseRepository = ____Import.parseRepository -- 10
local function canBuildTypeScript() -- 12
	return App.platform == "Windows" or App.platform == "macOS" or App.platform == "Android" or HttpServer.wsConnectionCount > 0 -- 13
end -- 12
function ____exports.start(repository) -- 16
	local begin, compileProject, render -- 16
	local host = Node() -- 17
	host.tag = "repository-importer" -- 17
	host.renderGroup = false -- 17
	host.order = 16000 -- 17
	host.renderOrder = 16000 -- 17
	host:addTo(Director.entry) -- 17
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 18
	local url = repository or "" -- 19
	local phase = "input" -- 20
	local message = "" -- 21
	local project -- 21
	local buildError -- 22
	local buildDeferred = false -- 23
	local compiled = false -- 23
	local operation -- 24
	local disposed = false -- 25
	local details = false -- 25
	local targetKey = "" -- 25
	local shownBytes -- 26
	local function getCloneBytes() -- 27
		local ____opt_0 = operation and operation.status -- 27
		local bytes = ____opt_0 and ____opt_0.transferredBytes -- 28
		return (operation and operation.phase) == "clone" and bytes and bytes > 0 and string.format("%.1f", bytes / 1048576) .. " MiB" or nil -- 29
	end -- 27
	local shownGitMessage -- 33
	local lastRefresh = 0 -- 34
	local shownPhase = "" -- 34
	local scroll -- 36
	local function finish() -- 37
		return emit("RepositoryImportDone") -- 37
	end -- 37
	local input = createTextInput({ -- 38
		fontSize = 14, -- 38
		singleLine = true, -- 38
		nativeSurface = true, -- 38
		getText = function() return url end, -- 38
		setText = function(value) -- 38
			url = value -- 38
		end, -- 38
		getPlaceholder = function() return "https://github.com/owner/project" end, -- 39
		isEnabled = function() return not disposed and phase == "input" end, -- 39
		onReturn = function() -- 40
			begin() -- 40
			return true -- 40
		end -- 40
	}) -- 40
	begin = function() -- 41
		local normalized = parseRepository(url) -- 42
		if not normalized then -- 42
			message = zh and "请输入 GitHub、AtomGit、Gitee 或 GitCode 的公开 HTTPS 仓库地址。" or "Enter a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode." -- 43
			render() -- 43
			return -- 43
		end -- 43
		input.blur() -- 44
		url = normalized.url .. (normalized.commit and "/commit/" .. normalized.commit or "") -- 44
		phase = "busy" -- 44
		message = "" -- 44
		project = nil -- 44
		local current = {canceled = false, phase = "clone"} -- 45
		operation = current -- 45
		render() -- 46
		local ____self_6 = importRepository(normalized, current) -- 46
		____self_6["then"]( -- 47
			____self_6, -- 47
			function(____, result) -- 47
				if disposed or current.canceled then -- 47
					return -- 48
				end -- 48
				project = result -- 49
				local entryExt = string.lower(Path:getExt(result.entry)) -- 50
				if entryExt == "ts" or entryExt == "tsx" then -- 50
					if canBuildTypeScript() then -- 50
						return compileProject(result, current) -- 52
					end -- 52
					buildDeferred = not Content:exist(Path:replaceExt(result.entry, "lua")) -- 53
				end -- 53
				phase = "ready" -- 55
				emit("RepositoryImported", result.entry) -- 55
				render() -- 55
			end -- 47
		):catch(function(____, ____error) -- 47
			if disposed or current.canceled then -- 47
				return -- 57
			end -- 57
			phase = "error" -- 58
			message = tostring(____error) -- 58
			render() -- 58
		end) -- 56
	end -- 41
	compileProject = function(imported, current) -- 61
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 61
			phase = "building" -- 62
			buildError = nil -- 62
			buildDeferred = false -- 62
			details = false -- 62
			render() -- 63
			local ____try = __TS__AsyncAwaiter(function() -- 63
				local result = __TS__Await(build({ -- 65
					workDir = Path:getPath(imported.entry), -- 66
					path = ".", -- 67
					singleProject = true, -- 68
					isCancelled = function() return current.canceled end -- 69
				})) -- 69
				if not result.success then -- 69
					local ____opt_7 = result.messages -- 69
					local failed = ____opt_7 and __TS__ArrayFind( -- 72
						result.messages, -- 72
						function(____, item) return not item.success end -- 72
					) -- 72
					buildError = result.message -- 73
					if failed and not failed.success then -- 73
						local diagnostic = string.match(failed.message, "^Compiling error:[^\n]*\n(.+)") -- 75
						buildError = (failed.file .. ": ") .. (diagnostic or failed.message) -- 76
					end -- 76
				elseif not Content:exist(Path:replaceExt(imported.entry, "lua")) then -- 76
					buildError = zh and "未生成入口文件。" or "The build did not produce the entry file." -- 79
				else -- 79
					compiled = true -- 81
				end -- 81
			end) -- 81
			____try = ____try.catch( -- 81
				____try, -- 81
				function(____, ____error) -- 81
					return __TS__AsyncAwaiter(function() -- 81
						buildError = tostring(____error) -- 84
					end) -- 84
				end -- 84
			) -- 84
			__TS__Await(____try) -- 64
			emit("RepositoryImported", imported.entry) -- 86
			if disposed or current.canceled then -- 86
				return ____awaiter_resolve(nil) -- 86
			end -- 86
			phase = "ready" -- 88
			render() -- 89
		end) -- 89
	end -- 61
	local function open(target) -- 91
		if not project or phase ~= "ready" then -- 91
			return -- 92
		end -- 92
		phase = "opening" -- 93
		message = "" -- 93
		render() -- 93
		local ____self_9 = openProject(target, project.root, project.entry) -- 93
		____self_9["then"]( -- 93
			____self_9, -- 93
			function(____, success) -- 94
				if disposed then -- 94
					return -- 95
				end -- 95
				phase = "ready" -- 96
				if not success then -- 96
					message = zh and "IDE 未响应，请重试或重新连接 IDE。" or "The IDE did not respond. Retry or reconnect it." -- 97
					render() -- 97
					return -- 97
				end -- 97
				if target.embedded then -- 97
					finish() -- 98
					emit("AppWebView", "/ide/show", true) -- 98
				else -- 98
					message = zh and "已在浏览器 IDE 中打开，请切换到浏览器。" or "Opened in the browser IDE. Switch to your browser." -- 99
					render() -- 99
				end -- 99
			end -- 94
		) -- 94
	end -- 91
	render = function() -- 102
		if disposed then -- 102
			return -- 103
		end -- 103
		local offset = scroll and scroll.offset.y or 0 -- 104
		input.unmount() -- 105
		host:removeAllChildren() -- 105
		host.scaleX = App.devicePixelRatio -- 106
		host.scaleY = App.devicePixelRatio -- 106
		local safe = App.safeArea -- 107
		local width = math.max( -- 107
			160, -- 107
			math.min(540, safe.width - 24) -- 107
		) -- 107
		local availableHeight = math.max(180, safe.height - 64) -- 108
		local height = math.max( -- 109
			180, -- 109
			math.min(480, availableHeight - 24) -- 109
		) -- 109
		local left = safe.left + (safe.width - width) / 2 - App.visualSize.width / 2 -- 110
		local bottom = safe.bottom + 64 + (availableHeight - height) / 2 - App.visualSize.height / 2 -- 111
		local targets = getTargets() -- 112
		targetKey = table.concat( -- 113
			__TS__ArrayMap( -- 113
				targets, -- 113
				function(____, target) return target.id end -- 113
			), -- 113
			"," -- 113
		) -- 113
		shownPhase = operation and operation.phase or "" -- 113
		local title = phase == "ready" and (project and project.existing and (zh and "项目已在本地" or "Already imported") or (zh and "项目已导入" or "Project imported")) or (phase == "error" and (zh and "导入未完成" or "Import failed") or (phase == "opening" and (zh and "正在打开项目…" or "Opening project…") or (phase == "building" and (zh and "正在编译项目…" or "Building project…") or (phase == "busy" and ((operation and operation.phase) == "verify" and (zh and "正在校验项目…" or "Verifying project…") or (zh and "正在下载项目…" or "Cloning project…")) or (zh and "从仓库导入" or "Import repository"))))) -- 114
		local buttonWidth = (width - 60) / 2 -- 118
		local contentWidth = width - 66 -- 118
		local importOnly = project and (Path:getFilename(project.entry) == "project.godot" or Content:isdir(project.entry)) -- 119
		local canReveal = phase == "ready" and #targets == 0 and not importOnly -- 120
		local hasFooterPrimary = phase == "input" or phase == "error" or canReveal -- 121
		local name = url ~= "" and Path:getFilename(url) or (zh and "公开开源仓库" or "Public repository") -- 122
		shownBytes = getCloneBytes() -- 123
		local ____opt_18 = operation and operation.status -- 123
		shownGitMessage = ____opt_18 and ____opt_18.message -- 124
		local items = {} -- 125
		local top = 0 -- 126
		local function add(node, height) -- 127
			if node then -- 127
				items[#items + 1] = {node = node, top = top, label = false} -- 127
				top = top + (height + 12) -- 127
			end -- 127
		end -- 127
		local function text(value, size, color) -- 128
			if size == nil then -- 128
				size = 14 -- 128
			end -- 128
			if color == nil then -- 128
				color = 11055037 -- 128
			end -- 128
			local node = Label("sarasa-mono-sc-regular", size, true) -- 129
			node.textWidth = contentWidth -- 130
			node.alignment = "Left" -- 130
			node.anchor = Vec2(0, 1) -- 130
			node.text = value -- 131
			node.color3 = Color3(color) -- 131
			items[#items + 1] = {node = node, top = top, label = true} -- 132
			top = top + (node.height + 14) -- 132
		end -- 128
		text(name, 20, 4294954035) -- 134
		if phase == "input" then -- 134
			local field = Node() -- 136
			field.tag = "repository-input" -- 136
			field.anchor = Vec2.zero -- 136
			field.size = Size(contentWidth, 44) -- 136
			input.mount(field) -- 136
			add(field, 44) -- 136
			add( -- 137
				toNode(React.createElement( -- 137
					MobileButton, -- 137
					{ -- 137
						tag = "import-paste", -- 137
						x = 0, -- 137
						y = 0, -- 137
						width = contentWidth, -- 137
						height = 36, -- 137
						text = zh and "粘贴仓库地址" or "Paste repository URL", -- 137
						fontSize = 13, -- 137
						onTapped = function() -- 137
							input.pasteFromClipboard(true) -- 137
						end -- 137
					} -- 137
				)), -- 137
				36 -- 137
			) -- 137
			text(zh and "支持 GitHub、AtomGit、Gitee 和 GitCode 的公开 HTTPS 仓库。" or "Public HTTPS repositories on GitHub, AtomGit, Gitee and GitCode.", 12) -- 138
		else -- 138
			text(url, 12) -- 139
		end -- 139
		if phase == "busy" then -- 139
			if (operation and operation.phase) == "verify" then -- 139
				text(zh and "✓ 下载完成" or "✓ Download complete", 14, 10280374) -- 142
				text(zh and "正在校验项目" or "Verifying project", 27, 10279679) -- 143
				text(zh and "正在检查仓库内容，通过后将导入工作区。" or "Checking repository contents before adding the project to the workspace.") -- 144
			else -- 144
				if operation and operation.retrying then -- 144
					text(zh and "连接中断，正在重新下载…" or "Connection interrupted. Retrying download…", 14) -- 146
				end -- 146
				if shownBytes then -- 146
					text(zh and "已传输" or "Transferred", 14) -- 148
					text(shownBytes, 32, 16768875) -- 149
				else -- 149
					text(zh and "等待 Git 传输数据" or "Waiting for Git data", 23, 16768875) -- 151
				end -- 151
				if shownGitMessage then -- 151
					text(shownGitMessage, 14) -- 153
				end -- 153
			end -- 153
		end -- 153
		if phase == "ready" then -- 153
			if compiled then -- 153
				text(zh and "编译完成，可以开始测试。" or "Build complete. The project is ready to test.", 13) -- 157
			elseif importOnly then -- 157
				text(zh and "源码已导入。添加 Dora init 入口后即可运行。" or "Source imported. Add a Dora init entry to run the project.", 13) -- 158
			elseif buildDeferred then -- 158
				text(zh and "源码已导入。请连接 Web IDE 编译项目。" or "Source imported. Connect the Web IDE to build the project.", 13) -- 159
			elseif buildError ~= nil then -- 159
				text(zh and "源码已导入，编译失败。" or "Source imported. Build failed.", 13) -- 161
				text( -- 162
					details and buildError or __TS__StringSubstring(buildError, 0, 130), -- 162
					12, -- 162
					16745861 -- 162
				) -- 162
				add( -- 163
					toNode(React.createElement( -- 163
						MobileButton, -- 163
						{ -- 163
							tag = "import-build-details", -- 163
							x = 0, -- 163
							y = 0, -- 163
							width = contentWidth, -- 163
							height = 32, -- 163
							fontSize = 12, -- 163
							text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 163
							onTapped = function() -- 163
								details = not details -- 163
								render() -- 163
							end -- 163
						} -- 163
					)), -- 163
					32 -- 163
				) -- 163
			else -- 163
				text(zh and "源码已就绪，选择下一步。" or "Source is ready. Choose what to do next.", 13) -- 164
			end -- 164
			if (buildError ~= nil or buildDeferred) and canBuildTypeScript() then -- 164
				add( -- 166
					toNode(React.createElement( -- 166
						MobileButton, -- 166
						{ -- 166
							tag = "import-build-retry", -- 166
							x = 0, -- 166
							y = 0, -- 166
							width = contentWidth, -- 166
							height = 36, -- 166
							fontSize = 13, -- 166
							text = buildDeferred and (zh and "编译项目" or "Build project") or (zh and "重试编译" or "Retry build"), -- 166
							onTapped = function() -- 166
								if project and operation and phase == "ready" then -- 166
									compileProject(project, operation) -- 166
								end -- 166
							end -- 166
						} -- 166
					)), -- 166
					36 -- 166
				) -- 166
			end -- 166
			if project and not importOnly and not buildDeferred and buildError == nil then -- 166
				add( -- 169
					toNode(React.createElement( -- 169
						MobileButton, -- 169
						{ -- 169
							tag = "import-run", -- 169
							x = 0, -- 169
							y = 0, -- 169
							width = contentWidth, -- 169
							height = 42, -- 169
							fontSize = 14, -- 169
							primary = true, -- 169
							text = zh and "测试运行" or "Test run", -- 169
							onTapped = function() -- 169
								if phase == "ready" then -- 169
									emit("RepositoryImportRun", project.entry) -- 170
								end -- 170
							end -- 170
						} -- 170
					)), -- 170
					42 -- 170
				) -- 170
			end -- 170
			if #targets > 1 then -- 170
				text(zh and "选择打开位置" or "Choose an IDE", 12) -- 172
			end -- 172
			do -- 172
				local i = 0 -- 173
				while i < #targets do -- 173
					local target = targets[i + 1] -- 174
					local caption = target.embedded and (zh and "在内置 IDE 中打开" or "Open in embedded IDE") or (zh and "在浏览器 IDE 中打开" or "Open in browser IDE") .. (#__TS__ArrayFilter( -- 175
						targets, -- 175
						function(____, t) return not t.embedded end -- 175
					) > 1 and (" (" .. string.sub(target.id, -4)) .. ")" or "") -- 175
					add( -- 176
						toNode(React.createElement( -- 176
							MobileButton, -- 176
							{ -- 176
								tag = "import-ide-" .. tostring(i), -- 176
								x = 0, -- 176
								y = 0, -- 176
								width = contentWidth, -- 176
								height = 42, -- 176
								fontSize = 14, -- 176
								primary = i == 0, -- 176
								text = caption, -- 176
								onTapped = function() return open(target) end -- 176
							} -- 176
						)), -- 176
						42 -- 176
					) -- 176
					i = i + 1 -- 173
				end -- 173
			end -- 173
		end -- 173
		if message ~= "" then -- 173
			text( -- 179
				details and message or __TS__StringSubstring(message, 0, 130), -- 179
				12, -- 179
				phase == "error" and 16745861 or 11055037 -- 179
			) -- 179
		end -- 179
		if phase == "error" then -- 179
			add( -- 180
				toNode(React.createElement( -- 180
					MobileButton, -- 180
					{ -- 180
						tag = "import-details", -- 180
						x = 0, -- 180
						y = 0, -- 180
						width = contentWidth, -- 180
						height = 32, -- 180
						fontSize = 12, -- 180
						text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 180
						onTapped = function() -- 180
							details = not details -- 180
							render() -- 180
						end -- 180
					} -- 180
				)), -- 180
				32 -- 180
			) -- 180
		end -- 180
		local viewHeight = height - 154 -- 181
		local contentHeight = math.max(viewHeight, top) -- 181
		scroll = ScrollArea({ -- 182
			width = width - 48, -- 182
			height = viewHeight, -- 182
			viewWidth = width - 48, -- 182
			viewHeight = contentHeight, -- 182
			paddingX = 0, -- 182
			paddingY = 0, -- 182
			scrollBar = true -- 182
		}) -- 182
		scroll.offset = Vec2( -- 183
			0, -- 183
			math.min( -- 183
				offset, -- 183
				math.max(0, contentHeight - viewHeight) -- 183
			) -- 183
		) -- 183
		local body = Node() -- 184
		body.anchor = Vec2.zero -- 184
		body.size = Size(contentWidth, contentHeight) -- 184
		body.y = viewHeight - contentHeight -- 184
		for ____, item in ipairs(items) do -- 185
			item.node.y = contentHeight - item.top - (item.label and 0 or item.node.height) -- 185
			body:addChild(item.node) -- 185
		end -- 185
		body:addTo(scroll.view) -- 186
		local ____toNode_32 = toNode -- 187
		local ____React_createElement_31 = React.createElement -- 187
		local ____React_createElement_result_30 = React.createElement( -- 187
			"draw-node", -- 187
			nil, -- 187
			React.createElement("rect-shape", {width = App.visualSize.width, height = App.visualSize.height, fillColor = 4279506198}) -- 187
		) -- 187
		local ____React_createElement_29 = React.createElement -- 187
		local ____array_28 = __TS__SparseArrayNew( -- 187
			"node", -- 187
			{ -- 187
				x = left, -- 187
				y = bottom, -- 187
				width = width, -- 187
				height = height, -- 187
				anchorX = 0, -- 187
				anchorY = 0 -- 187
			}, -- 187
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 187
			React.createElement("label", { -- 187
				x = 24, -- 187
				y = height - 24, -- 187
				anchorX = 0, -- 187
				anchorY = 1, -- 187
				fontName = "sarasa-mono-sc-regular", -- 187
				fontSize = 22, -- 187
				text = title, -- 187
				color3 = 16052712 -- 187
			}), -- 187
			React.createElement( -- 187
				"custom-node", -- 187
				{ -- 187
					x = width / 2, -- 187
					y = 86 + viewHeight / 2, -- 187
					onCreate = function() return scroll end -- 187
				} -- 187
			), -- 187
			React.createElement(MobileButton, { -- 187
				tag = "import-close", -- 187
				x = 24, -- 187
				y = 24, -- 187
				width = hasFooterPrimary and buttonWidth or width - 48, -- 187
				text = (phase == "busy" or phase == "building" or phase == "opening") and (zh and "取消" or "Cancel") or (zh and "完成" or "Done"), -- 187
				fontSize = 14, -- 187
				onTapped = finish -- 187
			}) -- 187
		) -- 187
		local ____temp_26 -- 194
		if phase == "input" or phase == "error" then -- 194
			____temp_26 = React.createElement(MobileButton, { -- 194
				tag = "import-primary", -- 194
				x = 36 + buttonWidth, -- 194
				y = 24, -- 194
				width = buttonWidth, -- 194
				primary = true, -- 194
				text = phase == "error" and (zh and "重试" or "Retry") or (zh and "导入项目" or "Import"), -- 194
				fontSize = 14, -- 194
				onTapped = begin -- 194
			}) -- 194
		else -- 194
			____temp_26 = nil -- 194
		end -- 194
		__TS__SparseArrayPush(____array_28, ____temp_26) -- 194
		local ____canReveal_27 -- 195
		if canReveal then -- 195
			____canReveal_27 = React.createElement( -- 195
				MobileButton, -- 195
				{ -- 195
					tag = "import-primary", -- 195
					x = 36 + buttonWidth, -- 195
					y = 24, -- 195
					width = buttonWidth, -- 195
					primary = true, -- 195
					text = zh and "查看项目" or "View project", -- 195
					fontSize = 14, -- 195
					onTapped = function() -- 195
						emit("RepositoryImportReveal", project.entry) -- 195
					end -- 195
				} -- 195
			) -- 195
		else -- 195
			____canReveal_27 = nil -- 195
		end -- 195
		__TS__SparseArrayPush(____array_28, ____canReveal_27) -- 195
		local scene = ____toNode_32(____React_createElement_31( -- 187
			"node", -- 187
			nil, -- 187
			____React_createElement_result_30, -- 187
			____React_createElement_29(__TS__SparseArraySpread(____array_28)) -- 187
		)) -- 187
		if scene ~= nil then -- 187
			scene:addTo(host) -- 198
		end -- 198
	end -- 102
	host:onCleanup(function() -- 200
		disposed = true -- 200
		if operation then -- 200
			operation.canceled = true -- 200
		end -- 200
		input.unmount() -- 200
	end) -- 200
	host:onAppChange(function(setting) -- 201
		if setting == "Size" then -- 201
			render() -- 201
		end -- 201
	end) -- 201
	host:onAppEvent(function(event) -- 202
		if event == "BackButton" then -- 202
			finish() -- 202
		end -- 202
	end) -- 202
	host:schedule(function() -- 203
		if App.runningTime - lastRefresh < 0.15 then -- 203
			return false -- 204
		end -- 204
		lastRefresh = App.runningTime -- 205
		local ____temp_43 = phase == "busy" -- 206
		if ____temp_43 then -- 206
			local ____temp_42 = shownPhase ~= (operation and operation.phase) or shownBytes ~= getCloneBytes() -- 206
			if not ____temp_42 then -- 206
				local ____shownGitMessage_41 = shownGitMessage -- 206
				local ____opt_37 = operation and operation.status -- 206
				____temp_42 = ____shownGitMessage_41 ~= (____opt_37 and ____opt_37.message) -- 206
			end -- 206
			____temp_43 = ____temp_42 -- 206
		end -- 206
		if ____temp_43 or phase == "ready" and targetKey ~= table.concat( -- 206
			__TS__ArrayMap( -- 206
				getTargets(), -- 206
				function(____, t) return t.id end -- 206
			), -- 206
			"," -- 206
		) then -- 206
			render() -- 206
		end -- 206
		return false -- 207
	end) -- 203
	attachGamepad( -- 209
		host, -- 209
		{ -- 209
			initialTag = "import-primary", -- 209
			onBack = finish, -- 209
			onScroll = function(amount) -- 209
				if scroll then -- 209
					scroll.offset = Vec2( -- 209
						0, -- 209
						math.max( -- 209
							0, -- 209
							math.min(scroll.view.height - scroll.height, scroll.offset.y + amount) -- 209
						) -- 209
					) -- 209
				end -- 209
			end -- 209
		} -- 209
	) -- 209
	render() -- 210
	if repository then -- 210
		begin() -- 210
	end -- 210
end -- 16
return ____exports -- 16