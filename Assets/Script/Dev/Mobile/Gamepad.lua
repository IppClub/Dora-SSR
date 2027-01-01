-- Shared controller navigation for the Go shell. Game nodes keep their own input.
local D = require("Dora")
local App, Node, Vec2, Color, DrawNode = D.App, D.Node, D.Vec2, D.Color, D.DrawNode
local exports = {}
-- System UI hosts can outlive a reload of this module. Keep their input
-- ownership and event deduplication in a registry shared by both generations.
local registryKey = "dora.go.gamepad.registry"
local registry = package.loaded[registryKey]
if not registry then
	registry = {screens = {}, claimedFrame = -1, claimedButton = ""}
	package.loaded[registryKey] = registry
end
local screens = registry.screens
local targets = {
	["mobile-feed-play"] = true, ["mobile-feed-remix"] = true,
	["mobile-feed-manage"] = true, ["mobile-feed-share"] = true,
	["mobile-feed-delete"] = true, ["mobile-feed-delete-cancel"] = true, ["mobile-feed-delete-accept"] = true,
	["mobile-feed-sync"] = true, ["mobile-feed-sync-cancel"] = true, ["mobile-feed-sync-force"] = true,
	["mobile-feed-create"] = true, ["mobile-feed-settings"] = true, ["mobile-feed-index"] = true,
	["mobile-feed-filter"] = true, ["mobile-feed-scene-toggle"] = true, ["mobile-feed-empty-index"] = true,
	["mobile-feed-layout"] = true, ["mobile-layout-touch"] = true, ["mobile-layout-handheld"] = true,
	["mobile-empty-new"] = true, ["mobile-empty-import"] = true, ["mobile-feed-download-cancel"] = true,
	["mobile-agent-config"] = true, ["mobile-feed-index-menu"] = true, ["mobile-feed-import"] = true,
	["mobile-engine-update"] = true, ["mobile-ui-mode-switch"] = true, ["mobile-web-ide"] = true,
	["mobile-engine-shutdown"] = true,
	["mobile-web-ide-close"] = true, ["mobile-web-ide-copy"] = true,
	["mobile-web-ide-open"] = true, ["mobile-web-ide-approve"] = true,
	["mobile-package-new"] = true, ["mobile-package-pick"] = true, ["mobile-package-close"] = true,
	["mobile-package-import"] = true, ["mobile-package-import-play"] = true,
	["mobile-package-share"] = true, ["mobile-package-save"] = true,
	["mobile-package-windows"] = true, ["mobile-package-apk"] = true,
	["mobile-package-html"] = true, ["mobile-package-http"] = true,
	["mobile-template-AtomGit"] = true, ["mobile-template-GitHub"] = true,
	["engine-update-close"] = true, ["engine-update-primary"] = true, ["engine-update-secondary"] = true,
	["engine-update-source-atomgit"] = true, ["engine-update-source-github"] = true,
	["engine-update-notes"] = true, ["engine-update-details"] = true, ["engine-update-ignore"] = true,
	["engine-update-d3d12"] = true, ["engine-update-opengl"] = true, ["engine-update-repair"] = true,
	["mobile-llm-provider"] = true, ["mobile-llm-provider-prev"] = true, ["mobile-llm-provider-next"] = true,
	["mobile-llm-key"] = true, ["mobile-llm-paste"] = true, ["mobile-llm-cancel"] = true, ["mobile-llm-save"] = true,
	["mobile-llm-detail-key-input"] = true, ["mobile-llm-detail-key-paste"] = true,
	["mobile-llm-detail-key-cancel"] = true, ["mobile-llm-detail-key-save"] = true,
	["mobile-llm-detail-delete-cancel"] = true, ["mobile-llm-detail-delete-confirm"] = true,
	["mobile-llm-detail-key-edit"] = true, ["mobile-llm-detail-delete"] = true,
	["mobile-llm-detail-back"] = true, ["mobile-llm-detail-select"] = true,
	["mobile-llm-add"] = true, ["mobile-llm-manager-close"] = true,
	["mobile-project-index-back"] = true, ["mobile-project-index-refresh"] = true, ["mobile-filter"] = true,
	["mobile-project-create-input"] = true, ["mobile-project-create-cancel"] = true,
	["mobile-project-create-submit"] = true,
	["mobile-project-create-language-typescript"] = true,
	["mobile-project-create-language-lua"] = true,
	["remix-back"] = true, ["remix-model-config"] = true,
	["remix-mode-plan"] = true, ["remix-mode-code"] = true,
	["remix-input"] = true, ["remix-question-input"] = true,
	["remix-question-back"] = true, ["remix-question-submit"] = true,
	["remix-voice"] = true, ["remix-voice-cancel"] = true, ["remix-voice-finish"] = true,
	["remix-send"] = true, ["remix-stop"] = true, ["remix-play"] = true,
	["remix-action-continue"] = true, ["remix-action-start-development"] = true,
	["remix-latest"] = true, ["remix-copy"] = true, ["remix-question-skip"] = true,
	["remix-title-edit"] = true, ["remix-title-input"] = true, ["remix-title-confirm"] = true,
	["remix-title-cancel"] = true,
	["workspace-close"] = true, ["workspace-editor"] = true, ["workspace-editor-back"] = true,
	["workspace-save"] = true, ["workspace-reload"] = true,
	["workspace-rollback"] = true, ["workspace-rollback-confirm"] = true,
}
local function visible(node)
	if not node.parent or not node.running then return false end
	while node do
		if not node.visible then return false end
		node = node.parent
	end
	return true
end
function exports.findGamepadNode(host, tag)
	if host.tag == tag then return host end
	local found
	host:eachChild(function(child)
		found = exports.findGamepadNode(child, tag)
		return found ~= nil
	end)
	return found
end
function exports.selectGamepadNode(host, tag)
	for i = #screens, 1, -1 do
		local state = screens[i]
		if state.select and (state.host == host or exports.findGamepadNode(state.host, tag)) then
			state.select(tag)
			return true
		end
	end
	return false
end
local function selectionKey(node)
	if node.tag == "remix-copy" then return "remix-copy:" .. node.parent.tag end
	return node.tag
end
-- Find the top modal and the library cursor in a single traversal. Scanning
-- once per possible sheet on every focus move is expensive on handhelds.
local sheetTags = {"mobile-project-create-sheet", "mobile-layout-dialog", "mobile-feed-delete-confirmation",
	"mobile-feed-sync-confirmation", "mobile-feed-management-menu", "mobile-feed-settings-menu", "mobile-feed-download"}
local priorities = {}
for i, tag in ipairs(sheetTags) do priorities[tag] = i end
for i, tag in ipairs({"mobile-llm-detail-key", "mobile-llm-detail-delete", "mobile-llm-detail",
	"mobile-llm-list", "remix-questionnaire"}) do priorities[tag] = #sheetTags + i end
local function focusScope(host)
	local scope, cursor, priority = host, nil, math.huge
	local function visit(node)
		if not node.visible or node.tag == "mobile-feed-settings-closing" then return false end
		local tag = node.tag
		local rank = priorities[tag]
		if rank and rank < priority and (tag ~= "mobile-llm-detail-delete" or not node.touchEnabled) then
			scope, priority = node, rank
		elseif tag == "mobile-handheld-current" then cursor = node end
		node:eachChild(visit)
		return false
	end
	visit(host)
	return scope.tag, priority <= #sheetTags and scope or host, scope == host and cursor or nil
end
local function collect(host, container, cursor)
	-- Library shortcuts stay tappable while the D-pad moves one game cursor.
	if cursor then return {cursor} end
	local result = {}
	local function visit(node)
		if not node.visible or node.tag == "mobile-feed-settings-closing" then return end
		local tag = node.tag
		if node.touchEnabled and node.width > 0 and node.height > 0 and
			(targets[tag] or tag:match("^import%-") or tag == "repository-input" or tag:match("^mobile%-project%-index%-entry%-%d+$") or
			tag:match("^mobile%-filter%-.+") or
			tag:match("^remix%-question%-.+%-option%-") or tag:match("^remix%-tool%-") or
			tag:match("^workspace%-file%-") or tag:match("^workspace%-change%-file%-") or tag:match("^workspace%-setting%-%d+$") or
			tag:match("^mobile%-llm%-config%-%d+%.?%d*$") or tag:match("^mobile%-llm%-detail%-%d+%.?%d*$")) then
			local center = node:convertToWorldSpace(Vec2(node.width / 2, node.height / 2))
			-- Skip controls clipped by the scrolling viewport.
			local parent, inside = node.parent, true
			while parent and parent ~= host do
				if parent.tag == "remix-transcript" or parent.tag == "workspace-scroll"
					or parent.tag == "remix-question-scroll" or parent.tag == "engine-update-scroll"
					or parent.tag == "mobile-llm-config-scroll" then
					local viewport = parent.tag == "remix-transcript" and parent or parent.area
					local p = viewport:convertToNodeSpace(center)
					inside = p.y >= 0 and p.y <= viewport.height
					break
				end
				parent = parent.parent
			end
			if inside then result[#result + 1] = node end
		end
		node:eachChild(function(child) visit(child); return false end)
	end
	visit(container)
	return result
end
function exports.attachGamepad(host, options)
	local control = Node()
	control.tag = "mobile-gamepad"
	control.order = math.max(20000, host.order + 1)
	control.renderGroup = true
	control:addTo(D.Director.systemUI)
	local ring = DrawNode()
	ring.renderOrder = 20000
	ring.visible = false
	ring:addTo(control)
	local state = {host = host, control = control}
	if visible(host) then
		for _, screen in ipairs(screens) do screen.suspend() end
	end
	screens[#screens + 1] = state
	local selectedTag = options.initialTag
	local selectedByScope = {}
	local scope = host.tag
	local active, background = options.initiallyActive == true, false
	local focusElapsed = 0
	local focusNode, focusOrigin, focusX, focusY, focusSize
	local controllerId = 0
	local axisX, axisY, scrollY, held, repeatTime = 0, 0, 0, nil, 0
	local receivedAxis = false
	local function ownsInput()
		if background or D.HttpServer.wsConnectionCount > 0 or not visible(host) then return false end
		for i = #screens, 1, -1 do
			if visible(screens[i].host) then
				return screens[i] == state
			end
		end
		return false
	end
	local function selection()
		local nextScope, container, cursor = focusScope(host)
		if nextScope ~= scope then
			selectedByScope[scope] = selectedTag
			scope = nextScope
			selectedTag = scope == "mobile-feed-delete-confirmation" and "mobile-feed-delete-cancel"
				or selectedByScope[scope] or options.initialTag
		end
		local items = collect(host, container, cursor)
		for _, item in ipairs(items) do if selectionKey(item) == selectedTag then return item, items end end
		local first = items[1]
		-- A card transition can briefly have no interactive controls. Keep the
		-- remembered tag until the rebuilt page supplies its buttons again.
		if first then selectedTag = selectionKey(first) end
		return first, items
	end
	local function clearFocus()
		if not focusNode then return end
		focusNode = nil
		ring:clear()
		ring.visible = false
		ring.tag = "mobile-gamepad-unfocused"
	end
	state.suspend = function()
		held, axisX, axisY, scrollY = nil, 0, 0, 0
		if receivedAxis and options.onSuspend then options.onSuspend() end
		receivedAxis = false
		clearFocus()
	end
	local function draw(refresh)
		if not active or not ownsInput() or (options.isEnabled and not options.isEnabled()) then clearFocus(); return end
		local item = focusNode
		if refresh then item = selection() end
		if not item or not visible(item) then clearFocus(); return end
		local origin = item:convertToWorldSpace(Vec2.zero)
		local x = item:convertToWorldSpace(Vec2(item.width, 0))
		local y = item:convertToWorldSpace(Vec2(0, item.height))
		local size = Vec2(item.width, item.height)
		if item == focusNode and origin:distanceSquared(focusOrigin) == 0
			and x:distanceSquared(focusX) == 0 and y:distanceSquared(focusY) == 0
			and size:distanceSquared(focusSize) == 0 then return end
		focusNode, focusOrigin, focusX, focusY, focusSize = item, origin, x, y, size
		ring:clear()
		ring.tag = "mobile-gamepad-focus:" .. item.tag
		ring.visible = true
		local corners = {}
		local radius = math.min(options.compactFocus and 13 or 17, item.height / 2, item.width / 2)
		for i, center in ipairs({Vec2(item.width + 3 - radius, item.height + 3 - radius),
			Vec2(-3 + radius, item.height + 3 - radius), Vec2(-3 + radius, -3 + radius),
			Vec2(item.width + 3 - radius, -3 + radius)}) do
			for step = 0, 6 do
				local angle = ((i - 1) * 90 + step * 15) * math.pi / 180
				local p = center + Vec2(math.cos(angle) * radius, math.sin(angle) * radius)
				corners[#corners + 1] = control:convertToNodeSpace(item:convertToWorldSpace(p))
			end
		end
		ring:drawPolygon(corners, Color(0x00000000), options.compactFocus and 1 or 2, Color(0xffffcc33))
	end
	state.select = function(tag)
		-- An explicit selection may be the first one after a modal change.
		selection()
		selectedTag = tag
		draw(true)
	end
	local function move(button, current, items)
		if not current then return end
		local origin = current:convertToWorldSpace(Vec2(current.width / 2, current.height / 2))
		local best, score
		for _, item in ipairs(items) do
			if item ~= current then
				local p = item:convertToWorldSpace(Vec2(item.width / 2, item.height / 2)) - origin
				local horizontal = button == "dpleft" or button == "dpright"
				local forward = horizontal and p.x or p.y
				if button == "dpleft" or button == "dpdown" then forward = -forward end
				local across = math.abs(horizontal and p.y or p.x)
				local candidate = forward + across * 3
				if forward > 1 and (not score or candidate < score) then best, score = item, candidate end
			end
		end
		if best then selectedTag = selectionKey(best) end
		return current, best ~= nil
	end
	local function cycle(delta, current, items)
		for index, item in ipairs(items) do
			if item == current then
				selectedTag = selectionKey(items[(index - 1 + delta) % #items + 1])
				return
			end
		end
	end
	local function dispatch(button, repeating)
		if not ownsInput() then return end
		if options.isEnabled and not options.isEnabled() then return end
		-- A confirmation may synchronously create another screen. Never dispatch
		-- that same native event to the newly registered screen as well.
		if registry.claimedFrame == App.frame and registry.claimedButton == button then return end
		registry.claimedFrame, registry.claimedButton = App.frame, button
		if not active then active = true; if options.onActive then options.onActive() end end
		local target, items = selection()
		if options.onButton and options.onButton(button, controllerId, target and target.tag) then draw(true); return end
		if button == "b" then options.onBack()
		elseif button == "a" then
			if target then
				if options.onActivate then options.onActivate(target)
				elseif target.tag == "mobile-llm-key" or target.tag:match("input$") then target:emit("GamepadActivate")
				else target:emit("Tapped") end
			end
		elseif button:match("^dp") then
			local current, moved = move(button, target, items)
			if current and not moved and not repeating and options.onDirectionEdge then
				options.onDirectionEdge(button)
			end
		elseif button == "leftshoulder" then cycle(-1, target, items)
		elseif button == "rightshoulder" then cycle(1, target, items) end
		draw(true)
	end
	control:onButtonDown(function(id, button)
		if not ownsInput() then return end
		controllerId = id
		if button:match("^dp") then held, repeatTime = button, 0.38 end
		dispatch(button)
	end)
	control:onButtonUp(function(id, button) if id == controllerId and held == button then held = nil end end)
	control:slot("ControllerRemoved", function(id)
		if id == controllerId then state.suspend() end
	end)
	control:onAxis(function(id, axis, value)
		if not ownsInput() then return end
		controllerId = id
		if options.onAxis then receivedAxis = true; options.onAxis(axis, value) end
		if axis == "righty" then scrollY = math.abs(value) > 0.25 and value or 0; return end
		if axis == "leftx" then axisX = value elseif axis == "lefty" then axisY = value else return end
		local nextButton
		if math.max(math.abs(axisX), math.abs(axisY)) >= 0.55 then
			if math.abs(axisX) > math.abs(axisY) then nextButton = axisX > 0 and "dpright" or "dpleft"
			else nextButton = axisY > 0 and "dpdown" or "dpup" end
		end
		if held ~= nextButton then
			held, repeatTime = nextButton, 0.38
			if nextButton then dispatch(nextButton) end
		end
	end)
	control:schedule(function(dt)
		if not host.parent then control:removeFromParent(true); return true end
		if not ownsInput() then
			state.suspend()
			return false
		end
		if held then
			repeatTime = repeatTime - dt
			if repeatTime <= 0 then repeatTime = 0.13; dispatch(held, true) end
		end
		if scrollY ~= 0 and options.onScroll and (not options.isEnabled or options.isEnabled()) then
			options.onScroll(scrollY * dt * 480)
		end
		if active then
			-- Follow animated controls every frame, but rescan the tree only periodically.
			focusElapsed = focusElapsed + dt
			local refresh = not focusNode or focusElapsed >= 0.1
			if refresh then focusElapsed = 0 end
			draw(refresh)
		end
		return false
	end)
	control:onAppEvent(function(event)
		if event == "WillEnterBackground" or event == "DidEnterBackground" then background = true; state.suspend()
		elseif event == "DidEnterForeground" then background = false end
	end)
	host:onCleanup(function() control:removeFromParent(true) end)
	control:onCleanup(function()
		for i = #screens, 1, -1 do if screens[i] == state then table.remove(screens, i); break end end
	end)
end
return exports
