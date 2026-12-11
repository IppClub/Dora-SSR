# Bundled MP4 to OGV converter

Single-thread FFmpeg WebAssembly core. Loaded only when a local-file upload
requests conversion. No CDN or installed FFmpeg is used at runtime.

Input: MP4 with H.264 video and optional AAC audio. Output: Ogg with Theora
video and optional Vorbis audio. No network, capture devices, H.264 encoding,
subtitle rendering, or unrelated codecs are enabled. FFmpeg is built without
GPL/nonfree components. Component licenses, including the embedded Emscripten,
musl and compiler-rt runtimes, are in `licenses/`.

Rebuild on Linux or WSL with Emscripten **3.1.40** activated and curl, xz, make,
autoconf, automake, libtool, and pkg-config installed:

```sh
bash Tools/dora-dora/scripts/video-converter/build.sh
```

`DORA_VIDEO_BUILD_DIR` can select a build cache on a native Linux filesystem;
`DORA_VIDEO_JOBS` defaults to 4. The script pins the following source revisions
and builds the dependencies, FFmpeg libraries, and the browser core. The
generated JS/WASM and licenses in this directory are shipped by Vite's public
asset copy and the normal Dora Web IDE packaging pipeline.

| Component | Source revision |
| --- | --- |
| [FFmpeg 5.1.8 release](https://ffmpeg.org/releases/ffmpeg-5.1.8.tar.xz) | SHA-256 `56d4daf10c17330a45c8fe11bc260997677ca2432d3d5951dbeb5515c26028cb` |
| [ffmpeg.wasm bindings and build scripts](https://github.com/ffmpegwasm/ffmpeg.wasm) | `f876f907c7e9b9bf51d4ed0b913a855a63ae63fc` |
| [Ogg](https://github.com/ffmpegwasm/Ogg) | `3328abd152508614f7ce4cd491dc98d14eba7ffc` |
| [Theora](https://github.com/ffmpegwasm/theora) | `35da3dc1f96f414bdaa1146fa6b67033fdf64ed6` |
| [Vorbis](https://github.com/ffmpegwasm/vorbis) | `beb80fd33dc125d7aa9ddd6a2a3e64c6ca82a46d` |

Use the linked repositories and the exact revisions above for the corresponding
source; the complete configuration and link command are in `build.sh`.
