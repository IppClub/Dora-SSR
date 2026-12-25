# Dora SSR (多萝珍奇引擎)

<table align="center" width="100%">
<tr>
<td width="20%" valign="middle" align="center">
<img src='Docs/static/img/site/dora.svg' alt='Dora SSR' width='100%'/>
<br/>
<sub>Web IDE · Coding Agent</sub><br/>
<sub>Target-device live game engine</sub>
</td>
<td width="80%" valign="middle" align="center">
<img src='Docs/static/img/art/derivative/dora-toto.webp' alt='Dora SSR hero' width='100%'/>
</td>
</tr>
</table>

#### English | [中文](README.zh-CN.md)

[![Release](https://img.shields.io/github/v/release/IppClub/Dora-SSR?color=blue)](https://github.com/IppClub/Dora-SSR/releases/latest)
[![Discord](https://img.shields.io/discord/1105021755426353152?color=5865F2&label=Discord&logo=discord&logoColor=white&style=flat)](https://discord.gg/ZfNBSKXnf9)
[![QQ Group](https://img.shields.io/badge/QQ_Group-512620381-blue?style=flat&logo=qq&logoColor=white)](https://qm.qq.com/q/VnzYhvCDgy)
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/IppClub/Dora-SSR)
[![Open Atom Foundation](https://img.shields.io/badge/Open_Atom_Foundation-Incubation-blue)](https://openatom.org/project/RJHufNnSKtDZ)

Dora SSR is a cross-platform game engine that lives on the device your game runs on — a phone, a handheld, or a desktop. Its built-in Web IDE opens in any browser on the same network, so you code, inspect, and iterate against the real runtime instead of a detached preview, with an AI coding agent and multi-engine hosting built in. The engine runs natively on `Android`, `iOS`, `Windows`, `macOS`, `Linux`, and [HarmonyOS](https://github.com/IppClub/ohos_dora_ssr). Try games and remix their source right in your browser with [Dora Studio](https://dora-ssr.net/studio/) and the [web gallery](https://dora-ssr.net/play), or export finished builds as Windows x64 ZIPs, Android APKs, and WebAssembly packages.

<div align='center'>

<img src='Docs/static/img/article/detail.svg' alt='How Dora SSR works: the engine runs on the target device and the Web IDE connects from a browser over the local network' width='880px'/>

</div>

<div align='center'>

<img src='Docs/static/img/showcase/web-ide-retina.webp' alt='Dora SSR Web IDE editing a TypeScript project, connected to the engine running on the device'/>

<sub>The Web IDE in a browser, editing code that runs on the device in real time.</sub>

</div>

## Why Dora SSR

- **Develop against the real runtime.** The engine runs on the target device and the browser is just a window onto it. What you edit is what runs — no emulator, no export step, no detached preview. On phones and handhelds, **Go Mode** adds a touch- and controller-friendly feed for local playtesting, package sharing, and on-device AI Remix.
- **A complete toolchain in the browser — or online.** The Web IDE covers project files, typed editing, completion, diagnostics, and jump-to-definition, plus built-in editors for animation, particles, physics, story scripts, Git, and more. Want to try Dora with zero installation? Open [Dora Studio](https://dora-ssr.net/studio/) to edit, compile, and play directly in the browser.
- **An AI agent built into the engine.** The [Coding Agent](Assets/Script/Lib/Agent) brings LLM-assisted development into both the Web IDE and Go Mode Remix — with Plan/Code modes, project skills, persistent memory, API lookup, safe edits, build checks, runtime validation, sub-agent delegation, and desktop **Local CLI Agent** integration (such as Codex and Claude Code).
- **Multi-engine hosting out of the box.** Run **Godot 4** (GDScript), **LÖVE 11.5**, and **TIC-80** projects natively alongside Dora scenes, complete with starter templates, asset import, and unified project launch.

<div align='center'>

<img src='Docs/static/img/showcase/dev-everywhere.webp' alt='Dora SSR running on handhelds and desktops while being edited from a laptop' width='640px'/>

<sub>The engine on the device, the IDE wherever you are.</sub>

</div>

### Built-in Coding Agent

Switch between **Plan** mode to align on an approach and **Code** mode to implement changes, verify builds, and test at runtime. The agent works inside the engine across both the Web IDE and mobile/handheld **Go Mode Remix**, with persistent memory, project skills (including optional vision checks, voice dictation, and procedural `AudioSynth` / MIDI audio generation), sub-agent delegation, and desktop integration with local CLI agents.

<div align='center'>

<img src='Docs/static/img/showcase/dora-agent-retina.webp' alt='The Coding Agent completing a project analysis task inside Dora SSR'/>

</div>

## Built-in Editors

Common game-production tasks stay inside the Web IDE:

<table>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-animation-editor.webp' alt='Animation editor' width='100%'/>
<sub><b>Animation editor</b> — skeletal animation timelines</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-particle-editor.webp' alt='Particle editor' width='100%'/>
<sub><b>Particle editor</b> — effects with live preview</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-physics-editor.webp' alt='Physics body editor' width='100%'/>
<sub><b>Physics editor</b> — shaping bodies and fixtures</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-yarn-editor.webp' alt='Yarn story editor' width='100%'/>
<sub><b>Yarn editor</b> — story scripts and node graphs</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-visual-script-editor.webp' alt='Visual script editor' width='100%'/>
<sub><b>Visual script editor</b> — logic as connected nodes</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-spine-animation.webp' alt='Spine animation preview' width='100%'/>
<sub><b>Spine preview</b> — inspecting skeletal animation data</sub>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-git-client.webp' alt='Git client' width='100%'/>
<sub><b>Git client</b> — history, remotes, and changes</sub>
</td>
<td width='50%' align='center' valign='top'>
<img src='Docs/static/img/showcase/dora-3d-debugging.webp' alt='Runtime profiler and debug console' width='100%'/>
<sub><b>Profiler</b> — runtime performance and debugging</sub>
</td>
</tr>
</table>

Also built in: a TIC-80 editor, tile-map support, an Excel-to-database workflow, Blockly for Scratch-style visual scripting, an MP4-to-OGV video converter, engine settings, and a dedicated repository importer (supporting `dora-ssr://` links, GitHub/AtomGit/Gitee/GitCode, and Git LFS).

## Runtime Capabilities

- **Scenes & 3D** — tree-based 2D and 3D scenes, an approachable [ECS](https://dora-ssr.net/docs/tutorial/using-ecs) module, glTF with PBR/IBL, HDR rendering, directional & spot lights with cascaded shadows and fog, skeletal & procedural 3D animation (layer blending, IK, SpringBone, `Tween3D`), 3D particles & trails, and **Jolt** 3D physics.
- **Multi-engine hosting** — embed and launch **Godot 4** ([`GodotNode`](https://dora-ssr.net/docs/tutorial/Using%20Nodes/using-godot-node)), **LÖVE 11.5** ([`LoveNode`](https://dora-ssr.net/docs/tutorial/Using%20Nodes/using-love2d)), and **TIC-80** projects natively inside Dora, with starter templates, asset import caching, and unified startup discovery.
- **2D production** — Spine2D, DragonBones, built-in skeletal animation, [PlayRho](https://github.com/louis-langholtz/PlayRho) physics, tile maps, particles, and retro TIC-80 content.
- **Graphics & media** — asynchronous asset loading, WebP/PNG textures, Ogg/Theora video, multi-format spatial audio with playback clock control and Ogg encoding, runtime shader compilation, Effekseer, NanoVG, ImGui, and TrueType rendering.
- **Native device I/O (SDL3)** — camera video capture, microphone PCM recording, accelerometer & gyroscope motion sensors, offline QR decoding, mutable RGBA textures, and full gamepad navigation & vibration.
- **UI & narrative** — CSS Flex layout, responsive TSX interfaces, and [Yarn Spinner](https://www.yarnspinner.dev) story scripting.
- **Data** — asynchronous [SQLite](https://www.sqlite.org) access plus Excel-to-database workflows.
- **Game patterns** — reusable logic and AI support for [2D platformers](https://dora-ssr.net/docs/example/Platformer%20Tutorial/start), and a machine-learning gameplay framework.

<div align='center'>

<img src='Docs/static/img/showcase/dora-3d-model.webp' alt='3D helmet model and asynchronous loading diagnostics in Dora SSR' width='640px'/>

</div>

## Languages

Write game code in the language your team already knows — they all drive the same engine APIs:

![Lua](https://img.shields.io/badge/Lua-2C2D72?logo=lua&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)
![TSX](https://img.shields.io/badge/TSX-3178C6)
![Teal](https://img.shields.io/badge/Teal-00757A)
![YueScript](https://img.shields.io/badge/YueScript-7C5CBF)
![Wa](https://img.shields.io/badge/Wa-00A97F)
![Rust](https://img.shields.io/badge/Rust-CE422B?logo=rust&logoColor=white)
![C#](https://img.shields.io/badge/C%23-68217A)

Prefer blocks over text? Blockly provides Scratch-style visual scripting for teaching and prototyping.

<div align='center'>

<img src='Docs/static/img/showcase/blockly.webp' alt='Blockly visual scripting in Dora SSR' width='480px'/>

</div>

A taste of TSX — declarative scenes with React-style APIs, compiled with [TSTL](https://typescripttolua.github.io):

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

<img src='Docs/static/img/showcase/dora-tsx-reactive-ui.webp' alt='Dora SSR TSX code alongside its reactive UI running in the native runtime' width='640px'/>

<sub>TSX code and the responsive UI it renders, live in the runtime.</sub>

</div>

<details>
<summary><b>Hello World in every supported language</b></summary>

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

**YueScript** — the story of this niche language supported by Dora SSR can be found [here](https://dora-ssr.net/blog/2024/4/17/a-moon-script-tale).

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

**TSX, reactive style** — use `toNode()` for one-shot scene construction, or `createRoot()` with `signal()` when the TSX tree should update by diffing changed data. Take the tutorials [here](https://dora-ssr.net/blog/2024/4/25/tsx-dev-intro).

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

**Wa** — runs as a scripting language on the built-in WASM runtime, with hot-reloading dev experience.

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

**Rust** — build your code into a WASM file named `init.wasm` and upload it to the engine to run. Details [here](https://dora-ssr.net/blog/2024/4/15/rusty-game-dev).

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

**C#** — native-speed bindings via C ABI and P/Invoke on Windows (.NET 8). Details in [Tools/dora-cs](Tools/dora-cs/README.md).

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

## Games Built with Dora

<table>
<tr>
<td width='50%' align='center' valign='top'>
<b>Ember Run</b> · <a href="https://dora-ssr.net/play/?game=ember-run">Play</a> · <a href="https://dora-ssr.net/studio/?sample=ember-run">Remix</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Ember%20Run">Source</a>
<img src='Docs/static/img/showcase/EmberRun.webp' alt='Ember Run 3D hovercraft racing gameplay' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>Luv Sense Digital Opening</b> · <a href="https://dora-ssr.net/play/?game=lsd-opening">Play</a> · <a href="https://dora-ssr.net/studio/?sample=lsd-opening">Remix</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/LSD-Opening">Source</a>
<img src='Docs/static/img/showcase/LSDOpening.webp' alt='Luv Sense Digital real-time 3D anime opening' width='100%'/>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<b>Steel Tempest</b> · <a href="https://dora-ssr.net/play/?game=steel-tempest">Play</a> · <a href="https://dora-ssr.net/studio/?sample=steel-tempest">Remix</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Steel%20Tempest">Source</a>
<img src='Docs/static/img/showcase/SteelTempest.webp' alt='Steel Tempest 3D mecha hangar and roster showcase' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>Loli War</b> · <a href="https://dora-ssr.net/play/?game=loli-war">Play</a> · <a href="https://dora-ssr.net/studio/?sample=loli-war">Remix</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Loli%20War">Source</a>
<img src='Docs/static/img/showcase/LoliWar.webp' alt='Loli War gameplay' width='100%'/>
</td>
</tr>
<tr>
<td width='50%' align='center' valign='top'>
<b>Signal Run</b> · <a href="https://dora-ssr.net/play/?game=signal-run">Play</a> · <a href="https://dora-ssr.net/studio/?sample=signal-run">Remix</a> · <a href="https://github.com/IppClub/Dora-Demo/tree/main/Signal%20Run">Source</a>
<img src='Docs/static/img/showcase/SignalRun.webp' alt='Signal Run TIC-80 pixel arcade gameplay' width='100%'/>
</td>
<td width='50%' align='center' valign='top'>
<b>Luv Sense Digital</b> · <a href="https://github.com/IppClub/LSD">Source</a>
<img src='Docs/static/img/showcase/LuvSenseDigital.webp' alt='Luv Sense Digital' width='100%'/>
</td>
</tr>
</table>

- Play these and more games instantly in your browser on the [web gallery](https://dora-ssr.net/play), or click **Remix** to open and edit their source live in [Dora Studio](https://dora-ssr.net/studio/).
- Learn individual APIs and engine features with [Dora-Example](https://github.com/IppClub/Dora-Example/tree/master/Example).
- See how real projects organize assets, scripts, and gameplay with [Dora-Demo](https://github.com/IppClub/Dora-Demo).

## Installation

### Android

1. Download the Android ZIP from the [release page](https://github.com/IppClub/Dora-SSR/releases/latest), extract it, and install the included APK on the target device.
2. Launch the app to open **Go Mode**; use **Local → + New** to create or import a project and enter Remix, or browse **Discover** to install games.
3. To write code on a computer, select **Classic UI**, then open its displayed server address in a browser on the same network.

### Windows

Download a Windows **x64** package from the [release page](https://github.com/IppClub/Dora-SSR/releases/latest). Dual-backend packages include D3D12 and OpenGL. Automatic mode tries D3D12 first and falls back to OpenGL if initialization fails. Choose a graphics backend in the embedded IDE window settings and restart Dora. For one launch, use `Dora.exe --renderer opengl`, `--renderer d3d12`, or `--renderer auto`.

- **MSI**: run the installer, then launch **Dora SSR** from the Start menu (automatically registers `dora-ssr://` links).
- **ZIP**: extract the entire archive into a writable folder, then run `Dora.exe`, keeping the bundled DLLs and resources together.

The built-in Web IDE opens automatically in the Dora SSR window. Create and run projects there. See the [installation guide](https://dora-ssr.net/docs/tutorial/installation/) for details, including browser link registration.

### macOS

Download and extract the [release](https://github.com/IppClub/Dora-SSR/releases/latest), or install with [Homebrew](https://brew.sh):

```sh
brew install --cask ippclub/tap/dora-ssr
```

Launch the app; its built-in Web IDE opens automatically.

### Linux

**AppImage (Recommended)**

Download `dora-ssr-*-linux-x86_64.AppImage` (desktop) or `dora-ssr-*-linux-aarch64.AppImage` (ARM64 Linux & KMSDRM handhelds) from the [release page](https://github.com/IppClub/Dora-SSR/releases/latest), mark it executable, and run it:

```sh
chmod +x dora-ssr-*-linux-*.AppImage
./dora-ssr-*-linux-*.AppImage
```

**Ubuntu Jammy (PPA)**

```sh
sudo add-apt-repository ppa:ippclub/dora-ssr
sudo apt update
sudo apt install dora-ssr
```

**Debian Bookworm (PPA)**

```sh
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 9C7705BF
sudo add-apt-repository -S "deb https://ppa.launchpadcontent.net/ippclub/dora-ssr/ubuntu jammy main"
sudo apt update
sudo apt install dora-ssr
```

Launch the app and open the displayed address in a browser.

### Build from Source

See the [official guide](https://dora-ssr.net/docs/tutorial/dev-configuration).

<div align='center'>

![Android](https://github.com/ippclub/Dora-SSR/actions/workflows/android.yml/badge.svg)
![iOS](https://github.com/ippclub/Dora-SSR/actions/workflows/ios.yml/badge.svg)
![Windows](https://github.com/ippclub/Dora-SSR/actions/workflows/windows.yml/badge.svg)
![Linux](https://github.com/ippclub/Dora-SSR/actions/workflows/linux.yml/badge.svg)
![macOS](https://github.com/ippclub/Dora-SSR/actions/workflows/macos.yml/badge.svg)
![Web](https://github.com/ippclub/Dora-SSR/actions/workflows/web.yml/badge.svg)

</div>

### From Install to First Game

1. In the Web IDE, click **New Project** in the **Projects** sidebar, enter a name, and choose a project type (such as TypeScript, TSX, Lua, or Godot 2D/3D) — or import an existing public repo via **Projects / Tools → Tools → Import repository**.
2. Open the generated `init` entry file and edit it. See [Languages](#languages) for examples.
3. Save the project and click the toolbar’s triangular **Run** button. The game runs on the device.
4. Right-click the project folder and choose **Export**. Choose **Export ZIP** to share editable files, or choose **Export HTML**, **Export server HTML**, **Export Windows ZIP**, or **Export Android APK** for a playable build.

> [!TIP]
> The [Quick Start tutorial](https://dora-ssr.net/docs/tutorial/quick-start) walks through all of this in detail.

Dora packages games directly inside the engine — with no extra Node.js, JDK, or Android SDK required — downloading and caching any missing runtime templates on demand (with custom APK icon and ABI selection on Android). On Windows, macOS, and Linux, `Dora cli` also supports terminal automation (`status`, `doctor --fix`, `build`, `run`, `export`, `doc search`, and `--json` output). See the [packaging guide](https://dora-ssr.net/docs/tutorial/game-app-pack/) and [Dora CLI guide](https://dora-ssr.net/docs/tutorial/command-line-interface/).

## Documentation & Community

- **Try Online** — [Dora Studio](https://dora-ssr.net/studio/) · [Web Gallery](https://dora-ssr.net/play)
- **Learn** — [Quick Start](https://dora-ssr.net/docs/tutorial/quick-start) · [API Reference](https://dora-ssr.net/docs/api/intro) · [Ask DeepWiki](https://deepwiki.com/IppClub/Dora-SSR)
- **Community** — [Discord](https://discord.gg/ZfNBSKXnf9) · [QQ Group 512620381](https://qm.qq.com/q/VnzYhvCDgy)
- **Examples** — [Dora-Example](https://github.com/IppClub/Dora-Example) · [Dora-Demo](https://github.com/IppClub/Dora-Demo)

Dora SSR is developed by [IppClub](https://ippclub.org) — come build with us!

## Contribute

Issues and pull requests are welcome! Please read the [Contributing Guidelines](CONTRIBUTING.md) first.

## Open Atom Foundation

Dora SSR is a donation and incubation project of the [Open Atom Foundation](https://openatom.org/project/RJHufNnSKtDZ), a non-profit foundation supporting open-source technologies. We are committed to building a more open and collaborative game-development environment.

<div align='center'>

<img src='Docs/static/img/art/casual/cheer.webp' alt='Dora and Toto cheering' width='480px'/>

</div>

## License

Dora SSR is released under the [MIT License](LICENSE.txt).

> [!NOTE]
> Please note that Dora SSR integrates the Spine Runtime library, which is a **commercial software**. The use of Spine Runtime in your projects requires a valid commercial license from Esoteric Software. For more details on obtaining the license, please visit the [official Spine website](http://esotericsoftware.com/).<br>
> Make sure to comply with all licensing requirements when using Spine Runtime in your projects. Alternatively, you can use the integrated open-source **DragonBones** system as an animation system replacement. If you only need to create simpler animations, you may also explore the Model animation module provided by Dora SSR to see if it meets your needs.
