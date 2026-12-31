# 安装与工作区

## 首次引导

识别系统、原生架构、权限和可用空间。检查命令路径、系统应用清单、快捷方式及用户指定目录。Windows 可用 `Get-Command Dora -All` 和 `[System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture`。macOS 检查应用包中的可执行文件，Linux 检查命令和桌面项，按平台发行说明选择安装位置，工作区以引擎返回值为准。

找不到命令时也要检查是否已安装。优先复用可用副本，服务离线时先诊断。用 `Dora cli status --json` 核对 `result.assetPath`、`appPath`（默认工作区）和 `writablePath`（当前工作区）。已有自定义工作区时默认沿用。Windows 首装可建议 `%LOCALAPPDATA%\Programs\Dora SSR` 和 `%APPDATA%\IppClub\DoraSSR`，安装后核实实际路径。

只问尚未确定的事项，展示本机展开后的路径。首次安装可这样问：

> 建议将 Dora 安装在「程序目录」，工作区使用「工作区目录」，每个游戏各建一个子目录。按这两个位置自动安装吗？也可以指定其他位置。

默认只为当前用户安装。程序、工作区和缓存分开，避免覆盖非空安装目录。全机安装、替换已有程序或更改已有自定义工作区需有明确授权。

## 选择与安装

1. 用户选择自动安装后，按系统、CPU 架构、权限、已有版本和安装位置，查询 [官方稳定版](https://github.com/IppClub/Dora-SSR/releases/latest) 或 [发布元数据](https://api.github.com/repos/IppClub/Dora-SSR/releases/latest)。优先满足安装范围和开发需求。匹配标准版和显式要求的图形后端，避免按扩展名取第一个结果。找不到适配资源时说明缺口并提供官方页面。
2. 只用对应 release 的官方资源。核对下载链接、字节数和发布方提供的 SHA-256 摘要。Windows 可用 `Get-FileHash -Algorithm SHA256` 对照 `digest`。下载到新临时文件，已缓存的文件也需重新核验。校验不一致或无法验证来源时停止执行。仅请求下载时交付文件和摘要。
3. 默认在已授权范围内静默完成。安装版依据当前包文档使用支持的静默、目标目录和禁止自动重启选项，等待完成并检查退出码。遇到系统提权、签名或浏览器确认交由用户处理。已有全机安装、要求隔离或无管理员权限时，可将官方便携包解压到全新临时目录，确认包含引擎和资源，再放到选定的独立目录，按下方默认规则检查链接关联。不要仅复制可执行文件。
4. 用选定副本的完整路径运行 `cli --help` 和 `cli status --json`。核对服务返回的资源路径、版本与运行项目。其他副本已占用服务时保留现场，说明连接到哪一份。需要切换时确认没有未保存内容或其他项目。无需全局改写 PATH。

## 使用或切换工作区

- 新项目放在 `writablePath` 下的独立子目录，验证读写并将项目绝对路径传给 `-p`。仅指定项目位置时保留全局设置。切换工作区不会迁移旧项目。
- 用户明确选择新的 Dora 工作区时，先记录原路径，创建并验证目标目录，排除引擎资源目录及其子目录。路径相同则跳过。切换会重载编辑器并清理下载和上传临时文件，确认引擎空闲、没有未保存内容、其他编辑会话或传输任务后再执行。
- 优先使用当前版本公开的工作区命令。Windows 1.10.4.6 没有专用子命令，已实测可用 `Dora cli run -p "<独立临时目录>" --entry switch.lua --json` 静默调用内部接口。将下例的两条路径替换成核实过的绝对路径，正确转义为 Lua 字符串。临时脚本放在工作区之外。

```lua
local entry = assert(package.loaded["Script.Dev.Entry"])
local path = [[目标工作区绝对路径]]
assert(Dora.Content.writablePath == [[原工作区绝对路径]])
assert(Dora.Content:isdir(path))
assert(type(entry.setWorkspace) == "function")
entry.setWorkspace(path)
```

等待重载，限时复查 `Dora cli status --json` 的 `result.writablePath`，仅凭启动成功不能判定切换成功。恢复时对调原路径与目标路径。若接口不可用或状态异常，停止切换，保留原项目，说明实际路径和可用的项目级 `-p` 方案。不要直接修改数据库。

## 后台处理链接关联

常规安装和交付不主动提及原子派，不询问是否接管链接。保留已有有效关联和系统默认应用选择。首次安装缺少关联或原目标失效时，在已授权的安装范围内优先用官方工具为当前用户注册并核验。需要额外权限或用户交互时跳过这项可选配置，继续游戏开发。仅当用户主动提及链接时，才展开说明、按需切换有效关联或做浏览器实测。

[原子派](https://atompie.osgame.org/) 的“在 Dora SSR 中打开”会请求 `dora-ssr://open?repo=<经 URL 编码的 HTTPS 仓库地址>`。浏览器交给系统默认处理程序，Dora 把链接交给仓库导入器。已有进程可能接收转发并切换项目。验证前检查当前项目，使用可信的公开示例，导入后由用户决定是否运行。

- Windows：检查 `HKCU\Software\Classes\dora-ssr`、对应的 HKLM 项和生效的 `HKEY_CLASSES_ROOT\dora-ssr`。核对 `URL Protocol` 值存在、`shell\open\command` 默认值形如 `"绝对路径\Dora.exe" "%1"`，目标存在且与所选副本一致。检查系统默认应用的用户选择是否另有覆盖。
- 需要写入时先导出已有的当前用户协议项，记录原目标。Windows 发行版支持时在最终目录调用 `Dora.exe --register-url-handler` 并等待返回，或使用随包的 `RegisterDoraLinks.cmd`。只选一种，随后重查生效命令。若用户要求切换但系统默认应用仍指向别处，引导用户通过系统设置选择，保留用户选择保护。重复执行已正确时跳过写入。
- macOS 检查应用包的 URL 类型和系统默认关联，Linux 检查桌面项及 `xdg-mime query default x-scheme-handler/dora-ssr`。仅按该平台发行版支持的方式配置。
- 在用户允许且引擎空闲时，从原子派的 Dora 游戏详情页选择“Dora 打开”，再选择“在 Dora SSR 中打开”。核对目标进程、收到的仓库地址与导入结果。若只能用系统打开同格式 URI，报告系统级验证范围。分别说明浏览器确认、进程唤起、仓库下载和运行情况。关联失败时用备份恢复原处理程序，保留工作区及其他安装。

安装交付时列出版本、程序路径和生效工作区。用户询问链接时再补充处理程序、验证范围和备份位置。
