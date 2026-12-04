-- Run with this repository's Assets. No network requests or game processes are started.
local D = require("Dora")
local json = require("json")
local Feed = require("Dev/Mobile/Feed")
local find = require("Dev/Mobile/Gamepad").findGamepadNode
local ProjectIndex = require("Dev/Mobile/ProjectIndex").ProjectIndex
local toNode = require("DoraX").toNode
local groupFeedProjects = require("Dev/Mobile/FeedModel").groupFeedProjects
local out = D.Path(D.Content.writablePath, "go-ui-feed")
D.Content:mkdir(out)
local reportPath = D.Path(out, "results.json")
D.Content:save(reportPath, json.encode({status = "running", startedAt = os.time()}))

local checks = {}
local function check(value, description)
	assert(value, description)
	checks[#checks + 1] = description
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
	D.sleep(0.08)
end

local function tap(host, tag)
	local node = assert(find(host, tag), "missing " .. tag)
	node:emit("Tapped")
	D.sleep(0.08)
end

D.thread(function()
	local feed, largeIndex
	local startedAt = os.time()
	local ok, err = xpcall(function()
		local localItem = {id = "local", title = "Local fixture", description = "Upstream sync fixture",
			kind = "local", fileName = "local.lua", workDir = "local", resource = {id = "local"}}
		local remote = {id = "remote", title = "Remote fixture", description = "Download fixture",
			kind = "discover", resource = {id = "remote"}}
		local catalogRequests, prepareCalls, syncCalls, plays = {}, {}, {}, {}
		local catalogEntries = {remote}
		for _, title in ipairs({"木工坊", "9号作品", "Moon", "迷宫", "飛行挑战", "🎮游戏", "㐀扩展"}) do
			catalogEntries[#catalogEntries + 1] = {id = title, title = title, kind = "discover"}
		end
		local deferRefresh, finishRefresh = false, nil
		local draft, createDraft
		local attemptedNames = {}
		local dirtyPath
		feed = Feed.startMobileFeed({
			getLocalEntries = function(dirty) if dirty then dirtyPath = dirty end; return {localItem} end,
			getDiscoverEntries = function() return catalogEntries end,
			syncDiscover = function(progress, done, force)
				catalogRequests[#catalogRequests + 1] = force
				progress("Fixture catalog update")
				if deferRefresh then finishRefresh = done else done(true) end
			end,
			prepare = function(entry, repair, progress, done, canceled)
				prepareCalls[#prepareCalls + 1] = {entry = entry, repair = repair, done = done, canceled = canceled}
				progress(0.25, "Fixture archive transfer", 1536)
			end,
			sync = function(entry, force, progress, done)
				syncCalls[#syncCalls + 1] = {entry = entry, force = force}
				progress(0.5, "Fixture upstream transfer", 1024)
				if force then done(true, {workDir = "local"})
				else done(false, nil, "Fixture local edits", true) end
			end,
			onPlay = function(entry) plays[#plays + 1] = entry end,
			onRemix = function(entry, create)
				assert(create, "unexpected Remix activation")
				draft, createDraft = entry, create
			end,
			createProject = function(name, language)
				attemptedNames[#attemptedNames + 1] = name
				assert(language == "typescript", "draft language changed")
				if name == "Existing" then return {success = false, error = "target-existed"} end
				return {success = true, entry = {id = name, title = name, workDir = name, kind = "local"}}
			end,
		})
		D.sleep(0.15)
		check(#catalogRequests == 1 and catalogRequests[1] == false, "feed starts with a non-forced catalog refresh")

		button("dpleft")
		button("dpleft")
		button("a")
		check(find(feed, "mobile-feed-management-menu"), "A opens the focused Manage action")
		tap(feed, "mobile-feed-sync")
		local requested = syncCalls[1]
		assert(#syncCalls == 1 and requested.force == false and requested.entry.id == localItem.id and requested.entry.workDir == localItem.workDir,
			string.format("normal sync expected: calls=%d, force=%s, entry=%s, connections=%d",
				#syncCalls, tostring(requested and requested.force),
				tostring(requested and requested.entry and requested.entry.id), D.HttpServer.wsConnectionCount))
		check(true, "management requests a normal upstream sync")
		check(find(feed, "mobile-feed-sync-confirmation"), "diverged sync opens confirmation")
		button("b")
		check(not find(feed, "mobile-feed-sync-confirmation") and #syncCalls == 1, "B keeps local files after diverged sync")
		tap(feed, "mobile-feed-manage")
		tap(feed, "mobile-feed-sync")
		tap(feed, "mobile-feed-sync-force")
		check(#syncCalls == 3 and syncCalls[3].force == true and dirtyPath == "local", "force confirmation syncs and reloads the changed project")

		tap(feed, "mobile-feed-create")
		assert(find(feed, "mobile-project-create-input")):emit("TextInput", "Existing")
		tap(feed, "mobile-project-create-submit")
		check(draft and createDraft and #attemptedNames == 0, "opening a draft defers its creation")
		check(createDraft().error == "target-existed", "the original draft name collides")
		draft.title = "Renamed"
		local retried = createDraft()
		check(retried.success and retried.entry.workDir == "Renamed" and #attemptedNames == 2
			and attemptedNames[1] == "Existing" and attemptedNames[2] == "Renamed",
			"retrying a renamed draft uses the new directory name")

		button("leftshoulder")
		check(find(feed, "mobile-feed-card-remote"), "left shoulder opens Discover")
		button("start")
		D.sleep(0.12)
		check(find(feed, "mobile-project-index-container"), "Start opens Discover index")
		check(find(feed, "mobile-project-index-group-F") and find(feed, "mobile-project-index-group-M")
			and find(feed, "mobile-project-index-group-#"), "the project index groups Chinese titles by their pinyin initial")
		local rowTitles = {}
		for index = 0, #catalogEntries - 1 do
			local row = assert(find(feed, "mobile-project-index-entry-" .. index))
			row:eachChild(function(child)
				if D.tolua.type(child) ~= "Label" then return false end
				rowTitles[#rowTitles + 1] = child.text
				return true
			end)
		end
		check(table.concat(rowTitles, "|") == "飛行挑战|迷宫|Moon|木工坊|Remote fixture|9号作品|㐀扩展|🎮游戏",
			"the project index mixes English and full pinyin in order and keeps Other last")
		button("x")
		check(#catalogRequests == 2 and catalogRequests[2] == true, "X forces catalog refresh from Discover index")
		D.sleep(0.15)
		button("b")
		check(not find(feed, "mobile-project-index-container") and find(feed, "mobile-feed-card-remote"), "B closes index and keeps Discover selection")

		tap(feed, "mobile-feed-play")
		D.sleep(0.9)
		check(#prepareCalls == 1 and prepareCalls[1].repair == false and prepareCalls[1].entry.id == remote.id, "Play starts a normal install")
		local percent = assert(find(feed, "mobile-feed-download-percent"))
		check(percent.text:find("25%%") and percent.text:find("1%.5 KiB"), "download shows percent and bytes")
		button("b")
		check(prepareCalls[1].canceled(), "B signals cancellation while transfer is active")
		prepareCalls[1].done(false, nil, "Fixture canceled", true)
		check(#plays == 0 and not find(feed, "mobile-feed-download"), "canceled installation returns to the card")
		tap(feed, "mobile-feed-play")
		D.sleep(0.9)
		check(#prepareCalls == 2 and prepareCalls[2].repair and not prepareCalls[2].canceled(), "repair retry starts with a fresh cancellation state")
		prepareCalls[2].done(true, {workDir = "remote", fileName = "remote.lua"})
		check(#plays == 1 and plays[1].fileName == "remote.lua", "successful retry hands off the installed entry")

		deferRefresh = true
		button("start")
		button("x")
		assert(finishRefresh, "refresh was not requested")
		button("b")
		tap(feed, "mobile-feed-play")
		catalogEntries = {{id = "replacement", title = "Replacement fixture", kind = "discover", installed = true}}
		finishRefresh(true)
		D.sleep(0.9)
		check(#plays == 2 and plays[2].id == remote.id,
			"catalog replacement during cartridge insertion plays the originally selected game exactly once")

		local cache = {}
		groupFeedProjects({{title = "木工坊"}, {title = "迷宫"}}, cache)
		local originalOrder = cache.order
		local reloaded = {{id = "fresh", title = "木工坊"}, {title = "迷宫"}}
		local groups = groupFeedProjects(reloaded, cache)
		check(cache.order == originalOrder and groups[1].entries[2] == reloaded[1],
			"reopening with the same titles reuses order and resolves fresh entries")
		reloaded[1].title = "飞行"
		groups = groupFeedProjects(reloaded, cache)
		check(cache.order ~= originalOrder and groups[1].key == "F", "renaming an entry refreshes the cached order")

		local projects = {}
		for i = 1, 10000 do
			local prefix = i <= 3333 and "A" or (i <= 6666 and "M" or "Z")
			projects[i] = {id = tostring(i), kind = "local", title = string.format("%s%05d", prefix, i)}
		end
		local picked
		local function openIndex(current)
			local node = toNode(ProjectIndex({
				entries = projects, kind = "local", current = current, sortCache = cache, zh = true,
				x = 0, y = 0, width = 360, height = 640,
				onClose = function() end, onSelect = function(_, entry) picked = entry end,
			}))
			D.Director.systemUI:addChild(node)
			D.sleep(0.05)
			return node
		end
		local function countRows(scroll)
			local count = 0
			scroll.view:eachChild(function(node)
				if node.tag:match("^mobile%-project%-index%-entry%-") then count = count + 1 end
				return false
			end)
			return count
		end

		largeIndex = openIndex(projects[9995])
		local scroll = assert(find(largeIndex, "mobile-project-index-scroll"))
		local rowLimit = math.ceil(scroll.area.height / 48) + 6
		local function row(index) return find(largeIndex, "mobile-project-index-entry-" .. (index - 1)) end
		local centered = row(9995)
		assert(centered and centered.visible and not row(1) and countRows(scroll) <= rowLimit,
			string.format("initial virtual window: current=%s y=%s offset=%s first=%s mounted=%d limit=%d",
				tostring(centered and centered.visible), tostring(centered and centered.y),
				tostring(scroll.offset.y), tostring(row(1) ~= nil), countRows(scroll), rowLimit))
		check(true,
			"opening at the selected project only mounts nearby rows in a 10,000-entry index")
		scroll:scrollTo(D.Vec2(0, 0))
		check(row(1).visible and not row(9995) and countRows(scroll) <= rowLimit,
			"a long scroll mounts the new window and removes the old rows")
		local rail = assert(find(largeIndex, "mobile-project-index-rail"))
		local popup = assert(find(largeIndex, "mobile-project-index-popup-label")).parent
		local inside = {worldLocation = rail:convertToWorldSpace(D.Vec2(rail.width / 2, rail.height / 6))}
		local outside = {worldLocation = rail:convertToWorldSpace(D.Vec2(-20, rail.height / 6))}
		rail:emit("TapBegan", inside)
		check(row(6667).visible and not row(1) and countRows(scroll) <= rowLimit,
			"the letter rail jumps to a distant group and mounts its first row")
		check(popup.visible, "the letter preview appears during a rail drag")
		rail:emit("TapMoved", outside)
		rail:emit("TapEnded", outside)
		-- A captured touch keeps moving after leaving the rail and emits no further TapEnded when released there.
		rail:emit("TapMoved", outside)
		check(not popup.visible, "captured motion outside the rail cannot reopen the letter preview")
		rail:emit("TapBegan", inside)
		check(popup.visible, "re-entering the rail resumes the letter preview")
		D.emit("AppEvent", "WindowFocusLost")
		rail:emit("TapMoved", inside)
		check(not popup.visible, "losing window focus cancels the letter preview")
		rail:emit("TapBegan", inside)
		rail:emit("TapEnded")
		check(not popup.visible, "releasing inside the rail hides the letter preview")
		button("dpdown")
		button("a")
		check(picked == projects[6668], "gamepad activation selects the logical row after a distant letter jump")
		button("dpleft")
		button("a")
		check(picked == projects[3334], "gamepad group navigation reaches the first row in the previous group")
		scroll:scrollTo(D.Vec2(0, scroll.viewSize.height - scroll.area.height))
		assert(row(10000)):emit("Tapped")
		check(picked == projects[10000] and countRows(scroll) <= rowLimit,
			"the last project stays clickable after scrolling to the end")
	end, debug.traceback)
	if largeIndex and largeIndex.parent then largeIndex:removeFromParent(true) end
	if feed and feed.parent then feed:removeFromParent(true) end
	D.Content:save(reportPath, json.encode({
		status = ok and "passed" or "failed",
		startedAt = startedAt,
		finishedAt = os.time(),
		checks = checks,
		error = ok and "" or tostring(err),
	}))
	print("Go feed check " .. tostring(ok) .. " " .. #checks .. " checks")
	if not ok then print(err) end
end)
