-- [tsx]: WebIDEPanel.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local Director = ____Dora.Director -- 1
local HttpServer = ____Dora.HttpServer -- 1
local Node = ____Dora.Node -- 1
local ____DoraX = require("DoraX") -- 2
local React = ____DoraX.React -- 2
local reference = ____DoraX.reference -- 2
local toNode = ____DoraX.toNode -- 2
local ____Controls = require("Dev.Mobile.Controls") -- 3
local MobileButton = ____Controls.MobileButton -- 3
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 4
local attachGamepad = ____Gamepad.attachGamepad -- 4
local ____Theme = require("Dev.Mobile.Theme") -- 5
local goTheme = ____Theme.goTheme -- 5
local ____Visual = require("Dev.Mobile.Visual") -- 6
local GoIcon = ____Visual.GoIcon -- 6
local SceneSurface = ____Visual.SceneSurface -- 6
function ____exports.startMobileWebIDE(options) -- 15
	local host = Node() -- 19
	host.tag = "mobile-web-ide-panel" -- 20
	host.order = 22000 -- 21
	host.renderGroup = true -- 22
	host:addTo(Director.systemUI) -- 23
	local countdown = reference() -- 24
	local progress = reference() -- 25
	local revision = "" -- 26
	local copied = false -- 27
	local function close() -- 28
		return host:removeFromParent(true) -- 28
	end -- 28
	local refresh -- 29
	refresh = function(force) -- 29
		if force == nil then -- 29
			force = false -- 29
		end -- 29
		local state = options.getState() -- 30
		local pending = state.pending -- 31
		local zh = (string.match(App.locale, "^zh")) ~= nil -- 32
		local ____temp_5 = state.url or "" -- 33
		local ____temp_6 = pending and pending.sessionId or state.pin -- 33
		local ____temp_4 = pending and pending.approved -- 33
		if ____temp_4 == nil then -- 33
			____temp_4 = false -- 33
		end -- 33
		local next = (((____temp_5 .. "|") .. ____temp_6) .. "|") .. tostring(____temp_4) -- 33
		if force or revision ~= next then -- 33
			revision = next -- 35
			countdown = reference() -- 36
			progress = reference() -- 37
			host:removeAllChildren() -- 38
			host.scaleX = App.devicePixelRatio -- 39
			host.scaleY = App.devicePixelRatio -- 40
			local safe = App.safeArea -- 41
			local width = math.min(420, safe.width - 16) -- 42
			local height = math.min(state.url and (pending and pending.approved and 170 or 294) or 112, safe.height - 12) -- 43
			local compact = height < 260 -- 44
			local inset = compact and 14 or 20 -- 45
			local innerWidth = width - 2 * inset -- 46
			local ____App_visualSize_9 = App.visualSize -- 47
			local viewWidth = ____App_visualSize_9.width -- 47
			local viewHeight = ____App_visualSize_9.height -- 47
			local addressHeight = compact and 32 or 40 -- 48
			local addressY = height - (compact and 77 or 109) -- 49
			local codeHeight = compact and 55 or 82 -- 50
			local codeY = addressY - (compact and 8 or 12) - codeHeight -- 51
			local copyWidth = compact and 64 or 76 -- 52
			local codeLabel = pending and (zh and "会话码" or "Session code") or (zh and "一次性 PIN" or "One-time PIN") -- 53
			local description = pending and (zh and "核对浏览器中的会话码，一致后再批准。" or "Approve only if the code matches the browser.") or (zh and "在另一台设备打开上方地址，输入此 PIN。" or "Open this address on another device and enter this PIN.") -- 54
			local ____toNode_26 = toNode -- 57
			local ____React_createElement_25 = React.createElement -- 57
			local ____React_createElement_result_24 = React.createElement( -- 57
				"node", -- 57
				{ -- 57
					x = -viewWidth / 2, -- 57
					y = -viewHeight / 2, -- 57
					width = viewWidth, -- 57
					height = viewHeight, -- 57
					anchorX = 0, -- 57
					anchorY = 0, -- 57
					touchEnabled = true, -- 57
					swallowTouches = true, -- 57
					onTapped = close -- 57
				}, -- 57
				React.createElement(SceneSurface, {width = viewWidth, height = viewHeight, radius = 0, fillColor = goTheme.scrim}) -- 57
			) -- 57
			local ____React_createElement_23 = React.createElement -- 57
			local ____array_22 = __TS__SparseArrayNew( -- 57
				"node", -- 57
				{ -- 57
					x = safe.left + (safe.width - width) / 2 - viewWidth / 2, -- 57
					y = safe.bottom + (safe.height - height) / 2 - viewHeight / 2, -- 57
					width = width, -- 57
					height = height, -- 57
					anchorX = 0, -- 57
					anchorY = 0, -- 57
					touchEnabled = true, -- 57
					swallowTouches = true -- 57
				}, -- 57
				React.createElement(SceneSurface, { -- 57
					width = width, -- 57
					height = height, -- 57
					radius = 16, -- 57
					fillColor = goTheme.background, -- 57
					borderWidth = goTheme.borderWidth, -- 57
					borderColor = goTheme.border, -- 57
					shadow = true -- 57
				}), -- 57
				React.createElement(SceneSurface, { -- 57
					x = inset, -- 57
					y = height - 42, -- 57
					width = 30, -- 57
					height = 30, -- 57
					radius = 8, -- 57
					fillColor = goTheme.selected -- 57
				}), -- 57
				React.createElement(GoIcon, { -- 57
					name = "code", -- 57
					x = inset + 7, -- 57
					y = height - 35, -- 57
					size = 16, -- 57
					color = goTheme.brand -- 57
				}), -- 57
				React.createElement("label", { -- 57
					x = inset + 41, -- 57
					y = height - 27, -- 57
					anchorX = 0, -- 57
					fontName = goTheme.headingFont, -- 57
					fontSize = 18, -- 57
					text = "Web IDE", -- 57
					color3 = goTheme.text -- 57
				}), -- 57
				React.createElement(MobileButton, { -- 57
					tag = "mobile-web-ide-close", -- 57
					x = width - inset - 34, -- 57
					y = height - 44, -- 57
					width = 34, -- 57
					height = 34, -- 57
					text = "", -- 57
					icon = "close", -- 57
					onTapped = close -- 57
				}) -- 57
			) -- 57
			local ____state_url_21 -- 72
			if state.url then -- 72
				local ____React_createElement_20 = React.createElement -- 72
				local ____array_19 = __TS__SparseArrayNew("node", nil) -- 72
				local ____compact_10 -- 73
				if compact then -- 73
					____compact_10 = nil -- 73
				else -- 73
					____compact_10 = React.createElement("label", { -- 73
						x = inset, -- 73
						y = addressY + addressHeight + 12, -- 73
						anchorX = 0, -- 73
						fontName = goTheme.font, -- 73
						fontSize = 11, -- 73
						text = zh and "局域网地址" or "LAN address", -- 73
						color3 = goTheme.muted -- 73
					}) -- 73
				end -- 73
				__TS__SparseArrayPush( -- 73
					____array_19, -- 73
					____compact_10, -- 73
					React.createElement(SceneSurface, { -- 73
						x = inset, -- 73
						y = addressY, -- 73
						width = innerWidth, -- 73
						height = addressHeight, -- 73
						radius = goTheme.radius, -- 73
						fillColor = goTheme.panel, -- 73
						borderWidth = goTheme.borderWidth, -- 73
						borderColor = goTheme.border -- 73
					}), -- 73
					React.createElement("label", { -- 73
						tag = "mobile-web-ide-url", -- 73
						x = inset + 11, -- 73
						y = addressY + addressHeight / 2, -- 73
						anchorX = 0, -- 73
						textWidth = innerWidth - (pending and 22 or copyWidth + 20), -- 73
						alignment = "Left", -- 73
						fontName = goTheme.monoFont, -- 73
						fontSize = 13, -- 73
						text = state.url, -- 73
						color3 = goTheme.text -- 73
					}) -- 73
				) -- 73
				local ____temp_11 -- 80
				if not pending then -- 80
					____temp_11 = React.createElement( -- 80
						MobileButton, -- 80
						{ -- 80
							tag = "mobile-web-ide-copy", -- 80
							x = width - inset - copyWidth - 4, -- 80
							y = addressY + 4, -- 80
							width = copyWidth, -- 80
							height = addressHeight - 8, -- 80
							fontSize = 11, -- 80
							text = copied and (zh and "已复制" or "Copied") or (zh and "复制地址" or "Copy address"), -- 80
							onTapped = function() -- 80
								if state.url then -- 80
									App:setClipboardText(state.url) -- 83
									copied = true -- 83
									refresh(true) -- 83
								end -- 83
							end -- 83
						} -- 83
					) -- 83
				else -- 83
					____temp_11 = nil -- 83
				end -- 83
				__TS__SparseArrayPush( -- 83
					____array_19, -- 83
					____temp_11, -- 83
					React.createElement(SceneSurface, { -- 83
						x = inset, -- 83
						y = codeY, -- 83
						width = innerWidth, -- 83
						height = codeHeight, -- 83
						radius = goTheme.radius, -- 83
						fillColor = pending and pending.approved and goTheme.panelRaised or goTheme.selected, -- 83
						borderWidth = goTheme.borderWidth, -- 83
						borderColor = goTheme.border -- 83
					}) -- 83
				) -- 83
				local ____pending_approved_18 -- 87
				if pending and pending.approved then -- 87
					____pending_approved_18 = React.createElement( -- 87
						"node", -- 87
						nil, -- 87
						React.createElement(GoIcon, { -- 87
							name = "check", -- 87
							x = inset + 13, -- 87
							y = codeY + codeHeight / 2 - 8, -- 87
							size = 16, -- 87
							color = goTheme.info -- 87
						}), -- 87
						React.createElement("label", { -- 87
							x = inset + 39, -- 87
							y = codeY + codeHeight / 2, -- 87
							anchorX = 0, -- 87
							textWidth = innerWidth - 52, -- 87
							alignment = "Left", -- 87
							fontName = goTheme.font, -- 87
							fontSize = 13, -- 87
							text = zh and "已批准，请返回浏览器继续。" or "Approved. Continue in the browser.", -- 87
							color3 = goTheme.text -- 87
						}) -- 87
					) -- 87
				else -- 87
					____pending_approved_18 = React.createElement( -- 87
						"node", -- 87
						nil, -- 87
						React.createElement("label", { -- 87
							x = inset + 12, -- 87
							y = codeY + codeHeight - (compact and 12 or 17), -- 87
							anchorX = 0, -- 87
							fontName = goTheme.font, -- 87
							fontSize = 11, -- 87
							text = codeLabel, -- 87
							color3 = goTheme.text -- 87
						}), -- 87
						React.createElement("label", { -- 87
							tag = pending and "mobile-web-ide-session-code" or "mobile-web-ide-pin", -- 87
							x = inset + 12, -- 87
							y = codeY + (compact and 20 or 31), -- 87
							anchorX = 0, -- 87
							fontName = goTheme.monoFont, -- 87
							fontSize = compact and 24 or 32, -- 87
							text = pending and pending.confirmCode or state.pin, -- 87
							color3 = goTheme.brand -- 87
						}), -- 87
						React.createElement("label", { -- 87
							ref = countdown, -- 87
							x = width - inset - 12, -- 87
							y = codeY + (compact and 20 or 31), -- 87
							anchorX = 1, -- 87
							fontName = goTheme.monoFont, -- 87
							fontSize = 12, -- 87
							color3 = goTheme.muted -- 87
						}), -- 87
						React.createElement(SceneSurface, { -- 87
							x = inset + 12, -- 87
							y = codeY + 7, -- 87
							width = innerWidth - 24, -- 87
							height = 2, -- 87
							radius = 1, -- 87
							fillColor = goTheme.border -- 87
						}), -- 87
						React.createElement( -- 87
							"node", -- 87
							{ -- 87
								ref = progress, -- 87
								x = inset + 12, -- 87
								y = codeY + 7, -- 87
								anchorX = 0, -- 87
								anchorY = 0 -- 87
							}, -- 87
							React.createElement(SceneSurface, {width = innerWidth - 24, height = 2, radius = 1, fillColor = goTheme.brand}) -- 87
						), -- 87
						React.createElement("label", { -- 87
							x = inset, -- 87
							y = codeY - (compact and 7 or 12), -- 87
							anchorX = 0, -- 87
							anchorY = 1, -- 87
							textWidth = innerWidth, -- 87
							alignment = "Left", -- 87
							fontName = goTheme.font, -- 87
							fontSize = 12, -- 87
							text = description, -- 87
							color3 = goTheme.muted -- 87
						}), -- 87
						React.createElement( -- 87
							MobileButton, -- 107
							{ -- 107
								tag = pending and "mobile-web-ide-approve" or "mobile-web-ide-open", -- 107
								x = inset, -- 107
								y = compact and 10 or 15, -- 107
								width = innerWidth, -- 107
								height = compact and 32 or 40, -- 107
								primary = pending ~= nil, -- 107
								text = pending and (zh and "批准连接" or "Approve connection") or (zh and "在本机打开" or "Open on this device"), -- 107
								onTapped = function() -- 107
									if pending then -- 107
										options.approve(pending.sessionId) -- 111
										refresh(true) -- 111
									else -- 111
										App:openURL("http://localhost:8866") -- 112
									end -- 112
								end -- 110
							} -- 110
						) -- 110
					) -- 110
				end -- 110
				__TS__SparseArrayPush(____array_19, ____pending_approved_18) -- 110
				____state_url_21 = ____React_createElement_20(__TS__SparseArraySpread(____array_19)) -- 110
			else -- 110
				____state_url_21 = React.createElement("label", { -- 110
					tag = "mobile-web-ide-url", -- 110
					x = inset, -- 110
					y = height - 62, -- 110
					anchorX = 0, -- 110
					anchorY = 1, -- 110
					textWidth = innerWidth, -- 110
					alignment = "Left", -- 110
					fontName = goTheme.font, -- 110
					fontSize = 13, -- 110
					text = zh and "Web IDE 暂不可用" or "Web IDE is unavailable", -- 110
					color3 = goTheme.muted -- 110
				}) -- 110
			end -- 110
			__TS__SparseArrayPush(____array_22, ____state_url_21) -- 110
			local scene = ____toNode_26(____React_createElement_25( -- 57
				"node", -- 57
				nil, -- 57
				____React_createElement_result_24, -- 57
				____React_createElement_23(__TS__SparseArraySpread(____array_22)) -- 57
			)) -- 57
			if scene then -- 57
				host:addChild(scene) -- 120
			end -- 120
		end -- 120
		if countdown.current then -- 120
			local remaining = pending and math.max( -- 123
				0, -- 123
				pending.expiresAt - os.time() -- 123
			) or state.expiresIn -- 123
			local seconds = string.format( -- 124
				"%d", -- 124
				math.floor(remaining) -- 124
			) -- 124
			local text = zh and ("剩余 " .. seconds) .. " 秒" or seconds .. "s left" -- 125
			if countdown.current.text ~= text then -- 125
				countdown.current.text = text -- 126
			end -- 126
			if progress.current then -- 126
				progress.current.scaleX = math.min(1, remaining / (pending and (pending.ttl or 60) or 30)) -- 127
			end -- 127
		end -- 127
	end -- 29
	attachGamepad(host, {initialTag = "mobile-web-ide-close", onBack = close}) -- 130
	host:onAppEvent(function(event) -- 131
		if event == "BackButton" then -- 131
			close() -- 131
		end -- 131
	end) -- 131
	host:onAppChange(function(setting) -- 132
		if setting == "Size" or setting == "Locale" then -- 132
			refresh(true) -- 132
		end -- 132
	end) -- 132
	host:schedule(function() -- 133
		if HttpServer.wsConnectionCount > 0 then -- 133
			close() -- 134
			return true -- 134
		end -- 134
		refresh() -- 135
		return false -- 136
	end) -- 133
	refresh(true) -- 138
	return host -- 139
end -- 15
return ____exports -- 15