-- Run with the native Go UI assets by opening this directory as a test project.
-- Controller events exercise the production focus router. All external actions use fixtures.
local D = require("Dora")
local G = require("Dev.Mobile.Gamepad")
local json = require("json")
local find = G.findGamepadNode
local system = D.Director.systemUI
local report = D.Path(D.Content.writablePath, "go-ui-gamepad-results.json")
local checks = {}
local function record(description)
	checks[#checks + 1] = description
end
local function loadWithMocks(file, mocks)
	local previous = {}
	for name, module in pairs(mocks) do
		previous[name] = package.loaded[name]
		package.loaded[name] = module
	end
	local ok, result = pcall(function()
		return assert(loadfile(D.Path(D.Content.assetPath, "Script", file)))()
	end)
	for name in pairs(mocks) do package.loaded[name] = previous[name] end
	assert(ok, result)
	return result
end
local function router()
	local found
	system:eachChild(function(node)
		if node.tag == "mobile-gamepad" and node.visible then found = node end
		return false
	end)
	return assert(found, "missing controller router")
end
local function press(button)
	local control = router()
	control:emit("ButtonDown", 0, button)
	control:emit("ButtonUp", 0, button)
	D.sleep(0.025)
end
local function focus()
	local tag
	router():eachChild(function(node)
		tag = node.tag:match("^mobile%-gamepad%-focus:(.+)$")
		return false
	end)
	return tag
end

-- Explore every directional edge from a reached control. Reset to the known
-- origin before each probe so cycles and one-way edges cannot hide missing actions.
local function cover(host, description, expected, directions, gamepad)
	press("leftstick")
	local initial = assert(focus(), description .. " has no initial focus")
	local visited, queue = {[initial] = {}}, {initial}
	directions = directions or {"dpup", "dpdown", "dpleft", "dpright", "leftshoulder", "rightshoulder"}
	local function restore(tag)
		local key = tag == "remix-copy" and (tag .. ":" .. assert(find(host, tag)).parent.tag) or tag
		assert((gamepad or G).selectGamepadNode(host, key) and focus() == tag, "cannot restore " .. tag)
	end
	local index = 1
	while index <= #queue do
		local origin = queue[index]
		index = index + 1
		for _, direction in ipairs(directions) do
			restore(origin)
			press(direction)
			local nextTag = assert(focus(), description .. " lost focus")
			if not visited[nextTag] then
				local path = {table.unpack(visited[origin])}
				path[#path + 1] = direction
				visited[nextTag] = path
				queue[#queue + 1] = nextTag
			end
		end
	end
	local missing = {}
	for _, tag in ipairs(expected) do
		if not visited[tag] then missing[#missing + 1] = tag end
	end
	assert(#missing == 0, description .. " unreachable: " .. table.concat(missing, ", ") ..
		" (reached: " .. table.concat(queue, ", ") .. ")")
	record(description .. ": " .. table.concat(expected, ", "))
	return function(tag)
		restore(initial)
		for _, button in ipairs(assert(visited[tag], tag)) do press(button) end
		assert(focus() == tag, "could not replay the route to " .. tag)
		press("a")
	end
end

local function testPackage()
	local actions = {}
	local app = setmetatable({
		openFileDialog = function(_, folder, callback)
			actions[#actions + 1] = folder and "save" or "pick"
			callback(folder and "" or "fixture.zip")
		end,
		shareFile = function() actions[#actions + 1] = "share"; return true end,
		saveFileDialog = function() actions[#actions + 1] = "save"; return true end,
	}, {__index = function(_, key) return D.App[key] end})
	local packagePanel = loadWithMocks("Dev/Mobile/PackagePanel.lua", {
		Dora = setmetatable({App = app}, {__index = D}),
		["Dev.Mobile.Package"] = {
			inspectPackage = function() return {title = "Fixture", bytes = 1024} end,
			discardPackage = function() end,
			installPackage = function() return {id = "fixture"} end,
			exportPackage = function() return {path = "fixture.zip", bytes = 1024} end,
			exportPlayable = function(format, _, _, _, options)
				actions[#actions + 1] = format
				if format == "windows" then
					local source = options.chooseSource("windows")
					if not source then return end
					actions[#actions + 1] = source
				end
				return "playable.zip"
			end,
		},
	})
	local open = packagePanel.startPackagePanel
	local function add()
		local panel = open({mode = "add", onClosed = function() end, onNew = function()
			actions[#actions + 1] = "new"
		end, onImported = function(entry, play)
			assert(entry.id == "fixture")
			actions[#actions + 1] = play and "import-play" or "import"
		end})
		return panel, cover(panel, "Package add", {"mobile-package-new", "mobile-package-pick", "mobile-package-close"})
	end
	local panel, activate = add()
	activate("mobile-package-new")
	assert(not panel.parent and actions[#actions] == "new")
	for _, suffix in ipairs({"import", "import-play"}) do
		panel, activate = add()
		activate("mobile-package-pick")
		D.sleep(0.08)
		assert(actions[#actions] == "pick")
		activate = cover(panel, "Package preview", {"mobile-package-import", "mobile-package-import-play", "mobile-package-close"})
		activate("mobile-package-" .. suffix)
		assert(not panel.parent and actions[#actions] == suffix)
	end
	panel = open({mode = "share", entry = {title = "Fixture", workDir = "/fixture", fileName = "/fixture/init"}, onClosed = function() end})
	D.sleep(0.08)
	activate = cover(panel, "Package export", {"mobile-package-save", "mobile-package-windows",
		"mobile-package-html", "mobile-package-http", "mobile-package-close"})
	activate("mobile-package-save")
	assert(actions[#actions] == "save")
	activate("mobile-package-windows")
	D.sleep(0.08)
	activate = cover(panel, "Package template sources", {"mobile-template-AtomGit", "mobile-template-GitHub", "mobile-package-close"})
	activate("mobile-template-GitHub")
	D.sleep(0.08)
	assert(actions[#actions - 1] == "windows" and actions[#actions] == "GitHub")
	press("b")
	assert(panel.parent, "first B should return from completed export")
	for _, format in ipairs({"html", "http"}) do
		activate = cover(panel, "Package export after returning", {"mobile-package-" .. format})
		activate("mobile-package-" .. format)
		D.sleep(0.08)
		assert(actions[#actions] == format, "A did not invoke " .. format .. " export")
		press("b")
	end
	press("b")
	assert(not panel.parent, "B did not close package panel")
	app.platform = "Android"
	panel = open({mode = "share", entry = {title = "Fixture", workDir = "/fixture", fileName = "/fixture/init"}, onClosed = function() end})
	D.sleep(0.08)
	activate = cover(panel, "Android package actions (simulated)", {"mobile-package-share", "mobile-package-save",
		"mobile-package-windows", "mobile-package-apk", "mobile-package-html", "mobile-package-http",
		"mobile-package-close"})
	activate("mobile-package-share")
	assert(actions[#actions] == "share")
	activate("mobile-package-apk")
	D.sleep(0.08)
	assert(actions[#actions] == "android")
	press("b")
	press("b")
	assert(not panel.parent)
end

local function testUpdater()
	local state = {phase = "available", available = true, platform = D.App.platform, serial = 1,
		source = "GitHub", comparison = -1, canDownload = true, canIgnore = true,
		currentVersion = D.App.version, targetVersion = "fixture", message = "",
		releaseUrl = "https://offline.invalid/release"}
	local actions = {}
	local updater = loadWithMocks("Tools/SelfUpdater/GoPanel.lua", {
		Dora = setmetatable({App = setmetatable({
			openURL = function(_, url) actions[#actions + 1] = url end,
		}, {__index = function(_, key) return D.App[key] end})}, {__index = D}),
		["Tools.SelfUpdater.Service"] = {
			getState = function() return state end,
			checkForUpdates = function(source) actions[#actions + 1] = source or "check" end,
			downloadUpdate = function(platform) actions[#actions + 1] = platform or "download" end,
			installUpdate = function() actions[#actions + 1] = "install" end,
			discardPrepared = function() actions[#actions + 1] = "discard" end,
			ignoreUpdate = function() actions[#actions + 1] = "ignore"; return true end,
		},
	})
	local panel = updater.createGoUpdaterPanel(function() end):addTo(system)
	local activate = cover(panel, "Updater", {"engine-update-primary", "engine-update-secondary",
		"engine-update-source-atomgit", "engine-update-source-github", "engine-update-details",
		"engine-update-ignore", "engine-update-notes", "engine-update-close"})
	for _, item in ipairs({{"primary", "download"}, {"secondary", "check"},
		{"source-atomgit", "AtomGit"}, {"source-github", "GitHub"}, {"notes", state.releaseUrl}}) do
		activate("engine-update-" .. item[1])
		assert(actions[#actions] == item[2], "wrong updater action")
	end
	state.phase, state.prepared, state.serial = "ready", true, 2
	D.sleep(0.08)
	assert(not find(panel, "engine-update-source-github").touchEnabled)
	activate = cover(panel, "Updater ready", {"engine-update-primary", "engine-update-secondary", "engine-update-close"})
	activate("engine-update-primary")
	assert(actions[#actions] ~= "install", "installation skipped confirmation")
	activate("engine-update-primary")
	assert(actions[#actions] == "install", "A did not confirm installation")
	press("b")
	assert(not panel.parent, "B did not close updater")

	state.phase, state.prepared, state.comparison = "available", false, 0
	state.platform, state.windows, state.packagePlatform = "Windows", true, "windows-x64-msi"
	panel = updater.createGoUpdaterPanel(function() end):addTo(system)
	cover(panel, "Updater installation details", {"engine-update-details"})("engine-update-details")
	local viewport = assert(find(panel, "engine-update-scroll"))
	router():emit("Axis", 0, "righty", 1)
	D.sleep(0.35)
	router():emit("Axis", 0, "righty", 0)
	assert(viewport.offset.y > 0, "right stick did not scroll installation details")
	activate = cover(panel, "Updater Windows backend and repair actions (simulated)", {
		"engine-update-d3d12", "engine-update-opengl", "engine-update-repair"})
	local windowsPlatform = require("Tools.SelfUpdater.Manifest").windowsUpdatePlatform
	activate("engine-update-d3d12")
	assert(actions[#actions] == windowsPlatform("d3d12", true))
	activate("engine-update-opengl")
	assert(actions[#actions] == windowsPlatform("wgl", true))
	activate("engine-update-repair")
	assert(actions[#actions] == "download")
	press("b")
	assert(not panel.parent)
end

local function testModelSetup()
	local panel = require("Dev.Mobile.LLMSetup").startMobileLLMSetup({
		onSaved = function() error("must not save a real API key") end,
	})
	D.sleep(0.3)
	press("dpdown")
	assert(focus() == "mobile-llm-key", "D-pad down from provider must focus the API Key field")
	press("a")
	assert(find(panel, "mobile-llm-key").keyboardEnabled, "A did not attach IME to the API Key field")
	press("b")
	assert(panel.parent and not find(panel, "mobile-llm-key").keyboardEnabled, "B must dismiss the IME first")
	cover(panel, "Model setup", {"mobile-llm-provider", "mobile-llm-provider-prev", "mobile-llm-provider-next",
		"mobile-llm-key", "mobile-llm-paste", "mobile-llm-save", "mobile-llm-cancel"})
	press("b")
	D.sleep(0.2)
	assert(not panel.parent, "second B did not close model setup")
end

local function testModelManager()
	local rows = {{1, "Fixture one", "https://offline.invalid/v1", "one", 128000},
		{2, "Fixture two", "https://offline.invalid/v1", "two", 128000}}
	local updated, deleted, selected
	local db = {
		query = function(_, sql)
			assert(sql:find("select id, name", 1, true), sql)
			return rows
		end,
		exec = function(_, sql, values)
			if sql:find("update LLMConfig", 1, true) then updated = values[3] end
			if sql:find("delete from LLMConfig", 1, true) then
				deleted = values[1]
				table.remove(rows, 2)
			end
			return 1
		end,
	}
	local model = loadWithMocks("Dev/Mobile/LLMSetup.lua", {
		Dora = setmetatable({DB = db}, {__index = D}),
		["Agent.Config.LLMConfigMigration"] = {upgradeLLMConfig = function() end},
	})
	local panel = model.startMobileLLMManager({selectedId = 1, onSelected = function(id) selected = id end})
	D.sleep(0.3)
	local list = {"mobile-llm-config-1", "mobile-llm-config-2", "mobile-llm-detail-1", "mobile-llm-detail-2",
		"mobile-llm-manager-close", "mobile-llm-add"}
	local detail = {"mobile-llm-detail-key-edit", "mobile-llm-detail-delete", "mobile-llm-detail-back", "mobile-llm-detail-select"}
	cover(panel, "Model list", list)("mobile-llm-detail-2")
	cover(panel, "Model details", detail)("mobile-llm-detail-key-edit")
	local activate = cover(panel, "Model key editor", {"mobile-llm-detail-key-input", "mobile-llm-detail-key-paste",
		"mobile-llm-detail-key-cancel", "mobile-llm-detail-key-save"})
	activate("mobile-llm-detail-key-input")
	local input = find(panel, "mobile-llm-detail-key-input")
	assert(input.keyboardEnabled)
	input:emit("TextInput", "fixture-key")
	press("b")
	activate("mobile-llm-detail-key-save")
	assert(updated == 2, "A did not save the edited key")
	cover(panel, "Model details after editing", detail)("mobile-llm-detail-delete")
	cover(panel, "Model removal confirmation", {"mobile-llm-detail-delete-cancel", "mobile-llm-detail-delete-confirm"})("mobile-llm-detail-delete-confirm")
	assert(deleted == 2, "A did not confirm model removal")
	cover(panel, "Model list after removal", {"mobile-llm-config-1", "mobile-llm-detail-1",
		"mobile-llm-manager-close", "mobile-llm-add"})("mobile-llm-config-1")
	D.sleep(0.2)
	assert(selected == 1 and not panel.parent, "A did not select the model")
end

local function testFeed()
	local feed = require("Dev.Mobile.Feed")
	local project = {id = "fixture", title = "Fixture", kind = "local", installed = true,
		description = ("A long game description.\n"):rep(16), workDir = "/fixture", fileName = "/fixture/init"}
	local modeSwitches = 0
	local host = feed.startMobileFeed({
		getLocalEntries = function() return {project, {id = "second", title = "Second", kind = "local", workDir = "/second"}} end,
		getDiscoverEntries = function() return {} end,
		onPlay = function() end,
		onRemix = function() end,
		createProject = function() error("unexpected project creation") end,
		onSwitchMode = function() modeSwitches = modeSwitches + 1 end,
	})
	D.sleep(0.25)
	press("b")
	assert(modeSwitches == 0 and find(host, "mobile-feed-card-fixture"), "Back left the Feed")
	press("leftstick")
	for _, tag in ipairs({"mobile-feed-scene-toggle", "mobile-feed-settings"}) do
		assert(G.selectGamepadNode(host, tag) and focus() == tag)
		press("dpdown")
		assert(focus() ~= tag and focus() ~= "mobile-feed-create" and focus() ~= "mobile-feed-settings", "Down did not leave the header")
		assert(find(host, "mobile-feed-card-fixture"), "Down changed the selected project")
	end
	assert(G.selectGamepadNode(host, "mobile-feed-play"))
	press("dpdown")
	D.sleep(0.4)
	assert(find(host, "mobile-feed-card-second") and focus() == "mobile-feed-play", "Down at the bottom did not advance and retain focus")
	assert(G.selectGamepadNode(host, "mobile-feed-scene-toggle"))
	press("dpup")
	D.sleep(0.4)
	assert(find(host, "mobile-feed-card-fixture") and focus() == "mobile-feed-scene-toggle", "Up at the top did not go back and retain focus")
	record("Feed: vertical focus navigation and edge paging")
	router():emit("Axis", 0, "righttrigger", 1)
	router():emit("Axis", 0, "righttrigger", 0)
	D.sleep(0.4)
	assert(find(host, "mobile-feed-card-second"), "Right trigger did not advance the feed")
	router():emit("Axis", 0, "lefttrigger", 1)
	router():emit("Axis", 0, "lefttrigger", 0)
	D.sleep(0.4)
	assert(find(host, "mobile-feed-card-fixture"), "Left trigger did not restore the first card")
	press("rightstick")
	local viewport = assert(find(host, "mobile-feed-description-scroll"), "right stick did not expand the description")
	router():emit("Axis", 0, "righty", 0.8)
	D.sleep(0.20)
	router():emit("Axis", 0, "righty", 0)
	assert(viewport.offset.y > 0, "right stick did not scroll the description")
	press("rightstick")
	assert(not find(host, "mobile-feed-description-scroll"), "right stick did not collapse the description")
	record("Feed description: expand, scroll, collapse")
	local settingsCard = assert(find(host, "mobile-feed-cartridge"))
	press("back")
	assert(find(host, "mobile-feed-cartridge") == settingsCard, "Opening settings rebuilt the cartridge")
	cover(host, "Feed settings", {"mobile-agent-config", "mobile-feed-index-menu", "mobile-feed-import",
		"mobile-engine-update", "mobile-ui-mode-switch"})
	press("b")
	assert(find(host, "mobile-feed-cartridge") == settingsCard, "Closing settings rebuilt the cartridge")
	press("y")
	cover(host, "Feed create", {"mobile-project-create-input", "mobile-project-create-language-typescript",
		"mobile-project-create-language-lua", "mobile-project-create-submit", "mobile-project-create-cancel"})
	press("b")
	press("b")
	assert(modeSwitches == 0, "Back switched to Classic UI")
	press("back")
	assert(G.selectGamepadNode(host, "mobile-ui-mode-switch"))
	press("a")
	assert(modeSwitches == 1, "Exit Go mode did not switch to Classic UI")
	record("Feed: Back stays in Go mode, settings can exit it")
	host:removeFromParent(true)
end

local function testFeedManagement()
	local app = setmetatable({platform = "Linux"}, {__index = function(_, key) return D.App[key] end})
	local feed = loadWithMocks("Dev/Mobile/Feed.lua", {
		Dora = setmetatable({App = app}, {__index = D}),
	})
	local quit, deleted, fail = 0, 0, true
	local entries = {{id = "trash-fixture", title = "Test game", kind = "local",
		workDir = "/fixture", fileName = "/fixture/init"}}
	local function open()
		return feed.startMobileFeed({
			getLocalEntries = function() return entries end, getDiscoverEntries = function() return {} end,
			onPlay = function() end, onRemix = function() end,
			onShutdown = function() quit = quit + 1 end,
			deleteProject = function(entry)
				assert(entry.id == "trash-fixture")
				deleted = deleted + 1
				if fail then return false end
				entries = {}
				return true
			end,
		})
	end
	for _, platform in ipairs({"Linux", "Windows", "macOS", "Android", "iOS", "Emscripten"}) do
		app.platform = platform
		local host = open()
		D.sleep(0.05)
		press("back")
		local item = find(host, "mobile-engine-shutdown")
		local desktop = platform == "Linux" or platform == "Windows" or platform == "macOS"
		assert((item ~= nil) == desktop, platform)
		if platform == "Linux" then
			assert(G.selectGamepadNode(host, "mobile-engine-shutdown"))
			press("a")
			assert(quit == 1)
			assert(G.selectGamepadNode(host, "mobile-feed-manage"))
			press("a")
			assert(G.selectGamepadNode(host, "mobile-feed-delete"))
			press("a")
			assert(focus() == "mobile-feed-delete-cancel", "Cancel must have initial focus")
			press("b")
			assert(find(host, "mobile-feed-management-menu") and not find(host, "mobile-feed-delete-confirmation"))
			assert(focus() == "mobile-feed-delete" and deleted == 0)
			press("a")
			assert(focus() == "mobile-feed-delete-cancel")
			press("dpright")
			assert(focus() == "mobile-feed-delete-accept")
			press("a")
			assert(deleted == 1 and find(host, "mobile-feed-delete-confirmation"))
			fail = false
			press("a")
			assert(deleted == 2 and not find(host, "mobile-feed-delete-confirmation")
				and not find(host, "mobile-feed-card-trash-fixture"))
		end
		host:removeFromParent(true)
		D.sleep(0.05)
	end
	record("Feed management: desktop-only shutdown and controller delete/cancel/retry")
end

local function testWebIDE()
	local approved
	local pending
	local feedModule = loadWithMocks("Dev/Mobile/Gamepad.lua", {})
	local launcher = loadWithMocks("Dev/Mobile/Feed.lua", {["Dev.Mobile.Gamepad"] = feedModule})
	local feed = launcher.startMobileFeed({
		getLocalEntries = function() return {{id = "web-ide-feed", title = "Fixture", kind = "local"}} end,
		getDiscoverEntries = function() return {} end,
		onPlay = function() end, onRemix = function() end,
	})
	D.sleep(0.05)
	press("leftstick")
	assert(feedModule.selectGamepadNode(feed, "mobile-feed-settings") and focus() == "mobile-feed-settings")
	local feedRouter = router()
	local frameModule = loadWithMocks("Dev/Mobile/Gamepad.lua", {})
	assert(frameModule ~= feedModule, "Expected a separate controller module generation")
	local webIDE = loadWithMocks("Dev/Mobile/WebIDEPanel.lua", {["Dev.Mobile.Gamepad"] = frameModule})
	local panel = webIDE.startMobileWebIDE({
		getState = function()
			return {url = "http://127.0.0.1:8866", pin = "123456", expiresIn = 30, pending = pending}
		end,
		approve = function(sessionId)
			approved = sessionId
			pending.approved = true
			return true
		end,
	})
	local panelRouter = router()
	assert(panelRouter ~= feedRouter and panelRouter.order > panel.order)
	-- Native controller events are broadcast to the background router too.
	local function broadcast(button)
		for _, control in ipairs({feedRouter, panelRouter}) do
			control:emit("ButtonDown", 0, button)
			control:emit("ButtonUp", 0, button)
		end
		D.sleep(0.05)
	end
	broadcast("leftstick")
	broadcast("dpdown")
	assert(focus() and focus():match("^mobile%-web%-ide%-"), "Web IDE did not own focus")
	local backgroundFocus
	feedRouter:eachChild(function(child)
		if child.visible then backgroundFocus = child.tag:match("^mobile%-gamepad%-focus:(.+)$") or backgroundFocus end
		return false
	end)
	assert(not backgroundFocus, "Feed kept a second focus ring behind the Web IDE: " .. tostring(backgroundFocus))
	cover(panel, "Web IDE pairing", {"mobile-web-ide-close", "mobile-web-ide-copy", "mobile-web-ide-open"}, nil, frameModule)
	assert(router().order > panel.order, "Web IDE focus ring is behind the panel")
	pending = {sessionId = "fixture", confirmCode = "1234", expiresAt = os.time() + 60}
	D.sleep(0.2)
	cover(panel, "Web IDE approval", {"mobile-web-ide-close", "mobile-web-ide-approve"}, nil, frameModule)("mobile-web-ide-approve")
	assert(approved == "fixture", "A did not approve the focused connection")
	press("b")
	assert(not panel.parent, "B did not close Web IDE")
	assert(focus() == "mobile-feed-settings", "Feed focus changed while the Web IDE was open")
	record("Web IDE: exclusive focus and Feed focus restoration")
	feed:removeFromParent(true)
end

local function testRemix()
	local clipboard
	local transcript = loadWithMocks("Dev/Mobile/RemixTranscript.lua", {
		Dora = setmetatable({App = setmetatable({
			setClipboardText = function(_, text) clipboard = text end,
		}, {__index = function(_, key) return D.App[key] end})}, {__index = D}),
	})
	local remix = loadWithMocks("Dev/Mobile/Remix.lua", {["Dev.Mobile.RemixTranscript"] = transcript})
	local session = {id = 1, kind = "main", status = "IDLE", workMode = "code"}
	local detail = {success = true, session = session, messages = {}, steps = {}, relatedSessions = {}}
	local replies, sent, stopped, continued
	local config = {success = true, id = 1, config = {url = "https://offline.invalid/v1",
		apiKey = "fixture", model = "fixture", contextWindow = 8192, maxTokens = 100}}
	local host = remix.startMobileRemix({
		entry = {id = "fixture", title = "Fixture"},
		onPlay = function() end,
		onBack = function() end,
		services = {
			createSession = function() return {success = true, session = session} end,
			getSession = function() return detail end,
			setWorkMode = function(_, mode) session.workMode = mode; return {success = true} end,
			sendPrompt = function(_, text)
				sent = text
				session.status, session.currentTaskId, session.currentTaskStatus = "RUNNING", 1, "RUNNING"
				return {success = true}
			end,
			respondQuestionnaire = function(_, _, answers)
				replies = answers
				detail.pendingQuestionnaire = nil
				return {success = true}
			end,
			stopSessionTask = function() stopped = true; return {success = true} end,
			continuePrompt = function() continued = true; return {success = true} end,
			getActiveLLMConfig = function() return config end,
			getLLMConfig = function() return config end,
			getLLMConfigSummaries = function() return {{id = 1, name = "Fixture"}} end,
		},
	})
	D.sleep(0.3)
	local activate = cover(host, "Remix composer", {"remix-back", "remix-title-edit", "remix-mode-code", "remix-mode-plan",
		"remix-input", "remix-model-config", "remix-send", "remix-tool-files", "remix-tool-changes",
		"remix-tool-logs", "remix-tool-settings"})
	for _, tab in ipairs({"files", "changes", "logs", "settings"}) do
		activate("remix-tool-" .. tab)
		local panel = assert(find(system, "go-workspace-panel"), "could not open workspace " .. tab)
		press("b")
		D.sleep(0.25)
		assert(not panel.parent, "could not leave workspace " .. tab)
	end
	activate("remix-title-edit")
	cover(host, "Remix title editor", {"remix-title-input", "remix-title-confirm", "remix-title-cancel"})("remix-title-cancel")
	activate = cover(host, "Remix composer after renaming", {"remix-mode-plan", "remix-input", "remix-send"})
	activate("remix-mode-plan")
	assert(session.workMode == "plan")
	activate("remix-input")
	assert(find(host, "remix-input").keyboardEnabled)
	find(host, "remix-input"):emit("TextInput", "fixture prompt")
	activate("remix-send")
	assert(sent == "fixture prompt")
	D.sleep(0.4)
	cover(host, "Remix running", {"remix-stop"})("remix-stop")
	assert(stopped)
	session.status, session.currentTaskStatus = "WAITING_USER", "WAITING_USER"
	detail.pendingQuestionnaire = {id = 1, schema = {title = "Fixture questions", questions = {
		{id = "choice", type = "single_choice", required = true, prompt = "Choose one", options = {
			{id = "first", label = "First"}, {id = "second", label = "Second"},
		}},
		{id = "text", type = "text", required = false, prompt = "Add an optional note"},
	}}}
	D.sleep(0.4)
	activate = cover(host, "Remix questionnaire choice", {"remix-question-choice-option-first",
		"remix-question-choice-option-second", "remix-question-submit"})
	activate("remix-question-choice-option-second")
	activate("remix-question-submit")
	activate = cover(host, "Remix questionnaire text", {"remix-question-input",
		"remix-question-back", "remix-question-skip", "remix-question-submit"})
	activate("remix-question-input")
	assert(find(host, "remix-question-input").keyboardEnabled)
	press("b")
	assert(find(host, "remix-question-input") and not find(host, "remix-question-input").keyboardEnabled)
	activate("remix-question-skip")
	assert(replies and #replies == 2 and replies[2].status == "skipped")
	session.status, session.currentTaskStatus = "IDLE", "STOPPED"
	detail.hasActivePlan = true
	detail.messages[1] = {id = 1, role = "assistant", content = "Fixture plan"}
	D.sleep(0.4)
	activate = cover(host, "Remix transcript actions", {"remix-copy", "remix-action-continue", "remix-action-start-development"})
	activate("remix-copy")
	assert(clipboard == "Fixture plan")
	activate("remix-action-continue")
	assert(continued)
	activate("remix-action-start-development")
	assert(session.workMode == "code" and sent:find("PLAN.md", 1, true))
	host:removeFromParent(true)
end

D.thread(function()
	D.Content:save(report, json.encode({status = "running"}))
	local webIDEEnabled = D.App.webIDEEnabled
	D.App.webIDEEnabled = false
	local existing = {}
	local previousSize = D.App.winSize
	system:eachChild(function(node)
		existing[node] = node.visible
		node.visible = false
		return false
	end)
	local ok, err = xpcall(function()
		for _ = 1, 30 do
			if D.HttpServer.wsConnectionCount == 0 then break end
			D.sleep(0.1)
		end
		assert(D.HttpServer.wsConnectionCount == 0, "disconnect the Web IDE before testing")
		D.App.winSize = D.Size(1000, 820)
		D.sleep(0.25)
		testPackage()
		testUpdater()
		testModelSetup()
		testModelManager()
		testFeed()
		testFeedManagement()
		testWebIDE()
		testRemix()
	end, debug.traceback)
	D.App.winSize = previousSize
	local fixtures = {}
	system:eachChild(function(node)
		if existing[node] == nil then fixtures[#fixtures + 1] = node end
		return false
	end)
	for _, node in ipairs(fixtures) do if node.parent then node:removeFromParent(true) end end
	for node, visible in pairs(existing) do if node.parent then node.visible = visible end end
	D.Content:save(report, json.encode({status = ok and "passed" or "failed", checks = checks, error = ok and "" or err}))
	D.App.webIDEEnabled = webIDEEnabled
end)
