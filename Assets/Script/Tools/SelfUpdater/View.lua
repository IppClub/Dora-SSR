-- [ts]: View.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Color = ____Dora.Color -- 2
local Node = ____Dora.Node -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ImGui = require("ImGui") -- 3
local Updater = require("Tools.SelfUpdater.Service") -- 5
____exports.createUpdaterPanel = function() -- 7
	local node = Node() -- 8
	local confirm = false -- 9
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 10
	if Updater.getState().phase == "idle" then -- 10
		Updater.checkForUpdates() -- 11
	end -- 11
	node:schedule(function() -- 12
		local state = Updater.getState() -- 13
		local width = math.min(460, App.visualSize.width - 24) -- 14
		local height = math.min(600, App.visualSize.height - 24) -- 15
		ImGui.SetNextWindowPos( -- 16
			Vec2(App.visualSize.width / 2, App.visualSize.height / 2), -- 16
			"Always", -- 16
			Vec2(0.5, 0.5) -- 16
		) -- 16
		ImGui.SetNextWindowSize( -- 17
			Vec2(width, height), -- 17
			"Always" -- 17
		) -- 17
		ImGui.PushStyleVar( -- 18
			"WindowRounding", -- 18
			16, -- 18
			function() return ImGui.PushStyleVar( -- 18
				"WindowPadding", -- 18
				Vec2(20, 18), -- 18
				function() -- 18
					ImGui.Begin( -- 19
						"EngineUpdate", -- 19
						{"NoDecoration", "NoSavedSettings", "NoMove"}, -- 19
						function() -- 19
							ImGui.Text(zh and "引擎更新" or "Engine update") -- 20
							ImGui.Separator() -- 21
							ImGui.BeginChild( -- 22
								"UpdateContent", -- 22
								Vec2(0, -62), -- 22
								function() -- 22
									local title = state.phase == "checking" and (zh and "正在检查更新…" or "Checking for updates…") or (state.phase == "ready" and (zh and "更新已准备好" or "Update ready") or (state.ignored and (zh and "已忽略此版本" or "This version is ignored") or (state.available and (zh and "有可用更新" or "Update available") or (state.comparison == 1 and (zh and "当前版本高于稳定版" or "Newer than stable") or (state.comparison == 0 and (zh and "版本相同" or "Matching release version") or (zh and "检查引擎更新" or "Check engine updates")))))) -- 23
									ImGui.TextColored(App.themeColor, title) -- 30
									if state.targetVersion then -- 30
										ImGui.Text(state.targetVersion) -- 31
									end -- 31
									ImGui.TextDisabled(((zh and "当前版本" or "Installed") .. " ") .. state.currentVersion) -- 32
									ImGui.Dummy(Vec2(0, 10)) -- 33
									ImGui.Text(state.platform .. (state.packagePlatform and " · " .. state.packagePlatform or "")) -- 34
									local disabled = state.prepared or state.phase == "checking" or state.phase == "downloading" or state.phase == "canceling" or state.phase == "installing" -- 35
									local function sources() -- 36
										local changed, index = ImGui.Combo(zh and "更新源" or "Source", state.source == "AtomGit" and 1 or 2, {"AtomGit", "GitHub"}) -- 37
										if changed then -- 37
											Updater.checkForUpdates(index == 1 and "AtomGit" or "GitHub") -- 38
										end -- 38
									end -- 36
									if disabled then -- 36
										ImGui.BeginDisabled(sources) -- 40
									else -- 40
										sources() -- 40
									end -- 40
									if state.publishedAt then -- 40
										ImGui.TextWrapped(((zh and "发布时间" or "Published") .. ": ") .. state.publishedAt) -- 41
									end -- 41
									if state.packageSize then -- 41
										ImGui.TextDisabled(string.format("%.1f", state.packageSize / 1048576) .. " MiB") -- 42
									end -- 42
									if state.usedCache then -- 42
										ImGui.TextWrapped(zh and "离线缓存结果，不作为新版本提示。请联网重新检查。" or "Offline cached result. Check again online to confirm availability.") -- 43
									end -- 43
									if state.source == "GitHub" and state.comparison == 0 then -- 43
										ImGui.TextWrapped(zh and "GitHub 无法判断发布修订；如需修复，可在安装选项中重新下载。" or "GitHub cannot compare release revisions. Redownload under installation options.") -- 44
									end -- 44
									if state.message ~= "" then -- 44
										ImGui.TextWrapped(state.message) -- 45
									end -- 45
									if state.canIgnore and ImGui.Button( -- 45
										zh and "忽略此版本" or "Ignore this version", -- 46
										Vec2(-1, 32) -- 46
									) then -- 46
										if Updater.ignoreUpdate() then -- 46
											node:removeFromParent(true) -- 47
										end -- 47
									end -- 47
									if state.progress then -- 47
										ImGui.TextWrapped(state.progress.message) -- 50
										ImGui.ProgressBar( -- 51
											state.progress.progress, -- 51
											Vec2(-1, 22) -- 51
										) -- 51
									end -- 51
									if state.releaseUrl and ImGui.Button( -- 51
										zh and "查看发布说明" or "Release notes", -- 53
										Vec2(-1, 32) -- 53
									) then -- 53
										App:openURL(state.releaseUrl) -- 53
									end -- 53
									if state.platform == "Linux" then -- 53
										ImGui.TextWrapped(zh and "请在引擎所在设备通过 PPA / apt 更新：\nsudo apt update\nsudo apt install --only-upgrade dora-ssr" or "Update on the engine device via PPA / apt:\nsudo apt update\nsudo apt install --only-upgrade dora-ssr")
									end -- 54
									if ImGui.CollapsingHeader(zh and "安装选项与校验信息" or "Installation and verification") then -- 54
										ImGui.TextWrapped(zh and "保留项目与设置。安装前验证文件大小和 SHA-256；AtomGit 同时验证发布签名。" or "Projects and settings are preserved. Size and SHA-256 are checked; AtomGit also verifies release signatures.") -- 56
										if state.platform == "macOS" then -- 56
											ImGui.TextWrapped(zh and "Homebrew 用户也可继续使用 brew upgrade。" or "Homebrew installations can also use brew upgrade.") -- 57
										end -- 57
										if state.canDownload and state.comparison == 0 and ImGui.Button(zh and "重新下载安装包" or "Redownload package") then -- 57
											Updater.downloadUpdate() -- 58
										end -- 58
										if state.prepared and state.phase ~= "installing" and ImGui.Button(zh and "丢弃安装包" or "Discard package") then -- 58
											confirm = false -- 59
											Updater.discardPrepared() -- 59
										end -- 59
									end -- 59
									if confirm then -- 59
										ImGui.TextWrapped(zh and "请先保存作品。确认后将退出并重启引擎，Android 将打开系统安装器。" or "Save your work first. Installation exits and restarts the engine, or opens the Android installer.") -- 61
									end -- 61
								end -- 22
							) -- 22
							ImGui.Separator() -- 63
							local cancelable = state.phase == "checking" or state.phase == "downloading" -- 64
							if ImGui.Button( -- 64
								confirm and (zh and "返回" or "Back") or (cancelable and (zh and "取消" or "Cancel") or (state.prepared and (zh and "稍后安装" or "Later") or (zh and "重新检查" or "Check again"))), -- 65
								Vec2((width - 52) / 2, 40) -- 65
							) then -- 65
								if confirm then -- 65
									confirm = false -- 66
								elseif cancelable then -- 66
									Updater.cancelOperation() -- 67
								elseif state.prepared then -- 67
									node:removeFromParent(true) -- 68
								else -- 68
									Updater.checkForUpdates() -- 69
								end -- 69
							end -- 69
							ImGui.SameLine() -- 71
							local function action() -- 72
								if ImGui.Button( -- 72
									state.prepared and (confirm and (zh and "确认安装" or "Confirm install") or (zh and "安装并重启" or "Install and restart")) or (zh and "下载更新" or "Download update"), -- 73
									Vec2((width - 52) / 2, 40) -- 73
								) then -- 73
									if state.prepared then -- 73
										if confirm then -- 73
											confirm = false -- 74
											Updater.installUpdate(true) -- 74
										else -- 74
											confirm = true -- 74
										end -- 74
									else -- 74
										Updater.downloadUpdate() -- 75
									end -- 75
								end -- 75
							end -- 72
							if state.comparison == -1 and state.canDownload or state.phase == "ready" then -- 72
								ImGui.PushStyleColor( -- 78
									"Button", -- 78
									App.themeColor, -- 78
									function() return ImGui.PushStyleColor( -- 78
										"Text", -- 78
										Color(4279702282), -- 78
										action -- 78
									) end -- 78
								) -- 78
							else -- 78
								ImGui.BeginDisabled(action) -- 79
							end -- 79
						end -- 19
					) -- 19
				end -- 18
			) end -- 18
		) -- 18
		return false -- 82
	end) -- 12
	return node -- 84
end -- 7
return ____exports -- 7