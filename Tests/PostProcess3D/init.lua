-- Run with Dora --asset "$PWD/Tests/PostProcess3D" to exercise native passes,
-- or lua Tests/PostProcess3D/init.lua for the deterministic controller checks.
local native = Dora ~= nil
if not native then
	_G.Dora = {}
	dofile("Source/Lua/Builtin/PostProcess3D.lua")
end
local post = Dora.PostProcess3D
local r = post.resolution {dynamic = true, minScale = 0.625, maxScale = 1, targetFPS = 60}
local function samples(count, dt)
	for _ = 1, count do r:sample(dt) end
	return r.scale
end
-- Isolated stalls and fluctuations within the dead band must not resize.
assert(samples(1, 0.1) == 1 and samples(100, 1/60) == 1)
assert(samples(100, 1/57) == 1)
assert(samples(12, 1/30) == 0.9375)
assert(samples(4, 1/30) == 0.9375)
assert(samples(180, 1/30) == 0.625)
assert(samples(20, 1/60) == 0.625)
assert(samples(700, 1/60) == 1)
assert(samples(50, 1) == 1 and samples(50, 0/0) == 1)
r:setScale(0.25)
assert(not r.dynamic and samples(200, 1/60) == 0.625)
r:setScale(3)
assert(r.scale == 1)
r:setDynamic(true)
assert(samples(12, 1/30) < 1)
local fit = post.resolution {scale = 2, maxScale = 2, maxWidth = 1920, maxHeight = 1080}
for _, v in ipairs({
	{2560, 1440, 1920, 1080}, {1080, 1440, 810, 1080},
	{512, 256, 1024, 512}, {0, 1080, 0, 0},
}) do
	local w, h = fit:size(v[1], v[2])
	assert(w == v[3] and h == v[4])
end
print("PostProcess3D resolution PASS")
if not native then return end

local D = Dora
assert(post == require("PostProcess3D"))
D.App.winSize = D.Size(480, 270)
local view, camera = D.Director.entry, D.Camera3D()
camera:lookAt(D.Vec3(0, 0, 6), D.Vec3(0, 0, 0))
D.Director:pushCamera(camera)
local signal = D.DrawNode()
signal:drawDot(D.Vec2(0, 0), 1, D.Color(0xfff0c878))
view:addChild(signal)
local visible, hdr = view.visible, view.hdrOutput
-- A self-contained emissive triangle exercises the real 3D and depth paths.
local function triangle()
	local json = [[{
		"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
		"meshes":[{"primitives":[{"attributes":{"POSITION":0},"material":0}]}],
		"materials":[{"doubleSided":true,"emissiveFactor":[1,0,0],
			"pbrMetallicRoughness":{"baseColorFactor":[0,0,0,1]}}],
		"buffers":[{"byteLength":36}],"bufferViews":[{"buffer":0,"byteLength":36}],
		"accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3",
			"min":[-1,-1,0],"max":[1,1,0]}]
	}]]
	json = json .. string.rep(" ", -#json % 4)
	local verts = string.pack("<fffffffff", -1,-1,0, 1,-1,0, 0,1,0)
	local bytes = string.pack("<c4I4I4I4c4", "glTF", 2, 28+#json+#verts, #json, "JSON")
		.. json .. string.pack("<I4c4", #verts, "BIN\0") .. verts
	local path = D.Path(D.Content.writablePath, "PostProcess3D-" .. tostring(D.App.rand) .. ".glb")
	assert(not D.Content:exist(path) and D.Content:save(path, bytes))
	local model = D.Model3D(path)
	D.Cache:unload(path)
	assert(D.Content:remove(path))
	return assert(model)
end

local function capture()
	local studio, lens = D.View3D(), D.Camera3D()
	studio.visible = false
	studio:addChild(triangle())
	-- This forces View3D to render its model in a second view. It must
	-- finish before the composite and the recorder's readback.
	studio:addChild(D.Node())
	lens:lookAt(D.Vec3(0, 0, 6), D.Vec3(0, 0, 0))
	local fx = post.offscreen(studio, lens, {
		dynamic = true, scale = 0.75, threshold = 0, clearColor = D.Color(0xff303030), focus = 3,
	})
	assert(not fx.resolution.dynamic)
	local pixels = {}
	local count = D.FrameRecorder.capture {
		width = 128, height = 72, frames = 4,
		sample = function(i, _, target)
			fx.exposure = i == 0 and 0 or 1
			fx.bloom = i == 2 and 1 or 0
			fx.aperture = i == 3 and 16 or 0
			fx:render(target)
			assert(fx.width == 96 and fx.height == 54 and not studio.visible and not studio.hdrOutput)
			assert(D.Director.currentCamera == camera and view.visible == visible and view.hdrOutput == hdr)
		end,
		onFrame = function(i, _, bytes)
			pixels[i] = bytes
		end,
	}
	assert(count == 4)
	local center = (36 * 128 + 64) * 4 + 1
	local red, green = pixels[1]:byte(center, center + 1)
	print("PostProcess3D pixels", red, green, pixels[0]:byte(1), pixels[1]:byte(1), pixels[2]:byte(1))
	assert(red > green + 64, "model missing")
	assert(pixels[0]:byte(1) == 0 and pixels[1]:byte(1) > 0, "exposure")
	assert(pixels[2]:byte(1) > pixels[1]:byte(1), "bloom")
	if fx.readableDepth then assert(pixels[1] ~= pixels[3], "depth of field") end
	fx:dispose()
	assert(not pcall(fx.render, fx, D.RenderTarget(16, 16)))
	studio:cleanup()
	print("PostProcess3D capture PASS")
end

local function verify()
	local fx = post.attach(view, camera, {
		bloom = 0.6, threshold = 0.45, focus = 6, aperture = 4,
		passes = {D.SpriteEffect("builtin:vs_sprite", "builtin:fs_sprite")},
	})
	assert(not pcall(post.attach, view, camera))
	local function check()
		for _ = 1, 4 do D.sleep() end
		assert(not fx.disposed and not fx.error, fx.error or "effect disposed")
		local size = D.App.bufferSize
		local w, h = fx.resolution:size(size.width, size.height)
		assert(fx.width == w and fx.height == h and w > 0 and h > 0)
		assert(not view.visible and view.hdrOutput == fx.hdr)
	end
	check()
	print("PostProcess3D", fx.width, fx.height, "hdr", fx.hdr, "depth", fx.readableDepth)
	fx.resolution:setScale(0.5)
	check()
	fx.bloom, fx.aperture = 0, 0
	check()
	assert(not fx.readableDepth)
	fx:dispose()
	fx:dispose()
	assert(fx.disposed and view.visible == visible and view.hdrOutput == hdr)
	fx = post.attach(view, camera, {hdr = false, dynamic = true, scale = 0.75})
	check()
	assert(not fx.hdr and not fx.readableDepth)
	fx:dispose()
	assert(view.visible == visible and view.hdrOutput == hdr)
	print("PostProcess3D render PASS")
	capture()
end
D.thread(function()
	local ok, err = pcall(verify)
	if not ok then print("PostProcess3D FAIL", err) end
	D.App.devMode = false
	D.App:shutdown()
end)
