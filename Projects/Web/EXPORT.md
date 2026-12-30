# Web game exports

Use `Dora cli export http` for an HTTPS static site, or `Dora cli export html` for a ZIP that can be extracted and opened locally. Keep all the companion files. The compact formats require a modern WebGL 2 browser with WebAssembly, Web Crypto and DecompressionStream.

For HTTP, serve `.js` files as JavaScript and `.pack` files as ordinary binary files. Do not set a blanket Brotli content encoding on `.pack`. The engine and the game data use different compression formats. Godot projects still require HTTP with COOP and COEP headers.

## Project settings

Newly prepared players compress ordinary non-Godot exports by default. The project can optionally add `.dora/web-export.json` to request a size budget and exclude development files.

```json
{
  "player": "2d",
  "exclude": ["Screenshots", "Tools"]
}
```

- `player` accepts `"2d"`. Omit it for the universal player. The 2D profile supports games using the standard Lua libraries, sprites, labels, audio and 2D physics. Use the universal player for Godot, Love, 3D or Rust-dependent projects.
- `exclude` lists exact project-relative file or directory names with forward slashes. Only exclude files the game never reads. TypeScript declaration files are omitted from Web exports.
- `fullFont` accepts a boolean. Set it to `true` for arbitrary player input, online content, encoded dialogue or characters generated at runtime. This keeps the original fonts and opts out of the 2D size budget. Otherwise the exporter collects characters from game text and built-in libraries and conservatively keeps full fonts for recognized input and network APIs. Include a UTF-8 text file in the game for additional known characters. A subset cannot supply characters missing from the source font.

The 2D HTTP budget requires **less than 5,000,000 bytes** for the cold player download including the loader, manifest, audio modules, compressed engine, built-in data and fallback decoder. Game files under `assets/` and the size of the complete ZIP are separate. If automatic font preservation exceeds this limit, the export reports it. Explicitly select full fonts when unrestricted text is necessary.

## Building the IDE

Run `pnpm build` in `Tools/dora-dora` and rebuild the native engine. Set `DORA_WEB_INCLUDE_2D=1` when building the IDE to include a second, smaller Web Player. Projects requesting the 2D profile use it if installed and otherwise apply the same size check to the compressed universal player. An existing optional player is refreshed on subsequent IDE builds.

Use `pnpm run prepare:web-runtime:2d` to prepare just that player. `DORA_WEB_2D_BUILD_DIR` and `DORA_WEB_2D_RUNTIME_LOCK` are independent of the universal player's build directory and override lock. Supply the project fonts unchanged for 2D builds. The universal player retains legacy packaging if its data does not contain the bundled fonts.

## Verification

Run `node --test Projects/Web/player-progress.test.mjs` and `cargo test --manifest-path Source/Rust/Cargo.toml --locked --test web_font`. With Playwright and Chrome installed, run `node Projects/Web/test-web-export.cjs <extracted-package>` for a 2D HTTP or local HTML package. Optional trailing arguments name uniforms expected to receive nonzero values. Set `DORA_TEST_CHROME` to use another Chromium executable.
