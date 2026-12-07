local D = require("Dora")
local ImGui = require("ImGui")
local path = D.Content.assetPath .. "/"
D.App.devMode = false
D.App.winSize = D.Size(1000, 760)
local node = D.Node()
node:addTo(D.Director.entry)
local ready = false
node:schedule(function()
	if ready then
		ImGui.SetNextWindowPos(D.Vec2.zero, "Always")
		local width, height = D.App.visualSize.width, D.App.visualSize.height
		ImGui.SetNextWindowSize(D.Vec2(width, height), "Always")
		ImGui.Begin("WebP texture validation", {"NoMove", "NoResize", "NoCollapse"}, function()
			ImGui.Text("PNG control / transparent lossless WebP")
			ImGui.Image(path .. "control.png", D.Vec2(120, 120))
			ImGui.SameLine()
			ImGui.Image(path .. "lossless.webp", D.Vec2(120, 120))
			if D.Content:exist(path .. "atompie-cover.png") then
				ImGui.Text("Real AtomPie cover (WebP bytes cached with a PNG suffix)")
				local scale = math.min((width - 24) / 768, (height - 210) / 432)
				ImGui.Image(path .. "atompie-cover.png", D.Vec2(768 * scale, 432 * scale))
			end
		end)
	end
	return false
end)
D.thread(function()
	local ok, err = pcall(function()
		if os.getenv("DORA_WEBP_TEST_GODOT") == "1" then
			D.Content:save(path .. "project.godot", '[application]\nconfig/name="WebP Coexist"\n')
			local done, available, result = false, false, ""
			D.GodotNode:checkCodeAsync(path, "res://probe.gd", "extends Node\n", function(ok, text)
				available, result, done = ok, text, true
			end)
			for i = 1, 100 do
				if done then break end
				D.sleep(0.1)
			end
			assert(done and available, "Godot coexistence: " .. result)
			D.Content:save(path .. "godot-check.json", result)
		end
		for _, file in ipairs({"lossless.webp", "lossy.webp", "webp-as-png.png", "control.png", "control.jpg", "atompie-cover.png"}) do
			local name = path .. file
			if D.Content:exist(name) then
				assert(D.Cache:load(name), "sync " .. file)
				local texture = assert(D.Texture2D(name), "texture " .. file)
				assert(texture.width > 0 and texture.height > 0, "dimensions " .. file)
				assert(D.Sprite(name), "sprite " .. file):removeFromParent()
				assert(D.Cache:unload(name), "unload " .. file)
				assert(D.Cache:loadAsync(name), "async reload " .. file)
				assert(D.Texture2D(name), "texture after async " .. file)
			end
		end
		for _, file in ipairs({"animation.webp", "truncated.webp", "invalid.webp"}) do
			assert(not D.Cache:load(path .. file), "reject sync " .. file)
			assert(not D.Cache:loadAsync(path .. file), "reject async " .. file)
		end
		for _, file in ipairs({"control.png", "lossless.webp"}) do
			local sprite = D.Sprite(path .. file)
			sprite.position = D.Vec2(2, 2)
			local target = D.RenderTarget(4, 4)
			target:renderWithClear(sprite, D.Color(0))
			target:saveAsync(path .. file .. ".render.png")
		end
		ready = true
		D.sleep(1)
		local capture = D.App:saveScreenshot(path .. "screen")
		D.sleep(0.5)
		assert(D.Content:exist(capture), "screen capture")
	end)
	D.Content:save(path .. "result.txt", ok and "passed" or tostring(err))
	D.Director.systemScheduler:schedule(function() D.App:shutdown(); return true end)
end)
