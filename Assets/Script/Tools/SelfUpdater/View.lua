-- [ts]: View.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Color = ____Dora.Color -- 2
local Node = ____Dora.Node -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ImGui = require("ImGui") -- 3
local Updater = require("Tools.SelfUpdater.Service") -- 5
local ____ToolNavigation = require("ToolNavigation") -- 6
local backToTools = ____ToolNavigation.backToTools -- 6
local finishTool = ____ToolNavigation.finishTool -- 6
local toolReturnTarget = ____ToolNavigation.toolReturnTarget -- 6
____exports.createUpdaterPanel = function() -- 8
	local node = Node() -- 9
	local target = toolReturnTarget() -- 10
	local confirm = false -- 11
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 12
	if Updater.getState().phase == "idle" then -- 12
		Updater.checkForUpdates() -- 13
	end -- 13
	node:schedule(function() -- 14
		local state = Updater.getState() -- 15
		local width = math.min(460, App.visualSize.width - 24) -- 16
		local height = math.min(600, App.visualSize.height - 24) -- 17
		ImGui.SetNextWindowPos( -- 18
			Vec2(App.visualSize.width / 2, App.visualSize.height / 2), -- 18
			"Always", -- 18
			Vec2(0.5, 0.5) -- 18
		) -- 18
		ImGui.SetNextWindowSize( -- 19
			Vec2(width, height), -- 19
			"Always" -- 19
		) -- 19
		ImGui.PushStyleVar( -- 20
			"WindowRounding", -- 20
			16, -- 20
			function() return ImGui.PushStyleVar( -- 20
				"WindowPadding", -- 20
				Vec2(20, 18), -- 20
				function() -- 20
					ImGui.Begin( -- 21
						"EngineUpdate", -- 21
						{"NoDecoration", "NoSavedSettings", "NoMove"}, -- 21
						function() -- 21
							if target then -- 21
								backToTools(zh, target) -- 23
								ImGui.SameLine() -- 24
							end -- 24
							ImGui.Text(zh and "引擎更新" or "Engine update") -- 26
							ImGui.Separator() -- 27
							ImGui.BeginChild( -- 28
								"UpdateContent", -- 28
								Vec2(0, -62), -- 28
								function() -- 28
									local title = state.phase == "checking" and (zh and "正在检查更新…" or "Checking for updates…") or (state.phase == "ready" and (zh and "更新已准备好" or "Update ready") or (state.ignored and (zh and "已忽略此版本" or "This version is ignored") or (state.available and (zh and "有可用更新" or "Update available") or (state.comparison == 1 and (zh and "当前版本高于稳定版" or "Newer than stable") or (state.comparison == 0 and (zh and "版本相同" or "Matching release version") or (zh and "检查引擎更新" or "Check engine updates")))))) -- 29
									ImGui.TextColored(App.themeColor, title) -- 36
									if state.targetVersion then -- 36
										ImGui.Text(state.targetVersion) -- 37
									end -- 37
									ImGui.TextDisabled(((zh and "当前版本" or "Installed") .. " ") .. state.currentVersion) -- 38
									ImGui.Dummy(Vec2(0, 10)) -- 39
									ImGui.Text(state.platform .. (state.packagePlatform and " · " .. state.packagePlatform or "")) -- 40
									local disabled = state.prepared or state.phase == "checking" or state.phase == "downloading" or state.phase == "canceling" or state.phase == "installing" -- 41
									local function sources() -- 42
										local changed, index = ImGui.Combo(zh and "更新源" or "Source", state.source == "AtomGit" and 1 or 2, {"AtomGit", "GitHub"}) -- 43
										if changed then -- 43
											Updater.checkForUpdates(index == 1 and "AtomGit" or "GitHub") -- 44
										end -- 44
									end -- 42
									if disabled then -- 42
										ImGui.BeginDisabled(sources) -- 46
									else -- 46
										sources() -- 46
									end -- 46
									if state.publishedAt then -- 46
										ImGui.TextWrapped(((zh and "发布时间" or "Published") .. ": ") .. state.publishedAt) -- 47
									end -- 47
									if state.packageSize then -- 47
										ImGui.TextDisabled(string.format("%.1f", state.packageSize / 1048576) .. " MiB") -- 48
									end -- 48
									if state.usedCache then -- 48
										ImGui.TextWrapped(zh and "离线缓存结果，不作为新版本提示。请联网重新检查。" or "Offline cached result. Check again online to confirm availability.") -- 49
									end -- 49
									if state.source == "GitHub" and state.comparison == 0 then -- 49
										ImGui.TextWrapped(zh and "GitHub 无法判断发布修订；如需修复，可在安装选项中重新下载。" or "GitHub cannot compare release revisions. Redownload under installation options.") -- 50
									end -- 50
									if state.message ~= "" then -- 50
										ImGui.TextWrapped(state.message) -- 51
									end -- 51
									if state.canIgnore and ImGui.Button( -- 51
										zh and "忽略此版本" or "Ignore this version", -- 52
										Vec2(-1, 32) -- 52
									) then -- 52
										if Updater.ignoreUpdate() then -- 52
											node:removeFromParent(true) -- 53
										end -- 53
									end -- 53
									if state.progress then -- 53
										ImGui.TextWrapped(state.progress.message) -- 56
										ImGui.ProgressBar( -- 57
											state.progress.progress, -- 57
											Vec2(-1, 22) -- 57
										) -- 57
									end -- 57
									if state.releaseUrl and ImGui.Button( -- 57
										zh and "查看发布说明" or "Release notes", -- 59
										Vec2(-1, 32) -- 59
									) then -- 59
										App:openURL(state.releaseUrl) -- 59
									end -- 59
									if state.platform == "Linux" then -- 59
										ImGui.TextWrapped(zh and "请在引擎所在设备通过 PPA / apt 更新：\nsudo apt update\nsudo apt install --only-upgrade dora-ssr" or "Update on the engine device via PPA / apt:\nsudo apt update\nsudo apt install --only-upgrade dora-ssr")
									end -- 60
									if ImGui.CollapsingHeader(zh and "安装选项与校验信息" or "Installation and verification") then -- 60
										ImGui.TextWrapped(zh and "保留项目与设置。安装前验证文件大小和 SHA-256；AtomGit 同时验证发布签名。" or "Projects and settings are preserved. Size and SHA-256 are checked; AtomGit also verifies release signatures.") -- 62
										if state.platform == "macOS" then -- 62
											ImGui.TextWrapped(zh and "Homebrew 用户也可继续使用 brew upgrade。" or "Homebrew installations can also use brew upgrade.") -- 63
										end -- 63
										if state.canDownload and state.comparison == 0 and ImGui.Button(zh and "重新下载安装包" or "Redownload package") then -- 63
											Updater.downloadUpdate() -- 64
										end -- 64
										if state.prepared and state.phase ~= "installing" and ImGui.Button(zh and "丢弃安装包" or "Discard package") then -- 64
											confirm = false -- 65
											Updater.discardPrepared() -- 65
										end -- 65
									end -- 65
									if confirm then -- 65
										ImGui.TextWrapped(zh and "请先保存作品。确认后将退出并重启引擎，Android 将打开系统安装器。" or "Save your work first. Installation exits and restarts the engine, or opens the Android installer.") -- 67
									end -- 67
								end -- 28
							) -- 28
							ImGui.Separator() -- 69
							local cancelable = state.phase == "checking" or state.phase == "downloading" -- 70
							if ImGui.Button( -- 70
								confirm and (zh and "返回" or "Back") or (cancelable and (zh and "取消" or "Cancel") or (state.prepared and (zh and "稍后安装" or "Later") or (zh and "重新检查" or "Check again"))), -- 71
								Vec2((width - 52) / 2, 40) -- 71
							) then -- 71
								if confirm then -- 71
									confirm = false -- 72
								elseif cancelable then -- 72
									Updater.cancelOperation() -- 73
								elseif state.prepared then -- 73
									if target then -- 73
										finishTool() -- 75
									else -- 75
										node:removeFromParent(true) -- 76
									end -- 76
								else -- 76
									Updater.checkForUpdates() -- 78
								end -- 78
							end -- 78
							ImGui.SameLine() -- 80
							local function action() -- 81
								if ImGui.Button( -- 81
									state.prepared and (confirm and (zh and "确认安装" or "Confirm install") or (zh and "安装并重启" or "Install and restart")) or (zh and "下载更新" or "Download update"), -- 82
									Vec2((width - 52) / 2, 40) -- 82
								) then -- 82
									if state.prepared then -- 82
										if confirm then -- 82
											confirm = false -- 83
											Updater.installUpdate(true) -- 83
										else -- 83
											confirm = true -- 83
										end -- 83
									else -- 83
										Updater.downloadUpdate() -- 84
									end -- 84
								end -- 84
							end -- 81
							if state.comparison == -1 and state.canDownload or state.phase == "ready" then -- 81
								ImGui.PushStyleColor( -- 87
									"Button", -- 87
									App.themeColor, -- 87
									function() return ImGui.PushStyleColor( -- 87
										"Text", -- 87
										Color(4279702282), -- 87
										action -- 87
									) end -- 87
								) -- 87
							else -- 87
								ImGui.BeginDisabled(action) -- 88
							end -- 88
						end -- 21
					) -- 21
				end -- 20
			) end -- 20
		) -- 20
		return false -- 91
	end) -- 14
	return node -- 93
end -- 8
return ____exports -- 8