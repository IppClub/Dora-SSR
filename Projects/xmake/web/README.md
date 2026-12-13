# Web build

The root xmake project owns the production Player, engine/vendor objects, Love
support/probes, AudioWorklet mixer, generated features, fixtures and staging.
Android's generated CMake bridge is unrelated to this Web pipeline.

```sh
xmake web
xmake web --pthreads
xmake app-package --platform=web --mode=release
```

Emscripten (including its Node runtime), Go and Rust/rustup are xmake-managed
host packages. Host Python is required to bootstrap Emscripten; install Node.js
separately only when running the retained JavaScript checks/frontend tooling.
Root xmake tasks are the supported entry points; shell compatibility wrappers
have been removed. Normal builds do not download the test repository.

The default is Release, `dora-preset`, single-threaded. Set `--profile=core` or
`custom`, and `DORA_WEB_FEATURE_<NAME>=AUTO|ON|OFF` for PHYSICS_2D, ENTITY,
PLATFORMER, BUILTIN_LIBS, ML, YUE, LOVE, MODEL_3D, MUSIC and VIDEO. PLATFORMER requires
ENTITY and PHYSICS_2D. LOVE/MODEL_3D/MUSIC default OFF even in `dora-preset`.
Rust is compiled only when MODEL_3D/MUSIC is enabled; pthread Rust rebuilds
its standard library with atomics in a separate Cargo target directory.

VIDEO enables `VideoNode` with Ogg/Theora video and embedded Vorbis audio. It is
ON in `dora-preset` and OFF in `core` unless explicitly selected. Love's
`love.graphics.newVideo` / `love.video.newVideoStream` are included when LOVE is
ON, independently of VIDEO. Both video paths decode on the browser logic loop,
including pthread builds, and use the AudioWorklet playback clock for embedded
audio. Single-thread packages need neither SharedArrayBuffer nor COOP/COEP for
video. Audio still follows browser user-gesture requirements; muted Sources
continue advancing. VideoNode supports pause/resume, seek/rewind, looping and
play after EOF; Love supports its corresponding Video/Source controls (set the
Source looping flag to repeat, and rewind before replaying after EOF).

Decoding and CPU colour conversion share the logic loop budget. Resolution,
frame rate and simultaneous game work affect smoothness; browser video support
does not imply hardware Theora decoding. Disable VIDEO to omit VideoNode, and
disable LOVE as well to omit Love's video implementation. Neither switch embeds
video media assets in the engine package.

Build/config/object/generated files are isolated under
`build/web-xmake/<profile>/<single|pthread>/<mode>`; override using
`DORA_WEB_BUILD_DIR`. Packages keep the established paths:

- `result/dora-web-build-probe`
- `result/dora-web-player` (or `result/dora-web-player-pthreads`)
- `result/love-pthread-player` (pthread mode)

Existing `DORA_WEB_PACKAGE_DIR`, `DORA_WEB_PLAYER_PACKAGE_DIR`,
`DORA_WEB_LOVE_PLAYER_PACKAGE_DIR`, `DORA_WEB_BUILTIN_FONT`, `JOBS`,
`DORA_WEB_BUILD_ENGINE`, `DORA_WEB_LINK_PLAYER`, `DORA_WEB_BUILD_LOVE_PROBE`,
`DORA_WEB_BUILD_LOVE_PTHREAD_PLAYER` and `DORA_WEB_LOVE_COMPLEX_PACKAGE` remain
supported. Complex fixtures require an explicitly supplied licensed package;
the build does not download it. Web compilation and linking use the active
Emscripten SDL3 port. The experimental main worker remains opt-in and uses
the same main-thread audio bridge as the Player, without an SDL2 source patch.

Trusted Studio host builds require explicit, separate build/probe/player
directories and cannot overwrite public output paths. They expose Agent
callbacks and must never be distributed as public game Players.

Serve packages over HTTP. Pthread packages require COOP/COEP response headers.
Static checkers and real-browser fixtures live in Dora-Example latest default-branch HEAD.
The complete `xmake test-suite --suite=web-ide` acceptance run first builds the
native CLI and runs `pnpm build` in `Tools/dora-dora` to prepare the Web runtime
and Vite assets. Install the package dependencies before that run. Individual
`--case` checks retain their explicit prerequisites. From a nested directory,
put the task first: `xmake test-suite -P ../.. --case=check_web_loader`;
putting `-P` first selects xmake's default build command instead.
Use `xmake web --tests` to build with those fixtures, and
`DORA_TEST_REPO=/path/to/Dora-Example` for local test development:

```sh
xmake test-suite --case=check_web_player_output -- result/dora-web-player
xmake test-suite --case=check_web_forbidden_deps -- result/dora-web-player
xmake test-suite --case=check_web_browser -- result/dora-web-player
xmake test-suite --case=check_web_love_player_output -- result/love-pthread-player
```

Pre-JS, shell and preload input changes invalidate the executable link; fixture
and manifest generation use content/config dependency tracking. CI installs
xmake latest and calls the same task, without CMake or a second SDK installer.

`--jobs` (or `JOBS`) also limits Binaryen's optimizer worker count. Release
symbol maps stay in the build directory for stack diagnosis, not in public
packages. Lua bindings use a shared locked generation record; host generator
executables are separated by build mode.

Local acceptance on 2026-10-01 covered core Debug and core/preset/custom
Release, pthread Player/Love Player, full preset browser input/render/network/
storage/audio/lifecycle checks, and independent Worklet DSP tests. See
`Docs/design/xmake-build-migration/PROGRESS.md` for exact evidence and remaining
release gates; remote CI, licensed complex games and experimental main-worker
runtime are not implied by local builds.

## Web startup compatibility

IDBFS keeps its original read request. After 10 seconds of foreground waiting,
the Player offers Keep waiting or a full-page reload; this is not a save-data
deadline. No automatic retry, replacement storage or empty-save write occurs.
Hosts can adjust `Module.doraStorageWaitNoticeMs`. Unused Emscripten Fetch
IndexedDB caching is disabled independently of IDBFS saves.

Worklet failure tries legacy Web Audio; if both fail, the game continues muted.
HTML mixer/worklet resources retain integrity checks but may fall back after
the existing 15-second audio initialization budget. Game WASM/data/assets remain
required; optional browser API failures retain their normal return semantics.


## Default Godot component

Dora 1.10.0 includes the GodotNode adapter and builds/stages the complete matching
LibGodot Web package by default. `DORA_WEB_GODOT_RUNTIME_DIR` selects an explicit
verified package; `DORA_WEB_GODOT=0` is an explicit Dora-only build. Standard output
contains `godot/` with JS/WASM, bridge modules, manifest and upstream notices.

The documentation gallery (`xmake gallery`) always builds a Dora-only
Player with `DORA_WEB_GODOT=0`; its deployment gate rejects enabled Godot or a
packaged `godot/` runtime. The Docs website uses Node.js 20 or newer.

Godot content requires COOP/COEP even with a single-thread Dora host, because the
Godot heap uses threads. Ordinary Dora HTML exports can still run without
isolation and skip Godot initialization. Godot projects use the HTTP export on
an isolated origin. The experimental main-worker host remains incompatible.

Godot directories/PCKs are prefetched through the verified game manifest before
main; imported directories include their `.godot` cache. `DORA_WEB_GODOT_DIAGNOSTICS=1`
is limited to interop/PCM diagnostics. Current project switching, browser and
hardware evidence boundaries are maintained in `Tools/Godot/RELEASE_1_0.md`.
