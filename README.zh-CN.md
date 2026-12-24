# 多萝珍奇引擎（Dora SSR）

<table align="center" width="100%">
<tr>
<td width="20%" valign="middle" align="center">
<img src='Docs/static/img/site/dora.svg' alt='Dora SSR' width='100%'/>
<br/>
<sub>Web IDE · Coding Agent</sub><br/>
<sub>真机开发游戏引擎</sub>
</td>
<td width="80%" valign="middle" align="center">
<img src='Docs/static/img/art/derivative/dora-toto.webp' alt='Dora SSR hero' width='100%'/>
</td>
</tr>
</table>

#### [English](README.md) | 中文

[![Release](https://img.shields.io/github/v/release/IppClub/Dora-SSR?color=blue)](https://github.com/IppClub/Dora-SSR/releases/latest)
[![Discord](https://img.shields.io/discord/1105021755426353152?color=5865F2&label=Discord&logo=discord&logoColor=white&style=flat)](https://discord.gg/ZfNBSKXnf9)
[![QQ群](https://img.shields.io/badge/QQ%E7%BE%A4-512620381-blue?style=flat&logo=qq&logoColor=white)](https://qm.qq.com/q/VnzYhvCDgy)
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/IppClub/Dora-SSR)
[![OpenAtom](https://img.shields.io/badge/%E5%BC%80%E6%94%BE%E5%8E%9F%E5%AD%90%E5%BC%80%E6%BA%90%E5%9F%BA%E9%87%91%E4%BC%9A-%E5%AD%B5%E5%8C%96%E4%B8%AD-blue)](https://openatom.org/project/RJHufNnSKtDZ)

Dora SSR 是一款跨平台游戏引擎，直接运行在游戏的目标设备上——手机、掌机或桌面电脑。通过同一网络内任意浏览器打开内置的 Web IDE，即可针对真实运行时编写、检查与迭代代码，而不是脱离设备的预览；引擎还内置了 AI 编程智能体与多引擎兼容运行能力。支持原生运行于 `Android`、`iOS`、`Windows`、`macOS`、`Linux` 与 [鸿蒙](https://github.com/IppClub/ohos_dora_ssr/blob/main/README.zh-CN.md)。无需安装即可通过 [Dora Studio](https://dora-ssr.net/zh-Hans/studio/) 和[网页游戏画廊](https://dora-ssr.net/zh-Hans/play)在浏览器中在线试玩并改编源码，完成的作品也可导出为 Windows x64 ZIP、Android APK 或 WebAssembly 网页版。

<div align='center'>

<img src='Docs/static/img/article/detail-zh.svg' alt='Dora SSR 工作方式：引擎运行在目标设备上，Web IDE 通过局域网从浏览器接入' width='880px'/>

</div>

<div align='center'>

<img src='Docs/static/img/showcase/web-ide-retina.webp' alt='Dora SSR Web IDE 编辑 TypeScript 项目，与设备上运行的引擎实时相连'/>

<sub>浏览器中的 Web IDE，实时编辑运行在设备上的代码。</sub>

</div>

## 为什么选择 Dora SSR

- **针对真实运行时开发。** 引擎运行在目标设备上，浏览器只是一扇窗。所改即所运行——没有模拟器、没有导出步骤、也没有脱离设备的预览。在手机与开源掌机上，**Go 模式**还提供适配触控与手柄的作品流界面，支持本地试玩、作品包分享与端上 AI Remix。
- **浏览器里的完整工具链——也可在线即用。** Web IDE 提供项目文件、类型化编辑、补全、诊断与定义跳转，并内置动画、粒子、物理、剧本、Git 等常用编辑器。想零安装体验，可直接打开 [Dora Studio](https://dora-ssr.net/zh-Hans/studio/) 在浏览器中编辑、编译并试玩。
- **内置 AI 编程智能体。** [编程智能体](Assets/Script/Lib/Agent) 将 LLM 辅助开发带入 Web IDE 与 Go 模式 Remix——支持计划/执行双模式、项目技能、持久记忆、API 查询、安全编辑、构建检查、运行时验证、子智能体派发，以及桌面端**本地 CLI Agent**（如 Codex、Claude Code）接入。
- **开箱即用的多引擎兼容宿主。** 在 Dora 场景中原生态运行 **Godot 4**（GDScript）、**LÖVE 11.5** 与 **TIC-80** 项目，自带项目模板、资源导入与统一启动发现。

<div align='center'>

<img src='Docs/static/img/showcase/dev-everywhere.webp' alt='Dora SSR 运行在掌机和桌面设备上，由笔记本电脑进行编辑' width='640px'/>

<sub>引擎在设备上，开发随时随地。</sub>

</div>

### 内置编程智能体

支持在**计划**模式对齐方案、在**执行**模式修改代码并完成构建检查与运行验证。智能体贯穿 Web IDE 与手机/掌机 **Go 模式 Remix**，具备持久记忆、项目技能（涵盖可选视觉模型看图自检、语音听写输入以及程序化 `AudioSynth` / MIDI 音频生成）、子智能体派发，并在桌面端支持接入本地 CLI 智能体。

<div align='center'>

<img src='Docs/static/img/showcase/dora-agent-retina.webp' alt='编程智能体在 Dora SSR 内完成项目分析任务'/>

</div>

## 内置编辑器

常见的游戏制作任务都在 Web IDE 内完成：

<table>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-animation-editor.webp' alt='动画编辑器' width='100%'/>
<sub><b>动画编辑器</b> —— 骨骼动画时间线</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-particle-editor.webp' alt='粒子编辑器' width='100%'/>
<sub><b>粒子编辑器</b> —— 实时预览特效</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-physics-editor.webp' alt='物理编辑器' width='100%'/>
<sub><b>物理编辑器</b> —— 编辑碰撞体</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-yarn-editor.webp' alt='Yarn 剧本编辑器' width='100%'/>
<sub><b>Yarn 编辑器</b> —— 剧本与节点图</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-visual-script-editor.webp' alt='可视化脚本编辑器' width='100%'/>
<sub><b>可视化脚本编辑器</b> —— 用节点搭建逻辑</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-spine-animation.webp' alt='Spine 动画预览' width='100%'/>
<sub><b>Spine 预览</b> —— 检查骨骼动画数据</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-git-client.webp' alt='Git 客户端' width='100%'/>
<sub><b>Git 客户端</b> —— 提交历史与变更</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-3d-debugging.webp' alt='运行时性能分析与调试控制台' width='100%'/>
<sub><b>性能分析器</b> —— 运行时调试与剖析</sub>
</td>
</tr>
</table>

此外还内置：TIC-80 编辑器、瓦片地图支持、Excel 到数据库的工作流、Scratch 风格的 Blockly 可视化编程、MP4 转 OGV 视频转换器、引擎设置面板，以及专用仓库导入工具（支持 `dora-ssr://` 协议链接、GitHub / AtomGit / Gitee / GitCode 与 Git LFS）。

## 运行时能力

- **场景与 3D** —— 树形 2D / 3D 场景、易用的 [ECS](https://dora-ssr.net/zh-Hans/docs/tutorial/using-ecs) 模块、glTF 模型与 PBR / IBL 渲染、HDR 输出、多光源级联阴影与大气雾效、3D 骨骼与程序化动画（多层混合、IK、SpringBone、`Tween3D`）、3D 粒子与拖尾，以及 **Jolt** 3D 物理。
- **多引擎宿主** —— 在 Dora 中原生嵌入并运行 **Godot 4**（[`GodotNode`](https://dora-ssr.net/zh-Hans/docs/tutorial/Using%20Nodes/using-godot-node)）、**LÖVE 11.5**（[`LoveNode`](https://dora-ssr.net/zh-Hans/docs/tutorial/Using%20Nodes/using-love2d)）与 **TIC-80** 项目，自带项目模板、资源导入缓存与统一启动发现。
- **2D 制作** —— Spine2D、DragonBones、内置骨骼动画、[PlayRho](https://github.com/louis-langholtz/PlayRho) 物理、瓦片地图、粒子与复古 TIC-80 内容。
- **图形与媒体** —— 异步资源加载、WebP / PNG 纹理、Ogg/Theora 视频、多格式空间音效（支持播放时钟控制与原生 Ogg 编码）、运行时 shader 编译、Effekseer、NanoVG、ImGui 与 TrueType 字体渲染。
- **原生设备 I/O（SDL3）** —— 摄像头视频采集、麦克风 PCM 录音、加速度计与陀螺仪运动传感器、离线二维码解码、可变 RGBA 纹理，以及完善的手柄导航与震动支持。
- **UI 与叙事** —— CSS Flex 布局、响应式 TSX 界面与 [Yarn Spinner](https://www.yarnspinner.dev) 故事系统。
- **数据** —— 异步访问 [SQLite](https://www.sqlite.org)，并提供 Excel 到数据库的工作流。
- **游戏模式** —— [2D 平台游戏](https://dora-ssr.net/zh-Hans/docs/example/Platformer%20Tutorial/start)的可复用逻辑与 AI 框架，以及机器学习玩法框架。

<div align='center'>

<img src='Docs/static/img/showcase/dora-3d-model.webp' alt='Dora SSR 中的 3D 头盔模型与异步加载诊断信息' width='640px'/>

</div>

## 开发语言

用团队熟悉的语言编写游戏代码——它们调用的是同一套引擎 API：

![Lua](https://img.shields.io/badge/Lua-2C2D72?logo=lua&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)
![TSX](https://img.shields.io/badge/TSX-3178C6)
![Teal](https://img.shields.io/badge/Teal-00757A)
![YueScript](https://img.shields.io/badge/YueScript-7C5CBF)
![Wa](https://img.shields.io/badge/Wa-00A97F)
![Rust](https://img.shields.io/badge/Rust-CE422B?logo=rust&logoColor=white)
![C#](https://img.shields.io/badge/C%23-68217A)

更习惯积木块而不是代码？Blockly 提供 Scratch 风格的可视化编程，适合教学与原型开发。

<div align='center'>

<img src='Docs/static/img/showcase/blockly-zh.webp' alt='Dora SSR 中的 Blockly 可视化编程' width='480px'/>

</div>

TSX 尝鲜——使用 React 风格 API 声明式地搭建场景，由 [TSTL](https://typescripttolua.github.io) 编译：

```tsx
import { React, toNode } from 'DoraX';
import { Ease } from 'Dora';

toNode(
  <sprite file='Image/logo.png'>
    <sequence>
      <event name="Count" param="3"/>
      <delay time={1}/>
      <event name="Count" param="2"/>
      <delay time={1}/>
      <event name="Count" param="1"/>
      <delay time={1}/>
      <scale time={0.1} start={1} stop={0.5}/>
      <scale time={0.5} start={0.5} stop={1} easing={Ease.OutBack}/>
    </sequence>
  </sprite>
)?.slot("Count", (_, param) => print(param));
```

<div align='center'>

<img src='Docs/static/img/showcase/dora-tsx-reactive-ui.webp' alt='Dora SSR 的 TSX 代码与原生运行时中渲染的响应式 UI' width='640px'/>

<sub>TSX 代码与其渲染出的响应式界面，实时运行在原生运行时中。</sub>

</div>

<details>
<summary><b>全部支持语言的 Hello World</b></summary>

<br/>

**Lua**

```lua
local _ENV = Dora

local sprite = Sprite("Image/logo.png")
sprite:once(function()
  for i = 3, 1, -1 do
    print(i)
    sleep(1)
  end
  print("Hello World")
  sprite:perform(Sequence(
    Scale(0.1, 1, 0.5),
    Scale(0.5, 0.5, 1, Ease.OutBack)
  ))
end)
```

**Teal**

```lua
local sleep <const> = require("sleep")
local Ease <const> = require("Ease")
local Scale <const> = require("Scale")
local Sequence <const> = require("Sequence")
local Sprite <const> = require("Sprite")

local sprite = Sprite("Image/logo.png")
if not sprite is nil then
  sprite:once(function()
    for i = 3, 1, -1 do
      print(i)
      sleep(1)
    end
    print("Hello World")
    sprite:perform(Sequence(
      Scale(0.1, 1, 0.5),
      Scale(0.5, 0.5, 1, Ease.OutBack)
    ))
  end)
end
```

**YueScript** —— 有关 Dora SSR 所支持的这门小众语言的故事在[这里](https://dora-ssr.net/zh-Hans/blog/2024/4/17/a-moon-script-tale)。

```moonscript
_ENV = Dora

with Sprite "Image/logo.png"
   \once ->
     for i = 3, 1, -1
       print i
       sleep 1
     print "Hello World!"
     \perform Sequence(
       Scale 0.1, 1, 0.5
       Scale 0.5, 0.5, 1, Ease.OutBack
     )
```

**TypeScript**

```typescript
import { Sprite, Ease, Scale, Sequence, sleep } from 'Dora';

const sprite = Sprite("Image/logo.png");
if (sprite) {
  sprite.once(() => {
    for (let i of $range(3, 1, -1)) {
      print(i);
      sleep(1);
    }
    print("Hello World");
    sprite.perform(Sequence(
      Scale(0.1, 1, 0.5),
      Scale(0.5, 0.5, 1, Ease.OutBack)
    ))
  });
}
```

**TSX 响应式风格** —— `toNode()` 适合一次性的静态场景构建；需要根据数据变化更新 TSX 树时，可以使用 `createRoot()` 配合 `signal()` 进行 diff 渲染。新手教程参见[这里](https://dora-ssr.net/zh-Hans/blog/2024/4/25/tsx-dev-intro)。

```tsx
import { React, createRoot, signal } from 'DoraX';
import { Director } from 'Dora';

const count = signal(0);
const root = createRoot(Director.entry);

root.render(() => (
  <label fontName="sarasa-mono-sc-regular" fontSize={30}>
    Count: {count.value}
  </label>
));

count.value += 1;
```

**Wa** —— 作为脚本语言运行在 Dora SSR 内置的 WASM 运行时上，并获得热重载的开发体验。

```go
import "dora"

func init {
  sprite := dora.NewSpriteWithFile("Image/logo.png")
  sprite.RunActionDef(
    dora.ActionDefSequence(&[]dora.ActionDef{
      dora.ActionDefEvent("Count", "3"),
      dora.ActionDefDelay(1),
      dora.ActionDefEvent("Count", "2"),
      dora.ActionDefDelay(1),
      dora.ActionDefEvent("Count", "1"),
      dora.ActionDefDelay(1),
      dora.ActionDefScale(0.1, 1, 0.5, dora.EaseLinear),
      dora.ActionDefScale(0.5, 0.5, 1, dora.EaseOutBack),
    }),
    false,
  )
  sprite.Slot("Count", func(stack: dora.CallStack) {
    stack.Pop()
    param, _ := stack.PopStr()
    dora.Println(param)
  })
}
```

**Rust** —— 编写 Rust 代码并构建为名为 `init.wasm` 的 WASM 文件，上传到引擎中加载运行。详情见[这里](https://dora-ssr.net/zh-Hans/blog/2024/4/15/rusty-game-dev)。

```rust
use dora_ssr::*;

fn main () {
  let mut sprite = match Sprite::with_file("Image/logo.png") {
    Some(sprite) => sprite,
    None => return,
  };
  let mut sprite_clone = sprite.clone();
  sprite.schedule(once(move |mut co| async move {
    for i in (1..=3).rev() {
      p!("{}", i);
      sleep!(co, 1.0);
    }
    p!("Hello World");
    sprite_clone.perform_def(ActionDef::sequence(&vec![
      ActionDef::scale(0.1, 1.0, 0.5, EaseType::Linear),
      ActionDef::scale(0.5, 0.5, 1.0, EaseType::OutBack),
    ]));
  }));
}
```

**C#** —— 基于 C ABI 与 P/Invoke 的 Windows 原生绑定（.NET 8），详情见 [Tools/dora-cs](Tools/dora-cs/README.zh-CN.md)。

```csharp
using Dora;
using System.Collections;

App.Run(() =>
{
    var node = new Sprite(Nvg.GetDoraSSR());
    node.Schedule(Co.Once(run));
    IEnumerator run()
    {
        for (int i = 3; i >= 1; i--)
        {
            Log.Info($"{i}");
            yield return Co.Seconds(1.0);
        }
        Log.Info("Hello World");
        node.Perform(ActionDef.Sequence(
        [
            ActionDef.Scale(0.1f, 1.0f, 0.5f),
            ActionDef.Scale(0.5f, 0.5f, 1.0f, EaseType.OutBack),
        ]));
    }
});
```

</details>

## 使用 Dora SSR 制作的游戏

<table>
<tr>
<td width='50%' align='center' valign='top'>
<b>余烬航线（Ember Run）</b> · <a href="https://dora-ssr.net/zh-Hans/play/?game=ember-run">试玩</a> · <a href="https://dora-ssr.net/zh-Hans/studio/?sample=ember-run">改编</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Ember%20Run">源码</a>
<img src='Docs/static/img/showcase/EmberRun.webp' alt='余烬航线 3D 浮空艇竞速游戏画面' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>灵数奇缘 · 开场动画</b> · <a href="https://dora-ssr.net/zh-Hans/play/?game=lsd-opening">试玩</a> · <a href="https://dora-ssr.net/zh-Hans/studio/?sample=lsd-opening">改编</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/LSD-Opening">源码</a>
<img src='Docs/static/img/showcase/LSDOpening.webp' alt='灵数奇缘 3D 实时开场动画画面' width='100%'/>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<b>钢铁风暴（Steel Tempest）</b> · <a href="https://dora-ssr.net/zh-Hans/play/?game=steel-tempest">试玩</a> · <a href="https://dora-ssr.net/zh-Hans/studio/?sample=steel-tempest">改编</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Steel%20Tempest">源码</a>
<img src='Docs/static/img/showcase/SteelTempest.webp' alt='钢铁风暴 3D 机甲整备界面画面' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>Loli War</b> · <a href="https://dora-ssr.net/zh-Hans/play/?game=loli-war">试玩</a> · <a href="https://dora-ssr.net/zh-Hans/studio/?sample=loli-war">改编</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Loli%20War">源码</a>
<img src='Docs/static/img/showcase/LoliWar.webp' alt='Loli War 游戏画面' width='100%'/>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<b>越维（Signal Run）</b> · <a href="https://dora-ssr.net/zh-Hans/play/?game=signal-run">试玩</a> · <a href="https://dora-ssr.net/zh-Hans/studio/?sample=signal-run">改编</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Signal%20Run">源码</a>
<img src='Docs/static/img/showcase/SignalRun.webp' alt='越维 TIC-80 像素飞行游戏画面' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>灵数奇缘（Luv Sense Digital）</b> · <a href="https://github.com/IppClub/LSD">源码</a>
<img src='Docs/static/img/showcase/LuvSenseDigital.webp' alt='灵数奇缘游戏画面' width='100%'/>
</td>
</tr>
</table>

- 打开[网页游戏画廊](https://dora-ssr.net/zh-Hans/play)，无需安装即可在浏览器中直接试玩上述与更多作品，也可点击**改编**在 [Dora Studio](https://dora-ssr.net/zh-Hans/studio/) 中实时编辑源码。
- 参考 [Dora-Example](https://github.com/IppClub/Dora-Example/tree/master/Example) 了解各项 API 与引擎能力的最小用法。
- 参考 [Dora-Demo](https://github.com/IppClub/Dora-Demo) 了解完整项目如何组织资源、脚本与游戏逻辑。

## 安装

### Android

1. 从[发布页](https://github.com/IppClub/Dora-SSR/releases/latest)下载 Android ZIP 压缩包，解压后在目标设备上安装其中的 APK。
2. 启动后默认进入 **Go 模式**，可通过「本地 → + 新建」新建或导入作品并进入 Remix，也可以在「发现」页安装游戏。
3. 若要用电脑手写代码，请切换到「传统界面」，再在同一局域网的电脑浏览器中打开显示的服务器地址。

### Windows

从[发布页](https://github.com/IppClub/Dora-SSR/releases/latest)下载 Windows **x64** 软件包。双后端包内含 D3D12 和 OpenGL。自动模式优先尝试 D3D12，初始化失败时回退到 OpenGL。可在内置 IDE 的窗口设置中选择图形后端，重启后生效。单次启动可用 `Dora.exe --renderer opengl`、`--renderer d3d12` 或 `--renderer auto`。

- **MSI 安装版**：运行安装程序，再从开始菜单启动 **Dora SSR**（自动注册 `dora-ssr://` 链接协议）。
- **ZIP 便携版**：将整个压缩包解压到可写目录，再运行 `Dora.exe`，保留随包 DLL 和资源目录。

启动后会自动打开内置 Web IDE，可直接在 Dora SSR 窗口中新建和运行项目。浏览器链接注册等详情见[安装指南](https://dora-ssr.net/zh-Hans/docs/tutorial/installation/)。

### macOS

下载并解压[软件](https://github.com/IppClub/Dora-SSR/releases/latest)，或通过 [Homebrew](https://brew.sh) 安装：

```sh
brew install --cask ippclub/tap/dora-ssr
```

启动软件后会自动打开内置 Web IDE，可直接在应用窗口中开始开发。

### Linux

**AppImage（推荐）**

从[发布页](https://github.com/IppClub/Dora-SSR/releases/latest)下载 `dora-ssr-*-linux-x86_64.AppImage`（桌面 Linux）或 `dora-ssr-*-linux-aarch64.AppImage`（ARM64 Linux 及支持 KMSDRM 的开源掌机），赋予可执行权限后直接运行：

```sh
chmod +x dora-ssr-*-linux-*.AppImage
./dora-ssr-*-linux-*.AppImage
```

**Ubuntu Jammy（PPA）**

```sh
sudo add-apt-repository ppa:ippclub/dora-ssr
sudo apt update
sudo apt install dora-ssr
```

**Debian Bookworm（PPA）**

```sh
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 9C7705BF
sudo add-apt-repository -S "deb https://ppa.launchpadcontent.net/ippclub/dora-ssr/ubuntu jammy main"
sudo apt update
sudo apt install dora-ssr
```

启动软件，并通过浏览器访问显示的地址。

### 编译构建引擎

详见[官方文档](https://dora-ssr.net/zh-Hans/docs/tutorial/dev-configuration)。

<div align='center'>

![Android](https://github.com/ippclub/Dora-SSR/actions/workflows/android.yml/badge.svg)
![iOS](https://github.com/ippclub/Dora-SSR/actions/workflows/ios.yml/badge.svg)
![Windows](https://github.com/ippclub/Dora-SSR/actions/workflows/windows.yml/badge.svg)
![Linux](https://github.com/ippclub/Dora-SSR/actions/workflows/linux.yml/badge.svg)
![macOS](https://github.com/ippclub/Dora-SSR/actions/workflows/macos.yml/badge.svg)
![Web](https://github.com/ippclub/Dora-SSR/actions/workflows/web.yml/badge.svg)

</div>

### 从安装到第一个游戏

1. 在 Web IDE 左侧的**项目**栏中点击**新建项目**，输入项目名称并选择项目类型（如 TypeScript、TSX、Lua 或 Godot 2D/3D）；也可以通过**项目 / 工具 → 工具 → 从仓库导入**直接导入公开代码仓库。
2. 打开自动生成的 `init` 入口文件进行编辑，示例见[开发语言](#开发语言)。
3. 保存后点击工具栏的三角形**运行**按钮，游戏即在设备上运行。
4. 右键点击项目文件夹，选择**导出**。分享可编辑项目时选择**导出 ZIP 包**。要生成可玩的成品，可选择**导出 HTML**、**导出 Server 版 HTML**、**导出 Windows ZIP**或**导出 Android APK**。

> [!TIP]
> [快速上手教程](https://dora-ssr.net/zh-Hans/docs/tutorial/quick-start)有更详细的图文说明。

Dora 直接在引擎内完成打包——无需额外安装 Node.js、JDK 或 Android SDK——缺少运行时模板时会按需下载并缓存（Android 导出支持自定义应用图标与 ABI 裁剪）。在 Windows、macOS 和 Linux 上，也可以通过 `Dora cli` 进行终端自动化操作（如 `status`、`doctor --fix`、`build`、`run`、`export`、`doc search` 与 `--json` 输出）。详见[项目打包指南](https://dora-ssr.net/zh-Hans/docs/tutorial/game-app-pack/)和 [Dora CLI 指南](https://dora-ssr.net/zh-Hans/docs/tutorial/command-line-interface/)。

## 文档与社区

- **在线体验** —— [Dora Studio](https://dora-ssr.net/zh-Hans/studio/) · [网页游戏画廊](https://dora-ssr.net/zh-Hans/play)
- **学习** —— [快速上手](https://dora-ssr.net/zh-Hans/docs/tutorial/quick-start) · [API 参考](https://dora-ssr.net/zh-Hans/docs/api/intro) · [DeepWiki 问答](https://deepwiki.com/IppClub/Dora-SSR)
- **社区** —— [Discord](https://discord.gg/ZfNBSKXnf9) · [QQ 群 512620381](https://qm.qq.com/q/VnzYhvCDgy)
- **示例** —— [Dora-Example](https://github.com/IppClub/Dora-Example) · [Dora-Demo](https://github.com/IppClub/Dora-Demo)

Dora SSR 由 [I++ 俱乐部](https://ippclub.org)开发维护，欢迎加入我们！

## 参与贡献

欢迎参与 Dora SSR 的开发和维护！提交 Issue 和 Pull Request 前，请先阅读[贡献指南](CONTRIBUTING.zh-CN.md)。

## 开放原子开源基金会

Dora SSR 现为[开放原子开源基金会](https://openatom.org/project/RJHufNnSKtDZ)的捐赠与孵化期项目。我们将继续致力于建设一个更开放、更协作的游戏开发环境。

<div align='center'>

<img src='Docs/static/img/art/casual/cheer.webp' alt='Dora 与 Toto 欢呼' width='480px'/>

</div>

## 许可证

Dora SSR 使用 [MIT 许可证](LICENSE.txt)。

> [!NOTE]
> 请注意，Dora SSR 集成了 Spine 运行时库，这是一个**商业软件**。在你的项目中使用 Spine 运行时需要获取 Esoteric Software 提供的有效商业许可证。有关获取许可证的更多详细信息，请访问 [Spine 官方网站](http://esotericsoftware.com/)。<br>
> 请确保遵守所有许可要求，再在项目中使用 Spine 运行时。或者可以使用同样集成的开源 **DragonBones** 系统作为动画系统的替代方案。如果你只需要创建比较简单的动画，也可以使用 Dora SSR 提供的 Model 动画模块看是否能满足需要。
