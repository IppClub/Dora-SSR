# Static WebP texture regression

Requires Python with Pillow. Run from the repository root after building the
matching native Debug engine and libraries:

```sh
python Tools/Tests/WebPTextures/fixtures.py build/webp-fixtures
xmake f -P Tools/Tests/WebPTextures -p windows -a x64 -m debug
xmake run -P Tools/Tests/WebPTextures WebPTextures /absolute/path/to/build/webp-fixtures
python Tools/Tests/WebPTextures/run_engine.py build/windows/x64/debug/Dora.exe build/webp-runtime --cover /path/to/downloaded-cover.webp
```

The decoder checks exact lossless RGBA pixels, orientation, partial alpha,
lossy pixels with tolerance, content detection despite a PNG suffix, rejected
animation/truncated/invalid inputs, and allocation failure. PNG/JPG are controls.
The engine checks synchronous/asynchronous cache loading, unloading/reloading,
Texture2D and Sprite construction, and matching PNG/WebP GPU readback. It saves
an ImGui screenshot for visual inspection; `--cover` also exercises an actual
downloaded cover without committing third-party artwork as a fixture.
Pass `--godot-library /path/to/dora_godot.dll` to also load an existing matching
Godot runtime and check GDScript in the same process before the texture checks.
Windows runs use an isolated exported-game ID, leaving an existing editor alone.
