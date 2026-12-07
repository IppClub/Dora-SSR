-- Native Remix/workspace navigation with an isolated project and an offline session.
local D = require("Dora")
local json = require("json")
local Remix = require("Dev/Mobile/Remix")
local Checkpoint = require("Agent.Tool.Checkpoint")
local buildWorkspaceDiff = require("Dev.Mobile.WorkspaceDiff").buildWorkspaceDiff
-- Compiled runtime screens share the controller registry under the dotted module name.
local gamepad = require("Dev.Mobile.Gamepad")
local find = gamepad.findGamepadNode
local out = D.Path(D.Content.writablePath, "go-ui-workspace")
D.Content:mkdir(out)
local report = D.Path(out, "results.json")
local startedAt = os.time()
D.Content:save(report, json.encode({status = "running", startedAt = startedAt}))
local checks = {}
local function check(value, message)
	assert(value, message)
	checks[#checks + 1] = message
end

local function button(name)
	local controls = {}
	D.Director.systemUI:eachChild(function(node)
		if node.tag == "mobile-gamepad" then controls[#controls + 1] = node end
		return false
	end)
	for _, control in ipairs(controls) do
		control:emit("ButtonDown", 0, name)
		control:emit("ButtonUp", 0, name)
	end
	D.sleep(0.1)
end

local function selectAndActivate(host, tag)
	assert(find(host, tag), "missing " .. tag)
	assert(gamepad.selectGamepadNode(host, tag))
	button("a")
end

local function checkVerticalScroll(panel, name)
	local scroll = assert(find(panel, "workspace-scroll"))
	scroll.offset = D.Vec2.zero
	local top = scroll.offset.y
	scroll:emit("TapBegan", {})
	scroll:emit("TapMoved", {delta = D.Vec2(90, 0)})
	local right = scroll.offset.x
	scroll:emit("TapMoved", {delta = D.Vec2(-180, 0)})
	check(right == 0 and scroll.offset.x == 0 and math.abs(scroll.offset.y - top) < 0.01, name .. " ignores horizontal drags")
	scroll:emit("TapMoved", {delta = D.Vec2(75, 72)})
	check(scroll.offset.x == 0 and scroll.offset.y > 0, name .. " scrolls vertically during a diagonal drag")
	scroll:emit("TapEnded")
	local bottom = scroll.viewSize.height - scroll.area.height
	for _, edge in ipairs({{offset = 0, delta = -72, label = "top"}, {offset = bottom, delta = 72, label = "bottom"}}) do
		scroll.offset = D.Vec2(0, edge.offset)
		scroll:emit("TapBegan", {})
		scroll:emit("TapMoved", {delta = D.Vec2(75, edge.delta)})
		check(scroll.offset.x == 0 and (scroll.offset.y - edge.offset) * edge.delta > 0,
			name .. " stretches past the " .. edge.label .. " only vertically")
		scroll:emit("TapEnded")
		D.sleep(0.35)
		check(scroll.offset.x == 0 and math.abs(scroll.offset.y - edge.offset) < 0.01,
			name .. " springs back to the " .. edge.label)
	end
	scroll.offset = D.Vec2.zero
end

-- The returned Remix captures the inert recorder. Restore the shared loader
-- immediately so other screens and fixtures continue to use their native modules.
local function remixWithFixtureRecorder(scenario)
	local names = {"Dev.Mobile.Remix", "Dev.Mobile.RemixVoice", "dora.remix_voice"}
	local previous = {}
	for _, name in ipairs(names) do previous[name] = package.loaded[name] end
	package.loaded[names[1]] = nil
	package.loaded[names[2]] = nil
	package.loaded[names[3]] = {
		start = function() scenario.voiceStarts = scenario.voiceStarts + 1; return {} end,
		poll = function() return "recording" end,
		transcribe = function() error("unexpected fixture transcription") end,
		cancel = function() scenario.voiceCancels = scenario.voiceCancels + 1 end,
	}
	local ok, module = pcall(require, names[1])
	for _, name in ipairs(names) do package.loaded[name] = previous[name] end
	assert(ok, module)
	return module
end

local function services(root, scenario)
	local session = {id = 91, title = "Workspace", projectRoot = root, kind = "main",
		rootSessionId = 91, memoryScope = "", workMode = "code", status = "DONE", updatedAt = 0, createdAt = 0}
	local detail = {success = true, session = session, relatedSessions = {}, messages = {{id = 17, role = "user", content = "Fixture conversation"}},
		steps = {}, checkpoints = {}, hasActivePlan = false}
	local function config()
		return {success = true, id = 91, config = {model = scenario.voice and "deepseek-flash" or "offline",
			url = scenario.voice and "https://api.deepseek.com/v1/chat/completions" or "https://offline.invalid/v1/chat/completions",
			apiKey = "fixture-only",
			contextWindow = 8192, temperature = 0, maxTokens = 100, supportsFunctionCalling = true}}
	end
	return {
		createSession = function() scenario.sessions = scenario.sessions + 1; return {success = true, session = session} end,
		getSession = function()
			session.currentTaskId = scenario.taskId
			return detail
		end,
		getActiveLLMConfig = config, getLLMConfig = config,
		getLLMConfigSummaries = function() return {{id = 91, name = "Offline", model = "offline"}} end,
	}
end

D.thread(function()
	local host, panel, scrollFixture
	local closed = 0
	local ok, err = xpcall(function()
		local before, after = {}, {}
		for i = 1, 24 do
			before[i] = "original " .. i .. "\n"
			after[i] = i == 5 and "replacement\n" or before[i]
		end
		table.insert(after, 20, "inserted\n")
		local hunks = assert(buildWorkspaceDiff(table.concat(before), table.concat(after)))
		check(#hunks == 2 and hunks[1].oldStart == 2 and hunks[1].oldCount == 7
			and hunks[2].oldStart == 17 and hunks[2].newCount == 7, "distant changes have separate hunks with three lines of context")
		check(hunks[1].lines[4].kind == "delete" and hunks[1].lines[4].text == "original 5\n"
			and hunks[1].lines[5].kind == "add" and hunks[1].lines[5].text == "replacement\n"
			and hunks[2].lines[4].kind == "add" and hunks[2].lines[5].kind == "context",
			"replacements and insertions label only the changed lines")
		local deletion = buildWorkspaceDiff("first\nlast\n", "first\n")
		local noNewline = buildWorkspaceDiff("first\nlast\n", "first\nlast")
		check(deletion[1].lines[2].kind == "delete" and noNewline[1].lines[3].text == "last"
			and #buildWorkspaceDiff("same\n", "same\n") == 0, "deleted lines and final newline changes remain visible")
		local root = D.Path(out, "fixture")
		D.Content:mkdir(root)
		local entryFile = D.Path(root, "init")
		if D.Content:exist(entryFile .. ".lua") then assert(D.Content:remove(entryFile .. ".lua")) end
		assert(D.Content:save(entryFile .. ".ts", "export const score = 1;"))
		local notes = D.Path(root, "notes.txt")
		assert(D.Content:save(notes, "base"))
		local scenario = {voice = true, sessions = 0, previews = 0, voiceStarts = 0, voiceCancels = 0}
		local remixOptions = {
			entry = {id = "workspace-fixture", kind = "local", title = "Workspace", fileName = entryFile, workDir = root, needsBuild = true},
			services = services(root, scenario),
			onBack = function() closed = closed + 1 end,
			onPlay = function(entry)
				assert(entry.fileName == entryFile and not host.visible)
				scenario.previews = scenario.previews + 1
			end,
		}
		host = Remix.startMobileRemix(remixOptions)
		D.sleep(0.25)
		local pendingPlay = assert(find(host, "remix-play"))
		check(not pendingPlay.touchEnabled and find(host, "remix-error"), "unbuilt project shows a build hint and disables preview")
		pendingPlay:emit("Tapped")
		check(host.visible and scenario.previews == 0, "activating an unbuilt entry keeps Remix visible")
		assert(D.Content:save(entryFile .. ".lua", "return {score = 1}"))
		host:emit("ResumeLocalUI")
		check(find(host, "remix-play").touchEnabled, "the same Remix session can play once the entry has been built")
		local voiceAvailable, recorder = pcall(require, "dora.remix_voice")
		local voice = find(host, "remix-voice")
		if voiceAvailable and type(recorder.start) == "function" then
			check(voice and voice.touchEnabled, "official DeepSeek configuration enables voice input")
		else
			check(not voice, "voice control remains hidden without native recorder support")
		end
		host:removeFromParent(true)
		scenario.sessions = 0
		host = remixWithFixtureRecorder(scenario).startMobileRemix(remixOptions)
		voice = find(host, "remix-voice")
		check(voice and voice.touchEnabled, "official DeepSeek configuration enables voice input with fixture recorder")
		voice:emit("Tapped")
		D.sleep(0.1)
		local play = assert(find(host, "remix-play"))
		check(scenario.voiceStarts == 1 and not play.touchEnabled, "GO is disabled while voice input is active")
		play:emit("Tapped")
		check(scenario.previews == 0 and host.visible, "a queued activation cannot preview during voice input")
		assert(find(host, "remix-voice-cancel")):emit("Tapped")
		check(scenario.voiceCancels == 1 and find(host, "remix-play").touchEnabled, "canceling voice input enables preview again")
		scenario.voice = false
		host:emit("ResumeLocalUI")
		check(not find(host, "remix-voice"), "unsupported provider hides voice input")
		local prompt = find(host, "remix-input")
		selectAndActivate(host, "remix-input")
		prompt:emit("TextInput", "preview draft")
		check(find(host, "message-17"), "conversation is visible before preview")
		selectAndActivate(host, "remix-play")
		check(scenario.previews == 1 and not host.visible, "GO opens the selected project preview")
		host.visible = true
		host:emit("ResumePreview")
		local resumed = find(find(host, "remix-input"), "remix-input-text")
		check(scenario.sessions == 1 and find(host, "message-17") and resumed and resumed.text == "preview draft",
			"returning from preview retains the session, conversation and unsent draft")
		local function open(tab)
			selectAndActivate(host, "remix-tool-" .. tab)
			panel = D.Director.systemUI:getChildByTag("go-workspace-panel")
			assert(panel, "workspace failed to open from " .. tab)
		end
		open("files")
		selectAndActivate(panel, "workspace-file-notes.txt")
		local editor = find(panel, "workspace-editor")
		check(editor, "controller opens a project file from Remix")
		editor:emit("KeyDown", "End")
		editor:emit("TextInput", "-draft")
		button("b")
		check(find(panel, "workspace-file-notes.txt"), "controller Back returns from editor to files")
		button("b")
		D.sleep(0.25)
		check(not panel.parent and host.visible and closed == 0, "closing workspace returns control to Remix")
		open("settings")
		if D.App.platform ~= "Web" then
			local export = find(panel, "workspace-setting-2")
			check(export and export.touchEnabled, "ready local project exposes export in settings")
		end
		button("b")
		D.sleep(0.25)
		open("files")
		selectAndActivate(panel, "workspace-file-notes.txt")
		local label = find(find(panel, "workspace-editor"), "remix-input-text")
		check(label and label.text == "base-draft", "unsaved text survives closing and reopening workspace")
		check(D.Content:load(notes) == "base", "navigation leaves the saved file intact")
		local declarations = D.Path(root, "types.d.ts")
		local declaration = "declare const score: number;\n" .. ("// A long change that wraps in the workspace panel.\n"):rep(36)
		assert(D.Content:save(declarations, ""))
		selectAndActivate(panel, "workspace-editor-back")
		selectAndActivate(panel, "workspace-file-types.d.ts")
		find(panel, "workspace-editor"):emit("TextInput", declaration)
		selectAndActivate(panel, "workspace-save")
		check(D.Content:load(declarations) == declaration, "saving a TypeScript declaration writes the edit")
		selectAndActivate(panel, "workspace-close")
		D.sleep(0.25)
		if D.App.platform ~= "Web" then
			open("settings")
			check(find(panel, "workspace-setting-2"), "saving a declaration keeps project export available")
			selectAndActivate(panel, "workspace-close")
			D.sleep(0.25)
		end
		selectAndActivate(host, "remix-play")
		check(scenario.previews == 2 and not host.visible, "saving a declaration keeps the project playable")
		host.visible = true
		host:emit("ResumePreview")
		open("changes")
		check(find(panel, "workspace-change-file-types.d.ts") and not find(panel, "workspace-change-diff-types.d.ts"),
			"change previews start collapsed")
		selectAndActivate(panel, "workspace-change-file-types.d.ts")
		local diff = assert(find(panel, "workspace-change-diff-types.d.ts"))
		check(find(diff, "workspace-diff-hunk") and find(diff, "workspace-diff-add") and not find(diff, "workspace-diff-delete"),
			"opening a newly written file displays added lines without deletion rows")
		checkVerticalScroll(panel, "Changes list")
		selectAndActivate(panel, "workspace-rollback")
		assert(D.Content:save(declarations, "declare const external: number;"))
		selectAndActivate(panel, "workspace-rollback-confirm")
		check(D.Content:load(declarations) == "declare const external: number;", "rollback preserves edits made after reviewing the change")
		assert(D.Content:save(declarations, declaration))
		selectAndActivate(panel, "workspace-rollback")
		selectAndActivate(panel, "workspace-rollback-confirm")
		check(D.Content:load(declarations) == "" and not find(panel, "workspace-rollback"), "confirmed rollback restores the file and consumes the checkpoint")
		button("b")
		D.sleep(0.25)

		local task = Checkpoint.createTask("Workspace change list fixture")
		assert(task.success, task.message)
		local changes = {{path = "notes.txt", op = "write", content = "edited note"}}
		for i = 1, 18 do
			changes[#changes + 1] = {path = string.format("review-%02d.txt", i), op = "write", content = "review fixture"}
		end
		local applied = Checkpoint.applyFileChanges(task.taskId, root, changes)
		assert(applied.success, applied.message)
		scenario.taskId = task.taskId
		D.sleep(0.35)
		open("changes")
		selectAndActivate(panel, "workspace-change-file-notes.txt")
		check(find(panel, "workspace-change-diff-notes.txt") and not find(panel, "workspace-change-diff-review-01.txt"),
			"expanding one file leaves the other files collapsed")
		local changeScroll = assert(find(panel, "workspace-scroll"))
		changeScroll.offset = D.Vec2(0, 80)
		assert(find(panel, "workspace-change-file-review-03.txt")):emit("Tapped")
		check(find(panel, "workspace-change-diff-notes.txt") and find(panel, "workspace-change-diff-review-03.txt")
			and math.abs(changeScroll.offset.y - 80) < 0.01, "tapping another file preserves open sections and scroll position")
		selectAndActivate(panel, "workspace-change-file-review-03.txt")
		check(find(panel, "workspace-change-diff-notes.txt") and not find(panel, "workspace-change-diff-review-03.txt"),
			"controller collapses only the selected file")
		button("b")
		D.sleep(0.25)
		open("changes")
		check(not find(panel, "workspace-change-diff-notes.txt"), "reopening the changes panel starts collapsed again")
		selectAndActivate(panel, "workspace-rollback")
		selectAndActivate(panel, "workspace-rollback-confirm")
		check(D.Content:load(notes) == "base" and not D.Content:exist(D.Path(root, "review-03.txt")),
			"rollback includes files whose previews were never expanded")
		scenario.taskId = nil
		button("b")
		D.sleep(0.25)
		scrollFixture = D.Path(root, "scroll-fixtures")
		D.Content:mkdir(scrollFixture)
		local longFile = ("long filename "):rep(16) .. "notes.txt"
		assert(D.Content:save(D.Path(scrollFixture, longFile), "long filename fixture"))
		for i = 1, 18 do
			assert(D.Content:save(D.Path(scrollFixture, "scroll-fixture-" .. i .. ".txt"), "fixture"))
		end
		open("files")
		local row = assert(find(panel, "workspace-file-scroll-fixtures/" .. longFile))
		local filename
		row:eachChild(function(child) filename = child; return true end)
		check(filename and row.height > 40 and row.height >= filename.height + 12, "wrapped file name fits its expanded row")
		checkVerticalScroll(panel, "File list")
		button("b")
		D.sleep(0.25)
		for i = 1, 30 do D.Log("Info", "Workspace scroll fixture " .. i .. (" long log text"):rep(15)) end
		open("logs")
		checkVerticalScroll(panel, "Log list")
	end, debug.traceback)
	if panel and panel.parent then panel:removeFromParent(true) end
	if host and host.parent then host:removeFromParent(true) end
	if scrollFixture then D.Content:remove(scrollFixture) end
	D.Content:save(report, json.encode({status = ok and "passed" or "failed", checks = checks,
		startedAt = startedAt, finishedAt = os.time(), error = ok and "" or tostring(err)}))
	print("Go workspace check " .. tostring(ok) .. " " .. #checks .. " checks")
	if not ok then print(err) end
end)
