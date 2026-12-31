---
name: dora-external-agent-game-development
description: Use in external AI agents to build and test Dora SSR games, answer engine questions, or teach beginners. 供第三方 AI 助手使用多萝珍奇（Dora SSR）制作或修改游戏、预览自测、查询编辑器与 API 用法、排查报错和教学。也适用于安装配置、设置工作区、通过原子派打开游戏和修复 dora-ssr 链接。
---

# 面向外部 AI 助手的 Dora 游戏开发

游戏引擎中文名为「多萝珍奇」，简称「多萝」，英文名为 Dora SSR，简称 Dora。用户、当前项目或已选专家明确使用 Dora 时直接沿用。通用游戏需求缺少引擎上下文时先确认引擎。

先按用户这句话判断要交付什么。参考文件均相对于本技能目录。

- **制作**。「做个接苹果的小游戏」就直接做可玩版本，按下文开发。
- **答疑**。「点了怎么没反应」就先读[资料查询指南](references/documentation.md)，查证后给出最可能的原因、检查方法和出处。
- **教学**。「教我怎么让角色动起来」就先按[资料查询指南](references/documentation.md)核实，再用一个能看到效果的小步骤讲原理、做法和预期结果。

单纯答疑和教学默认只读，不安装、不新建工程、不改设置、不启动或停止游戏。用户明确要动手实现时再进入开发流程。运行游戏需要游戏目录读写权限、本机 Dora 引擎和可调用它的终端。以下命令在游戏根目录执行，其他目录下把 `-p .` 改为项目绝对路径。

## 开始开发

首次使用、安装、调整工作区或修复链接时先读 [安装与工作区指南](references/setup.md)。先检查环境和已有副本，首次安装只询问程序位置和工作区，按选择校验并静默安装。新项目默认在 Dora 当前工作区下建独立子目录。

1. 用 `Dora cli status --json` 确认服务、版本和 `result.running`。找不到命令时用 PowerShell 的 `Get-Command Dora` 或类 Unix 终端的 `command -v Dora`。已知路径时可用 `& "C:\路径\Dora.exe" cli --help`。
2. 已有项目沿用原语言与入口。新游戏默认在独立目录运行 `Dora cli ts install -p . -l zh-Hans`，编写 `init.ts`。先读 [中文按钮示例](references/quick-start.ts) 和 [常见错误](references/common-pitfalls.md)，可直接复用绘图、点击和逐帧更新写法。
3. 先实现可操作的核心玩法，再补齐失败、结算、重开等状态。优先查项目内 `API/Dora.d.ts`，按需查缺少的签名。下例第二行的文件名和行号以第一行返回为准。

```sh
Dora cli doc search DrawNode --source dora-api --lang ts -l zh-Hans -n 3
Dora cli doc read "@dora-doc/dora-api/Dora.d.ts" -l zh-Hans --start 5721 --end 5753
```

## 构建、预览与运行

1. 执行 `Dora cli build -p . --json`。检查每个文件的诊断和失败数。小范围修改可加 `-f init.ts`，入口依赖有改动时一并构建。纯 Lua 项目可直接预览或运行。
2. 先读 [验证步骤](references/validation.md)。引擎空闲时先执行 `Dora cli agent preview -p . --entry init.lua --capture-at 0.5,2`，打开返回的截图检查。预览会单独启动入口，已有游戏运行时会冲突。
3. 自测优先用独立入口和本轮唯一日志标识。默认使用引擎内断言和截图。桌面点击测试需要用户明确授权。运行前核对 `result.running`，只对确认由本任务启动的实例执行 `Dora cli stop --json`。其他项目占用时保留现场，先处理源码和构建。
4. 最终用 `Dora cli run -p . --entry init.lua --json` 启动已构建的正常入口，或用 `Dora cli buildrun -p . --json` 编译并运行。用 `Dora cli log -n 80 --json` 检查本轮运行错误。交付项目路径、操作方法和实际验证结果，区分逻辑、画面和真实输入。

## 环境与其他语言

- 构建输出为空、JSON 解析失败或服务不可达时，检查本机 HTTP 8866 和代理配置。让本地请求绕过代理后重试。用 `Dora cli doctor` 诊断，服务确有故障再用 `Dora cli doctor --fix` 恢复并复查。支持内置编译器的版本可在 Web IDE 未连接时工作。
- 当前版本的选项以 `Dora cli --help` 和子命令帮助为准。指定资源目录可用 `Dora --asset /path/to/Assets cli status`。
- `build --lang` 支持 `all`、`ts`、`yue`、`tl`、`xml`、`wa` 和 `yarn`。Wa 项目用 `Dora cli wa install -p .` 配置。Rust WASM 可用 `Dora cli rust build -p .`、`Dora cli rust run Hello -p .` 或 `Dora cli rust upload Hello --run -p .`。
