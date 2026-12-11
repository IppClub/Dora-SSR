local D = require("Dora")
local root = D.Content.assetPath
D.Content.searchPaths = {root .. "/Script/Lib"}
local json = require("json")
local Player = require("GodotPlayer")
local events = {}
local controller = D.Node():addTo(D.Director.ui)
local player, alias, held, current
local waitFrames, nextAction = 0, nil
local finished = false
local expectFailure = D.Content:exist(root .. "/expect-unload-failure")

local function record(stage, detail)
	events[#events + 1] = {stage = stage, frame = D.App.frame, detail = detail}
	D.Content:save(root .. "/events.json", json.encode(events))
end

local function later(frames, action)
	waitFrames, nextAction = frames, action
end

local function finish(ok, message)
	if finished then return end
	finished = true
	record("result", {ok = ok, message = message or ""})
	D.App:saveLog(root .. "/engine.log")
	D.App:shutdown()
end

local function capture(name)
	local path = D.App:saveScreenshot(root .. "/" .. name .. ".tga")
	assert(path ~= "", "screenshot request failed")
	record("capture", {name = name, path = path})
end

local function request(index)
	local projects = {"A", "B", "A", "B", "A"}
	local buffers = {2, 3, 4, 2, 3}
	if index > #projects then
		player:closeAsync(function(ok, message)
			record("closed", {ok = ok, message = message})
			assert(ok, message)
			local cancelledAgain = assert(D.GodotNode(root .. "/B", "", 640, 360, 2))
			cancelledAgain:addTo(D.Director.ui)
			cancelledAgain:unloadAsync(function(cancelledOK, error)
				record("cancelled-after-unload", {ok = cancelledOK, message = error})
				if not cancelledOK then finish(false, error) end
			end)
			later(60, function()
				capture("retained-after-close")
				alias:removeFromParent()
				alias, held, current = nil, nil, nil
				collectgarbage("collect")
				later(120, function() finish(true) end)
			end)
		end)
		return
	end
	player:switchAsync(root .. "/" .. projects[index], {width = 640, height = 360, buffers = buffers[index]}, function(ok, game, message)
		record("switch", {index = index, project = projects[index], buffers = buffers[index], ok = ok, message = message})
		if expectFailure and index == 2 then
			assert(not ok and message ~= "" and player.state == "faulted", "unsafe unload was accepted")
			-- The DLL stays loaded after the failed switch. Cancelling a new
			-- node before it opens a project still requires no unload.
			local cancelled = assert(D.GodotNode(root .. "/B", "", 640, 360, 2))
			cancelled:addTo(D.Director.ui)
			cancelled:unloadAsync(function(cancelledOK, error)
				record("cancelled-legacy-before-boot", {ok = cancelledOK, message = error})
				later(120, function() finish(cancelledOK, error) end)
			end)
			return
		end
		assert(ok, message)
		current = game
		game.x, game.scaleX, game.scaleY = 220, 0.45, 0.45
		later(60, function()
			if index == 1 then
				held = game.texture
				alias = D.Sprite(held):addTo(D.Director.ui)
				alias.x, alias.scaleX, alias.scaleY = -220, 0.45, 0.45
			end
			capture("switch-" .. index)
			if index == 1 and not expectFailure then
				assert(game:resizeViewport(800, 450), "resize rejected")
				later(60, function()
					assert(game.viewportSize.width == 800 and game.viewportSize.height == 450, "resize did not complete")
					record("resized", {width = 800, height = 450})
					capture("retained-baseline")
					later(30, function() request(index + 1) end)
				end)
			else
				later(30, function() request(index + 1) end)
			end
		end)
	end)
end

controller:schedule(function()
	if finished then return true end
	if nextAction then
		waitFrames = waitFrames - 1
		if waitFrames <= 0 then
			local action = nextAction
			nextAction = nil
			local ok, message = pcall(action)
			if not ok then finish(false, tostring(message)) end
		end
	end
	return false
end)

record("environment", {version = D.App.version, unsupported = D.GodotNode.getUnsupportedReason()})
if expectFailure then
	player = Player()
	request(1)
	return
end
local cancelled = assert(D.GodotNode(root .. "/A", "", 640, 360, 2))
cancelled:addTo(D.Director.ui)
cancelled:unloadAsync(function(ok, message)
	record("cancelled-before-boot", {ok = ok, message = message})
	if not ok then finish(false, message); return end
	player = Player()
	request(1)
end)
