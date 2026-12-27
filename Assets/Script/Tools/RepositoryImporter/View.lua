-- [tsx]: View.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local busyTitle -- 1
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
function busyTitle(phase, zh) -- 212
	if phase == "verify" then -- 212
		return zh and "正在校验项目…" or "Verifying project…" -- 213
	end -- 213
	return zh and "正在下载项目…" or "Cloning project…" -- 214
end -- 214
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
	local shownProgress -- 33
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
		local ____self_7 = importRepository(normalized, current) -- 46
		____self_7["then"]( -- 47
			____self_7, -- 47
			function(____, result) -- 47
				if disposed or current.canceled then -- 47
					return -- 48
				end -- 48
				project = result -- 49
				local entryExt = string.lower(Path:getExt(result.entry)) -- 50
				local ____temp_6 -- 51
				if entryExt == "lua" then -- 51
					____temp_6 = __TS__ArrayFind( -- 52
						__TS__ArrayMap( -- 52
							{"ts", "tsx"}, -- 52
							function(____, ext) return Path:replaceExt(result.entry, ext) end -- 52
						), -- 52
						function(____, file) return Content:exist(file) end -- 52
					) -- 52
				else -- 52
					____temp_6 = (entryExt == "ts" or entryExt == "tsx") and result.entry or nil -- 53
				end -- 53
				local sourceEntry = ____temp_6 -- 51
				if sourceEntry ~= nil then -- 51
					if canBuildTypeScript() then -- 51
						return compileProject(result, current) -- 55
					end -- 55
					buildDeferred = not Content:exist(Path:replaceExt(sourceEntry, "lua")) -- 56
				end -- 56
				phase = "ready" -- 58
				emit("RepositoryImported", result.entry) -- 58
				render() -- 58
			end -- 47
		):catch(function(____, ____error) -- 47
			if disposed or current.canceled then -- 47
				return -- 60
			end -- 60
			phase = "error" -- 61
			message = tostring(____error) -- 61
			render() -- 61
		end) -- 59
	end -- 41
	compileProject = function(imported, current) -- 64
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 64
			phase = "building" -- 65
			buildError = nil -- 65
			buildDeferred = false -- 65
			details = false -- 65
			render() -- 66
			local ____try = __TS__AsyncAwaiter(function() -- 66
				local result = __TS__Await(build({ -- 68
					workDir = Path:getPath(imported.entry), -- 69
					path = ".", -- 70
					singleProject = true, -- 71
					isCancelled = function() return current.canceled end -- 72
				})) -- 72
				if not result.success then -- 72
					local ____opt_8 = result.messages -- 72
					local failed = ____opt_8 and __TS__ArrayFind( -- 75
						result.messages, -- 75
						function(____, item) return not item.success end -- 75
					) -- 75
					buildError = result.message -- 76
					if failed and not failed.success then -- 76
						local diagnostic = string.match(failed.message, "^Compiling error:[^\n]*\n(.+)") -- 78
						buildError = (failed.file .. ": ") .. (diagnostic or failed.message) -- 79
					end -- 79
				elseif not Content:exist(Path:replaceExt(imported.entry, "lua")) then -- 79
					buildError = zh and "未生成入口文件。" or "The build did not produce the entry file." -- 82
				else -- 82
					compiled = true -- 84
				end -- 84
			end) -- 84
			____try = ____try.catch( -- 84
				____try, -- 84
				function(____, ____error) -- 84
					return __TS__AsyncAwaiter(function() -- 84
						buildError = tostring(____error) -- 87
					end) -- 87
				end -- 87
			) -- 87
			__TS__Await(____try) -- 67
			emit("RepositoryImported", imported.entry) -- 89
			if disposed or current.canceled then -- 89
				return ____awaiter_resolve(nil) -- 89
			end -- 89
			phase = "ready" -- 91
			render() -- 92
		end) -- 92
	end -- 64
	local function open(target) -- 94
		if not project or phase ~= "ready" then -- 94
			return -- 95
		end -- 95
		phase = "opening" -- 96
		message = "" -- 96
		render() -- 96
		local ____self_10 = openProject(target, project.root, project.entry) -- 96
		____self_10["then"]( -- 96
			____self_10, -- 96
			function(____, success) -- 97
				if disposed then -- 97
					return -- 98
				end -- 98
				phase = "ready" -- 99
				if not success then -- 99
					message = zh and "IDE 未响应，请重试或重新连接 IDE。" or "The IDE did not respond. Retry or reconnect it." -- 100
					render() -- 100
					return -- 100
				end -- 100
				if target.embedded then -- 100
					finish() -- 101
					emit("AppWebView", "/ide/show", true) -- 101
				else -- 101
					message = zh and "已在浏览器 IDE 中打开，请切换到浏览器。" or "Opened in the browser IDE. Switch to your browser." -- 102
					render() -- 102
				end -- 102
			end -- 97
		) -- 97
	end -- 94
	render = function() -- 105
		if disposed then -- 105
			return -- 106
		end -- 106
		local offset = scroll and scroll.offset.y or 0 -- 107
		input.unmount() -- 108
		host:removeAllChildren() -- 108
		host.scaleX = App.devicePixelRatio -- 109
		host.scaleY = App.devicePixelRatio -- 109
		local safe = App.safeArea -- 110
		local width = math.max( -- 110
			160, -- 110
			math.min(540, safe.width - 24) -- 110
		) -- 110
		local availableHeight = math.max(180, safe.height - 64) -- 111
		local height = math.max( -- 112
			180, -- 112
			math.min(480, availableHeight - 24) -- 112
		) -- 112
		local left = safe.left + (safe.width - width) / 2 - App.visualSize.width / 2 -- 113
		local bottom = safe.bottom + 64 + (availableHeight - height) / 2 - App.visualSize.height / 2 -- 114
		local targets = getTargets() -- 115
		targetKey = table.concat( -- 116
			__TS__ArrayMap( -- 116
				targets, -- 116
				function(____, target) return target.id end -- 116
			), -- 116
			"," -- 116
		) -- 116
		shownPhase = operation and operation.phase or "" -- 116
		local title = phase == "ready" and (project and project.existing and (zh and "项目已在本地" or "Already imported") or (zh and "项目已导入" or "Project imported")) or (phase == "error" and (zh and "导入未完成" or "Import failed") or (phase == "opening" and (zh and "正在打开项目…" or "Opening project…") or (phase == "building" and (zh and "正在编译项目…" or "Building project…") or (phase == "busy" and busyTitle(operation and operation.phase, zh) or (zh and "从仓库导入" or "Import repository"))))) -- 117
		local buttonWidth = (width - 60) / 2 -- 121
		local contentWidth = width - 66 -- 121
		local canReveal = phase == "ready" and #targets == 0 -- 122
		local hasFooterPrimary = phase == "input" or phase == "error" or canReveal -- 123
		local name = url ~= "" and Path:getFilename(url) or (zh and "公开开源仓库" or "Public repository") -- 124
		shownBytes = getCloneBytes() -- 125
		local ____opt_19 = operation and operation.status -- 125
		shownProgress = ____opt_19 and ____opt_19.message -- 126
		local items = {} -- 127
		local top = 0 -- 128
		local function add(node, height) -- 129
			if node then -- 129
				items[#items + 1] = {node = node, top = top, label = false} -- 129
				top = top + (height + 12) -- 129
			end -- 129
		end -- 129
		local function text(value, size, color) -- 130
			if size == nil then -- 130
				size = 14 -- 130
			end -- 130
			if color == nil then -- 130
				color = 11055037 -- 130
			end -- 130
			local node = Label("sarasa-mono-sc-regular", size, true) -- 131
			node.textWidth = contentWidth -- 132
			node.alignment = "Left" -- 132
			node.anchor = Vec2(0, 1) -- 132
			node.text = value -- 133
			node.color3 = Color3(color) -- 133
			items[#items + 1] = {node = node, top = top, label = true} -- 134
			top = top + (node.height + 14) -- 134
		end -- 130
		text(name, 20, 4294954035) -- 136
		if phase == "input" then -- 136
			local field = Node() -- 138
			field.tag = "repository-input" -- 138
			field.anchor = Vec2.zero -- 138
			field.size = Size(contentWidth, 44) -- 138
			input.mount(field) -- 138
			add(field, 44) -- 138
			add( -- 139
				toNode(React.createElement( -- 139
					MobileButton, -- 139
					{ -- 139
						tag = "import-paste", -- 139
						x = 0, -- 139
						y = 0, -- 139
						width = contentWidth, -- 139
						height = 36, -- 139
						text = zh and "粘贴仓库地址" or "Paste repository URL", -- 139
						fontSize = 13, -- 139
						onTapped = function() -- 139
							input.pasteFromClipboard(true) -- 139
						end -- 139
					} -- 139
				)), -- 139
				36 -- 139
			) -- 139
			text(zh and "支持 GitHub、AtomGit、Gitee 和 GitCode 的公开 HTTPS 仓库。" or "Public HTTPS repositories on GitHub, AtomGit, Gitee and GitCode.", 12) -- 140
		else -- 140
			text(url, 12) -- 141
		end -- 141
		if phase == "busy" then -- 141
			if (operation and operation.phase) == "verify" then -- 141
				text(zh and "✓ 下载完成" or "✓ Download complete", 14, 10280374) -- 144
				text(zh and "正在校验项目" or "Verifying project", 27, 10279679) -- 145
				text(zh and "正在检查仓库内容，通过后将导入工作区。" or "Checking repository contents before adding the project to the workspace.") -- 146
			else -- 146
				if operation and operation.retrying then -- 146
					text(zh and "连接中断，正在重新下载…" or "Connection interrupted. Retrying download…", 14) -- 148
				end -- 148
				if shownBytes then -- 148
					text(zh and "已传输" or "Transferred", 14) -- 150
					text(shownBytes, 32, 16768875) -- 151
				else -- 151
					text(zh and "等待 Git 传输数据" or "Waiting for Git data", 23, 16768875) -- 152
				end -- 152
				if shownProgress then -- 152
					text(shownProgress, 14) -- 153
				end -- 153
			end -- 153
		end -- 153
		if phase == "ready" then -- 153
			if compiled then -- 153
				text(zh and "编译完成，可以开始测试。" or "Build complete. The project is ready to test.", 13) -- 157
			elseif buildDeferred then -- 157
				text(zh and "源码已导入。请连接 Web IDE 编译项目。" or "Source imported. Connect the Web IDE to build the project.", 13) -- 158
			elseif buildError ~= nil then -- 158
				text(zh and "源码已导入，编译失败。" or "Source imported. Build failed.", 13) -- 160
				text( -- 161
					details and buildError or __TS__StringSubstring(buildError, 0, 130), -- 161
					12, -- 161
					16745861 -- 161
				) -- 161
				add( -- 162
					toNode(React.createElement( -- 162
						MobileButton, -- 162
						{ -- 162
							tag = "import-build-details", -- 162
							x = 0, -- 162
							y = 0, -- 162
							width = contentWidth, -- 162
							height = 32, -- 162
							fontSize = 12, -- 162
							text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 162
							onTapped = function() -- 162
								details = not details -- 162
								render() -- 162
							end -- 162
						} -- 162
					)), -- 162
					32 -- 162
				) -- 162
			else -- 162
				text(zh and "源码已就绪，选择下一步。" or "Source is ready. Choose what to do next.", 13) -- 163
			end -- 163
			if (buildError ~= nil or buildDeferred) and canBuildTypeScript() then -- 163
				add( -- 165
					toNode(React.createElement( -- 165
						MobileButton, -- 165
						{ -- 165
							tag = "import-build-retry", -- 165
							x = 0, -- 165
							y = 0, -- 165
							width = contentWidth, -- 165
							height = 36, -- 165
							fontSize = 13, -- 165
							text = buildDeferred and (zh and "编译项目" or "Build project") or (zh and "重试编译" or "Retry build"), -- 165
							onTapped = function() -- 165
								if project and operation and phase == "ready" then -- 165
									compileProject(project, operation) -- 165
								end -- 165
							end -- 165
						} -- 165
					)), -- 165
					36 -- 165
				) -- 165
			end -- 165
			if project and not buildDeferred and buildError == nil then -- 165
				add( -- 168
					toNode(React.createElement( -- 168
						MobileButton, -- 168
						{ -- 168
							tag = "import-run", -- 168
							x = 0, -- 168
							y = 0, -- 168
							width = contentWidth, -- 168
							height = 42, -- 168
							fontSize = 14, -- 168
							primary = true, -- 168
							text = zh and "测试运行" or "Test run", -- 168
							onTapped = function() -- 168
								if phase == "ready" then -- 168
									emit("RepositoryImportRun", project.entry, project.root) -- 169
								end -- 169
							end -- 169
						} -- 169
					)), -- 169
					42 -- 169
				) -- 169
			end -- 169
			if #targets > 1 then -- 169
				text(zh and "选择打开位置" or "Choose an IDE", 12) -- 171
			end -- 171
			do -- 171
				local i = 0 -- 172
				while i < #targets do -- 172
					local target = targets[i + 1] -- 173
					local caption = target.embedded and (zh and "在内置 IDE 中打开" or "Open in embedded IDE") or (zh and "在浏览器 IDE 中打开" or "Open in browser IDE") .. (#__TS__ArrayFilter( -- 174
						targets, -- 174
						function(____, t) return not t.embedded end -- 174
					) > 1 and (" (" .. string.sub(target.id, -4)) .. ")" or "") -- 174
					add( -- 175
						toNode(React.createElement( -- 175
							MobileButton, -- 175
							{ -- 175
								tag = "import-ide-" .. tostring(i), -- 175
								x = 0, -- 175
								y = 0, -- 175
								width = contentWidth, -- 175
								height = 42, -- 175
								fontSize = 14, -- 175
								primary = i == 0, -- 175
								text = caption, -- 175
								onTapped = function() return open(target) end -- 175
							} -- 175
						)), -- 175
						42 -- 175
					) -- 175
					i = i + 1 -- 172
				end -- 172
			end -- 172
		end -- 172
		if message ~= "" then -- 172
			text( -- 178
				details and message or __TS__StringSubstring(message, 0, 130), -- 178
				12, -- 178
				phase == "error" and 16745861 or 11055037 -- 178
			) -- 178
		end -- 178
		if phase == "error" then -- 178
			add( -- 179
				toNode(React.createElement( -- 179
					MobileButton, -- 179
					{ -- 179
						tag = "import-details", -- 179
						x = 0, -- 179
						y = 0, -- 179
						width = contentWidth, -- 179
						height = 32, -- 179
						fontSize = 12, -- 179
						text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 179
						onTapped = function() -- 179
							details = not details -- 179
							render() -- 179
						end -- 179
					} -- 179
				)), -- 179
				32 -- 179
			) -- 179
		end -- 179
		local viewHeight = height - 154 -- 180
		local contentHeight = math.max(viewHeight, top) -- 180
		scroll = ScrollArea({ -- 181
			width = width - 48, -- 181
			height = viewHeight, -- 181
			viewWidth = width - 48, -- 181
			viewHeight = contentHeight, -- 181
			paddingX = 0, -- 181
			paddingY = 0, -- 181
			scrollBar = true -- 181
		}) -- 181
		scroll.offset = Vec2( -- 182
			0, -- 182
			math.min( -- 182
				offset, -- 182
				math.max(0, contentHeight - viewHeight) -- 182
			) -- 182
		) -- 182
		local body = Node() -- 183
		body.anchor = Vec2.zero -- 183
		body.size = Size(contentWidth, contentHeight) -- 183
		body.y = viewHeight - contentHeight -- 183
		for ____, item in ipairs(items) do -- 184
			item.node.y = contentHeight - item.top - (item.label and 0 or item.node.height) -- 184
			body:addChild(item.node) -- 184
		end -- 184
		body:addTo(scroll.view) -- 185
		local ____toNode_33 = toNode -- 186
		local ____React_createElement_32 = React.createElement -- 186
		local ____React_createElement_result_31 = React.createElement( -- 186
			"draw-node", -- 186
			nil, -- 186
			React.createElement("rect-shape", {width = App.visualSize.width, height = App.visualSize.height, fillColor = 4279506198}) -- 186
		) -- 186
		local ____React_createElement_30 = React.createElement -- 186
		local ____array_29 = __TS__SparseArrayNew( -- 186
			"node", -- 186
			{ -- 186
				x = left, -- 186
				y = bottom, -- 186
				width = width, -- 186
				height = height, -- 186
				anchorX = 0, -- 186
				anchorY = 0 -- 186
			}, -- 186
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 186
			React.createElement("label", { -- 186
				x = 24, -- 186
				y = height - 24, -- 186
				anchorX = 0, -- 186
				anchorY = 1, -- 186
				fontName = "sarasa-mono-sc-regular", -- 186
				fontSize = 22, -- 186
				text = title, -- 186
				color3 = 16052712 -- 186
			}), -- 186
			React.createElement( -- 186
				"custom-node", -- 186
				{ -- 186
					x = width / 2, -- 186
					y = 86 + viewHeight / 2, -- 186
					onCreate = function() return scroll end -- 186
				} -- 186
			), -- 186
			React.createElement(MobileButton, { -- 186
				tag = "import-close", -- 186
				x = 24, -- 186
				y = 24, -- 186
				width = hasFooterPrimary and buttonWidth or width - 48, -- 186
				text = (phase == "busy" or phase == "building" or phase == "opening") and (zh and "取消" or "Cancel") or (zh and "完成" or "Done"), -- 186
				fontSize = 14, -- 186
				onTapped = finish -- 186
			}) -- 186
		) -- 186
		local ____temp_27 -- 193
		if phase == "input" or phase == "error" then -- 193
			____temp_27 = React.createElement(MobileButton, { -- 193
				tag = "import-primary", -- 193
				x = 36 + buttonWidth, -- 193
				y = 24, -- 193
				width = buttonWidth, -- 193
				primary = true, -- 193
				text = phase == "error" and (zh and "重试" or "Retry") or (zh and "导入项目" or "Import"), -- 193
				fontSize = 14, -- 193
				onTapped = begin -- 193
			}) -- 193
		else -- 193
			____temp_27 = nil -- 193
		end -- 193
		__TS__SparseArrayPush(____array_29, ____temp_27) -- 193
		local ____canReveal_28 -- 194
		if canReveal then -- 194
			____canReveal_28 = React.createElement( -- 194
				MobileButton, -- 194
				{ -- 194
					tag = "import-primary", -- 194
					x = 36 + buttonWidth, -- 194
					y = 24, -- 194
					width = buttonWidth, -- 194
					primary = true, -- 194
					text = zh and "查看项目" or "View project", -- 194
					fontSize = 14, -- 194
					onTapped = function() -- 194
						emit("RepositoryImportReveal", project.entry, project.root) -- 194
					end -- 194
				} -- 194
			) -- 194
		else -- 194
			____canReveal_28 = nil -- 194
		end -- 194
		__TS__SparseArrayPush(____array_29, ____canReveal_28) -- 194
		local scene = ____toNode_33(____React_createElement_32( -- 186
			"node", -- 186
			nil, -- 186
			____React_createElement_result_31, -- 186
			____React_createElement_30(__TS__SparseArraySpread(____array_29)) -- 186
		)) -- 186
		if scene ~= nil then -- 186
			scene:addTo(host) -- 197
		end -- 197
	end -- 105
	host:onCleanup(function() -- 199
		disposed = true -- 199
		if operation then -- 199
			operation.canceled = true -- 199
		end -- 199
		input.unmount() -- 199
	end) -- 199
	host:onAppChange(function(setting) -- 200
		if setting == "Size" then -- 200
			render() -- 200
		end -- 200
	end) -- 200
	host:onAppEvent(function(event) -- 201
		if event == "BackButton" then -- 201
			finish() -- 201
		end -- 201
	end) -- 201
	host:schedule(function() -- 202
		if App.runningTime - lastRefresh < 0.15 then -- 202
			return false -- 203
		end -- 203
		lastRefresh = App.runningTime -- 204
		local ____temp_44 = phase == "busy" -- 205
		if ____temp_44 then -- 205
			local ____temp_43 = shownPhase ~= (operation and operation.phase) or shownBytes ~= getCloneBytes() -- 205
			if not ____temp_43 then -- 205
				local ____shownProgress_42 = shownProgress -- 205
				local ____opt_38 = operation and operation.status -- 205
				____temp_43 = ____shownProgress_42 ~= (____opt_38 and ____opt_38.message) -- 205
			end -- 205
			____temp_44 = ____temp_43 -- 205
		end -- 205
		if ____temp_44 or phase == "ready" and targetKey ~= table.concat( -- 205
			__TS__ArrayMap( -- 205
				getTargets(), -- 205
				function(____, t) return t.id end -- 205
			), -- 205
			"," -- 205
		) then -- 205
			render() -- 205
		end -- 205
		return false -- 206
	end) -- 202
	attachGamepad( -- 208
		host, -- 208
		{ -- 208
			initialTag = "import-primary", -- 208
			onBack = finish, -- 208
			onScroll = function(amount) -- 208
				if scroll then -- 208
					scroll.offset = Vec2( -- 208
						0, -- 208
						math.max( -- 208
							0, -- 208
							math.min(scroll.view.height - scroll.height, scroll.offset.y + amount) -- 208
						) -- 208
					) -- 208
				end -- 208
			end -- 208
		} -- 208
	) -- 208
	render() -- 209
	if repository then -- 209
		begin() -- 209
	end -- 209
end -- 16
return ____exports -- 16