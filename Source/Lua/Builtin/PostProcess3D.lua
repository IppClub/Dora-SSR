--[[ Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. ]]

local D, Post = Dora, {}
local min, max, floor = math.min, math.max, math.floor

local function finite(n)
	return type(n) == "number" and n > -math.huge and n < math.huge
end

local function clamp(value, fallback, lo, hi)
	return min(hi, max(lo, finite(value) and value or fallback))
end

-- Independent of the scene graph so an offline renderer can use the same
-- bounds without feeding simulation time into the feedback loop.
function Post.resolution(options)
	local o = options or {}
	local low = clamp(o.minScale, 0.5, 0.25, 2)
	local high = clamp(o.maxScale, 1, low, 2)
	local fps = clamp(o.targetFPS, 60, 10, 240)
	local capX = floor(clamp(o.maxWidth, 3840, 1, 8192))
	local capY = floor(clamp(o.maxHeight, 2160, 1, 8192))
	local state = {scale = clamp(o.scale, 1, low, high), dynamic = o.dynamic == true}
	local average, slow, fast, cooldown = 1, 0, 0, 0

	function state:setDynamic(enabled)
		self.dynamic = enabled == true
		average, slow, fast, cooldown = 1, 0, 0, 0
	end

	function state:setScale(value)
		self.scale = clamp(value, self.scale, low, high)
		self:setDynamic(false)
	end

	function state:sample(seconds)
		if not self.dynamic or not finite(seconds) or seconds <= 0 or seconds > 0.25 then
			return self.scale
		end
		if cooldown > 0 then
			cooldown = cooldown - 1
			return self.scale
		end
		-- Bound individual spikes, then require sustained pressure. Recovery
		-- is deliberately slower and works on a display capped at targetFPS.
		average = average * 0.8 + min(2, seconds * fps) * 0.2
		slow = average > 1.1 and slow + 1 or 0
		fast = average < 1.025 and fast + 1 or 0
		if slow >= 6 or fast >= 90 then
			self.scale = clamp(self.scale + (slow >= 6 and -0.0625 or 0.0625), 1, low, high)
			average, slow, fast, cooldown = 1, 0, 0, 12
		end
		return self.scale
	end

	function state:size(width, height)
		if not finite(width) or not finite(height) or width < 1 or height < 1 then
			return 0, 0
		end
		local scale = min(self.scale, capX / width, capY / height)
		return max(1, floor(width * scale + 0.5)), max(1, floor(height * scale + 0.5))
	end

	return state
end

local function effect(name)
	-- SpriteEffect can be non-nil with no passes after a compile failure.
	local pass = assert(D.Pass("builtin:vs_sprite", "builtin:fs_post3d_" .. name),
		"PostProcess3D shader unavailable: " .. name)
	local fx = D.SpriteEffect()
	fx:add(pass)
	return fx
end

local function resize(sprite, width, height)
	local texture = sprite.texture
	sprite.scaleX, sprite.scaleY = width / texture.width, height / texture.height
end

local function quad(parent, texture, fx)
	local sprite = D.Sprite(texture)
	sprite.effect = fx
	sprite.blendFunc = D.BlendFunc("One", "Zero")
	parent:addChild(sprite)
	return sprite
end

local function build(group, view, camera, options, width, height, bloom, depth)
	local root = assert(D.RenderTarget(width, height, options.hdr == false and "RGBA8" or "RGBA16F", depth))
	root.camera = camera
	local stages = {{target = root, node = view}}
	local chain = D.Node()
	chain.visible = false
	group:addChild(chain)
	local source = root.texture
	local function append(fx, w, h)
		local target = assert(D.RenderTarget(w, h, root.format, false))
		local sprite = quad(chain, source, fx)
		resize(sprite, w, h)
		sprite.position = D.Vec2(w * 0.5, h * 0.5)
		stages[#stages + 1] = {target = target, node = sprite}
		source = target.texture
	end
	for _, fx in ipairs(options.passes or {}) do
		append(fx, width, height)
	end

	local color = source
	local screen = quad(group, color, effect("composite"))
	local composite = screen.effect:get(1)
	local highlight, wide = color, color
	local extract
	if bloom then
		local hot, glow = effect("bloom"), effect("bloom")
		extract = hot:get(1)
		append(hot, max(1, floor(width / 2)), max(1, floor(height / 2)))
		highlight = source
		glow:get(1):set("u_postTent", 1 / source.width, 1 / source.height, 0, 1.75)
		append(glow, max(1, floor(width / 4)), max(1, floor(height / 4)))
		wide = source
	end
	-- Never bind a write-only depth attachment, even to an unused sampler.
	composite:set("s_postDepth", root.readableDepth and root.depthTexture or color, 1)
	composite:set("s_postBloom", highlight, 2)
	composite:set("s_postWide", wide, 3)
	return {
		root = root, group = group, stages = stages, screen = screen,
		composite = composite, extract = extract, bloom = bloom, depth = depth,
	}
end

local owners = setmetatable({}, {__mode = "k"})

local function pipeline(view, camera, options, offline)
	assert(view and camera and view.hdrOutput ~= nil, "PostProcess3D needs a View3D and camera")
	if not offline then assert(not owners[view], "PostProcess3D already attached") end
	local o = options or {}
	local resolution = Post.resolution(o)
	if offline then resolution:setDynamic(false) end
	local result = {
		resolution = resolution, width = 0, height = 0, hdr = false, readableDepth = false,
		exposure = o.exposure or 1, bloom = o.bloom or 0, threshold = o.threshold or 0.8,
		focus = o.focus or 1, aperture = o.aperture or 0, disposed = false,
	}
	local original, originalHDR = view.visible, view.hdrOutput
	local host, trigger = D.Node(), nil
	local plan, cleaning
	local function close()
		cleaning = true
		result:dispose()
	end
	local function release()
		if result.disposed then return end
		if not cleaning then view:slot("Cleanup"):remove(close) end
		if trigger then
			view.visible, view.hdrOutput = original, originalHDR
			trigger:removeFromParent()
			owners[view] = nil
		end
		host, plan = nil, nil
		result.disposed = true
		result.dispose = function() end
		if offline then result.render = function() error("PostProcess3D is disposed") end end
	end
	function result:dispose()
		if not host then return end
		-- Node posts Cleanup at the end of the frame. Explicit disposal must
		-- allow an immediate reattach without a stale cleanup restoring HDR.
		host:removeFromParent()
		release()
	end
	host:slot("Cleanup", release)
	view:slot("Cleanup", close)
	host.visible = not offline
	D.Director.ui:addChild(host, -100)

	local function render(size, output)
		local w, h = resolution:size(size.width, size.height)
		local bloom = clamp(result.bloom, 0, 0, 8)
		local aperture = clamp(result.aperture, 0, 0, 32)
		if w ~= result.width or h ~= result.height or not plan
			or plan.bloom ~= (bloom > 0) or plan.depth ~= (aperture > 0) then
			-- Stage a replacement, then detach the previous resource graph.
			local group = D.Node()
			host:addChild(group)
			local nextPlan = build(group, view, camera, o, w, h, bloom > 0, aperture > 0)
			if plan then plan.group:removeFromParent() end
			plan = nextPlan
			result.width, result.height = w, h
			result.hdr = plan.root.format == "RGBA16F"
			result.readableDepth = plan.root.readableDepth
		end
		resize(plan.screen, size.width, size.height)
		if plan.extract then
			plan.extract:set("u_postTent", 1 / w, 1 / h, clamp(result.threshold, 0.8, 0, 64), 1)
		end
		local p = plan.composite
		p:set("u_postColor", clamp(result.exposure, 1, 0, 64), bloom, result.hdr and 1 or 0, 0)
		p:set("u_postLens", 1 / size.width, 1 / size.height, clamp(result.focus, 1, 0, D.View.farPlaneDistance),
			result.readableDepth and aperture or 0)
		p:set("u_postZ", D.View.nearPlaneDistance, D.View.farPlaneDistance, 0, 0)
		local clear = o.clearColor or D.Director.clearColor
		-- RenderTarget prepends each submission to View. Submit consumers
		-- first so the GPU sees producers before their consumers.
		if output then
			plan.screen.position = D.Vec2(size.width * 0.5, size.height * 0.5)
			output:renderWithClear(plan.screen, clear)
		end
		view.visible, view.hdrOutput = true, result.hdr
		for i = #plan.stages, 1, -1 do
			local stage = plan.stages[i]
			stage.target:renderWithClear(stage.node, clear)
		end
		view.visible = false
	end

	if offline then
		-- Render with the target camera without touching Director's camera
		-- stack. Preserve the live view even if a pass fails during capture.
		function result:render(output)
			assert(output and not output.camera, "PostProcess3D needs a camera-less output target")
			local visible, hdr = view.visible, view.hdrOutput
			local ok, err = pcall(render, output, output)
			view.visible, view.hdrOutput = visible, hdr
			if not ok then
				self.error = tostring(err)
				self:dispose()
				error(err)
			end
		end
		return result
	end

	trigger = D.Node()
	D.Director.postNode:addChild(trigger)
	view.visible, owners[view] = false, true
	trigger:onRender(function()
		local size = D.App.bufferSize
		if size.width < 1 or size.height < 1 then return false end
		resolution:sample(D.App.deltaTime)
		local ok, err = pcall(render, size)
		if not ok then
			-- Leave the original scene usable on unsupported renderers.
			-- Defer removal of the node whose render callback is executing.
			view.visible, view.hdrOutput = original, originalHDR
			host.visible = false
			result.error = tostring(err)
			print("PostProcess3D: " .. result.error)
			host:schedule(function() result:dispose() return true end)
			return true
		end
		return false
	end)
	return result
end

function Post.attach(view, camera, options)
	return pipeline(view, camera, options, false)
end

function Post.offscreen(view, camera, options)
	return pipeline(view, camera, options, true)
end

rawset(D, "PostProcess3D", Post)
