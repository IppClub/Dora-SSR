# GodotNode：共享 GPU 纹理集成

当前升级候选为 Godot **4.7.2-stable**，macOS arm64 Metal、Linux ARM64 EGL Release（virgl）与 x64 EGL Release（QEMU/llvmpipe）最小项目切换验收已通过；新版状态见 [TRACKING.md](TRACKING.md)。下文既有多平台运行记录属于 4.6 基线，不能直接视为 4.7.2 已通过。导入/导出使用匹配的 4.7 编辑器，当前固定 4.7.2。


测试、验证与诊断程序已迁至 Dora-Example 的 `Test/Godot`，旧 Metal 原型位于 `Test/LibGodotMetalProbe`。生产构建与包/SDK完整性校验仍由本目录维护。运行本文测试命令前，先从引擎根目录执行 `xmake test-deps --env-file=/path/to/test-env`，或设置 `DORA_TEST_REPO=/absolute/path/to/Dora-Example`；Python/Shell 测试使用 `DORA_ENGINE_ROOT` 指向当前引擎，未设置时从引擎工作目录解析。统一轻量入口为 `xmake test-suite --repo=/path/to/Dora-Example --suite=godot-contract`。

第三方依赖采用完整独立LibGodot模式：保留Godot各平台原有依赖实现，Dora分别构建自己的版本；库共享开关和codec函数表实验已移除，历史见归档（`history/2026-11-03-library-sharing-removed/README.md`）。

将固定版本 Godot 4.6 的项目离屏输出作为 Dora Sprite 使用。Apple Silicon macOS 上，Dora/bgfx 已可创建 2–4 张 host-owned Metal render target，Godot 导入后直接渲染，双向 GPU event 同步且稳态零 blit。Linux ARM64 EGL、Windows WGL、Android EGL 与 WebGL2 也已通过各自记录范围内的 direct-target 节点测试。LibGodot、Godot 场景树与渲染器实际运行在 Dora 进程内。

直接运行的2D/3D项目与简明操作步骤见 [示例快速开始](examples/README.md)。

1.0 支持矩阵、延期项和最终候选包缺口见 [收口清单](RELEASE_1_0.md)。当前平台状态、产品决策和待办任务统一维护在 [`TRACKING.md`](TRACKING.md)。阶段安排见 [`PLAN.md`](PLAN.md)，源码升级、可选包和排障见 [维护指南](MAINTENANCE.md)，详细实验过程保留在 历史归档（`history/2026-11-02-vendor-xmake-progress/README.md`）。

iOS 兼容策略：普通 Dora 保持 Apple2 GPU Family；可选 GodotNode 要求 Apple4 GPU Family，不满足时可查询原因并安全拒绝。Metal host-owned targets 扩展已编入并导出于 iOS simulator runtime/framework，宿主也已完成链接与签名；当前模拟器只暴露 Apple2，因此验证结果是启动前安全拒绝，不能作为 Apple4+ 共享画面、物理 GPU、真实触摸或真实音频证据。原整合证据见 DIRECT-04 历史（`history/2026-11-02-pre-vendor-xmake/TRACKING.md`），当前迁移缺口见 [XMAKE-08](TRACKING.md)。

Web PCM 更新（2026-10-29）：宿主与 Godot 运行在同一 window 线程时，PCM 在宿主请求时按需混音；不启动 PCM 生产 pthread，不预填充 lookahead 队列。此路径用于避免 Firefox ScriptProcessor 突发回调耗尽异步队列，原生平台继续使用后台生产队列。包含 Web 排空记账修正的新运行库已通过 Chrome/Firefox/Playwright WebKit 的 2/3/4 缓冲矩阵；实际设备输出、长期复杂混音及端到端延迟仍待验收，历史证据见 原整合清单（`history/2026-11-02-pre-vendor-xmake/TRACKING.md`），当前迁移状态见 [XMAKE-07](TRACKING.md)。

## 工程导入、导出与试玩

仓库/Git URL/源码 ZIP 的隔离导入、PCK 试玩包导出、归档安装和普通 Dora 试玩入口见 [工程与试玩包](PROJECTS.md)。游戏数据包复用宿主 LibGodot，不重复包含引擎二进制；常驻实例的跨工程卸载/切换已在 [macOS Metal / Linux EGL / Windows x64 WGL / Android EGL / WebGL2 默认支持](PROJECT_SWITCH.md)，无需实验开关；已提供卸载完成通知及Lua串行控制器，官方2D/3D源码和PCK反复切换通过，正式化和其他平台单列跟踪。

## 默认正式组件（Dora 1.10.0）

Godot 默认参与构建并随产物打包，不需要预先运行独立实验脚本。桌面 `xmake build Dora` 构建匹配模式的运行库；`xmake app-package --platform=macosx|linux|windows --mode=release` 自动封包。默认 macOS 分别输出 arm64 Metal 和 x86_64 OpenGL 两个 ZIP、Windows 为 x64 双后端（D3D12 和 OpenGL），Linux 支持 x86_64/arm64。运行库和许可证必须完整，缺失或模式/架构不符会失败，不静默输出缺功能的包。

Android 的默认 Gradle APK/AAB包含各选定ABI的Godot运行库及vendor Java AAR；原生库按ABI串行构建，正式库采用Release。`xmake web` 默认包含WebGL2桥接和独立Godot JS/WASM。`xmake studio` 同时生成专用Agent引擎和pthread游戏Player，`Studio/pnpm build`也会执行此步骤。Studio准备、打包和Go静态服务均包含Godot资源及通知；Godot内容要求COOP/COEP，普通Dora离线HTML不初始化Godot。

iOS默认arm64包嵌入`DoraGodot.framework`，Dora Apple2/Godot Apple4门槛保持不变；包含运行库不代表已完成iOS正向渲染验收。需要旧架构或明确裁剪时，桌面用`--dora_godot_runtime=n`、打包用`--without-godot`、Android用`-Pdora.godot=false`、Web用`DORA_WEB_GODOT=0`。`--godot-runtime`仅用于显式替换经过验证且模式/架构/后端匹配的包。

生产运行库输出在`build/godot-component/<platform>/<arch>/<mode>/package`（iOS另分SDK），独立维护脚本及其旧输出位置继续可用。源码、CI、包完整性和GPU验收仍分别记录，见[1.0支持与交付清单](RELEASE_1_0.md)。

## 构建和验证

官方开源项目回归目前使用 `godotengine/godot-demo-projects` 的
`2d/dodge_the_creeps`。先用匹配版本的官方 Godot 4.6 编辑器执行一次
`--headless --path /absolute/path/to/project --import`，再把生成了 `.godot/imported`
的项目交给普通 macOS Release 宿主：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_dodge_the_creeps_macos.py \
  --app build/macosx/arm64/release/Dora.app \
  --library build/godot-runtime/release/package/libdora_godot.dylib \
  --project /absolute/path/to/imported/dodge_the_creeps \
  --output /absolute/path/to/fresh-results \
  --upstream-commit 52e30044658448149b04e8f69b475eebbfbd8f6e \
  --editor-sha256 fc15ceb6280420f117ab4ef62332654db0088078faeeb9025dd814276185ed3b
```

入口不修改项目源码；它使用 Dora 公共 `GodotNode` API 驱动开始按钮、键盘、暂停、
恢复、移除和退出，并核对截图变化、三缓冲 Metal direct-target 零 blit、GPU 排空及
项目 OGG 的非零 PCM/零欠载。该用例只证明小型完整2D项目在原生macOS上的当前组合，
不替代其他平台、中大型项目、插件、物理音频可听性或性能验收。

Linux 自动回归入口：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/ci_linux.py --jobs 2
```

系统依赖见 `.github/workflows/godot.yml`。入口依次构建运行库与 Dora 测试宿主，检查着色器构建失败后的立即退出/同进程恢复，再执行 EGL 2/3/4 缓冲矩阵和同进程 100 轮创建/销毁，最后构建普通宿主并执行项目拒绝/恢复、随包加载及缺库退化。测试宿主、普通宿主与运行库分别保存哈希，普通构建不能覆盖测试产物；全部阶段通过后才写聚合 verification.json，初始化失败/普通宿主报告索引分别位于 init_failure_reports、ordinary_reports。新增阶段的独立运行与新版聚合入口验收分开记录，详见 TRACKING.md。

优化普通 Linux Release 的自动回归另有入口，复用已构建且清单校验通过的 Godot 运行库，不重编 LibGodot：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/ci_linux_release.py --jobs 2
```

该入口构建普通优化宿主、从编译命令检查优化标志和 NDEBUG，然后执行 2/3/4 缓冲活动退出、创建后立即退出、随包/缺库退化。报告位于 `build/godot-runtime/ci-linux-release/`；Godot 工作流在原 Debug/循环回归后执行本入口并上传两组结果。本地复现可显式指定 `--source-root`、`--library`、`--output`；`--prebuilt-receipt` 仅用于原产物与完整 source-audit.json 均存在、源码/二进制哈希未变的复现，报告会标明跳过构建。该模式不能证明本轮重新编译或远程 CI 已通过。Ubuntu ARM64 VM/llvmpipe 与 SDL dummy 音频的边界见 TRACKING。

日志、截图、产物哈希及严格报告保存到 `build/godot-runtime/ci-linux/`。需要 Weston 12+；软件渲染可设置 `LIBGL_ALWAYS_SOFTWARE=1`，验证范围为相应 EGL 驱动。仅复用明确已构建的本地产物时使用 `--skip-build --ordinary-binary /absolute/path/to/ordinary/Dora`，测试宿主/运行库仍由原环境选择器指定，报告会保留构建跳过标记。每次本地复验应选择新的 `--output` 目录。Linux 循环观察 bgfx 资源计数/估计字节，不包含 macOS 专用的 Metal 分配量查询。默认构建分支也可能使用编译缓存，不能据 build_skipped=false 推断再次全量编译。

原生初始化失败回归（要求 `DORA_BUILD_GODOT_NODE_TEST=1` 构建的测试宿主）：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_init_failure.py --binary /absolute/path/to/test/Dora --library /absolute/path/to/libdora_godot.dylib --output /absolute/path/to/fresh-failure-results --mode exit
python3 $DORA_TEST_REPO/Test/Godot/tests/run_init_failure.py --binary /absolute/path/to/test/Dora --library /absolute/path/to/libdora_godot.dylib --output /absolute/path/to/fresh-recovery-results --mode recover
```

Linux 使用 `.so`，无显示会话时由 `tests/with_weston.py` 包裹。测试宿主向实际编译器传入缺少入口的无效源码，要求 Lua 构造拒绝。exit 用例在首帧前正常退出，并检查 SpriteRenderer 在 bgfx 设备之前释放；recover 在同一进程撤销故障注入后完成 1000 帧、15 截图和完整输入/控制器、resize/cancel、别名、音频及排空。原始日志完整保留；只对明确标记的预期故障区间作单独验证，恢复阶段继续使用原有严格校验器。注入入口仅编译进专用测试宿主，普通 Release 不包含该入口或注入标记。

真实 Safari 的 WebDriver 入口（要求 Safari 已启用“允许远程自动化”）：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_safari.py --package /absolute/path/to/prepared-node-player --buffers 3 --output /absolute/path/to/fresh-results
```

输入包需由 `tests/web/prepare_node_game.py` 准备。脚本使用已安装的 `/usr/bin/safaridriver`，不修改 Safari 设置，复用严格像素/GPU/PCM 校验器；它只在所服务的测试页面加载公共采集脚本，不修改运行库文件。Playwright 与 Safari 共用 `acceptance_init.js`。原生Safari26.6.2的DPR2矩阵现已通过，当前范围见WEB-02。默认WebDriver端口0由系统选择空闲端口；显式端口不可bind时在启动前失败，不附着他人服务。

macOS 普通应用的项目边界回归：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_project_boundary_macos.py --app /absolute/path/to/ordinary/Dora.app --library /absolute/path/to/libdora_godot.dylib --output /absolute/path/to/fresh-results
```

验证项目 A 动画、关闭、不同路径项目 B 明确拒绝、A 再次创建与动画，以及成功/失败客户端的 GPU 清理。此项不提供多项目切换或运行库卸载能力。

Linux 对应入口（需先构建不带 `DORA_BUILD_GODOT_NODE_TEST` 的普通宿主）：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py --logs /absolute/path/to/weston-logs -- \
  python3 $DORA_TEST_REPO/Test/Godot/tests/run_project_boundary_linux.py --binary /absolute/path/to/ordinary/Dora --library /absolute/path/to/package/libdora_godot.so --output /absolute/path/to/fresh-results
```

入口复用公共图像/排空校验，记录 GL 实际渲染器；普通 Debug 宿主已在 Ubuntu ARM64 VM / Mesa llvmpipe 通过此用例，历史证据见 迁移前整合记录（`history/2026-11-02-pre-vendor-xmake/README.md`）。普通宿主与原生测试宿主的结果分别记录。

Linux 普通宿主的随包加载和缺库退化回归：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py --logs /absolute/path/to/weston-logs -- \
  python3 $DORA_TEST_REPO/Test/Godot/tests/run_ordinary_linux.py --binary /absolute/path/to/ordinary/Dora --library /absolute/path/to/package/libdora_godot.so --output /absolute/path/to/fresh-results
```

两项用例各有独立资产树，检查相对路径 GodotProject、默认资产目录中的运行库加载、Godot 动画、Dora 图形运动和退出；缺库项实际移除 `.so`，确认 Godot 未启动而 Dora 内容继续。Godot 许可复制到 `GodotNotices/`，保留 Dora 原有的 `LICENSES` 文件。Ubuntu VM / llvmpipe 两项已通过，正式安装/升级、Release 与物理硬件范围仍待验收。

运行库部署包校验：

```sh
xmake lua Tools/Godot/verify_package.lua /absolute/path/to/runtime-package
python3 $DORA_TEST_REPO/Test/Godot/tests/package_integrity.py
```

macOS Release 运行库使用 `DORA_GODOT_TARGET=template_release Tools/Godot/build_runtime.sh`，由原生 xmake 目标以 `-O3`、宿主架构对应的后端、macOS 11 最低版本构建，arm64 输出至 `build/godot-runtime/release/package`，指定 `DORA_GODOT_ARCH=x86_64` 时输出至 `build/godot-runtime/x86_64/release/package`，日志为 `build-release.log`；默认 Debug 包也使用原生 xmake，启用调试宏/符号并关闭优化，输出至 `build/godot-runtime/package`。`test_macos.sh` 同样接受该变量选择运行库。Release 运行库与 Release Dora 宿主需分别确认，不能仅凭运行库 target 推断宿主构建模式。

已构建的独立 macOS 测试宿主可直接指定运行库验收：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_macos_node.py --app build/godot-runtime/release-host/Dora.app --library build/godot-runtime/release/package/libdora_godot.dylib --results build/godot-runtime/release-node-3 --host-mode release --buffers 3 --audio --controller --resize --aliases
```

该入口不会重建或修改宿主包，要求宿主已启用 `DORA_BUILD_GODOT_NODE_TEST=1`；报告记录双端 SHA-256。`--host-mode` 只记录声明，实际模式以对应 xmake 构建配置/日志为准。

当前打包工具生成 `dora-godot-runtime` v1 清单，包含声明的 Godot/bridge 版本、固定源码归档哈希，以及库、许可证和配套文件的逐文件 SHA-256。校验器不加载库；签名、实际二进制 ABI、GPU 运行和发布验收仍须分别执行。旧清单需用当前打包工具重新生成，不能通过手改版本字段升级。Android 在 JNI/STL 文件复制后重新封存完整清单，iOS 在 framework 签名后封存；正式应用重签名会改变哈希，应在最终产物阶段重新记录。

在仓库根目录运行：

```sh
$DORA_TEST_REPO/Test/Godot/test_macos.sh
$DORA_TEST_REPO/Test/LibGodotMetalProbe/test_matrix.sh
```

构建需要 Xcode 和 xmake 3.x；下面 Dora-Example 的外部验收程序另需 Python 3 和 Pillow。运行库从 `Source/3rdParty/Godot` 的固定 vendor 源码构建，prepare 入口只读校验；构建依赖缓存、动态库和测试包位于 `build/`（外部 SDK/工具链保持原安装位置）。第一个命令构建完整标准模块的 Godot 运行时和可选 Dora 测试入口，开启 Metal API Validation，检查动画、暂停/恢复、输入、场景重载和节点移除后重建。第二个命令对原始条码原型执行 2/3/4 缓冲的真实 GPU 回归，包含消费者积压。

报告分别位于：

- `build/godot-runtime/node-results/verification.json`
- `build/godot-metal-probe/current-matrix/verification.json`

三个桌面平台的测试入口还会在独立进程中检查真实动态库的启动前 C ABI 边界：
版本／结构体尺寸、输出缓冲区保护、无效参数／句柄及关闭后状态。该报告位于
结果目录的 `abi-preboot/verification.json`，明确不代表 GPU 通过。也可单独运行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/runtime_abi.py --library build/godot-runtime/package/libdora_godot.dylib --backend Metal --output build/godot-runtime/abi-native-macos
```

每次启动测试先删除该轮旧报告，失败不会保留旧的成功标记。截图用于检查最终 Dora 合成结果；共享传图不经过 CPU 像素读回或上传。

单独运行截图验证器也会先清除旧报告。可运行
`python3 $DORA_TEST_REPO/Test/Godot/tests/verifier_failures.py`，检查缺失日志和错误日志均不能残留
成功报告；这项检查不启动引擎，也不代表 GPU 验证通过。

## GL direct-target 验收

`DORA_GODOT_GL_DIRECT=1`（或 `direct`）强制使用 direct-target，`0`（或 `blit`）
强制使用兼容 blit，`auto` 按 GL transport 能力选择；无效值和不支持平台上的强制
direct 会在绑定阶段失败。未设置变量时，已验收且声明 direct-target 能力的 GL transport
默认使用 direct；不具备能力时自动回退 blit。驱动兼容问题可显式设置 `0/blit`，无需
重新编译。所有选择都会输出 `DORA_GODOT_GL_TRANSPORT` 诊断，不做静默回退。
该诊断在 bind/close 记录 mode、policy、capability、reason、`blits` 与
`direct_publications`；两个计数器在 WGL、EGL 与 WebGL2 上使用相同实现。
Linux EGL 还可用同一生产场景做交替顺序的 direct/blit 对照：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_gl_ab_linux.py \
  --binary build/godot-direct01-linux/host/Dora \
  --library build/godot-direct01-linux/runtime/package/libdora_godot.so \
  --output build/godot-direct06-linux-ab --repetitions 2
```

该入口固定宿主和运行库哈希，依次测试 2/3/4 缓冲，记录 Dora profiler、进程
耗时/RSS、纹理内存及 transport 计数。`DORA_GODOT_GL_METRICS=1` 时 EGL 会异步
采集 blit timer query；若虚拟驱动把 `TIME_ELAPSED` 错报为秒级绝对时间，报告会将
样本计入 `blit_gpu_rejected` 并标记 timer 不可靠，绝不会用该值决定默认策略。

direct-target 可让 Godot 把最终颜色附件切换到 Dora/bgfx 管理的 2–4 张 RGBA8
render-target 纹理，绘制后只发布 GPU fence，稳态不调用 `glBlitFramebuffer`。
Web 生产桥默认显式强制同一 direct-target 算法。WebGL2 已通过 Chromium、Firefox 与 Playwright WebKit 的 2/3/4 缓冲矩阵及
Chrome context-loss/页面重载恢复；重启后的系统 Safari 26.6.2 也已完成 2/3/4 矩阵，
三档均确认 direct-target 且稳态零 blit。Android 当前以 API 35 ARM64 模拟器完成验收；
这些虚拟设备结果不扩张为物理 GPU、真实触摸或真实音频兼容结论。

系统重启后，原生 Safari direct-target 的完整矩阵使用全新输出目录运行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_safari_matrix.py \
  --package build/godot-web/dora-player \
  --runtime-package build/godot-web/package \
  --output build/godot-web/direct-node-safari-matrix-after-reboot \
  --cabi-observer
```

聚合报告只有在真实 Safari 的 2/3/4 三项严格图像、生命周期、GPU/PCM 排空校验均通过，
且每项都确认 `direct_target=true`、`steady_state_blits=0` 后才会生成。

Linux 预构建宿主和运行库的完整矩阵入口为：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_direct_linux.py \
  --binary build/godot-direct01-linux/host/Dora \
  --library build/godot-direct01-linux/runtime/package/libdora_godot.so \
  --output build/godot-direct01-linux/direct-matrix
```

入口在独立 Weston 会话中依次运行 2/3/4 缓冲，要求动画、暂停/恢复、输入、节点
重建、resize、纹理别名、PCM 和退出排空通过，并从运行日志核对所有 direct 会话
均为 `blits=0`。报告会记录实际 renderer；virgl、llvmpipe 等结果不能代替物理显卡
兼容或性能验收。

## Metal host-owned render target 验收

macOS Metal 路径由 Dora/bgfx 创建带 `RenderTarget | ShaderRead` 用途的 RGBA8 纹理，
Godot 通过版本化 targets ABI 导入同一 `MTLTexture`，直接将它设为最终 render target。
每个槽使用共享事件分别等待 Dora 消费完成和发布 Godot 生产完成，稳态不调用 Metal blit。
2/3/4 缓冲功能矩阵与三缓冲 18000 帧耐久报告位于：

- `build/godot-direct04-metal/macos-2/verification.json`
- `build/godot-direct04-metal/macos-3-v4/verification.json`
- `build/godot-direct04-metal/macos-4/verification.json`
- `build/godot-direct04-metal/macos-soak-3-18000/verification.json`

iOS simulator 可用于构建、链接、签名、ABI 导出与 Apple4 能力拒绝检查，但不能执行正向
Apple4 共享输出。其负向能力报告为
`build/godot-direct04-metal/ios-simulator-apple4-rejection/unsupported-gpu.json`。

## GPU 粒子动画验收

`tests/particle_project` 同时运行两种真实 `GPUParticles2D`：自定义 `DELTA`
着色器和标准 `ParticleProcessMaterial`，分别与独立 CPU 积分的红色标记比较。
测试包含时间倍率 1／0.25／2／0、SceneTree 暂停（Always 与 Pausable 两种语义）、
冻结时切换视口尺寸及恢复。每个平台执行 1,000 个控制帧，检查 13 张 Dora 合成截图，
并要求生产者和所有宿主 GPU 读取完成、无错误及资源泄漏日志。

先构建对应运行库与可选测试宿主，再运行：

```sh
DORA_BUILD_GODOT_NODE_TEST=1 xmake build -j2 Dora
python3 $DORA_TEST_REPO/Test/Godot/tests/run_particles.py --results build/godot-runtime/particles-local
# Linux 无显示会话时：
python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py --logs build/godot-runtime/particles-weston -- python3 $DORA_TEST_REPO/Test/Godot/tests/run_particles.py --results build/godot-runtime/particles-local
```

可用 `--library` 指定运行库；Windows 必须在实际图形用户会话中运行。
时间条码使用高精度浮点转整数及位移，避免 GLES `exp2` 近似值破坏低位。
粒子场景将物理追帧上限设为 512，隔离首次 GPU 着色器编译停顿造成的追帧时间裁剪；
这项验收不覆盖追帧上限下的游戏时间策略。详细桌面结果索引为
`build/godot-runtime/particles-desktop.json`，平台范围仍限于 macOS Metal、
Ubuntu ARM64／virgl EGL 和 Windows 11 ARM64 虚拟机内的 x64 WGL。

此测试发现并修复两个实际问题：Godot 材质键按位域填充字节比较导致着色器缓存泄漏，
现在只打包逻辑字段参与哈希与比较；无表面 EGL 上粒子变换反馈所需的帧缓冲不完整，
现在使用私有 1×1 辅助 FBO，支持 pbuffer 时使用私有 pbuffer。共享图像仍使用原有
GPU 纹理与 fence 协议。`tests/particle_key.py` 单独检查材质键的填充字节不变性，
该 CPU 回归不等于 GPU 验收。

## 节点使用

普通 macOS / Linux / Windows Dora 构建包含节点适配层。默认构建随附各平台 LibGodot，显式裁剪的 Dora-only 构建仍可在缺库时安全返回不支持。必须使用本目录脚本构建的 Dora bridge 运行库；上游原版 LibGodot 没有此 C ABI，不能直接替换。指定 `DORA_GODOT_LIBRARY` 为 `build/godot-runtime/package/libdora_godot.dylib` 的绝对路径，或将匹配动态库放到资源根目录的 `libdora_godot.dylib`。Linux 对应 `build/godot-linux/package/libdora_godot.so`。请以构建脚本实际输出的 package 路径为准。

正式桌面包使用版本1运行库目录，而不是只传单个动态库。打包入口先验证Godot 4.6、bridge ABI、逐文件哈希和许可清单，再把库放入默认资源根，将清单与许可放入`GodotRuntimeNotices/`：

```sh
DORA_GODOT_TARGET=template_release Tools/Godot/build_runtime.sh
xmake app-package --platform=macosx --arch=arm64 --mode=release \
  --godot-runtime="$PWD/build/godot-runtime/release/package"
```

macOS 默认分别打包两个架构，产物在 `build/package/macosx/<arch>/<mode>/`。arm64 使用 Metal / Mobile，x86_64 使用 OpenGL 4.1 Core / Compatibility，通过 CGL 共享纹理。需使用 Compatibility 兼容的工程和着色器。`--arch=arm64` 或 `--arch=x86_64` 可单独打包。手动指定 `--arch=universal` 会同时合并主程序和 Godot 运行库，`--without-godot` 可省略 Godot 运行库。Windows Godot包使用`--arch=x64`，Linux使用与运行库清单一致的`--arch=x86_64`或`--arch=arm64`。未传`--godot-runtime`时，自动构建并打包正式Godot组件。

Windows优化运行库使用`xmake lua Tools/Godot/build_windows_runtime.lua --target template_release --arch x86_64`；Linux使用`DORA_GODOT_TARGET=template_release Tools/Godot/build_linux_runtime.sh`。Debug仍是两个入口的默认值，Release应使用独立build目录，避免把旧目标的产物误当成当前包。

Linux在隔离或离线构建机上可用`DORA_APPIMAGETOOL=/absolute/path/to/appimagetool-<host-arch>.AppImage`显式指定已校验的主机架构工具，并用`DORA_APPIMAGE_RUNTIME=/absolute/path/to/runtime-<target-arch>`固定目标架构的AppImage runtime；未设置时仍由工具使用缓存或网络获取缺失项。交叉打包时工具自身架构必须匹配构建主机，输出架构由`--arch`决定。普通Linux随包测试可重复传`--runner`为目标二进制增加执行前缀；报告会保留该前缀，转译或模拟执行不能冒充原生硬件验收。

桌面包布局可用`tests/verify_desktop_package.py`核对运行库、原清单和声明许可是否逐字节随包；macOS还应从ZIP解到全新目录，再用`tests/run_ordinary_macos.py --use-bundled-library`验证默认查找、动态画面和缺库安全路径。该本地流程使用ad-hoc签名，不替代分发签名、公证或Gatekeeper下载隔离验收。

Lua 示例：

```lua
local Dora = require("Dora")
local reason = Dora.GodotNode.getUnsupportedReason()
assert(reason == "", reason) -- GPU/backend only; runtime library is checked during startup.
local node = Dora.GodotNode("/absolute/path/to/godot-project", "", 640, 360, 3)
assert(node, "Godot node creation failed")
node:addTo(Dora.Director.ui)
-- 启动异步完成；检查 node.running 和 node.lastError。
-- node:pause() / node:resume() / node:restart()
```

项目路径支持包含 `project.godot` 的目录或导出的 `.pck` 文件。空场景路径使用项目主场景。项目保持自身 SceneTree 根路径、current_scene 和 autoload。显式 `sendPointer` 坐标以 Godot 输出窗口左上角为原点，单位为输出纹理像素；Godot 按自身内容拉伸变换转换为场景坐标。

创建前能力查询也提供给 Rust（`GodotNode::get_unsupported_reason()`）、Wa（`dora.GodotNodeGetUnsupportedReason()`）。返回空字符串表示当前 GPU/后端支持，非空字符串解释拒绝原因；不会加载运行库，也不保证项目或可选库可用。这些语言已有编译与运行验证，具体范围见 TRACKING.md。

在异步启动完成前调用 `pause()` 也会生效。暂停使用 Godot SceneTree 原生语义，`PROCESS_MODE_ALWAYS` 节点仍持续处理；恢复不会重建项目。失焦会释放桥接层持有的按键、鼠标和标准手柄按钮／轴状态。

GodotNode 会订阅 Dora 的标准 `ButtonDown`／`ButtonUp`／`Axis` 事件，并映射为 Godot
`InputEventJoypadButton`／`InputEventJoypadMotion`。该扩展复用现有输入结构，不改变 ABI
版本：`button` 保存 Dora 控制器 ID，`text` 保存 SDL 标准按钮／轴名，`x` 保存归一化
轴值。macOS Metal、Windows WGL、Linux EGL、Android EGL 与 WebGL2 的当前源码运行库均已通过 `a` 与
`leftx` 转发以及持有状态失焦释放，同时完成 720 帧三缓冲、别名和宿主 PCM 回归，
GPU 错误与欠载均为 0。报告分别为
`build/godot-runtime/node-controller-focus-macos-2/verification.json`、
`build/godot-runtime/windows-controller-focus/verification.json`、
`build/godot-runtime/linux-controller-focus/verification.json` 和
`build/godot-runtime/android-controller-focus/verification.json`；Web 2／3／4 缓冲矩阵为
`build/godot-web/node-controller-teardown/verification.json`。Windows 使用的 x64 DLL
SHA-256 为 `c13761f608e82fcf08fc3c94bda4cac9b67fa074916dff20eb3c450ce5ce08f7`。
这些测试注入 Dora 标准事件，不是物理手柄、热插拔或震动的通过证据。

Godot 输出采用预乘透明度。默认节点着色器和混合模式同时处理该编码及 Dora 节点透明度；替换 `effect` 或 `blendFunc` 时需要保留此语义。导入纹理、半透明像素、节点透明度和加法光效已使用实际截图校验。

嵌入视口默认保留透明背景。当前 3D 相机使用天空作为背景时，Dora 自动允许 Godot 绘制天空，切换到没有天空背景的场景后恢复透明。项目可启用 `rendering/viewport/transparent_background` 或透明窗口来保持透明，也可在运行时设置根视口的 `transparent_bg` 来接管背景模式。

## 同步协议

每个槽位独立持有 RGBA8 Metal 纹理和两条递增的 SharedEvent 时间线。生产者在 Godot 队列上等待该槽位最后一次消费完成，再 blit Viewport 并发布 ready。每个实际 bgfx 帧保守地等待所有已发布槽位的 ready，在全部绘制结束后为所有槽位发布 consumed，覆盖其他 Sprite/effect 保留的纹理引用。逻辑线程只发布已预留的槽位，防止异步回调错配。

原生 OpenGL / GLES 使用三个及以上槽位时，逻辑线程可提前预留下一帧。渲染线程在 bgfx 帧开始、宿主读取纹理前最多推进一次 Godot，完成结果由逻辑线程按序发布。双缓冲 GL 和 WebGL 保留单请求路径，推进前通过 bgfx 原有 flip 路径提交已编码的宿主帧，正常 flip 会识别该帧已经提交，避免重复呈现。

两条路径均保留渲染器配置的交换间隔。新输出在 GPU 上等待目标槽位最后一次宿主读取完成。原生 GL 默认在上一份输出完成后推进。开启帧重叠且使用三槽及以上时，允许最近一帧仍在执行，此时检查更早一帧的完成信号，最多保留两帧在途。该优化要求宿主已提交读取完成信号，且目标槽不含最新输出。GL ABI 2 增加 `can_advance` / `advance_async` 实现此路径，ABI 1 的原有三函数前缀仍可查询，当前 Dora 节点要求 ABI 2。

原生 EGL、WGL、CGL 在创建共享上下文时读取 `DORA_GODOT_GL_OVERLAP`。设为 `1` 启用两帧在途，`0` 保持单帧在途。Android 默认启用，其他原生平台默认关闭。切换变量后重启进程。双槽、WebGL 和非 GL 后端不采用该策略。对照方法见[共享纹理回归测试](tests/gl/README.md)。

Dora 嵌入式原生 OpenGL / GLES 渲染器会复用上一帧或更早释放的小型 2D 多边形缓冲区。顶点和索引字节数都必须匹配，复用时重新设置属性并上传全部数据。缓存最多保留 256 组，每组不超过 16 KiB，超过三帧未复用或卸载工程时释放。

传图每个生产帧有一次 GPU blit。稳定运行期间不逐帧用 CPU 等待 GPU 完成；节点关闭和最终退出才排空队列。bgfx 包装 retain 外部 Metal 纹理，保证排队绘制期间资源仍存活。启动导入安排在 bgfx 实际创建纹理之后，避免节点重建时复用句柄而绑定旧资源。

`node.texture` 引用某个环形槽位，后续会随该槽位复用而变化；它不是不可变截图。
其他 Sprite 可以保留该引用。macOS 已通过 2／3／4 缓冲的别名引用测试：各 720 帧、
9 张截图，包含动画、暂停和原节点移除；合计 81 组上下条码一致，1,992 个活动
GPU 帧全部完成，错误与音频源欠载为 0。汇总报告为
`build/godot-runtime/alias-matrix-macos.json`，其中链接每组的原始报告。
Linux ARM64 EGL 和 Windows WGL 的三缓冲别名检查也已通过各 720 帧、9 张截图、
27 组条码。Linux 报告 `build/godot-runtime/linux-gl2-alias-graphics-only/verification.json`
只证明图形部分；同一轮音频验收因欠载失败，不属于完整通过。Windows 图形报告为
`build/godot-windows/alias-gl2-results/verification.json`。

```sh
DORA_GODOT_TEST_AUDIO=1 DORA_GODOT_TEST_ALIASES=1 $DORA_TEST_REPO/Test/Godot/test_macos.sh
# 使用 DORA_GODOT_TEST_BUFFERS=2 或 4 选择其他缓冲数；默认 3。
```

Android 优化运行库使用独立输出，不覆盖默认 Debug 包：

```sh
xmake lua Tools/Godot/build_android_runtime.lua --sdk "$ANDROID_HOME" --target template_release --arch arm64 --jobs 2
```

Android arm64 Release 默认使用原生 xmake；可隔离原生包与日志：

```sh
xmake lua Tools/Godot/build_android_runtime.lua --sdk "$ANDROID_HOME" \
  --target template_release --arch arm64 --jobs 4 \
  --build-dir build/godot-android-xmake/release-arm64
```

该入口要求 xmake 3.x、NDK 29.0.14206865，固定 API 28 和共享 libc++；可用
`--xmake /absolute/path/to/xmake` 指定工具。对象、库与生成物位于
`build/godot-xmake/android/arm64-v8a`，不写回 vendor 源码。当前已通过
原生构建、JNI 导出对照、封包、vendor Java/AAR、普通 Release 模拟器矩阵及未修改官方 Dodge 项目。
Debug / Release 和 arm64、arm32、x86_64 均使用原生 xmake；`auto` 仅为 xmake 别名，不再提供 SCons 入口。ARM32 按上游限制关闭 raycast/Embree。任务状态见 [TRACKING.md](TRACKING.md)。

Java/resources 默认从 vendor 源码构建，使用固定上游 Gradle/AGP/Kotlin 配置，不触发 SCons 或原生编译：

```sh
xmake lua Tools/Godot/prepare_android_aar.lua --sdk "$ANDROID_HOME" \
  --vendor-build-dir build/godot-android-xmake/vendor-java \
  --output build/godot-android-xmake/java
```

需要 Java 17；可用 `--java-home` 显式选择。独立构建目录保存命令、源码哈希、日志与 AAR 清单；
输出包移除 JNI 条目并改用 Dora 的 FileProvider。应用通过
`-Pdora.godot.javaAar=<生成的 godot-java-4.7.2.stable.aar 绝对路径>` 选择此包。
未覆盖 Java 路径时应用使用 `build/godot-android/java/godot-java-4.7.2.stable.aar`；准备脚本可从 `ANDROID_HOME` 或 `ANDROID_SDK_ROOT` 获取 SDK。`--builder maven` 保留固定哈希的上游 AAR 对照。

包位于 `build/godot-android/release/arm64/package`。Gradle 可通过
`-Pdora.godot.runtimePackage=<包的绝对路径>` 选择 JNI 运行库，通过
`-Pdora.godot.buildDir=<独立目录>` 隔离应用构建产物。测试驱动
`$DORA_TEST_REPO/Test/Godot/tests/android/run_node.py --runtime-package <同一包路径>`
先验证封存清单，再核对 APK 内运行库哈希；构建通过不表示模拟器或真机运行通过。
Godot 4.6 Java AAR含Kotlin 2.1元数据：启用Godot时固定R8 8.6.17；Gradle命令同时传`-Pandroid.experimental.lint.version=8.9.3`，使用能读取该元数据的Lint。普通Dora沿用AGP自带R8。依据见[Android兼容表](https://developer.android.com/build/kotlin-support)和[独立Lint说明](https://googlesamples.github.io/android-custom-lint-rules/user-guide.html#configuring-the-lint-version)。
启用Godot时，Gradle按运行库清单核对并将Godot/第三方/NDK许可写入APK的`assets/GodotRuntimeNotices/`，不改源Assets。
普通Godot游戏可用`-Pdora.godot.assets=<资源目录绝对路径>`选择独立资源树，默认仍使用仓库Assets；该属性只在`dora.godot=true`时生效。`dora.godot.test=false`的Release不启用原生验收入口或debuggable，签名应在最终交付步骤单独处理。
启用 `dora.godot.test=true` 时，专用 prototype 包的 Release 变体保留
debuggable 并使用开发调试签名，以便 run-as 导出原生报告；普通 Release 包不受影响。
此验收验证优化代码，不代表最终生产签名或分发包验收。

普通 macOS 应用验收入口为 `$DORA_TEST_REPO/Test/Godot/tests/run_ordinary_macos.py`，显式指定
`--app`、`--library`、全新 `--output`。它拒绝含原生测试入口的宿主，复制应用后
执行真实 Lua 启动和默认资源目录加载，再移除可选库检查退化。测试副本使用本地
ad-hoc 签名；这不替代最终分发签名、安装和升级验收。

同进程循环与资源验收使用新增模式的原生测试宿主：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_cycles_macos.py --app /absolute/path/Dora.app \
  --library /absolute/path/libdora_godot.dylib --output /absolute/path/new-results \
  --cycles 100 --buffers 3 --warmup 5 --max-metal-growth-bytes 0
```

每轮检查真实场景动画、移除后画面、GPU/PCM 排空，并在空闲期读取 bgfx 资源计数
及同一 MTLDevice 的 currentAllocatedSize。资源阈值不自动放宽，失败保留采样和日志。
该指标不包含全部 CPU 堆或驱动分配，不能据此宣称所有项目均无内存泄漏。

## 普通 Release 宿主的活动节点退出回归

退出测试需保留正在运行的 GodotNode 和每个共享纹理槽的 Sprite 别名，再调用公开 App.shutdown。预先移除节点的正常退出用例不能覆盖这个路径。使用未编入 Godot 测试入口的 macOS Release 应用：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_active_stop_macos.py --app /absolute/path/to/ordinary/Dora.app --library /absolute/path/to/libdora_godot.dylib --output /absolute/path/to/fresh-results --buffers 3
```

分别使用 2/3/4 缓冲和全新的输出目录。入口封存产物哈希、开启 Metal 验证、截取两张图像，并在节点和所有别名仍存活时请求停止。严格校验器要求动画条码推进、各别名槽内容不同、GPU 生产/消费排空且无错误、PCM 零欠载及 48kHz 双声道音调。execution.json 只证明子进程执行记录；仅当全部验收通过才生成 verification.json。异常时保留原日志，超时不自动重启仍活动的进程。

普通 Release 原先在 SDL_QUIT 中直接 std::_Exit，无法提供此路径的最终排空证据。当前工作区修复为：一旦 Godot 会话被接受，该进程退出时走正常引擎清理；即使节点先被移除也保留该要求。未使用 Godot 的普通 Dora 内容保留原有快速退出。修复的实际验收与提交范围见 TRACKING.md，不据源码修改宣称已通过。

Linux 的对应入口使用普通宿主可执行文件，并在隔离 Weston 中运行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py --logs /absolute/path/to/fresh-weston-logs -- python3 $DORA_TEST_REPO/Test/Godot/tests/run_active_stop_linux.py --binary /absolute/path/to/ordinary/Dora --library /absolute/path/to/libdora_godot.so --output /absolute/path/to/fresh-results --buffers 3
```

同样分别执行 2/3/4 缓冲。校验包含实际 Godot OpenGL 渲染器字符串、条码/别名、GPU 和 PCM 排空。虚拟机、软件 EGL 和 SDL dummy 音频仅证明对应接口路径，不能替代物理 GPU/音频输出验收。Linux Dora 宿主的 release 模式需启用 mode.release 规则；本地新增构建规则后，还需从实际编译命令确认优化标志及 NDEBUG，不能只依据输出目录名。

macOS 启动中退出另有入口，在创建节点后、节点尚未 running 时立刻调用 App.shutdown：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_early_stop_macos.py --app /absolute/path/to/ordinary/Dora.app --library /absolute/path/to/libdora_godot.dylib --output /absolute/path/to/fresh-results
```

校验要求实际引擎清理日志。若 Godot 在退出事件处理前已启动，仍必须有完整 GPU/PCM 排空；若尚未启动，则不应产生客户端排空记录。此用例不代替持续动画或设备丢失测试。

Windows 对应入口如下（新增，实际验收进度见 TRACKING.md）：

```powershell
py -3.12 $DORA_TEST_REPO/Test/Godot/tests/run_active_stop_windows.py --binary C:/path/to/ordinary/Dora.exe --library C:/path/to/dora_godot.dll --output C:/path/to/fresh-active-results --buffers 3
py -3.12 $DORA_TEST_REPO/Test/Godot/tests/run_early_stop_windows.py --binary C:/path/to/ordinary/Dora.exe --library C:/path/to/dora_godot.dll --output C:/path/to/fresh-early-results
py -3.12 $DORA_TEST_REPO/Test/Godot/tests/run_ordinary_windows.py --binary C:/path/to/ordinary/Dora.exe --library C:/path/to/package/dora_godot.dll --output C:/path/to/fresh-bundle-results
```

使用普通 Release EXE，编译时不要启用 DORA_BUILD_GODOT_NODE_TEST 或 DORA_BUILD_CSHARP_NATIVE。Windows target 同样需启用 mode.release，并从实际编译命令确认优化和 NDEBUG；运行入口设置 DORA_GODOT_WINDOWS_GL=1，选择待测 WGL 路径。活动退出的公共严格校验器沿用 verify_active_stop_linux.py，Windows 入口传入 --platform windows 以正确记录平台；像素、GPU 与 PCM 阈值相同。需要 Pillow；虚拟机和 SDL dummy 的限制同上。

随包/缺库入口要求完整的 version-1 Windows 运行库包。分别将库和许可声明放入测试资产目录、以及省略可选库后运行普通 Dora 内容；不设置库路径覆盖，检查默认资产查找、相对项目路径、两次真实截图中的动画和缺库错误。该检查不覆盖安装器、签名或自动更新。

## Rust / Wa 异步错误反馈回归

以下入口使用普通 macOS Release 宿主、真实 Wasm3 和生成绑定，分别检查缺少可选库、Godot 场景启动失败时的 lastError/running，以及错误后的 Dora 动画和正常退出：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run_async_error_macos.py --app /absolute/path/to/ordinary/Dora.app --library /absolute/path/to/libdora_godot.dylib --source-root /absolute/path/to/binding-source --output /absolute/path/to/fresh-results --language Rust --case missing-library
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/verify_async_error.py /absolute/path/to/fresh-results
```

分别使用 Rust / Wa 和 missing-library / missing-scene，在全新目录执行四项。运行器需要 Rust wasm32-wasip1 / Wa 编译器及 Pillow；source-root 指定实际参与编译的绑定源码，宿主和 LibGodot 可复用封存产物，不能因此称为重新构建整套源码。execution.json 只记录实际执行；严格诊断、截图、清理和产物哈希均通过后，校验器才生成 verification.json。

Wa 的公共 Emit 必须导入 dora_emit，与宿主导出一致。若刻意复用修复前的封存 vendor 树，可显式传入 --wa-import-overlay /absolute/path/to/fixed/dora.wa；入口只接受这一行精确替换并记录前后 SHA，不改变封存源码。错误校验只接受当前封存运行库的精确预期诊断，额外错误或非零 pending 均拒绝。该回归覆盖错误反馈与 Dora 继续运行；有效 Godot 纹理共享、同进程场景恢复和其他平台另行验收。

Godot 整合 1.0 不提供 C# GodotNode 绑定，也不启用 Godot .NET/Mono 项目脚本；Dora 原有 C# 功能保留。此前 C# 实验与测试入口仅作为历史保存在 history/2026-10-29-pre-1.0（`history/2026-10-29-pre-1.0/INDEX.md`）。

## 宿主音频接入

原生PCM生产线程使用有界队列，宿主回调只复制数据。Android生产线程使用与SDL消费者相同的`THREAD_PRIORITY_AUDIO`，预混音目标6144帧（48kHz下128ms）；其他原生平台保持4096帧（85.3ms）。Android目标较先前增加42.7ms，用于覆盖实测的调度延迟及消费突发；该数值是预混音余量，不是端到端延迟测量。Web仍在宿主请求时按需混音。

启用`DORA_GODOT_TEST_AUDIO=1`的测试宿主会在停止并join生产线程后输出有界生产调度/混音计时、宿主设备协商配置及欠载事件。性能诊断不在回调中分配内存或逐回调打印。软件渲染加三CPU负载的Android2/3/4矩阵及macOS共享代码回归已通过；物理设备、最终发布APK、长期复杂混音和输出延迟仍按TRACKING分别验收。


新增可选 `GodotBridgeAudio.h` 扩展表，提供 48 kHz 双声道 float32 PCM 拉取。
音频 ABI 2 使用无音频设备的 Dummy 驱动，由注册到 Godot 的专用线程生产 PCM，
通过有界 SPSC 队列交给 SoLoud 源，生产不依赖渲染帧。宿主混音回调通过 ABI
只读队列，短缺时补零并保持流存活，不调用 Godot 混音器或 VM、不分配内存。
节点关闭时先停止宿主源，再停止并等待 Godot 音频线程。需同步更新宿主与运行库。
旧运行库没有音频扩展时保留原有无声画面行为。

可用以下命令验证实际 Godot 测试音到宿主混音源回调的路径：

```sh
DORA_GODOT_TEST_AUDIO=1 $DORA_TEST_REPO/Test/Godot/test_macos.sh
# 注入两次 250 ms 渲染停顿，并追加 12,000 帧动画；每 300 帧采样检查冻结/撕裂。
DORA_GODOT_TEST_AUDIO=1 DORA_GODOT_TEST_AUDIO_STALL=1 DORA_GODOT_TEST_ALIASES=1 \
  DORA_GODOT_TEST_SOAK_FRAMES=12000 $DORA_TEST_REPO/Test/Godot/test_macos.sh
DORA_GODOT_TEST_AUDIO=1 $DORA_TEST_REPO/Test/Godot/test_linux.sh
python $DORA_TEST_REPO/Test/Godot/test_windows.py --audio
```

测试项目产生左声道 440 Hz、右声道 660 Hz 信号；验证器检查两个节点生命周期的
PCM 消费计数和完整一秒样本的频率。它不会把回调验证报告为扬声器可听性测试。
这些命令需要匹配的新运行库。macOS 已通过 720 帧音频/图形节点测试：两个节点
生命周期各取得完整一秒左右声道样本，440/660 Hz 匹配，宿主源欠载为 0，退出无
Godot 对象泄漏警告。Linux EGL 与 Windows WGL 的音频 ABI 2 实际运行回归也已通过，
具体环境和报告见文末；编译和 CPU 队列测试不能代替音频路径运行验证。

## 当前边界

1.0 候选的范围与交付缺口见 [RELEASE_1_0.md](RELEASE_1_0.md)。运行库为标准原生 Godot 构建，未启用 Godot Mono/C# 项目运行时；GodotNode 不提供 C# 宿主绑定；Dora 原有 C# 功能保留。macOS Metal 有原生运行证据，Linux、Windows、Android 的现有运行证据限虚拟机/模拟器；Web 已通过 Chrome、Firefox、Playwright WebKit，macOS原生Safari26.6.2的2/3/4矩阵也已通过；移动浏览器、完整DOM/IME和真实后台策略仍需单独验收。iOS 保持 Dora Apple2 / Godot Apple4，模拟器仅验证普通 Dora 与 Godot 安全拒绝边界。各平台最新范围与报告统一见 [TRACKING.md](TRACKING.md)。

Windows、macOS 和 Linux 上，活动的 `GodotNode` 响应项目的 `Input.MOUSE_MODE_CAPTURED`，
以原生鼠标增量生成 `InputEventMouseMotion`。切换回 `MOUSE_MODE_VISIBLE`、窗口失焦或卸载
节点会退出这次捕获。Dora 默认关闭文本输入，文本控件取得焦点时仍可通过原有 IME 桥接启用。

当前支持单运行时、单个活动 GodotNode。匹配的 macOS Metal、Linux EGL、Windows x64 WGL、Android EGL 和 WebGL2 运行库默认支持卸载工程后切换不同源码目录/PCK，同时保留 LibGodot；尺寸和2/3/4缓冲环可随工程重建。通过 `unloadAsync` 完成通知或 `GodotPlayer` 串行切换，限制见 [PROJECT_SWITCH.md](PROJECT_SWITCH.md)。其他后端仍保留既有项目边界；节点移除不卸载运行库，最终 shutdown 后不承诺再次初始化。设备丢失恢复、多项目并行、完整 IME、物理控制器热插拔/震动及最终分发仍待完成。

`tests/protocol.sh` 的 macOS/Linux 结果证明共享的 C ABI、缓冲所有权 CPU 协议，以及内嵌着色器源码的有界长度。`tests/embedded_shader.py` 使用全新字节列表，覆盖带/不带末尾零与带/不带末尾逗号的四种组合，编译实际 string_view 封装头，检查长度和与上游源码的逐字节一致性，避免旧生成头掩盖干净构建缺陷。`tests/abi_targets.sh` 只证明目标头文件可编译，均不等于平台 GPU 测试。实验历史见 迁移实施历史（`history/2026-11-02-vendor-xmake-progress/MIGRATION_LOG.md`），当前任务状态见 [TRACKING.md](TRACKING.md)。

## Linux EGL 验证

在 Linux 主机安装 C++20 编译器、EGL/GLES3 开发头文件和 xmake 3.x 后运行；Dora-Example 的外部验收程序另需 Python：

```sh
$DORA_TEST_REPO/Test/Godot/tests/gl/run.sh
Tools/Godot/build_linux_runtime.sh
$DORA_TEST_REPO/Test/Godot/test_linux.sh
```

第一条只验证独立共享 EGL 上下文、GPU 纹理 blit、GLsync 和生产背压，不启动 Godot 或 Dora。Linux ARM64 / Mesa virgl 的 2/3/4 缓冲实际测试已通过 3,600 个消费帧和 99 个抽样帧，报告为 `build/godot-runtime/gl-transport-linux-arm64.json`。

无桌面的测试环境可用 `python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py -- $DORA_TEST_REPO/Test/Godot/test_linux.sh` 启动隔离的 GL Weston，测试后自动清理。该模式依赖 Weston 12+，实际驱动仍以报告为准。

Linux ARM64 已通过完整 GodotNode 720 帧测试及导入资源 PCK 测试。归档报告为 `build/godot-runtime/node-linux-arm64/verification.json` 和 `build/godot-runtime/node-imported-pck-linux-arm64/verification.json`。实际设备为 Mesa virgl (Apple M1 Pro Compat)。当前源码也已交叉构建 x86_64 LibGodot 与 Dora 宿主；在 ARM64 Ubuntu 虚拟机的 Rosetta 转译环境中，ANGLE／SwiftShader 独立消费者通过 360 帧共享 GPU 纹理、动画暂停／恢复及零 GPU 错误验证。完整 Dora 节点路径分别受 Rosetta 对 Mesa LLVM AOT 的限制和 ANGLE 启动期终止阻断，因此仍未验证 Linux x86_64 原生硬件上的完整节点输出。报告为 `build/godot-runtime/linux-x64-rosetta-report.json`；该结果不能替代原生 x86_64 GPU 验收。

完整 Linux 运行时使用原生 Compatibility 渲染器，保留标准 Godot 模块，并导出可选的 GL 同步扩展表。Dora 后端要求 bgfx OpenGL/OpenGLES 和 EGL，Vulkan 尚不支持。GL 上下文销毁前调用 Godot 退出钩子；两个上下文分别保留自己的 framebuffer/VAO 等状态，只共享纹理和 fence。

Linux 构建自动校验并静态链接固定 AccessKit 0.22.3 SDK，配置见 `Projects/xmake/godot/linux_accesskit_sdk.json`；归档和每个输入均有固定 SHA-256，SDK 头必须与 vendor 一致。运行包包含 SDK 许可与 `GODOT-ACCESSKIT-PROVENANCE.json`，不增加独立 AccessKit 动态库。

`build_linux_runtime.sh` 和 macOS 构建脚本会生成带上游 MIT 许可、第三方 notices 与二进制校验清单的 `package/` 目录。清单仅记录开发构建产物，不能替代平台运行验证。

## Web 启动失败与队列清理

Web最终停止（含启动失败）会先停止WebTaskQueue并释放排队捕获，再销毁自动释放池/GPU。已安排的回调随后为空操作，停止后不接受新任务；重新启动须创建新Module/重载页面。该路径不提供原地context恢复。

`tests/web/task_queue_stop.py --output <directory>`用实际C++队列与确定性调度器检查外部停止、任务内部停止、捕获释放及晚到回调；已接入protocol.sh，不代表GPU执行。

真实浏览器回归使用`tests/web/bootstrap_failure.lua`作为测试包init.lua：先排入日志任务再主动报错。复制普通Player到独立输出目录，使用`Projects/xmake/tools/web/package_web_game.mjs`打包该脚本，然后运行：

```sh
DORA_PLAYWRIGHT_MODULE=/absolute/path/to/node_modules/playwright node $DORA_TEST_REPO/Test/Godot/tests/web/run_bootstrap_failure.cjs /path/to/failure-player /path/to/fresh-results
```

依赖Playwright1.62.1（Node>=20）及浏览器；`DORA_BROWSER_ENGINE`可选chromium/firefox/webkit。脚本要求预期Lua错误、faulted状态、已释放输入/IME服务、无Wasm/JS异常或GL错误。Linux Web CI会安装Chromium并在真实Player上执行此项；只有该job实际通过才记为远程通过。该故障用例本身不证明Godot GPU输出，正常共享输出仍须另外运行node矩阵。

## Rust / Wa 绑定

节点接口也通过 Dora 的生成绑定提供给 Rust 和 Wa。Rust 使用
`GodotNode::new(project, scene, width, height, buffers)`；Wa 使用
`dora.NewGodotNode(project, scene, width, height, buffers)`。它们使用同一个节点、异步状态与
GPU 传输协议，后端支持范围与 Lua 一致。

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/generate.py
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/build.py
DORA_BUILD_GODOT_NODE_TEST=1 xmake build -j2 Dora
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run.py
```

生成需要 Yue；编译需要 Rust `wasm32-wasip1` 目标和 Wa；只编译某些语言时
可用 `--languages Rust Wa`。macOS 需要先用 `build_runtime.sh` 构建运行库。
Linux 需要先用 `build_linux_runtime.sh` 构建运行库；无桌面时将最后一步放在
`tests/with_weston.py --` 后执行。修改项目路径时，构建和运行两步都应指定
相同的 `--project`，因为测试模块会嵌入该路径。

Rust / Wa 测试在真实 Wasm3 中创建节点，并通过生成的函数转发全部 Godot
控制操作，检查两次创建、运行状态、字符串字段、暂停恢复、指针、按键、文本和
场景重载，再校验最终 Dora 截图与 GPU 计数。结果位于
`build/godot-bindings/node-{rust,wa}/verification.json`。
视口尺寸回归可用以下命令执行（固定三缓冲）：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run.py --resize --cancel-resize --aliases --audio --audio-stall --reservation
```

该模式由语言模块实际调用 `viewportSize` / `resizeViewport` 对应接口，覆盖
800×450、暂停中的 320×180、恢复 640×360、忙时拒绝、非法尺寸、同尺寸空操作、
移除时取消请求；每种语言运行 1000 帧并校验 15 张 GPU 截图。
生成器在 `build/` 隔离目录运行，只回写 GodotNode 的 Wasm/Rust/Wa 绑定，保留其他生成文件。
`--verify-only` 复核已有截图与完整命令名计数，不启动 GPU；失败会删除 PASS 报告。

Wa 的 GodotNode → Sprite 转换可单独启用，要求原生宿主注册 `object_to_sprite`；每个生命周期检查转换保留同一原生对象、普通 Node 转换返回 nil。其余 GPU/音频条件保持与上述完整矩阵相同：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/build.py --output build/godot-bindings-wa-sprite-cast --languages Wa --sprite-cast
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run.py --output build/godot-bindings-wa-sprite-cast --languages Wa --sprite-cast --app /path/to/test/Dora.app --library /path/to/libdora_godot.dylib --resize --cancel-resize --aliases --audio --audio-stall --reservation
```

构造错误与恢复可在独立目录验证。Rust/Wa 使用真实Wasm3：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/build.py --output build/godot-bindings-constructor-rejections --languages Rust Wa --constructor-rejections
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run.py --output build/godot-bindings-constructor-rejections --languages Rust Wa --constructor-rejections --app /path/to/test/Dora.app --library /path/to/libdora_godot.dylib --resize --cancel-resize --aliases --audio --audio-stall --reservation
```

每轮通过真实生成绑定检查零宽、零高、过大宽度、1/5缓冲及缺失项目返回 None/nil，再创建正常节点。两轮共12次拒绝后，仍要求完整1000帧/15截图回归。原始run.log保留全部预期错误；单独recovered/run.log只移除精确匹配的10条尺寸/缓冲错误及2条缺失项目错误，其他错误继续由原严格校验器拒绝。共同的constructor_rejections.py要求全部错误诊断精确匹配预期消息与次数；非预期错误、critical或warning均拒绝。该模式不能替代运行库缺失、异步启动失败或其他错误面的验收。

无效项目与 Wasm 初始化失败的退出回归可单独运行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/build.py --languages Rust --output build/godot-bindings/invalid --project /dora-godot-intentionally-missing-project
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/failure.py --module build/godot-bindings/invalid/rust/target/wasm32-wasip1/debug/godot-bindings.wasm --output build/godot-bindings/invalid-results
```

该测试故意触发 Wasm 初始化失败；通过条件是宿主返回测试失败码 2，同时没有崩溃、
GPU 句柄泄漏或延迟销毁的 C++ 对象。GodotNode 在构造 Sprite 前验证路径和缓冲参数，
避免失败启动创建随后无法正常排空的默认 GPU 效果资源。Linux 版本也需提供桌面或
使用 `with_weston.py` 包装运行命令。

## Windows WGL 构建与验证

运行库脚本启用 `--dora_godot_standalone=y`，不安装 Dora 的 Go/Rust 工具。PCRE2 16/32、JPEG 8/12 直接以四个原生 object 目标编译同一上游源码，不新增 wrapper C 或 codec 动态库。

2026-11-04 已完成13种架构/后端配置的 Debug/Release 串行构建、链接和封包（共26项），自有 SCons 入口及依赖已移除，上游构建文件保留。动态验收缺口仍见 [TRACKING.md](TRACKING.md)；本次新记录按要求暂存 `build/godot-xmake-only-v1/PROGRESS-DRAFT.md`。

原生 xmake 编译要求 vendor 输入树没有 SCons 生成物。编译前会检查源码旁的 `.gen.*`、`.sconsign*` 与 `bin/obj`；发现残留时先归档到源码树以外，再重试。SCons 对照请使用独立 checkout；`godot-codegen` 本身也执行干净输入检查，可在独立输出目录中用于生成物等价比较。

Windows 使用独立 WGL 上下文、同一像素格式和 share group，与 bgfx 共享 OpenGL
纹理和 GLsync。Godot 仍在进程内使用原生 Compatibility 渲染器。它与 Linux EGL
共用纹理环、GPU blit 和 fence 逻辑；上下文创建与释放分别由平台实现。

Windows 独立 WGL 传输测试已通过 2／3／4 缓冲共 3,600 个消费帧，真实 LibGodot
动画、暂停恢复和中文项目路径测试也已通过 360 帧，GPU 错误均为 0。测试环境为
Parallels Windows 11 ARM64，x64 程序通过系统模拟运行，OpenGL 3.3 由 Parallels
Metal 驱动提供。Windows Dora 节点的源码项目与导入 PCK 两组测试均通过：
合计 1,440 个消费帧、16 张最终合成截图，包含动画、暂停恢复、输入、场景重载、
节点重建、导入纹理、预乘透明度和加法混合，GPU 错误为 0。实际报告位于
`build/godot-windows/node-source-after-readback/verification.json` 和
`build/godot-windows/node-pck-results/verification.json`。
双后端 Windows 宿主可用 `--renderer opengl` 选择 WGL。构建需要同时启用 D3D12 和 OpenGL 3.3，
不能复用只包含 D3D11 的旧 bgfx 静态库。Windows shaderc 同时启用 HLSL 和 GLSL，
以编译节点的透明度处理着色器及其他自定义效果。GLSL 优化器的 C 源文件按 C11
编译，以保留与 C++ 调用方匹配的 C 符号。渲染器不匹配时，节点构造会直接失败。

在具备 Visual C++ / xmake 3.x 环境的 Windows 主机上（外部 Python 验收工具按需安装）：

```powershell
xmake lua Tools/Godot/build_windows_runtime.lua
python $DORA_TEST_REPO/Test/Godot/test_windows.py --skip-build
```

WGL x64 Release 默认选择原生 xmake 构建入口。
Linux 交叉构建示例（需要 xmake 3.x 和 MinGW-w64 SDK；旧版 xmake 会在配置前被明确拒绝，可用 `--xmake /path/to/xmake` 指定工具）：

```sh
xmake lua Tools/Godot/build_windows_runtime.lua \
  --target template_release --backend WGL --arch x86_64 \
  --xmake-sdk /usr --xmake-cross x86_64-w64-mingw32-
```

日志与密封包仍位于`build/godot-windows`；独立对象与DLL位于
`build/godot-xmake/windows/x86_64/wgl`。WGL x64 Release 默认使用原生 xmake / MinGW；
其他受支持 profile 也使用原生 xmake；SCons 构建选项与回退已移除，
`--builder xmake` 可强制选择并检查支持范围。Windows 本地验收使用 Parallels 虚拟 GPU，
DLL构建和封包与实际运行验收分别记录。

测试宿主和密封包就绪后，可统一执行WGL 2/3/4缓冲功能矩阵及独立时钟测试：

```powershell
python $DORA_TEST_REPO/Test/Godot/tests/run_windows_runtime_matrix.py --runtime-package build/godot-windows/package --results build/godot-windows/xmake-matrix --environment virtual-machine
```

`--results`必须是新目录；物理机运行时将`--environment`设为`native`。
报告中的环境声明不能替代实际渲染器、截图和GPU计数证据。

普通WGL宿主另有待取消await的退出清理回归：子节点销毁和场景退出时各保留一个600秒计时器，要求零对象泄漏和零孤立StringName。夹具不修改官方游戏工程。

```powershell
python $DORA_TEST_REPO/Test/Godot/tests/run_await_cleanup_windows.py --binary C:/path/to/ordinary/Dora.exe --library C:/path/to/package/dora_godot.dll --asset-root Assets --output C:/path/to/fresh-await-results
```

Windows ARM64 上应使用原生 ARM64 xmake，以便正确选择宿主 Rust/Go 工具链；
Dora 和 Godot 的目标架构仍为 x64。有完整工具包但不在 PATH 时，可使用
`--xmake C:\path\to\xmake.exe`。已经构建 DLL 时，可用
`--skip-runtime-build --library C:\path\to\dora_godot.dll` 只构建 Dora 并运行测试。
若 CI 或虚拟机中的服务账户使 xmake 托管的 Rust sysroot 路径超过旧版 Windows
路径上限，可将完整 `.cargo` 和 `.rustup` 目录复制到短路径，并分别设置
`DORA_CARGO_HOME`、`DORA_RUSTUP_HOME`。构建入口会把它们传给 Cargo/rustup；普通
交互构建不设置时仍沿用原有工具包路径。目录联接可能被 Rust 解析回真实长路径，
因此不能替代短路径实体副本。

上面的 `--skip-build` 需要事先构建测试宿主；也可直接运行
`python $DORA_TEST_REPO/Test/Godot/test_windows.py`，由它构建运行库和测试宿主，并设置需要的
渲染器环境。验证导入 PCK 时使用 `--project 路径/project.pck --fixture 路径/fixture.json`。
测试结果只有在真实 Windows 进程、最终 Dora 截图和 GPU 计数检查
通过后才写入 `build/godot-runtime/node-windows-results/verification.json`。

### Windows 双后端与物理机验收

`xmake app-package --platform=windows --arch=x64 --mode=release --format=both` 默认生成双后端 ZIP 和 MSI。单后端调试可用 `--windows-backend=d3d12` 或 `--windows-backend=wgl`。直接编译宿主时对应的配置项是 `--dora_godot_windows_backend=dual`。使用预编译组件时，`--godot-runtime` 指向同时包含 `d3d12/package` 和 `wgl/package` 的目录。两者独立校验版本、架构、后端、库哈希及许可证。

双后端版的 D3D12 库位于程序根目录，WGL 库位于 `OpenGL/`，各有一份 `GodotRuntimeNotices`。宿主按启动参数 `--renderer auto|d3d12|opengl`、兼容环境变量 `DORA_GODOT_WINDOWS_GL=1`、已保存偏好的顺序选择。自动模式优先 D3D12。bgfx 创建设备返回失败时只尝试另一条有桥接的路径。引擎启动后，`GodotRuntime` 按实际渲染器统一分派服务、会话和关闭操作。同一进程内不热切换设备。

仅 Windows 双后端版在内嵌 Web IDE 的窗口设置和 Classic UI 的统计面板「杂项」中提供图形后端和 Godot 渲染模式。两处都使用 `dora.db` 的 `Config` 表。启动时只读 `windowsRenderer`，缺少该项时沿用旧版 `renderer.txt` 的值，由 Config 保存。命令行参数不覆盖数据库。脚本启动后用 `godotRenderingMethod` 初始化 `GodotNode.renderingMethod`，脚本可在首次启动 Godot 服务或游戏前覆盖。默认值 `auto` 跟随工程。D3D12 支持 Forward+ 和 Mobile，OpenGL 支持 Compatibility。设置中的选中项是保存的偏好，列表按实际后端标注切换要求。实际模式由桥接库在服务初始化成功或启动游戏时回报，初始化前显示「尚未初始化」。代码检查、导入和运行均在提交请求时读取模式，首次初始化后保留渲染器。导入包含单个最近工程的外层目录时，先定位工程再读取渲染配置。

模式不匹配时继续运行，并按界面语言提示差异。Windows 双后端编辑器中点击提示按钮会通过 Config 保存目标后端和明确的渲染模式，回读成功后启动新进程。新进程等待原进程退出再获取 GUI 锁，保留资源目录，直接进入编辑器。

D3D12 宿主启动时按 DXGI 的高性能顺序尝试硬件显卡，并在 Dora 日志中记录尝试的显卡、
初始化失败的步骤和错误码，以及 bgfx 回退后的实际渲染器。

Godot D3D12运行库需要Godot NIR依赖；先按上游脚本安装，再显式给出目录：

```powershell
xmake lua Tools/Godot/build_windows_runtime.lua --backend D3D12 `
  --mesa-libs C:\path\to\godot-nir --arch x86_64
```

D3D12 也只通过原生 xmake 构建；本轮不做 D3D12 动态渲染验收：

```powershell
xmake lua Tools/Godot/build_windows_runtime.lua --backend D3D12 `
  --builder xmake --target template_release --arch x86_64 `
  --mesa-libs C:\path\to\godot-nir
```

NIR SDK 必须匹配固定的410项文件清单；D3D12 包自动附带组件通知和来源清单，缺失或摘要不匹配会被拒绝。复现说明见 [NIR 通知材料](licenses/nir-25.3.1-1/README.md)。

运行库清单记录`graphics_backend=d3d12`。`test_windows.py --runtime-package`会在加载DLL或
启动GPU前核对清单后端，拒绝把WGL运行库交给D3D12宿主。已有宿主与运行库可生成物理机
验收包：

```powershell
python $DORA_TEST_REPO/Test/Godot/package_windows_d3d12_test.py `
  --host-dir build/godot-d3d12-physical/host `
  --runtime-package build/godot-d3d12-physical/runtime-package `
  --output build/godot-d3d12-physical/DoraGodot-D3D12-Physical-x64
```

解压ZIP后先运行`setup-python.cmd`，再在原生x64 Windows和支持Shader Model 6的物理GPU
上运行`run-d3d12-2.cmd`。只有双缓冲CPU fence基线通过，才运行
`run-d3d12-matrix.cmd`验证2/3/4缓冲。物理机缺失时，当前跟踪口径允许使用虚拟机/WARP
推进功能验收，但报告必须保留软件适配器、虚拟设备和非物理GPU边界。本轮仅验证 x64 Windows 产物，不新增 ARM64 Windows 目标验收；若在 ARM Windows VM 执行 x64，报告须保留翻译层边界。

交接包还提供 `run-d3d12-full-matrix.cmd`，包含2/3/4缓冲功能、音频、输入、resize/cancel、所有权、别名、soak及独立timing；每次使用新结果目录。生成 WARP 包时指定 `--acceptance-mode virtual-warp`。在现有 Windows 测试工作树中也可直接执行：

```powershell
python $DORA_TEST_REPO/Test/Godot/tests/run_windows_runtime_matrix.py --backend D3D12 --warp `
  --environment virtual-machine --runtime-package C:\path\to\runtime `
  --results C:\path\to\new-results
```

该矩阵需要已构建的 x64 D3D12 Dora 测试宿主；运行命令存在不代表测试通过，未修改真实项目的验收仍独立记录。

普通 D3D12 宿主的随包加载、缺库回退可独立验证（使用不含测试入口的宿主）：

```powershell
python $DORA_TEST_REPO/Test/Godot/tests/run_ordinary_windows.py --backend D3D12 --warp `
  --environment virtual-machine --binary C:\path\to\ordinary\Dora.exe `
  --library C:\path\to\runtime\dora_godot.dll --output C:\path\to\new-ordinary-results
```

加 `--backend-mismatch-only` 时，测试使用 Dora 默认渲染器并要求 D3D12 桥安全拒绝，
不启动 Godot。成功渲染用例要求 CPU fence 排空且与 client 生产帧一致，不用 GL reader
计数代替 D3D12 同步证据。省略 `--backend` 时保留 WGL 验收入口；`--warp` 仅适用于
D3D12。Windows 测试宿主构建可通过 `DORA_GODOT_TEST_TARGETDIR` 隔离输出。

自动 IME 宿主改动后，Windows 11 交互会话中的当前 Dora 源码重新用 MSVC 编译，
并配合先前已验证的 ABI-2 WGL DLL 完成 720 帧、三缓冲、别名和宿主 PCM 回归；GPU
错误与音频欠载均为 0。报告：
`build/godot-windows/node-auto-ime-host-results/verification.json`。由于 macOS 本机没有
MinGW，该次报告只证明新宿主兼容旧运行库。随后在隔离 Ubuntu ARM64 构建机安装
MinGW POSIX 工具链，从当前源码生成了完整 Godot 4.6 x86_64 DLL；PE 导出表包含
`dora_godot_get_ime_api` 等六个 Dora 接口，SHA-256 为
`b594469d73d48577cad433f99086b9748bfdb7a32e0192e76390cbf7771aff1d`，产物位于
`build/godot-windows/ime-package/dora_godot.dll`。随后以已登录 Windows 用户的交互式 GPU
会话加载这一精确 DLL，通过 228 项 ABI 预检以及 720 帧三缓冲 GodotNode 回归：两次
节点生命周期均完成，纹理别名、暂停／恢复、输入、场景重启和宿主 PCM 均通过，GPU
错误、待处理 reader 和 PCM 欠载均为 0。报告：
`build/godot-windows/node-new-ime-runtime-results/verification.json`。以 Parallels Tools 的
SYSTEM 会话直接启动图形程序会在加载 Godot DLL 前崩溃于 `prl_gldd.dll`，不能作为运行库
失败证据；WGL 验证必须在已登录的交互桌面会话运行。当前 DLL 的自动 IME ABI 已随实际
GodotNode 执行验证，但 Windows 原生候选词／组合编辑 UI 仍未验收。

`test_windows.py --ime` 进一步使用真实 Godot `LineEdit` 验证自动文本输入生命周期。
当前源码宿主与上述精确 DLL 在交互桌面通过 720 帧回归：首次场景自动绑定 IME，节点
移除后解绑，重建后再次绑定；Win32 `SendInput` 向前台 `SDL_app` 窗口提交 `WinIME中`，
经 `WM_CHAR`／SDL 文本事件进入 Godot。三缓冲 reader 均排空，GPU 错误和 PCM 欠载为
0。报告：`build/godot-windows/windows-ime-acceptance-results/verification.json`。该 Windows
ARM 虚拟机没有为窗口暴露传统 IMM32 context，因此这证明自动生命周期及操作系统来源的
已提交 Unicode 文本，不证明候选词窗口或组合编辑；报告中的
`composition_candidate_ui_tested=false` 必须保留。

Linux 上可用 MinGW 交叉编译运行库：

```sh
xmake lua Tools/Godot/build_windows_runtime.lua --jobs 2
python3 $DORA_TEST_REPO/Test/Godot/tests/wgl/build.py --godot-source Source/3rdParty/Godot --dora-objects
```

第二步编译两个真实 Windows 测试程序，以及 Dora 的节点和 DLL 加载器对象。
它使用固定 Godot 源码中的 GLAD。将 `transport.exe`、`runtime.exe`、运行库包和
测试项目放到 Windows 后，运行 `python $DORA_TEST_REPO/Test/Godot/tests/wgl/run.py`，可分别验证
共享上下文传输和真正的 LibGodot 输出；两者均不能替代 Dora 节点的最终合成测试。
交叉编译报告的 `gpu_tested` 始终为 false。Windows 运行库保留标准模块，关闭
原生窗口辅助功能 AccessKit；宿主音频、动态 Viewport 尺寸等边界与其他后端一致。


### Windows Unicode 路径回归

运行库路径读取已改用 [GetEnvironmentVariableW](https://learn.microsoft.com/en-us/windows/win32/api/processenv/nf-processenv-getenvironmentvariablew)，测试宿主也把项目、Wasm 模块和截图目录转换为 UTF-8，再交给 Dora 接口。实际 Windows x64 进程已通过中文与 emoji 路径的 DLL、项目/截图、导入 PCK/截图三组测试：合计 2,160 帧、24 张截图，GPU 错误为 0。报告位于 `build/godot-windows/unicode-results/verification.json`；这些结果使用新 GL ABI 2 运行库，与前面的旧 DLL 基线分开保存。

准备好当前代码的测试宿主后，可运行：

```powershell
python $DORA_TEST_REPO/Test/Godot/tests/unicode_windows.py --library build/godot-windows/package/dora_godot.dll --fixture build/godot-runtime/imported-fixture/fixture.json
```

驱动创建包含中文和 `🚀` 的运行库、项目、截图及 PCK 目录，每种情况运行完整节点测试。提供 `--fixture` 时包含三组；不提供时只包含运行库和源码项目两组。只有实际 Windows 进程与图像／GPU 计数都通过，才生成 `build/godot-windows/unicode-results/verification.json`。CLI 帮助或语法检查不代表这些用例已通过。

### 音频线程解耦后的桌面回归（2026-10-28）

音频 ABI 2 的实际 macOS Metal、Linux ARM64 EGL、Windows x64 WGL 运行均通过
720 帧动态画面、暂停、重启、节点移除/重建和保留纹理引用检查；每轮注入两次
250 ms 渲染线程停顿，两个宿主音频源均零欠载，440/660 Hz 双声道采样通过。
Windows 是 ARM64 虚拟机中的 x64 进程，Linux 使用 Mesa virgl；不代表原生独显或移动平台。
物理扬声器可听性不在此次验收范围内。

原始报告分别位于 `build/godot-runtime/node-audio2-macos/verification.json`、
`build/godot-runtime/audio2-linux/node-audio/verification.json`、
`build/godot-windows/audio2-results/verification.json`。
macOS 另通过双缓冲与四缓冲各 720 帧检查，报告目录为
`node-audio2-two-macos` 与 `node-audio2-four-macos`。

正式 Dora 节点的 macOS 三缓冲持续测试也通过：附加 12,000 帧动画，共推进
12,720 帧、生产并完成 12,603 个 GPU 图像帧；40 张持续测试采样均保持动画，
共 147 组别名纹理上下条码一致。GPU 错误、未完成任务和音频源欠载均为 0。
报告：`build/godot-runtime/node-audio2-soak-macos/verification.json`。
桌面本轮结果索引：`build/godot-runtime/audio2-desktop.json`。

### 动态视口尺寸

C++／Lua（以及对应 Yue／Teal／TypeScript 接口）提供 `resizeViewport(width,height)`
和只读 `viewportSize`。返回值表示接受请求，尺寸字段在新纹理发布后更新。尺寸范围
为 1–8192，忙碌或未启动时拒绝；就绪节点同尺寸请求不重新分配。可选 viewport ABI 1
保持基础 ABI 不变，旧库仍可运行固定尺寸节点。GL 使用可选 GL targets ABI 1，
由 bgfx 拥有目标纹理、Godot 借用 GL 名称；没有对应扩展时调整尺寸返回 false。
Rust／Wa 的尺寸接口已完成实际运行验收，见语言绑定章节。

尺寸切换暂停新图像生产，等待已提交消费者／生产者 GPU 工作完成后，更换共享槽位。
场景、autoload、暂停和音频保持运行；宿主保留的旧纹理引用继续显示冻结画面。
只有切换边界会等待 GPU，正常帧继续使用原来的异步多缓冲路径。

```sh
DORA_GODOT_TEST_AUDIO=1 DORA_GODOT_TEST_ALIASES=1 DORA_GODOT_TEST_RESIZE=1 \
  DORA_GODOT_TEST_CANCEL_RESIZE=1 $DORA_TEST_REPO/Test/Godot/test_macos.sh
```

macOS 的 2／3／4 缓冲尺寸切换均已通过 Lua 实际运行测试，各 1,000 帧、15 张截图。
覆盖 800×450 → 320×180（暂停）→ 640×360、切换途中移除节点、重建和保留旧纹理引用。
合计 2,743 个 GPU 图像全部完成，135 组条码、90 个角标／边界采样通过，GPU 错误与
音频源欠载均为 0。三缓冲、四缓冲还各注入两次 250 ms 渲染停顿。
汇总报告：`build/godot-runtime/viewport-macos-matrix.json`。GL 后端的实际验证见下一节。

### 创建失败与单运行时占用

初始化失败的 GodotNode 会清理已创建的会话，并从 Dora 的未托管节点收养路径中移除，
不会在返回 nil／nullptr 后悄悄加入场景。只有成功取得运行时占用权的会话才能释放该占用。

三个桌面环境的回归在启动中、运行中及重建后各尝试竞争创建，并检查失败节点未加入
场景、原节点继续动画／输入／音频、移除后能重新创建。macOS 同时覆盖尺寸切换和
切换中取消。原始报告汇总：`build/godot-runtime/reservation-desktop.json`。

```sh
DORA_GODOT_TEST_RESERVATION=1 DORA_GODOT_TEST_AUDIO=1 DORA_GODOT_TEST_ALIASES=1 $DORA_TEST_REPO/Test/Godot/test_macos.sh
DORA_GODOT_TEST_RESERVATION=1 DORA_GODOT_TEST_AUDIO=1 DORA_GODOT_TEST_ALIASES=1 $DORA_TEST_REPO/Test/Godot/test_linux.sh
python $DORA_TEST_REPO/Test/Godot/test_windows.py --reservation --audio --aliases
# 对实际通过的日志副本注入错误，验证竞争创建与场景数量检查不能被跳过。
python $DORA_TEST_REPO/Test/Godot/tests/reservation_verifier_failures.py --results build/godot-runtime/node-reservation-fixed-macos
```

### Godot 项目主动改尺寸与内容拉伸

匹配的新运行库提供可选 `GodotBridgeOutput.h`／output ABI 1。项目修改根 Window
的 `size` 后，Dora 自动进行共享槽位重建；`viewportSize`、纹理矩形和节点尺寸在新画面
发布时一起更新。启动时 `_ready()` 修改尺寸也走该协商，不再由桥接层覆盖。
连续改尺寸会按最新请求重试；即使尺寸回到上一份已发布的值，也重建尚未发布的资源代。
旧运行库没有该扩展时，仍可运行原有固定尺寸节点。

内容拉伸由 Godot 自身的 Window／Viewport 变换计算，支持 Disabled、Canvas Items、
Viewport、Keep／Ignore／Expand 及整数缩放。需要外层缩放或留边时，运行库添加一个
Godot 离屏合成视口，保留预乘透明度，再走原有 GPU 纹理传输；边缘留空区域为透明。
无需外层合成的普通视口直接使用原输出。输入坐标是输出纹理左上角起算的像素，
Godot 再转换为逻辑场景坐标，Dora Sprite 的显示缩放和位置由 Dora 处理。

实际测试包含启动尺寸协商、八种配置及连续逐帧改尺寸，每轮 1,260 个控制帧、
16 张截图。测试从 SDL 事件进入 Dora Touch，再命中真实 Godot Button；根据平台的
Dora 输入来源使用鼠标事件或 SDL 鼠标转换对应的触摸事件，不直接调用按钮回调。
它检查最终尺寸、角标、透明边缘、半透明合成、动画、GUI 命中和 GPU 排空。
输入命中在各次尺寸切换完成后采样，不代表完整多点触摸、IME 或设备恢复验收。

```sh
DORA_BUILD_GODOT_NODE_TEST=1 xmake build -j2 Dora
python3 $DORA_TEST_REPO/Test/Godot/tests/run_output.py --startup --results build/godot-runtime/output-local
# 无显示会话的 Linux 使用 tests/with_weston.py 包装同一命令。
```

桌面证据索引为 `build/godot-runtime/output-desktop.json`。可用
`tests/output_verifier_failures.py --results <已通过的目录> --output <负例结果目录>`
检查缺失 GUI 命中、连续改尺寸记录、截图和错误日志都不能残留成功报告；此项仅检查
验收器，不会启动 GPU。

### GL 目标纹理与尺寸切换

EGL／WGL 新运行库可借用 Dora／bgfx 自己分配的 RGBA8 GL 纹理。每个生产帧仍只有
一次 GPU blit；新尺寸分配与排空仅发生在生命周期切换时。旧纹理由其 Texture2D／Sprite
引用持有，不会因 Godot 替换目标或关闭客户端而被释放，也不需要保存无限的旧分配列表。

`tests/gl/run_host_targets.sh` 已在真实 EGL／GLES 3.0 上验证 2／3／4 缓冲、三代尺寸、
54 个像素采样和错误参数拒绝，覆盖重绑、清空与销毁传输层后宿主纹理仍有效。旧接口
另通过 3,600 个消费者帧／99 次采样回归。两者属于传输层证据；完整 GodotNode 证据单独记录。

测试项目的条码会随实际视口尺寸重排，暂停时也响应尺寸变化。完整尺寸测试同时检查
新尺寸当前画面的上下条码，以及其他 Sprite 持有的旧纹理条码。四缓冲缩略图排布避开
放大视口的角标，颜色阈值未放宽。

Linux EGL 与 Windows WGL 的双／三／四缓冲完整尺寸矩阵均已通过，每组 1,000 帧、15 张截图。
加上 Metal 四缓冲回归，本轮共 7,000 个控制帧、105 张截图、330 组旧纹理条码与 42 组
当前新尺寸纹理条码，中心 3D 场景在恢复后确实变化。所有 GPU 工作完成，GPU 错误与
宿主混音源欠载均为 0；物理扬声器可听性未测试。三个桌面普通构建也通过。

完整报告：`build/godot-runtime/gl-targets-desktop.json`。Linux 使用 ARM64／Mesa virgl，
Windows 使用 Parallels Windows 11 ARM64 的 x64 进程；这些结果不代表其他 GPU、移动端或 Web。

### 材质时间与手动渲染

手动渲染消费 Godot `Main::iteration` 本轮实际计算的缩放后渲染步长，不再按每次绘制
固定增加 1/60 秒。Dora 显示后端禁用主循环的额外自动绘制，避免待处理 RD 资源造成
重复推进；尺寸重绘没有新的主循环步长时使用零步长。手动绘制也更新 Godot 已绘制帧计数。

这保留 Godot 的时间语义：`Engine.time_scale` 影响渲染时间，SceneTree 暂停本身不冻结
材质 `TIME`。主循环原生渲染步长在物理追赶上限裁剪之前计算，长停顿时不应强行改成
被裁剪后的场景 delta。时钟测试项目提高物理追赶上限，以隔离渲染时间接入的偏差。

专用测试在每次 Godot `_process` 中延迟 60 ms，GPU 分别绘制材质 `TIME` 与独立脚本
累积时钟的二进制条码。macOS Metal、Linux ARM64 EGL、Windows WGL 实际运行均通过
1／0.25／2／0 倍速、SceneTree 暂停、零倍速下尺寸重绘与恢复；39 张采样在 64 Hz 分辨率
下未见相对漂移。该结果验证材质时间，不代替粒子、设备恢复或移动端验证。
报告：`build/godot-runtime/timing-desktop.json`。

```sh
DORA_GODOT_TEST_TIMING=1 DORA_GODOT_TEST_PROJECT="$PWD/$DORA_TEST_REPO/Test/Godot/tests/timing_project" $DORA_TEST_REPO/Test/Godot/test_macos.sh
DORA_GODOT_TEST_TIMING=1 DORA_GODOT_TEST_PROJECT="$PWD/$DORA_TEST_REPO/Test/Godot/tests/timing_project" $DORA_TEST_REPO/Test/Godot/test_linux.sh
python $DORA_TEST_REPO/Test/Godot/test_windows.py --timing --project $DORA_TEST_REPO/Test/Godot/tests/timing_project
```

修复前的真实 GPU 采样保留在 `timing-before-fix-macos`：正常阶段材质时钟仅推进
29/64 秒，脚本时钟推进 136/64 秒，已绘制帧计数停在 1。当前验证器明确拒绝该数据，
并在失败时清除旧的通过报告。

### Android 实验构建

Android 使用上游 Java/JNI 平台服务和源码编译的标准 Godot 运行库；Dora 继续拥有
SDL/EGL、主循环和音频设备。Godot 不创建 Android 渲染视图，双方通过共享 EGL
纹理与 GPU fence 交接画面。Java 服务在 UI 线程构造，Godot Main 在 Dora 渲染线程运行。

需要 Android SDK 36、Build Tools 36.1.0、NDK 29.0.14206865，以及JDK 17（Gradle 8.11.1 / AGP 8.6.1）。
准备 xmake 3.x 与上述工具链后执行（不需要 SCons/venv）：

```sh
xmake lua Tools/Godot/prepare_android_aar.lua
python3 $DORA_TEST_REPO/Test/Godot/prepare_android_test_assets.py
xmake lua Tools/Godot/build_android_runtime.lua --sdk "$ANDROID_HOME" --jobs 2
Projects/Android/Dora/gradlew -p Projects/Android/Dora :app:assembleDebug \
  -Pdora.godot=true -Pandroid.experimental.lint.version=8.9.3 -Pdora.godot.test=true -Pdora.android.abis=arm64-v8a \
  -Pdora.android.jobs=2 --max-workers=2 --no-daemon
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_node.py --serial emulator-5554 \
  --sdk "$ANDROID_HOME" \
  --apk build/godot-android/gradle-app/outputs/apk/debug/app-debug.apk \
  --output build/godot-runtime/android-node-local --case lifecycle --buffers 3
```

Android EGL direct-target 的 2/3/4 聚合入口为：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_direct.py --serial DEVICE_SERIAL \
  --sdk "$ANDROID_HOME" \
  --apk build/godot-android/gradle-app/outputs/apk/debug/app-debug.apk \
  --runtime-package build/godot-android/package \
  --output build/godot-direct02-android/device-matrix
```

该Debug prototype入口默认要求物理设备；`--allow-emulator-regression` 只用于本地
模拟器回归。即使在物理设备通过，它也只关闭功能回归，不会把Debug APK冒充普通
nondebuggable Release验收；聚合报告始终保持`direct02_physical_device_accepted=false`。

测试 APK 使用独立包名 `org.ippclub.dorassr.godotprototype` 和独立测试资源，不替换普通
Dora 安装。驱动校验 APK 包名、隔离入口和运行库哈希；超时会保留原生进程与所有权记录，
供继续检查。可选择 `--buffers 2/3/4`、`--resize --cancel-resize --aliases`、
`--audio --audio-stall --reservation --ime --controller`，或 `--case timing/particles/output`。
这些选项表示可运行的验证入口，实际通过范围以 `TRACKING.md` 和对应报告为准。

已通过 API35 ARM64 模拟器的 2／3／4 缓冲、共 3,000 帧／45 张截图，包含尺寸切换、
纹理别名、生命周期和宿主音频检查。报告：`build/godot-runtime/android-node.json`。尚不代表 Android
真机、后台恢复、完整触摸/输入法、音频可听性或移动端分发验收。

自动 Godot Control IME 桥接合入后，源码重新构建为 ARM64 运行库和独立 APK，并在同一
API35 模拟器重新执行 2／3／4 缓冲矩阵。三组各通过 720 帧、两次节点生命周期，保留
纹理别名数分别为 2／3／4；所有 GPU reader 均 `pending=0`、`gpu_errors=0`。三缓冲组
同时通过两段 48 kHz 双声道宿主 PCM，欠载为 0。报告目录为
`build/godot-runtime/android-auto-ime-node-buffers2`、
`build/godot-runtime/android-auto-ime-node` 和
`build/godot-runtime/android-auto-ime-node-buffers4`。这证明新 IME ABI 没有破坏 Android
编译、动态画面与 GPU 同步。专用 `--ime` 回归还让真实 Godot `LineEdit` 自动聚焦，
确认 Android `InputMethodManager` 已显示软键盘且服务对象为 SDL `DummyEdit`，并把系统
输入通道提交的 `IME42` 送入 LineEdit；同一运行通过 720 帧三缓冲 GPU 回归。报告为
`build/godot-runtime/android-auto-ime-soft-keyboard/verification.json`。这证明软键盘生命周期
和已提交拉丁文本路由，不代表中文候选词或组合编辑 UI 已验收。

控制器桥接更新后，当前 Godot ARM64 运行库与独立 APK 已重新构建，并在 Pixel 7 /
API35 ARM64 模拟器通过 `--controller --audio --aliases` 联合回归。`a` 按钮、`leftx`
轴及失焦自动释放均进入真实 Godot Input；同一进程完成 720 帧三缓冲、两次节点生命周期、
三份保留纹理别名及两段宿主 PCM，GPU 错误、待处理 reader 和音频欠载均为 0。运行库
SHA-256 为 `20af7feb71feee0c2c1f943cc71deec70f1017f5aa7fb214d64b69bc53d9f389`，
报告：`build/godot-runtime/android-controller-focus/verification.json`。这仍是模拟的 Dora
标准控制器事件，不代表 Android 物理手柄、热插拔或震动验收。

普通非debuggable Release验收使用独立资源树（`-Pdora.godot.assets=...`）与`dora.godot.test=false`，不含原生Godot测试入口。Android中的Godot项目需要先用Content.copy从APK资源解包到真实可写目录；公开Lua验收夹具见`tests/android/ordinary_release.lua`。

普通 Release QA 资源可用以下入口完整准备（包含两个 Godot 夹具、公开 Lua 控制器及真实 Object 所有权 trap Wasm）：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/android/prepare_ordinary_assets.py \
  --output build/godot-android/ordinary-assets
```

应用构建时传入 `-Pdora.godot.assets=<上述资源目录绝对路径>`，准备脚本要求新目录以保留旧证据。

可给准备入口增加 `--dodge-project <已导入的官方工程目录>` 和
`--dodge-baseline <已审计上游 artifacts.json>`，将源码与生成缓存打包到同一 QA APK。
工程的非缓存文件必须与基线逐字节一致；控制器在设备端解压，退出后重新计算哈希。
运行 `run_ordinary_release.py` 时增加 `--dodge-manifest <资源目录/GodotDodge.json>`，
使用三缓冲默认 direct 模式，可验收角色移动、暂停/恢复、原始 OGG 音频和完整退出。

普通包的生命周期控制器单独构建，不加入交付应用：

```sh
Projects/Android/Dora/gradlew -p $DORA_TEST_REPO/Test/Godot/tests/android/lifecycle :app:assembleDebug --no-daemon
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_ordinary_release.py \
  --sdk "$ANDROID_HOME" --serial emulator-5580 --owned-avd DoraGodotRC1_local \
  --apk /path/to/locally-signed-release.apk --runtime-package /path/to/runtime-package \
  --lifecycle-apk $DORA_TEST_REPO/Test/Godot/tests/android/lifecycle/app/build/outputs/apk/debug/app-debug.apk \
  --output /path/to/new-evidence --buffers 3
```

目标和控制器需使用同一本地测试证书；模拟器驱动只允许`DoraGodotRC1_`命名的专用AVD，物理设备必须显式传入`--physical-device`。目标保持普通包名和nondebuggable；独立Android framework instrumentation在目标UID内准备夹具，在Lua用例完成后调用`Activity.finish()`并等待SDL/引擎清理，再把扁平证据导出到目标的`Android/media`目录供非root ADB读取。`App.shutdown()`在Android上不退出应用；不能用强停代替完整清理证据。动态用例检查7图、暂停/恢复、指针、Wasm trap后继续渲染、PCM和GPU排空；缺库APK使用`--missing`检查Dora继续运行及正常Activity退出。

普通Release direct-target的2/3/4缓冲完整验收使用聚合入口：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_direct_release.py \
  --sdk "$ANDROID_HOME" --serial DEVICE_SERIAL --physical-device \
  --apk /path/to/locally-signed-release.apk --runtime-package /path/to/runtime-package \
  --lifecycle-apk $DORA_TEST_REPO/Test/Godot/tests/android/lifecycle/app/build/outputs/apk/debug/app-debug.apk \
  --output /path/to/fresh-direct-evidence
```

默认命令显式请求 direct；要验证“变量未设置时默认 direct”，增加 `--default-policy`。
单项普通Release要检查兼容回退时，使用 `run_ordinary_release.py --blit`；测试控制器会
显式传入 `DORA_GODOT_GL_DIRECT=0`，并在报告中记录 `gl_policy=forced-blit`。

模拟器改用`--owned-avd DoraGodotRC1_local`且不传`--physical-device`。聚合入口要求普通nondebuggable包、2/3/4缓冲全部启用direct-target并记录`blits=0`，同时执行系统触摸、SDL IME提交、同PID Home恢复、三档resize、等量保留纹理别名、PCM及完整退出。只有物理设备上全部通过时报告才写`direct02_accepted=true`；模拟器报告始终为false。首次沉浸式全屏教育弹窗只在检测到系统`android:id/ok`节点时关闭并记录，不向正常真机盲发按键。模拟器结束后须关闭，报告保留；本地测试签名也不等同生产签名。

需要搬到另一台真机主机时，可生成带完整哈希、同证书检查和ZIP CRC的自校验包：

```sh
python3 $DORA_TEST_REPO/Test/Godot/package_android_direct_test.py \
  --sdk "$ANDROID_HOME" --apk /path/to/locally-signed-release.apk \
  --lifecycle-apk $DORA_TEST_REPO/Test/Godot/tests/android/lifecycle/app/build/outputs/apk/debug/app-debug.apk \
  --runtime-package /path/to/runtime-package --output /path/to/new-physical-test-bundle
```

包内`run-physical.sh`和`run-physical.cmd`只接受显式设备序列号与新结果目录，运行前复核全部受管文件；`.venv/`与`results/`是仅有的运行时可写目录。打包报告始终写`physical_device_tested=false`、`direct02_accepted=false`，只有包内真实矩阵完成后生成的结果报告才能改变验收结论。

Android 原生编译可使用 `-Pdora.android.jobs=2` 限制 Ninja 编译与链接并发（1–32）。
Gradle `--max-workers` 只约束 Gradle 任务，不能约束每个 ABI 内部的 Ninja 并发。
执行 GPU 时钟等验证时需避免不受控的后台编译使单帧延迟超过测试物理追赶上限；
测试保留 Godot 原生时间语义，不通过放宽时钟像素误差掩盖异常。

Android 进一步通过材质时间、真实 GPU 粒子、八种场景主动尺寸／拉伸配置和实际
SDL 触摸事件到 Godot GUI 的测试，以及真实 Home／返回前台时同一进程中的表面销毁
重建。报告：`build/godot-runtime/android-advanced.json`。该批共 3,980 帧／50 张截图，
与 2／3／4 缓冲回归使用同一 APK 和运行库；强制上下文丢失与真机仍待验证。
`run_node.py --case lifecycle --background --audio` 可重复 Home／返回前台测试。

### iOS 实验构建

iOS 原型保留 Godot 的 `OS_IOS` 服务，由 Dora 拥有 UIKit 应用、Metal 呈现和音频设备。
运行库使用签名的 `DoraGodot.framework`，从应用 `Frameworks` 目录加载，只导出版本化
Dora ABI。标准 Godot 模块保持启用；当前包没有额外的 iOS 原生导出插件。

iOS Debug / Release 均使用原生 xmake，不把 archive/framework 构建成功作为动态渲染通过：

```sh
xmake lua Tools/Godot/build_ios_runtime.lua --device simulator --target template_release \
  --builder xmake --jobs 4 --build-dir build/godot-ios-xmake/simulator
xmake lua Tools/Godot/link_ios_runtime.lua --device simulator \
  --build-dir build/godot-ios-xmake/simulator
```

设备构建将两处 `--device` 改为 `device` 并使用独立目录。两种 SDK 的源码清单、
生成物及对象隔离；最终静态库合并全部子库，framework 继续只导出 Dora C ABI。
`tests/ios/run_runtime_abi.py --udid UDID --framework PATH --output FRESH_DIR`
在已启动的专用模拟器内检查实际 framework 的版本、ABI 表、边界 canary、无效参数与关闭状态，
不初始化 Godot/GPU，也不启动或关闭模拟器。设备 archive 不能用模拟器执行。

升级源码或 SDK 后，用 `xmake project -k compile_commands -t TARGET OUTPUT_DIR`
分别导出十一个 Godot 编译子目标（七个子系统及四个 codec object 目标）的实际编译参数；`audit_ios_include_order.py` 接受
`--baseline`（隔离 SCons 的 compile_commands.json）、`--xmake-db`（十一份 JSON）、
`--generated-root` 和新 `--output`，核对源码数量及逐文件 include 顺序。
SDK 路径逐文件展开，重复 include 保留首次位置；该检查不代替其他编译选项、ABI 或 GPU 验收。

xmake Debug 构建和宿主用例：

```sh
xmake lua Tools/Godot/build_ios_runtime.lua --device simulator --jobs 2
xmake lua Tools/Godot/link_ios_runtime.lua --device simulator
python3 $DORA_TEST_REPO/Test/Godot/build_ios_host.py --device simulator --jobs 2
# 从 xcrun simctl list 中选择已启动的专用测试模拟器 UDID。
python3 $DORA_TEST_REPO/Test/Godot/tests/ios/run_node.py --udid YOUR_TEST_SIMULATOR_UDID \
  --app build/godot-ios/host/simulator/arm64/debug/Dora.app \
  --framework build/godot-ios/simulator/package/DoraGodot.framework \
  --output build/godot-runtime/ios-node-local --case lifecycle --buffers 3
```

宿主构建使用独立包名 `org.ippclub.dorassr.godotprototype.ios`、资源入口、配置和产物目录。
构建器只刷新自己的包缓存，并校验资源入口及签名。测试驱动校验实际安装的 framework
哈希，记录原生 PID 和结束标记；未结束的原生运行必须先检查，不自动重启。

iOS 原生运行库启用 `disable_path_overrides=no`，支持宿主传入项目目录或 PCK。
模拟器 SDK 不提供 MetalFX 与定时 Metal 呈现 API：模拟器将可选 MetalFX 能力报告为
不可用，继续使用实际 Metal 渲染；真机分支保持上游能力。最低编译目标为 iOS 14。
`--device device` 可编译真机产物；本地 ad-hoc 签名不表示真机安装或分发通过。

当前编译、framework 链接和签名检查已通过。实际探针确认当前 iOS 模拟器最高仅提供
Apple2，立方体数组纹理被 Metal 拒绝；Godot Metal 驱动要求 Apple4，因而模拟器
尚未通过 Godot GPU 共享验收。能力诊断：`build/godot-runtime/ios-metal-capabilities`。
实际范围以 `TRACKING.md` 与对应运行报告为准，不以编译成功代替 GPU 测试。

根据硬件能力分别检查，Dora iOS 最低要求保持 Apple2 GPU 家族，并拒绝 Metal
初始化失败后的 Noop 回退。模拟器保留 Dora 可支持的宿主测试，GodotNode 则在加载
运行库之前明确拒绝缺少 Apple4 能力的设备。Apple4 GPU 家族与 Metal 4 API 版本
是不同概念；Godot 的独立门槛不会影响普通 Dora 内容的硬件要求。

Apple 的模拟器能力说明：
[Developing Metal apps that run in Simulator](https://developer.apple.com/documentation/metal/developing-metal-apps-that-run-in-simulator)。
`tests/ios/run_node.py --expect-unsupported-gpu` 仅验证硬件拒绝与清理路径，写入
`unsupported-gpu.json`，不生成 GPU 渲染通过报告。

自动 Godot Control 输入法桥接更新后，模拟器运行库、framework 与宿主已重新编译并在
专用 iOS 26.5 模拟器复测。最新 framework SHA-256 为
`61911bd313a740ba2d641bd124f450d9f145b05392d60851939b86dc010ad31a`；Apple2 配置在
Godot 初始化前按预期拒绝，0 张截图，随后 bgfx 正常关闭。报告：
`build/godot-runtime/ios-user-request-simulator-apple4-rejection/unsupported-gpu.json`。这仍不是 iOS
共享 GPU 输出通过证据。


### Web 共享 WebGL2 传输探针

`tests/web/run_transport.py` 编译两个独立 Emscripten 模块，在一个真实 WebGL2 context
中传递同一 `WebGLTexture`，分别维护 WASM 内存和 GL 整数对象表。需要 Emscripten、
Node.js、Playwright 和已安装的 Chrome。Playwright 可通过 `DORA_PLAYWRIGHT_MODULE`
指定模块路径，默认使用 Node 的 `playwright` 包。

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_transport.py
```

测试使用临时本地 HTTP 端口，退出时关闭浏览器和服务；报告记录源文件、WASM 和 JS
的 SHA-256、编译命令、工具链与实际 GPU。失败前清除旧的通过报告。

当前 Chrome / ANGLE Metal / Apple M1 Pro 上，2／3／4 缓冲共 720 帧、1,815 个像素
采样通过；其中 357 帧不做像素读回，槽位复用通过异步 fence 检查并在未就绪时让出
浏览器事件循环。报告：`build/godot-web/transport-async/verification.json`。
像素读回仅用于测试判定，传输本身直接共享 GPU 纹理。

`web/shared_gl.js` 保存和恢复两个运行时的 GL 状态、共享纹理的各自整数名字，以及
Emscripten 挂在 context 上的 program / pixel-buffer 缓存。回归会故意在生产者中改绑
着色器与像素缓冲；消费者复用恢复后的着色器，避免重新绑定掩盖状态污染。
释放纹理前还会清除快照引用，防止恢复已删除纹理。活动 transform feedback 不允许跨边界。

这只证明传输方案可行，不是 LibGodot 或 Dora GodotNode 的 Web 验收。该组测试不覆盖真实 Dora Web 节点；实际节点与宿主 PCM 的后续验收见文末，DOM 输入和分发覆盖仍待完成。LibGodot Web 运行库的独立 GPU 测试见下节。首个运行时入口、异步 GPU 操作和资源生命周期仍需在实际 Dora /
Godot 双引擎上验收。该全量状态探针也未做性能验收。


### 真实 LibGodot Web 运行库

Debug / Release 均使用原生 xmake；不安装或调用 SCons：

```sh
xmake lua Tools/Godot/build_web_runtime.lua --target template_release \
  --jobs 4 --build-dir build/godot-web-xmake/release
```

该入口要求 xmake 3.x；使用 Dora 管理的 Emscripten SDK，报告记录目标实际编译器，
不采用调用端 PATH 的版本推测。对象/生成物/JS/WASM 位于独立 `build/godot-xmake/web/wasm32`，
封包放在指定目录的 `package`。自有构建与代码生成入口均使用 Lua，不调用 SCons 编译；Emscripten 等三方工具内部的 Python 保持原样。
当前源码及链接已接入，构建和浏览器验收状态以 [TRACKING.md](TRACKING.md) 为准。
排查原生 Wasm trap 时可设置 `DORA_GODOT_WEB_PROFILE_FUNCTIONS=1` 保留函数名；
这会使用诊断链接设置。正常构建不设置该变量，诊断包与验收候选分开保存。
原始模块化工厂须给 `initConfig` 传入 `godotPoolSize:4` 等上游初始化项；桥接已补齐，
不要求游戏改写默认线程配置。


以下为 xmake Debug 构建和独立消费端用例：

```sh
xmake lua Tools/Godot/build_web_runtime.lua --jobs 2
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_runtime.py --buffers 2 --output build/godot-web/runtime-matrix-2
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_runtime.py --buffers 3 --output build/godot-web/runtime-matrix-3
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_runtime.py --buffers 4 --output build/godot-web/runtime-matrix-4
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_runtime.py --buffers 3 --pack --output build/godot-web/runtime-pck-3
```

需要前节的浏览器工具链及 xmake 管理的 Emscripten；PCK 用例
还需要 Godot 编辑器，默认查找 `godot` 命令或 macOS 的 `/Applications/Godot.app`。
可用 `--godot-editor` 指定路径。早期独立消费端验收工具链为 Emscripten5.0.5-git、Chrome156、
ANGLE Metal／Apple M1 Pro。PCKPacker 由本机 Godot4.4.1 执行，包由4.6运行库消费；
这是简单 GDScript/TSCN 资源包，不代表完整 Web 导出包或导入纹理覆盖。

运行库继续使用固定4.6源码与 Web 平台标准模块，启用上游的
`disable_path_overrides=no`，提供宿主驱动的 LibGodot 初始化／帧推进／关闭。Godot
保留自己的 Web OS、WASM 内存、对象表和线程；画布与主循环归宿主。此多线程原型
需要 COOP／COEP 响应头，测试 HTTP 服务已设置；普通 Dora Web 构建没有开启该功能。

`web/runtime_bridge.js` 在两个独立模块间映射纹理编号。纹理由宿主创建，Godot 借用
并直接作为最终颜色附件绘制；关闭后测试检查宿主纹理仍存在。两者已经严格校验为同一 WebGL2
context，GPU 命令天然按同一队列排序，Web 路径不调用原生跨 context 的 waitSync，
不为稳态传图 CPU 等待 fence。完成状态仍由真实 GL fence／最终排空检查。

实际矩阵四轮共 1,440 帧、3,620 个像素采样，其中716帧不读回像素；每轮包含30帧
暂停图像检查、恢复与场景重启。纹理方向始终为 Godot 逻辑左上角对应纹理 y=0；
各轮 produced=completed=360，GPU 错误与 GL 校验警告为0。清理后宿主 GL 对象仍可
使用。索引：`build/godot-web/runtime-matrix.json`；最新原始双 WASM 传输探针另见
`build/godot-web/transport-current/verification.json`。

这是真实 Godot 运行库到独立 WASM GL 着色器的验证，**该组报告不代表 Dora GodotNode 输出验收**。
Emscripten 的主线程阻塞诊断原文保留在 `browser_errors` / `browser_diagnostics`；
图形判定只单独识别这条 SDK 诊断，其他 Godot 错误和 GL 校验错误仍导致失败。
主线程延迟、性能、宿主音频与完整输入／节点生命周期仍未验收。

构建产物位于 `build/godot-web/package`，包含 JS／WASM、桥接 JS 模块、上游许可证、
第三方声明和来源／编译参数／文件哈希清单。构建通过与浏览器 GPU 通过分别报告。


### Dora GodotNode Web

#### Release 交付配置

Godot与Dora的Release分别构建，运行库默认仍输出Debug包；Release不会覆盖该包：

```sh
xmake lua Tools/Godot/build_web_runtime.lua --target template_release --jobs 2
DORA_WEB_GODOT=1 DORA_WEB_GODOT_DIAGNOSTICS=0 \
DORA_WEB_GODOT_RUNTIME_DIR="$PWD/build/godot-web/release/package" \
DORA_WEB_BUILD_DIR="$PWD/build/godot-web/release-build" \
DORA_WEB_PACKAGE_DIR="$PWD/build/godot-web/release-probe" \
DORA_WEB_PLAYER_PACKAGE_DIR="$PWD/build/godot-web/release-player" \
DORA_WEB_BUILD_LOVE_PROBE=0 xmake web -P "$PWD" --mode=release --profile=dora-preset --jobs=2
```

`dora-preset`是默认交付配置，包含Dora Demo通常启用的模块。`core`只用于明确需要最小宿主的裁剪场景，不能用其验收结果替代默认配置。

准备验收数据时，为`prepare_node_game.py`或`run_node_matrix.py`显式传入同一`--runtime-package build/godot-web/release/package`。关闭原生Info诊断时，使用`verify_node.py --cabi-observer`（矩阵入口也接受该参数）；测试脚本只观察原有C ABI和PCM，不向交付运行时加入测试入口。

部署目录须完整包含Player、manifest、assets、AudioWorklet和godot运行库/许可。使用HTTPS或localhost；响应头要求`Cross-Origin-Opener-Policy: same-origin`与`Cross-Origin-Embedder-Policy: require-corp`。`.wasm`应为`application/wasm`，`.js/.mjs`应为JavaScript MIME；未散列的入口/运行库采用重新验证或禁用缓存的策略。实际服务器响应和浏览器`crossOriginIsolated`均需核验，不能只看静态文件。context loss按安全停止并重新加载页面恢复；不承诺原地恢复。

原Debug实验命令保留如下：

```sh
xmake lua Tools/Godot/build_web_runtime.lua --jobs 2
DORA_WEB_GODOT=1 DORA_WEB_GODOT_DIAGNOSTICS=1 \
DORA_WEB_BUILD_DIR="$PWD/build/godot-web/dora-build" \
DORA_WEB_PACKAGE_DIR="$PWD/build/godot-web/dora-probe" \
DORA_WEB_PLAYER_PACKAGE_DIR="$PWD/build/godot-web/dora-player" \
DORA_WEB_BUILD_LOVE_PROBE=0 xmake web --mode=debug --profile=core --jobs=2
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_node_matrix.py
```

`DORA_WEB_GODOT` 默认关闭；开启后打包匹配的 Godot JS／WASM 和桥接模块，画布与
主循环仍归 Dora。`DORA_WEB_GODOT_DIAGNOSTICS` 只为节点与 PCM 的测试计数开启日志，
不是普通包的要求。主循环位于 Worker 的实验模式暂不支持此桥接。需要 COOP／COEP；
普通 Web 包不加载 Godot，也不因该功能而要求隔离响应头。

宿主和 Godot 使用独立堆／函数表。C ABI 的宿主 thunk 只传整数、复制字符串／资源／
PCM；纹理保持在同一个 WebGL2 context 中。原有 GodotNode GPU 环、全部别名读取
记录与 bgfx 回调继续使用，最终图片由真正的 Dora Sprite 合成。首个 context 创建时
捕获干净状态；Godot 的默认 VAO 也单独隔离，避免修改宿主默认 VAO 的属性。

启动时先通过 Dora 已验证的资源清单预加载 Godot 项目目录或 PCK，再复制到 Godot
虚拟文件系统；目录资源打包会包含对应 `.godot` 缓存。当前为项目资源启动快照，不是
两套文件系统的持续镜像。Godot `user://` 映射到独立 WASM 的 `/userfs` IDBFS；嵌入式
LibGodot 不经过官方 `web_main.cpp` 的同步循环，因此构建脚本为该挂载启用 Emscripten
写入自动持久化。

Chrome156／Apple M1 Pro 上已完成目录2／3／4缓冲和 PCK3缓冲：共2,480控制帧、
48张 Dora 合成截图、440个颜色采样及全部上下条码／别名一致性检查。覆盖预启动
暂停、恢复、C ABI 指针／按键、重启、640×360→480×270、保留别名、移除与重建。
各轮实际生产 fence 均排空，GPU错误0；PCM经宿主SoLoud读取，440／660 Hz两声道
与零欠载检查通过。索引：`build/godot-web/node-desktop-browser-matrix.json`。
普通 core Debug 的独立构建和浏览器启动／停止回归也通过，未加载 Godot。

控制器桥接源码更新后，当前 Web LibGodot 与 Dora Player 已增量重建，并重新完成
目录2／3／4缓冲矩阵：共1,860控制帧、36张 Dora 合成截图。每轮均验证 device 7 的
`a`、`leftx=0.75`、Input 状态和持有状态失焦释放；两次节点生命周期的 GPU reader
全部排空，GPU错误与PCM欠载均为0。报告：
`build/godot-web/node-controller-teardown/verification.json`。这是合成的 Dora 控制器事件，
不代表浏览器物理手柄、热插拔或震动验收。

同一矩阵还验证正常 `stopped` 状态会幂等销毁 Web 平台服务：DOM 监听器不再进入
已关闭的 WASM，IME 控件被移除，按键／指针状态归零，音频上下文关闭；停止后再次
触发 blur／visibilitychange 无错误。当前二进制又通过两个完整页面生命周期的
`user://` IndexedDB 计数 1→2 恢复，报告为
`build/godot-web/persistence-teardown-results/verification.json`。

运行中的三缓冲节点还通过显式宿主 suspend/resume：引擎帧在 70 保持不变，Web Audio
上下文由 running→suspended→running，恢复后继续完成 620 帧、12 张截图、两次节点
生命周期，GPU错误与PCM欠载为0；报告：
`build/godot-web/node-suspend-results/verification.json`。这验证宿主生命周期接口，
不等同于所有浏览器在真实后台标签页中的节流策略或后台持续播放保证。另有完全不含
Godot 文件的普通 core Player 通过相同停止清理，报告：
`build/godot-web/ordinary-teardown-results/execution.json`。

当前 LibGodot Web 构建还通过真实 `WEBGL_lose_context` 故障注入：运行中的共享
WebGL2 context 确认进入 lost 状态，页面显示明确的“重启运行时”错误，宿主音频、
输入监听与 IME 服务幂等关闭；Godot reader 以 `pending=0`、`gpuErrors=0` 排空。
共享状态边界在 context 丢失后不再恢复 `null` 状态或继续图形调用。2／3／4 缓冲
均在动态动画帧后通过真实丢失测试，reader 分别完成 72／74／72 帧且全部
`pending=0`、`gpuErrors=0`。修复后的同一 WASM 随后重新通过完整 2／3／4 缓冲
正常矩阵：共 1,860 帧、36 张截图、330 个像素检查，覆盖暂停／恢复、缩放、控制器、
移除／重建和零 PCM 欠载。索引报告为
`build/godot-web/context-loss-matrix.json`。三缓冲恢复用例还在完成故障清理后重新加载
同一页面，确认新的 Godot 运行时再次启动并完整完成 620 帧，最后正常停止并关闭平台
服务。当前策略是经页面重载恢复，并非原地恢复 WebGL 设备。

复现当前故障注入（第一个参数必须是已打包的节点验收 Player）：

```sh
node $DORA_TEST_REPO/Test/Godot/tests/web_context_loss.mjs \
  build/godot-web/node-controller-teardown/player-3 \
  build/godot-web/context-loss-reload-recovery \
  --reload-recovery
```

Web 默认 sample 音频捷径不经过 Godot mixer，因此本桥接选择 stream＋Dummy PCM。
宿主目前使用既有 ScriptProcessor 路径。实际截图负载曾产生欠载；失败报告保留在
`node-metrics-3`／`node-audio-diagnostic-3`，不算通过。当前 Web 在 window 线程按需
混音，不启用预填充或额外 lookahead；原生平台后台队列目标维持4,096帧。矩阵保持零欠载标准；
这项缓冲增加延迟，**不代表低延迟或主线程性能通过**。SDK主线程阻塞与现有
ScriptProcessor弃用诊断仍保留。真实中文输入法候选窗／组合 UI、完整浏览器覆盖、
导入资源／更广泛项目和发布包验收仍未完成。

PCK单独复现：复制已构建的 Player到独立目录，运行
`prepare_node_game.py --package <目录> --buffers 3 --pack`，再运行
`run_node.cjs <目录> <结果目录>` 与 `verify_node.py <结果目录> --buffers 3`。
浏览器驱动先写 execution.json；只有独立像素／GPU／PCM校验通过才写 verification.json。


### Web 真实 DOM 输入回归

在上述诊断版 Player 构建完成后，复制到独立目录并运行：

```sh
cp -R build/godot-web/dora-player build/godot-web/dom-player
python3 $DORA_TEST_REPO/Test/Godot/tests/web/prepare_dom_game.py
DORA_DOM_HEADED=1 node $DORA_TEST_REPO/Test/Godot/tests/web/run_dom_input.cjs \
  build/godot-web/dom-player build/godot-web/dom-input-acceptance
```

需要 Playwright 与已安装的 Chrome；可通过 `DORA_PLAYWRIGHT_MODULE` 或 `NODE_PATH`
指定模块。在 macOS 上可见窗口测试会激活它自己的 Chrome 进程，切换到 Finder 后再
返回，以产生真实 OS 失焦；Playwright 的人工焦点保持在导航完成后关闭。

`build/godot-web/dom-input-auto-ime-headless-2/verification.json` 的 19 项检查通过：真实鼠标
左右键、触摸、旋转／缩放／平移节点后的坐标、A 键状态、Shift／Ctrl、带 Shift 的
鼠标事件、ASCII 和 Unicode 提交文本，以及失焦时释放仍按住的键与鼠标。浏览器
受信任的 `input` 事件提交“中文”，Godot 收到码点 20013／25991。原始 DOM 的 `isTrusted`
事件与实际 Godot 日志共同验证；未直接调用 SDL 或 Godot 输入接口。报告保存五个
宿主／运行库／清单文件的哈希。Godot `LineEdit` 通过自定义 DisplayServer 的版本化
IME 状态扩展自动启用／释放 Dora 隐藏文本控件，并把光标位置投影到窗口坐标
`(404, 290)`；不再需要 Lua 侧显式 `attachIME`。Web 平台按 UTF-8 码点边界拆分提交
文本。该检查仍不代表真实中文输入法候选窗／组合更新 UI 已完成。

本轮修复 Dora 已归一化鼠标编号被重复交换、自动输入丢失修饰键和双侧修饰键聚合，
并防止页面在引擎 main 初始化前失焦时进入原生清理接口。焦点通知桥接本身正常。
测试期间的静音音频流在切换 OS 焦点时记录 12,288 帧欠载，因此该报告仅接受输入，
不接受后台音频连续性。更新后另跑三缓冲图形／PCM 回归：620 控制帧、12 PNG、
110 颜色采样与双声道频率检查通过，GPU 错误和欠载均为零；报告位于
`build/godot-web/node-auto-ime-regression/verification.json`。公共输入修改后的
macOS Metal 原生节点也重新执行了完整三缓冲回归：720 帧、9 张截图、27 组别名
条码、两个音频生命周期和 739 个完成的 GPU 生产帧全部通过，GPU 错误及音频欠载
均为零；报告位于 `build/godot-runtime/node-auto-ime-macos/verification.json`。
该轮未重跑所有原生平台的 GPU 测试。

初始化前失焦保护也在全新的普通 core Debug 构建中通过真实 Chrome 启动／停止；
该包的清单和文件树均不包含 Godot 运行库，浏览器错误为空。报告位于
`build/godot-web/ordinary-final-results/execution.json`。

Unicode 输入改动后的实际 Web 三缓冲节点回归也通过 620 帧、12 张截图、110 个颜色
采样、440／660 Hz 和零 GPU 错误／欠载；报告：
`build/godot-web/node-unicode-regression-3/verification.json`。同一结构改动在 macOS
Metal 完整节点回归中通过，报告：
`build/godot-runtime/node-ime-structure-macos/verification.json`。

`user://` 回归在同一真实 Chrome 源上运行两个完整页面、Dora 和 Godot WASM 生命周期：
首轮写入计数 1，第二轮从 IndexedDB 恢复后写入 2；两轮 GPU 队列均排空且音频欠载为
零。报告位于 `build/godot-web/persistence-autopersist-results/verification.json`。持久化
改动后的三缓冲节点回归仍通过 620 帧、12 张截图、110 个颜色采样、440／660 Hz 和
零欠载，报告位于 `build/godot-web/node-persistence-regression-3/verification.json`。


代表性 3D 项目可通过普通 macOS 宿主运行（必须没有原生测试入口）。该 fixture 运行时解析 glTF 网格与两条动画，加载空间着色器，严格验证实际图像中的运动、暂停、恢复、移除和 GPU 排空：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/run_project_3d_macos.py --app /path/to/ordinary/Dora.app --library /path/to/libdora_godot.dylib --output build/godot-project-3d
```

每次使用新输出目录，保留执行来源、原始日志与六张截图；失败不会保留成功报告。此用例不覆盖大型场景、PCK、插件/GDExtension或其他平台，也不验证音频内容。

Windows/Linux 普通宿主共用同一项目、图像和GPU条件（Linux命令需在有Weston的环境运行）：

```sh
# Windows: use an ordinary x64 EXE and its original asset tree.
python $DORA_TEST_REPO/Test/Godot/tests/run_project_3d_windows.py --binary C:/path/to/Dora.exe --library C:/path/to/dora_godot.dll --asset-source C:/path/to/Assets --output build/godot-project-3d-windows
# Linux: run one isolated headless EGL compositor.
python3 $DORA_TEST_REPO/Test/Godot/tests/with_weston.py --logs build/godot-project-3d-linux-weston -- python3 $DORA_TEST_REPO/Test/Godot/tests/run_project_3d_native.py --binary /path/to/Dora --library /path/to/libdora_godot.so --asset-source /path/to/Assets --output build/godot-project-3d-linux
```

结果记录原生渲染器、实际宿主/运行库/启动/资源字节。虚拟机WGL转换、llvmpipe软件渲染须与物理GPU验收区分；只更换后端标签和渲染器诊断检查，模型、运动、暂停、移除和排空判据相同。

## Wasm 初始化失败的对象所有权回归

导出的原生 Object 引用按 Wasm 实例记账；模块清理或初始化异常时回收仍持有的引用。原生 Dora C# 的释放入口保持原有语义。这不等于对所有非 Object FFI 堆内存的全面泄漏验收。

下列测试不需要 Rust/Wa 编译器，生成极小的可审计 Wasm：创建 Node、retain两次、release一次，再执行 unreachable。使用启用 DORA_BUILD_GODOT_NODE_TEST 的宿主：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run_object_ownership_trap.py --app /path/to/test/Dora.app --output /path/to/fresh-results
# Linux：由 tests/with_weston.py 包裹，并改用 --binary /path/to/test/Dora --asset-source Assets
```

真实 GodotNode 的 Wa 失败路径另有重复引用用例：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/build.py --languages Wa --ownership-failure --output build/godot-owned-failure
python3 $DORA_TEST_REPO/Test/Godot/tests/bindings/run_ownership_failure_macos.py --app /path/to/test/Dora.app --module build/godot-owned-failure/wa.wasm --library /path/to/libdora_godot.dylib --output /path/to/fresh-results
```

预期模块失败码为2，必须完成原生生命周期清理且无对象泄漏、GPU错误或pending；GUI既有实例激活、崩溃或缺少预期故障均不算通过。Wa用例故意将Sprite转换导入改为缺失名称，触发创建节点之后的懒链接失败。

macOS嵌入运行库对dora-metal显示后端固定使用Godot已有的lazy着色器库加载：首次使用时同步编译，避免初始化故障快速退出后仍遗留Metal库编译回调。iOS本来采用该策略。渲染能力不减少，首次使用着色器的耗时可能改变；这不是修复Godot所有异步编译路径的声明。prepare.lua与包清单记录该配置及实际驱动源码哈希。

### Linux 显式转译下的功能回归

`tests/run_await_cleanup_linux.py` 使用普通 Linux EGL 宿主检查 pending await 的节点销毁和退出清理；参数与 Windows 入口相同，另可指定 `--emulator /path/to/qemu-x86_64-static`。用 `tests/with_weston.py --logs /fresh/weston -- python3 ...` 提供独立 Wayland compositor。实际渲染器以日志为准，软件渲染/转译不能替代原生硬件性能证据。

官方项目入口 `tests/run_dodge_the_creeps_linux.py` 也支持显式 `--emulator`；此时必须同时给出目标架构的 `--abi-python` 和 `--abi-python-home`，使 ctypes ABI 检查也实际运行在目标架构进程内。宿主、运行库、emulator、ABI Python及生成的测试控制器摘要分别记录。只有显式转译模式将控制器墙钟超时保护从45秒延长到180秒；仍要求原455控制tick、9截图及完整图像/音频/资源检查。转译执行不记为原生性能通过。

对于慢速运行中已结束并返回标题页的官方Dodge工程，可显式加`--restart-before-pause`。驱动仅通过公共Start按钮在动画和暂停测试前重新进入游戏，并用按钮区域变化作前置检查；官方工程源码不变，原455控制tick和所有图像/资源阈值保留。该模式多一张before-pause截图，共10张；默认仍9张。

Linux矩阵可用`tests/run_linux_runtime_matrix.py --binary /path/to/test/Dora --runtime-package /path/to/package --results /fresh/results --environment virtual-machine`，执行2/3/4功能、独立soak与timing。显式转译时同样传`--emulator`、`--abi-python`、`--abi-python-home`；目标ABI检查实际执行，不使用跳过ABI选项。脚本记录实际宿主/库/转译器摘要；官方项目及普通宿主回退另行验收。

Android pending await最小清理入口：先以`tests/android/prepare_ordinary_assets.py --await-cleanup --output /fresh/assets`准备普通Release的QA assets，将指定密封包嵌入APK并按通常流程构建/签名；实际APK必须含相同的入口和4份Godot源码。执行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_await_cleanup.py --sdk /path/to/sdk --serial emulator-5554 --owned-avd DoraGodotRC1_example --apk /path/to/ordinary.apk --runtime-package /path/to/package --lifecycle-apk /path/to/lifecycle-controller.apk --output /fresh/results
```

该入口只允许专用AVD的全新测试安装，使用与目标相同测试证书签名的独立生命周期控制器（构建方式见Android普通Release验收）。Lua完成后由控制器调用Activity.finish，要求Godot全局停止和native Logger析构；移除root task不保证完整执行onDestroy，不能用作清理通过依据。Android的App.shutdown本身不会结束Activity，Java缓存进程不等于native引擎仍在运行。测试失败/超时保留原进程和证据，先检查而非重启；通过后再清理本任务APK和模拟器。

Web pending await 清理回归使用同一四文件夹具。在独立目录复制普通 Web Player 后执行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/web/prepare_await_cleanup.py --package /fresh/player --runtime-package /sealed/web-runtime --stage /fresh/fixture
node $DORA_TEST_REPO/Test/Godot/tests/web/run_node.cjs /fresh/player /fresh/results --await-cleanup
python3 $DORA_TEST_REPO/Test/Godot/tests/web/verify_await_cleanup.py /fresh/results
```

用 `DORA_BROWSER_ENGINE=firefox` 或 `webkit` 选择对应 Playwright 引擎。原生 Safari 使用 `run_safari.py --package /fresh/player --output /fresh/results --buffers 3 --await-cleanup`，需已有远程自动化权限。驱动观察正常 App/LibGodot 停止，核对两个 FS 的夹具摘要、两次 await 取消、零泄漏与 GPU 排空；关闭页面不算通过。

原生 Safari 完整音频矩阵要求专用窗口在前台，并实际取得可信画布指针和完整音频 oracle。窗口聚焦或自动化会话失败不能记作图形回归通过。

追赶上限时的时钟验证：`run_timing_cap_native.py`（与await入口同样的binary/library/asset-root/output参数，可选Linux emulator）运行同一 `timing_cap_project`，`verify_timing_cap.py`检查实际显示帧的TIME、受限脚本delta和独立墙钟。原版Godot4.6及Metal/EGL ARM64/x64四份结果可用 `make_timing_cap_reference.py --help` 的必填参数生成带摘要引用的对照报告。原64步场景用 `verify_timing.py --physics-catchup-reference /path/to/reference.json ...`明确选择上游追赶契约；Linux矩阵同样接受该参数。未指定时保持严格脚本/Shader parity；不能用提高物理追赶上限替代原场景验收。

官方Dodge在慢速模拟环境可显式加`--real-time-input --restart-before-pause`，按真实时间公开持键采样并在活动场景暂停；仍要求48份原源码一致、455tick、完整像素/角色位移/音频/GPU排空断言。默认控制不改变。

原生Metal/EGL/WGL的Godot CPU读回入口（通过范围见清单）：给 `tests/run_timing_cap_native.py` 加 `--engine-readback --buffers 2 --resize`（另跑3/4缓冲）。夹具直接验证Godot get_image生成的两张PNG与640×360→800×450尺寸，透明背景合法；不以宿主截图替代该API。默认无engine-readback选项仍验证宿主实际显示纹理；Windows须在已登录交互桌面运行，工具显式选择WGL。跨平台通过范围见DIRECT-READBACK-01及后续GL/RD回归任务。

Web 的 Godot CPU 读回使用独立入口：先复制普通 Web Player 到自有输出目录，用 `tests/web/prepare_timing_cap.py --package /path/to/player --runtime-package /path/to/runtime --stage /path/to/new-stage --buffers 2` 封包，再运行 `node tests/web/run_timing_cap.cjs /path/to/player /path/to/new-results` 和 `python3 tests/verify_timing_cap.py /path/to/new-results --engine-readback --web-execution --buffers 2`；另跑3/4。浏览器由 `DORA_BROWSER_ENGINE=chromium|firefox|webkit` 选择，Playwright模块沿用其他Web测试配置。原生Safari不由WebKit结果替代。

该入口保留规范 `timing_cap_project` 三份源码不变，附加继承场景设置普通Godot环境变量；直接从Godot独立heap导出get_image的PNG，通过host FS小标记触发resize，图像不会被宿主截图替代。退出观察器计数真实 `_dora_web_shutdown` 调用及完成。默认先让节点清理30帧，再由Web stop退出；`prepare_timing_cap.py --host-shutdown` 单独检查同帧移除节点后Lua `App.shutdown()`，其异步Info日志可能未全部输出，此时验证器显式加 `--cabi-observer` 检查原生产C ABI的close/reader计数、pending和错误；默认仍保留日志检查，像素/时间/尺寸/零blit门槛相同。

Linux矩阵可通过 `run_linux_runtime_matrix.py --scenarios 3 4 soak timing ...` 显式续验部分用例，默认仍跑全部2/3/4/soak/timing。报告只声明实际选择的用例；需要与保留的原始通过项分别核对，不能将部分报告当完整矩阵。


Android 的 Godot CPU 读回使用普通非 debuggable Release APK：先运行
`tests/android/prepare_ordinary_assets.py --engine-readback --output /fresh/assets`，
按 Android 普通包流程嵌入指定密封运行库及此资源树，再开发签名。构建独立生命周期控制器后执行：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/android/run_ordinary_release.py \
  --sdk /path/to/sdk --serial emulator-5554 --owned-avd DoraGodotRC1_example \
  --apk /path/to/ordinary-readback.apk --runtime-package /path/to/package \
  --lifecycle-apk /path/to/lifecycle-controller.apk \
  --engine-readback --buffers 2 --output /fresh/readback-2
```

另跑3/4缓冲，每次使用新的结果目录。夹具保留规范Godot计时源码，仅添加Android继承场景与输出路径配置；
使用Godot自身get_image生成PNG，Lua触发640×360→800×450 resize，独立验证条码、墙钟、实际尺寸及零blit。
控制器在完成后调用Activity.finish，验证Godot停止、Logger析构后才清理Java缓存进程。
结果可用`tests/verify_timing_cap.py /fresh/readback-2 --engine-readback --android-execution --buffers 2`复查。
当前通过范围为专用SwiftShader模拟器的冷安装；保留缓存重启仍被严格shader binary告警门槛拒绝，已定位为模拟器转译层的链接状态兼容限制。按用户决定只接受真正binary恢复，不关闭缓存、放宽告警、忽略link失败或增加磁盘源码缓存；详见MAINTENANCE。

独立检查模拟器GLES program binary可使用同一控制器APK的独立Instrumentation（目标是控制器自身，不启动Dora/LibGodot）：

```sh
adb -s emulator-5554 shell am instrument -w \
  org.dora.godotrc1.lifecycle/org.dora.godotrc1.ShaderBinaryProbe
adb -s emulator-5554 pull \
  /sdcard/Android/media/org.dora.godotrc1.lifecycle/dora-shader-binary-probe.json /fresh/probe.json
```

探针的`complete`表示执行完成；是否支持二进制恢复需分别检查`same_context/new_context.linked`及像素，不能仅据Instrumentation结束码判断通过。


Android 暖缓存排查可在上述普通驱动增加`--cache-audit`，控制器将启动前与native退出后的
`files/shader_cache`文件摘要写入controller.json，不修改或清空该缓存。连续启动使用相同APK的
`install -r`，必须核对下一次before与前一次after相等，不能只凭第二次启动就认定缓存已保留。

对已由独立GLES探针复现的二进制缓存告警，可生成补充诊断：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/verify_timing_cap.py /fresh/warm-results \
  --engine-readback --android-execution --buffers 3 \
  --diagnose-android-shader-cache /path/to/independent-gles-probe.json
```

该命令要求日志仅出现指定缓存告警、探针renderer/version匹配且同/新context恢复均失败，
仍执行全部像素、时钟、尺寸、GPU与退出检查。成功完成诊断也**返回1**，输出
`shader-cache-diagnostic.json`的`passed=false`、`pixel_contract_passed=true`，
不会写成严格验收通过，不覆盖`verification.json`；默认验收继续拒绝任何Godot告警。


原生 Safari 的 Godot CPU 读回使用上述已由`tests/web/prepare_timing_cap.py`准备的独立包：

```sh
python3 $DORA_TEST_REPO/Test/Godot/tests/web/run_timing_cap_safari.py \
  --package /path/to/prepared-player --output /fresh/native-safari-readback-2 --buffers 2
```

另跑3/4缓冲，每次使用新结果目录。要求已获授权的Safari远程自动化权限；入口不改变偏好设置。
测试通过原生Safari WebDriver读取独立Godot heap中的get_image PNG，在host/Godot两侧核对夹具摘要，
观察实际LibGodot shutdown调用/完成，并运行同一严格像素/时钟/GPU验证器；不以WebKit结果或宿主截图替代。
配套完整显示矩阵继续使用`tests/web/run_safari.py --package ... --output /fresh/... --buffers 2 --cabi-observer`；
该入口要求实际可信画布点击及音频解锁，Mac锁定时保持失败，不降低门槛。


原生计时上限夹具的宿主截图模式会临时设置640×480窗口，退出前恢复原窗口大小；Godot CPU读回模式不改变窗口。`captureGameAsync`会对超过1280像素的buffer缩小输出，因此宿主像素条码用例记录每张图的`*.source.json`并核对PNG与源buffer尺寸相同；不对图像后处理、不放宽条码几何/时钟门槛。原大窗口与视口变化继续由独立完整功能矩阵覆盖。

### GLES shader cache 失败回收回归

```sh
python3 "$DORA_TEST_REPO/Test/Godot/test_shader_cache_cleanup.py" \
  --output /path/to/fresh-output
```

从实际vendor源码提取缓存加载、初始化与清理方法，使用C++17和确定性的GL故障驱动，检查链接失败、部分加载/数据截断、成功所有权移交、源码回退及重复失败的program释放。可加 `--baseline-ref ac9882929` 验证修复前泄漏的负向控制。无需GPU或模拟器；这不证明SwiftShader二进制缓存兼容或暖缓存无告警。

## Web 项目卸载与切换最小复验

使用本页Web构建命令生成默认`dora-preset` Release宿主和匹配LibGodot，准备固定的官方demo仓库与Godot4.6编辑器。测试源在Dora-Example；下列`PACKAGE`为本轮专用宿主包副本，`WORK`和结果目录须为新目录。

```sh
python3 "$DORA_TEST_REPO/Test/Godot/tests/web/prepare_project_switch.py" \
  --engine "$PWD" --source /path/to/official-demo-repository \
  --editor /path/to/Godot-4.6 --work "$WORK" --package "$PACKAGE" --runtime "$RUNTIME_PACKAGE"
DORA_PLAYWRIGHT_MODULE=/path/to/playwright-core DORA_BROWSER_ENGINE=chromium \
  node "$DORA_TEST_REPO/Test/Godot/tests/web/run_project_switch.cjs" "$PACKAGE" "$RESULT" --context-loss
python3 "$DORA_TEST_REPO/Test/Godot/tests/web/verify_project_switch.py" "$RESULT" "$PACKAGE"
```

主组合成功后，另用宿主包副本、同一`WORK`及`--smoke`准备A→B→A包；依次设置`DORA_BROWSER_ENGINE=firefox`、调用原生`run_project_switch_safari.py PACKAGE RESULT`、设置`DORA_BROWSER_ENGINE=webkit`，每项运行后调用同一校验器。浏览器不得并行，每项成功后不重复。Safari依赖已授权的远程自动化开关，不由测试修改系统设置。`project_copy_contract.mjs /absolute/path/to/Tools/Godot/web/runtime_bridge.js`仅验证文件所有权/回滚和能力协商的CPU契约，不能替代浏览器验收。

### Android binary 缓存最小配对

先按上文构建普通Release读回APK及独立生命周期控制器。宿主Gradle固定使用JDK17。专用`DoraGodotRC1_`模拟器应没有旧的测试目标安装；以下入口仅三缓冲、一次冷启动和一次保留缓存重启，第二次`install -r`保持应用数据：

```sh
python3 "$DORA_TEST_REPO/Test/Godot/tests/android/run_warm_cache.py" \
  --sdk "$ANDROID_HOME" --serial emulator-5580 --owned-avd DoraGodotRC1_example \
  --apk /path/to/ordinary-readback.apk --runtime-package /path/to/runtime-package \
  --lifecycle-apk /path/to/lifecycle-controller.apk --output /fresh/cold-warm-results \
  --probe /path/to/independent-gles-probe.json
```

入口保持严格校验失败码，要求两次是不同应用进程、暖启动前缓存哈希与冷退出后完全一致，并读取专用userdebug模拟器的实际GLSC binary内容保存证据。可选`--probe`仅生成明确失败的补充诊断，不能通过验收；不重复启动、不改驱动能力或cache开关。结束后由任务所有者归档证据、卸载本轮测试APK并关闭模拟器。实际长度保存的CPU回归为`Test/Godot/test_shader_cache_binary.py --output /fresh/length --baseline-ref b206381f2`，不替代真实binary恢复验证。

## 内置素材导入与跨平台检查

桌面 `execute_command` 的 Lua 注入函数 `importGodotAssets` 直接调用内置 LibGodot，不执行 Godot 命令行，也不启动场景、Autoload 或用户脚本。先停止正在运行的 Godot 工程，然后调用：

```lua
local result = importGodotAssets({project=".", paths={"art/player.png", "audio/jump.wav", "models/player.glb"}, force=false})
assert(result.success)
```

路径相对于 Agent 工作区，素材必须位于所选 Godot 工程内。首批支持 PNG/JPEG/WebP/SVG/BMP/TGA、WAV/MP3/Ogg Vorbis、TTF/OTF/WOFF/WOFF2 和 glTF/GLB，支持按文件设置图片 mipmap、WAV 循环和 MP3/Ogg 循环及起点（见下文）。字体、模型保持默认导入设置。图片保存为无损 PortableCompressedTexture2D，音频和字体保存为 Godot 原生资源，模型保存为 PackedScene。模型始终重新导入，以覆盖外部纹理／buffer 的变化。其他模型格式、自定义编辑器导入插件及已有编辑器导入配置暂不支持；明确返回失败并保留原配置。

函数返回并打印批量结果，也附加到 `execute_command.godotImports`；任一批次失败会使命令失败，没有新增独立 Agent tool。每个文件返回 `success/status/path/output/message`。服务写入 `.godot/imported`、原素材旁的 `.import` 及 UID 缓存，不改原素材。普通素材按源文件、产物 SHA-256 及有效设置的规范化哈希判定缓存；`force` 可按保留的设置重新导入。`.import` 使用标准 Godot importer 标识，附加 `[dora]` 区域记录缓存所有权，官方编辑器可以从原素材重新导入。版本管理保留 `.import`，忽略 `.godot`。成功导入后仍需 `build` 和预览，导入不代表代码或画面验证成功。

公共实现位于 `runtime_check.h`、`runtime_import.h`、`runtime_check_boot.h` 和 `runtime_service_api.inc`。宿主的线程调度统一在 `GodotNode.cpp`，ABI 加载与结果复制统一在 `GodotRuntimeServices.h`。Metal、WGL/EGL/GLES、D3D12 只提供设备／上下文及符号解析适配；Web 另外复制独立 WASM 堆之间的字符串和工程资源。检查入口覆盖 macOS/iOS、Windows WGL/D3D12、Linux/Android GL 和 WebGL；素材导入只开放 macOS、Windows、Linux。旧 runtime 缺少扩展时报告能力错误，不回退外部进程。Dora Studio 不提供 Godot 开发支持。

测试位于 Dora-Example：`Test/Godot/tests/services/import_macos.mm`（真实 LibGodot 导入、缓存、资源 preload、检查与项目生命周期），`Test/Godot/tests/web/test_compiler_bridge.mjs`（跨堆传输及异常清理），以及 `Test/Agent/test_godot_import_runtime.py`（execute_command 注入函数与模型结果）。其他平台仍需在对应设备／CI 执行，macOS 验收不能替代这些平台的运行验证。

## 静态场景查询

`execute_command` 的 Lua 环境注入 `inspectGodotScene`，不新增 Agent tool：

```lua
local scene = inspectGodotScene({path="main.tscn"})
assert(scene.success)
local player = inspectGodotScene({path="main.tscn", nodePath="Player", maxNodes=32, maxProperties=32})
```

文件路径相对于工作区；默认查找文件最近的 Godot 工程，也可显式指定 `project`。直接调用内置 runtime 的版本化 `GodotBridgeScene` API，各后端共用 `runtime_scene.h`。使用 Godot VariantParser 的元数据模式：资源引用用原生空 Resource 占位，不调用 ResourceLoader，不构造场景节点，不运行 GDScript／自定义 Resource／Autoload，不切换工程设置。查询线程的诊断与游戏运行错误隔离，其他工作线程的真实游戏错误仍会记录。`Object(...)` 明确拒绝；类型容器保留原始值而不加载其脚本来验证类型。元数据模式的改动不影响普通 Godot 资源解析。

返回 `nodes/resources/subresources/connections`、总数、警告和截断标记；脚本、实例场景及嵌套资源值保留引用和类型。节点属性是源文件实际写入的属性，继承／实例场景不展开，脚本导出定义、默认值与运行时属性不推测，查询成功也不代表构建验证通过。`nodePath` 是节点相对路径，根为 `.`，不是文件路径；它只过滤节点，资源声明和信号连接仍提供场景级信息。结果自动打印并附加到命令的 `godotScenes`；失败会使命令失败。查询不标记源码为待构建。

默认返回至多 128 个节点、每个节点／子资源 64 个属性；允许 `maxNodes=1..512`、`maxProperties=0..128`。外部资源、子资源和信号连接各返回至多 128 项。源文件上限 2 MiB、8192 节；嵌套解析上限 64 层，报告值上限 8 层，每个集合最多 64 项、字符串最多 2048 字符，整体值预算 4096；不完整输出标记 `truncated`。超过 256 KiB 的报告明确失败，应收窄 `nodePath` 或减少返回节点／属性。二进制 `.scn` 与 Dora Studio 暂不支持。

Web 桥接为查询建立独立的临时元数据镜像，只复制当前场景／工程配置正文，其他文件仅建立存在标记，不覆盖运行中工程的文件；查询结束或失败后回收镜像。不会跟随源符号链接。桌面版在原路径上只读查询，拒绝越出工程的目标路径。

Dora-Example 测试：`Test/Godot/tests/services/run_scene_macos.py` 验证真实 runtime 查询、类型值／引用／连接、限制、源码保持、脚本与 Autoload 不执行，以及查询其他工程时活动工程不变；`Test/Agent/test_godot_scene_runtime.py` 验证真实编译器及注入函数、失败传递、工具集合不变；`Test/Godot/tests/web/test_scene_bridge.mjs` 验证 Web 独立堆与活动文件隔离、部分写入回滚。跨平台桥接仍需在目标平台运行验收。

## Godot 错误日志转发

内置 runtime 的错误、警告以及 GDScript `printerr()` 通过可选的 `GodotBridgeLog` API 接入 Dora 原有日志通道，以 `[Godot]` 为前缀。原生日志窗口、Web IDE 和 `cli agent log` 读取同一份 Dora 日志；不新增 Agent tool。Godot 错误回调提供的文件、行号、函数名会保留，`printerr()` 仅包含原始文本；普通 `print()` 和完整脚本堆栈不在本次转发范围内。

各后端共用 `runtime_log.h` 和宿主 `GodotRuntimeLog.h`。Godot 回调只写线程安全的有界队列，宿主在渲染线程取出后调用 Dora 日志入口，不在 Godot 全局日志锁内回调宿主。队列最多保留 128 条、每条最多 8192 字节，UTF-8 截断不拆字符；溢出后输出丢弃条数。每帧最多取出 129 条，防止持续输出阻塞宿主。警告不会改变 `lastError`，错误继续遵循原有首错记录和停止行为；已转发的错误摘要不再由 `GodotNode` 重复输出。

日志捕获覆盖工程启动、运行及卸载。编译／导入／静态场景查询的调用线程诊断保留在服务结果中，其他线程上的真实运行错误仍可转发。Web 通过标量入口复制独立 WASM 堆之间的日志文本和级别；原生桥接头不传递 Godot／STL 对象。旧库缺少扩展时仍保持原有 `lastError` 行为，重新构建宿主和运行库后启用新日志流。

Dora-Example 测试：`Test/Godot/test_runtime_logs.py` 覆盖生产队列和宿主转发的并发、隔离、级别、UTF-8／容量限制、去重和旧库回退；`Test/Godot/tests/web/test_log_bridge.mjs` 覆盖跨堆复制及关闭后的取出；二者已接入协议 CI。`Test/Godot/test_native_runtime_logs.py --engine /path/to/Dora --library /path/to/libdora_godot.dylib --output /fresh/output` 在临时用户目录启动真实宿主，通过内置 runtime 触发错误／警告／stderr／卸载输出，再从 Web IDE 使用的 `/log` 接口核对内容、级别和去重。真实运行验收需要目标系统的图形环境，交叉语法检查不能替代设备运行。

## 按文件指定导入设置

```lua
local result = importGodotAssets({
	project=".",
	paths={"art/player.png", "audio/music.ogg", "audio/jump.wav"},
	settings={
		["art/player.png"]={mipmaps=true},
		["audio/music.ogg"]={loop=true, loopOffsetSeconds=0.5},
		["audio/jump.wav"]={loop=false},
	},
})
assert(result.success)
```

`settings` 的键必须与 `paths` 中的路径完全一致；每个值是该文件的增量设置，不传时沿用此前由 Dora 保存的设置。图片支持 `mipmaps` 布尔值（默认 false）；WAV 支持 `loop` 布尔值，不指定时保留 WAV 内嵌循环点，显式 true 使用整段向前循环。MP3/Ogg 支持 `loop`（默认 false）与 `loopOffsetSeconds`（默认 0，有限非负秒数；启用循环时必须小于音频长度）。字体和模型暂无可配置项。未知字段、错误类型和不适用于文件类型的设置明确失败，不忽略。Godot 4 的纹理过滤／重复由节点、材质或项目的采样设置控制，不属于图片导入参数。

有效设置附加在逐文件结果的 `settings` 中，同时保存在 `.import` 的 `[dora]` 区域，并同步相应的标准 `[params]` 参数；不修改已有编辑器管理的 `.import`。部分设置与历史值合并，发送默认值可将某一项恢复默认。设置变化会使缓存失效，即使源文件未变也重新导入；相同设置或省略设置可命中缓存。旧 Dora 产物尚无设置记录时按原来的默认行为处理。

宿主请求导入 API v2，以防旧 runtime 静默忽略设置；缺少该版本时要求重建 runtime，不启动外部编辑器。新版 runtime 仍接受旧的 v1 调用，保留默认导入调用兼容性。测试新增了设置缓存／合并／force、非法参数保留原产物和元数据、实际资源重载后的 mipmap／WAV／MP3／Ogg 循环属性，以及真实 execute_command 注入函数的设置结果与失败传递。

### Read-only live scene snapshots

`GodotNode.inspectRuntimeSceneAsync(project, optionsJson, callback)` uses the optional
`dora_godot_get_runtime_scene_api` ABI v1, shared across renderer backends. It runs
on the runtime owner/render thread and only inspects an already active matching
project. Old libraries report a capability error. No external Godot process,
resource loading, project switch, input injection or script invocation is used.

Agent Lua exposes `inspectGodotRuntimeScene({project=".", nodePath="Main",
properties={"position", "script:hp", "script:won"}, maxNodes=128})` inside
`execute_command`; results also populate `godotRuntimeScenes`. Native state uses
an explicit type/property allowlist. Optional nodeType filters exact native class
names while retaining the traversal bound. GDScript instance backing storage is read
without `Object::get`, `_get`, script getters, property-list hooks or expression
evaluation. Static/computed members, objects and containers are unavailable.
Reports include typed values and explicit truncation. Query/node/property/string,
traversal and response limits are enforced in the native runtime, not only Lua.

Native regression: `Dora-Example/Test/Godot/tests/services/run_live_scene_macos.py`.
Registered Agent injection regression: `Test/Agent/test_godot_live_scene_runtime.py`.
