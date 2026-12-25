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
local busyTitle, progressMessage -- 1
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
function busyTitle(phase, zh) -- 214
	if phase == "godot" then -- 214
		return zh and "正在导入 Godot 资源…" or "Importing Godot assets…" -- 215
	end -- 215
	if phase == "verify" then -- 215
		return zh and "正在校验项目…" or "Verifying project…" -- 216
	end -- 216
	return zh and "正在下载项目…" or "Cloning project…" -- 217
end -- 217
function progressMessage(operation) -- 220
	local ____temp_42 -- 221
	if (operation and operation.phase) == "godot" then -- 221
		____temp_42 = operation.assetProgress -- 221
	else -- 221
		local ____opt_38 = operation and operation.status -- 221
		____temp_42 = ____opt_38 and ____opt_38.message -- 221
	end -- 221
	return ____temp_42 -- 221
end -- 221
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
		shownProgress = progressMessage(operation) -- 126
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
			elseif (operation and operation.phase) == "godot" then -- 146
				text(shownProgress or (zh and "正在检查资源…" or "Checking assets…"), 27, 10279679) -- 148
			else -- 148
				if operation and operation.retrying then -- 148
					text(zh and "连接中断，正在重新下载…" or "Connection interrupted. Retrying download…", 14) -- 150
				end -- 150
				if shownBytes then -- 150
					text(zh and "已传输" or "Transferred", 14) -- 152
					text(shownBytes, 32, 16768875) -- 153
				else -- 153
					text(zh and "等待 Git 传输数据" or "Waiting for Git data", 23, 16768875) -- 154
				end -- 154
				if shownProgress then -- 154
					text(shownProgress, 14) -- 155
				end -- 155
			end -- 155
		end -- 155
		if phase == "ready" then -- 155
			if compiled then -- 155
				text(zh and "编译完成，可以开始测试。" or "Build complete. The project is ready to test.", 13) -- 159
			elseif buildDeferred then -- 159
				text(zh and "源码已导入。请连接 Web IDE 编译项目。" or "Source imported. Connect the Web IDE to build the project.", 13) -- 160
			elseif buildError ~= nil then -- 160
				text(zh and "源码已导入，编译失败。" or "Source imported. Build failed.", 13) -- 162
				text( -- 163
					details and buildError or __TS__StringSubstring(buildError, 0, 130), -- 163
					12, -- 163
					16745861 -- 163
				) -- 163
				add( -- 164
					toNode(React.createElement( -- 164
						MobileButton, -- 164
						{ -- 164
							tag = "import-build-details", -- 164
							x = 0, -- 164
							y = 0, -- 164
							width = contentWidth, -- 164
							height = 32, -- 164
							fontSize = 12, -- 164
							text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 164
							onTapped = function() -- 164
								details = not details -- 164
								render() -- 164
							end -- 164
						} -- 164
					)), -- 164
					32 -- 164
				) -- 164
			else -- 164
				text(zh and "源码已就绪，选择下一步。" or "Source is ready. Choose what to do next.", 13) -- 165
			end -- 165
			if (buildError ~= nil or buildDeferred) and canBuildTypeScript() then -- 165
				add( -- 167
					toNode(React.createElement( -- 167
						MobileButton, -- 167
						{ -- 167
							tag = "import-build-retry", -- 167
							x = 0, -- 167
							y = 0, -- 167
							width = contentWidth, -- 167
							height = 36, -- 167
							fontSize = 13, -- 167
							text = buildDeferred and (zh and "编译项目" or "Build project") or (zh and "重试编译" or "Retry build"), -- 167
							onTapped = function() -- 167
								if project and operation and phase == "ready" then -- 167
									compileProject(project, operation) -- 167
								end -- 167
							end -- 167
						} -- 167
					)), -- 167
					36 -- 167
				) -- 167
			end -- 167
			if project and not buildDeferred and buildError == nil then -- 167
				add( -- 170
					toNode(React.createElement( -- 170
						MobileButton, -- 170
						{ -- 170
							tag = "import-run", -- 170
							x = 0, -- 170
							y = 0, -- 170
							width = contentWidth, -- 170
							height = 42, -- 170
							fontSize = 14, -- 170
							primary = true, -- 170
							text = zh and "测试运行" or "Test run", -- 170
							onTapped = function() -- 170
								if phase == "ready" then -- 170
									emit("RepositoryImportRun", project.entry, project.root) -- 171
								end -- 171
							end -- 171
						} -- 171
					)), -- 171
					42 -- 171
				) -- 171
			end -- 171
			if #targets > 1 then -- 171
				text(zh and "选择打开位置" or "Choose an IDE", 12) -- 173
			end -- 173
			do -- 173
				local i = 0 -- 174
				while i < #targets do -- 174
					local target = targets[i + 1] -- 175
					local caption = target.embedded and (zh and "在内置 IDE 中打开" or "Open in embedded IDE") or (zh and "在浏览器 IDE 中打开" or "Open in browser IDE") .. (#__TS__ArrayFilter( -- 176
						targets, -- 176
						function(____, t) return not t.embedded end -- 176
					) > 1 and (" (" .. string.sub(target.id, -4)) .. ")" or "") -- 176
					add( -- 177
						toNode(React.createElement( -- 177
							MobileButton, -- 177
							{ -- 177
								tag = "import-ide-" .. tostring(i), -- 177
								x = 0, -- 177
								y = 0, -- 177
								width = contentWidth, -- 177
								height = 42, -- 177
								fontSize = 14, -- 177
								primary = i == 0, -- 177
								text = caption, -- 177
								onTapped = function() return open(target) end -- 177
							} -- 177
						)), -- 177
						42 -- 177
					) -- 177
					i = i + 1 -- 174
				end -- 174
			end -- 174
		end -- 174
		if message ~= "" then -- 174
			text( -- 180
				details and message or __TS__StringSubstring(message, 0, 130), -- 180
				12, -- 180
				phase == "error" and 16745861 or 11055037 -- 180
			) -- 180
		end -- 180
		if phase == "error" then -- 180
			add( -- 181
				toNode(React.createElement( -- 181
					MobileButton, -- 181
					{ -- 181
						tag = "import-details", -- 181
						x = 0, -- 181
						y = 0, -- 181
						width = contentWidth, -- 181
						height = 32, -- 181
						fontSize = 12, -- 181
						text = details and (zh and "收起详情" or "Hide details") or (zh and "查看详情" or "Show details"), -- 181
						onTapped = function() -- 181
							details = not details -- 181
							render() -- 181
						end -- 181
					} -- 181
				)), -- 181
				32 -- 181
			) -- 181
		end -- 181
		local viewHeight = height - 154 -- 182
		local contentHeight = math.max(viewHeight, top) -- 182
		scroll = ScrollArea({ -- 183
			width = width - 48, -- 183
			height = viewHeight, -- 183
			viewWidth = width - 48, -- 183
			viewHeight = contentHeight, -- 183
			paddingX = 0, -- 183
			paddingY = 0, -- 183
			scrollBar = true -- 183
		}) -- 183
		scroll.offset = Vec2( -- 184
			0, -- 184
			math.min( -- 184
				offset, -- 184
				math.max(0, contentHeight - viewHeight) -- 184
			) -- 184
		) -- 184
		local body = Node() -- 185
		body.anchor = Vec2.zero -- 185
		body.size = Size(contentWidth, contentHeight) -- 185
		body.y = viewHeight - contentHeight -- 185
		for ____, item in ipairs(items) do -- 186
			item.node.y = contentHeight - item.top - (item.label and 0 or item.node.height) -- 186
			body:addChild(item.node) -- 186
		end -- 186
		body:addTo(scroll.view) -- 187
		local ____toNode_31 = toNode -- 188
		local ____React_createElement_30 = React.createElement -- 188
		local ____React_createElement_result_29 = React.createElement( -- 188
			"draw-node", -- 188
			nil, -- 188
			React.createElement("rect-shape", {width = App.visualSize.width, height = App.visualSize.height, fillColor = 4279506198}) -- 188
		) -- 188
		local ____React_createElement_28 = React.createElement -- 188
		local ____array_27 = __TS__SparseArrayNew( -- 188
			"node", -- 188
			{ -- 188
				x = left, -- 188
				y = bottom, -- 188
				width = width, -- 188
				height = height, -- 188
				anchorX = 0, -- 188
				anchorY = 0 -- 188
			}, -- 188
			React.createElement(MobilePanelSurface, {width = width, height = height}), -- 188
			React.createElement("label", { -- 188
				x = 24, -- 188
				y = height - 24, -- 188
				anchorX = 0, -- 188
				anchorY = 1, -- 188
				fontName = "sarasa-mono-sc-regular", -- 188
				fontSize = 22, -- 188
				text = title, -- 188
				color3 = 16052712 -- 188
			}), -- 188
			React.createElement( -- 188
				"custom-node", -- 188
				{ -- 188
					x = width / 2, -- 188
					y = 86 + viewHeight / 2, -- 188
					onCreate = function() return scroll end -- 188
				} -- 188
			), -- 188
			React.createElement(MobileButton, { -- 188
				tag = "import-close", -- 188
				x = 24, -- 188
				y = 24, -- 188
				width = hasFooterPrimary and buttonWidth or width - 48, -- 188
				text = (phase == "busy" or phase == "building" or phase == "opening") and (zh and "取消" or "Cancel") or (zh and "完成" or "Done"), -- 188
				fontSize = 14, -- 188
				onTapped = finish -- 188
			}) -- 188
		) -- 188
		local ____temp_25 -- 195
		if phase == "input" or phase == "error" then -- 195
			____temp_25 = React.createElement(MobileButton, { -- 195
				tag = "import-primary", -- 195
				x = 36 + buttonWidth, -- 195
				y = 24, -- 195
				width = buttonWidth, -- 195
				primary = true, -- 195
				text = phase == "error" and (zh and "重试" or "Retry") or (zh and "导入项目" or "Import"), -- 195
				fontSize = 14, -- 195
				onTapped = begin -- 195
			}) -- 195
		else -- 195
			____temp_25 = nil -- 195
		end -- 195
		__TS__SparseArrayPush(____array_27, ____temp_25) -- 195
		local ____canReveal_26 -- 196
		if canReveal then -- 196
			____canReveal_26 = React.createElement( -- 196
				MobileButton, -- 196
				{ -- 196
					tag = "import-primary", -- 196
					x = 36 + buttonWidth, -- 196
					y = 24, -- 196
					width = buttonWidth, -- 196
					primary = true, -- 196
					text = zh and "查看项目" or "View project", -- 196
					fontSize = 14, -- 196
					onTapped = function() -- 196
						emit("RepositoryImportReveal", project.entry, project.root) -- 196
					end -- 196
				} -- 196
			) -- 196
		else -- 196
			____canReveal_26 = nil -- 196
		end -- 196
		__TS__SparseArrayPush(____array_27, ____canReveal_26) -- 196
		local scene = ____toNode_31(____React_createElement_30( -- 188
			"node", -- 188
			nil, -- 188
			____React_createElement_result_29, -- 188
			____React_createElement_28(__TS__SparseArraySpread(____array_27)) -- 188
		)) -- 188
		if scene ~= nil then -- 188
			scene:addTo(host) -- 199
		end -- 199
	end -- 105
	host:onCleanup(function() -- 201
		disposed = true -- 201
		if operation then -- 201
			operation.canceled = true -- 201
		end -- 201
		input.unmount() -- 201
	end) -- 201
	host:onAppChange(function(setting) -- 202
		if setting == "Size" then -- 202
			render() -- 202
		end -- 202
	end) -- 202
	host:onAppEvent(function(event) -- 203
		if event == "BackButton" then -- 203
			finish() -- 203
		end -- 203
	end) -- 203
	host:schedule(function() -- 204
		if App.runningTime - lastRefresh < 0.15 then -- 204
			return false -- 205
		end -- 205
		lastRefresh = App.runningTime -- 206
		if phase == "busy" and (shownPhase ~= (operation and operation.phase) or shownBytes ~= getCloneBytes() or shownProgress ~= progressMessage(operation)) or phase == "ready" and targetKey ~= table.concat( -- 206
			__TS__ArrayMap( -- 207
				getTargets(), -- 207
				function(____, t) return t.id end -- 207
			), -- 207
			"," -- 207
		) then -- 207
			render() -- 207
		end -- 207
		return false -- 208
	end) -- 204
	attachGamepad( -- 210
		host, -- 210
		{ -- 210
			initialTag = "import-primary", -- 210
			onBack = finish, -- 210
			onScroll = function(amount) -- 210
				if scroll then -- 210
					scroll.offset = Vec2( -- 210
						0, -- 210
						math.max( -- 210
							0, -- 210
							math.min(scroll.view.height - scroll.height, scroll.offset.y + amount) -- 210
						) -- 210
					) -- 210
				end -- 210
			end -- 210
		} -- 210
	) -- 210
	render() -- 211
	if repository then -- 211
		begin() -- 211
	end -- 211
end -- 16
return ____exports -- 16