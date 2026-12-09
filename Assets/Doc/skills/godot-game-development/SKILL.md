---
name: godot-game-development
description: Create, modify, or debug GDScript Godot games hosted by Dora GodotNode, including project.godot, scenes, resources, resource import, and Dora preview.
---

# Godot Game Development

## Project and runtime boundaries

- Locate `project.godot` before editing. The Web IDE's Godot 2D/3D templates put it beside `init.ts`, `main.tscn`, and `main.gd` in the project root.
- `init.ts` runs in Dora and creates a `GodotNode`. Godot scripts run in the Godot SceneTree and use GDScript/Godot APIs. Keep Dora imports and globals out of `.gd` files.
- Keep the standard Godot project editable in the official editor. Retain resource paths, node paths, scene IDs, signal connections, and `.uid`/`.import` metadata when changing existing files. Do not hand-edit `.godot` caches or generated `init.lua` when `init.ts` exists.
- Current Dora Godot delivery supports GDScript projects; Godot C#/Mono and native GDExtension sidecars are outside that supported workflow.

## Inspect saved scenes

Use the existing `execute_command` Lua injection `inspectGodotScene({path="main.tscn"})` before editing an unfamiliar scene. Optional `project` selects a workspace-relative Godot directory; otherwise the nearest enclosing project is used. `nodePath="Player"` selects a scene subtree (`.` is root), `maxNodes` is 1–512 (default 128), and `maxProperties` is 0–128 (default 64).

The bundled runtime parses authored nodes, script/instance/resource references, sub-resource properties and signal connections without loading resources, constructing scene nodes, running scripts or changing the active project. Read typed values in `properties`, references in `script`/`instance`, and check `warnings`, counts and `truncated`. Inheritance/instances are not expanded and script export defaults are not evaluated. Missing resources are reported, not loaded. This query is not build validation. Reports are returned/printed and attached to `execute_command.godotScenes`; query failures fail the command. Narrow the query when bounded output is insufficient. Binary `.scn`, inline Object constructors and Dora Studio are unsupported. There is no extra Godot Agent tool and no external editor process.

## Inspect the running game

Use `execute_command` with `inspectGodotRuntimeScene({nodePath="Main/Player", properties={"position", "script:hp", "script:won"}, maxNodes=128})` to read live state without adding telemetry to game code. `project` is an optional workspace-relative Godot project directory (default `.`) and must match the running project. Start the host entry first and wait for Godot readiness. The query never starts, stops or restarts a game and works while paused. Paths are relative to `SceneTree.root`, so `.` includes the main scene and Autoloads; discover actual names before narrowing. Use `nodeType="CharacterBody2D"` or `nodeType="AudioStreamPlayer"` to find exact native classes beyond large terrain subtrees; the traversal cap still applies. Absolute paths, `..` and property subpaths are rejected.

Native properties are explicitly allowed by node type: `position`, `global_position`, `velocity`, `visible`; `AudioStreamPlayer`, `AudioStreamPlayer2D` and `AudioStreamPlayer3D` add `playing`, `stream_paused`, `volume_db` and `stream_path`. These use known C++ accessors, never dynamic property dispatch. `script:identifier` reads GDScript instance backing storage, including inherited members, and skips script getters, computed/static properties and constants. There are no expression evaluation, method calls or setters. Do not request `Object.get()`, `_get()`, property-list hooks or object stringification. Only scalar/string/Vector2/Vector3 values are returned as `{type, value}`; unsupported/missing values return `{unavailable}`. Containers and object references are not traversed.

The result is returned/printed and attached to `execute_command.godotRuntimeScenes`; query failures fail the command and do not mark the project edited. Defaults: 128 nodes and `{position, visible, playing}`. Limits: 1–256 nodes, 32 property names, 8 KiB query, 128 KiB response, 512 characters per string and 4096 pending/visited nodes. `truncated` also covers clipped strings and byte/traversal limits; narrow the subtree/property set before drawing conclusions. This is a point-in-time observation, not proof of an input outcome: compare observations around bounded input steps, stop on success/failure and always release keys. Saved-scene `inspectGodotScene` and live-state inspection serve different purposes. Dora Studio is unsupported.

## Edit, import, validate, run

1. Read the project settings, main scene, relevant scripts, and Dora host entry. Check Autoloads, input actions, and the configured renderer when the change depends on them.
2. Edit authored Godot files and assets with the workspace tools. Small procedural scenes can run without external asset imports. On desktop, use the `execute_command` Lua injection for new/changed source assets before building: `importGodotAssets({project=".",paths={"art/player.png","audio/jump.wav","models/player.glb"}})`. It returns and prints per-file results and attaches them to `execute_command.godotImports`; any failed batch makes the command fail. It uses the bundled runtime directly, never an external editor/process. Images, WAV/MP3/Ogg Vorbis audio, fonts and glTF/GLB scenes are supported. Optional `settings` maps exact paths from `paths` to per-file settings, e.g. `settings={["art/player.png"]={mipmaps=true},["audio/music.ogg"]={loop=true,loopOffsetSeconds=0.5}}`. Images support `mipmaps` (default false); WAV supports `loop` (otherwise retains source loop points); MP3/Ogg support `loop` (default false) and `loopOffsetSeconds` (default 0, finite non-negative seconds, less than duration when looping). Omitted settings retain prior Dora-owned settings; partial objects merge with them. Changing settings invalidates the cache; `force` reimports with retained settings. Results include effective `settings`. Unknown or format-inapplicable settings fail. Godot 4 texture filtering/repeat are node/material/project sampling settings, not import options. Each file returns imported/skipped/failed, a message and its generated resource path; repair failures before proceeding. Models always reimport to pick up external buffers/textures. Stop a running Godot project before importing. Editor-managed `.import` options are preserved and are not reimported by this service. Other model formats/custom editor import plugins still require the official editor.
3. Call `build` with the Godot project directory, for example `{"paths":["."]}`. This calls the bundled Godot runtime compiler for GDScript and text-resource checks, then compiles the Dora host entry. No external Godot executable is launched. An old host/library without the compiler bridge reports a tool capability error; rebuild the bundled host/runtime instead of rewriting game code.
4. Repair returned file/line diagnostics and rebuild. Live `.gd`, `.tscn`, `.tres`, `.gdshader`, and `.gdshaderinc` editor checks use the same native API with unsaved text. The checker does not start the project main scene, instantiate scene nodes, or run Autoloads. Shaders use the native preprocessor and ShaderLanguage; standalone includes use Godot include mode, while full shaders validate the expanded include context. Diagnostics retain the actual included file and line. Standalone include success does not prove all consumer contexts are valid. Static validation does not import PNG/audio/font/model assets, perform backend GPU shader/pipeline compilation, or establish correct gameplay/GPU rendering. Asset import is a separate preparation step; do not claim it occurred during code validation.
5. Run the built Dora host entry, normally `init.ts`/`init.lua`, through the existing entry tools. Do not run `main.gd` as a Dora Lua entry. For a requested visual check, `previewGame({entry="init.ts", captureAtSeconds={1}})` uses the same host entry and capture budgets as other Dora games. Capturing a screenshot saves an artifact. Review its appearance only when the current tool list includes image analysis.
6. Check asynchronous startup (`GodotNode.running` and `lastError`) and reproduce relevant inputs. GodotNode forwards mouse/touch and provides `sendPointer`, `sendKey`, and `sendText`. Confirm gameplay separately from a screenshot.

## Start a clean source project

```lua
-- init.lua, with the source project at GodotGame/project.godot.
-- Use a Dora build with the embedded Godot runtime.
-- Copy bundled read-only sources to Dora.Content.writablePath first.
-- Add their parent directory to Dora's resource search paths.
-- Stop any running Godot session before importing.
local Dora = require("Dora")
local json = require("json")
local source = Dora.Path:getPath(Dora.Content:getFullPath("GodotGame/project.godot"))

Dora.thread(function()
    Dora.GodotNode:importProjectAsync(source, function(available, result)
        assert(available, result)
        local imported, err = json.decode(result)
        assert(imported, err)
        assert(imported.success, imported.message)

        -- Start the main scene from the prepared directory returned by the importer.
        local game = assert(Dora.GodotNode(imported.project), "Could not create GodotNode")
        game:addTo(Dora.Director.ui)
        game:schedule(function()
            if game.lastError ~= "" then
                print(game.lastError)
                game:removeFromParent()
                return true
            end
            if game.running then print("Godot project ready") end
            return game.running
        end)
    end, function(completed, total)
        -- Optional per-request progress. Omit it to use the global GodotProjectImportProgress event.
        -- A cache hit may finish without progress updates.
        print(string.format("Godot import: %d/%d resources", completed, total))
    end)
end)
```

## Fit GodotNode to the screen

- Choose a fixed Godot output size matching the game's design aspect ratio. With the default Dora UI camera, center the Sprite at the origin in `Director.ui`. Apply `min(View.size.width / outputWidth, View.size.height / outputHeight)` equally to `scaleX` and `scaleY` before the first frame, then update the fit as the window changes. `View.size` is in render pixels and can differ from `App.visualSize` on high-DPI displays. Keep the Godot output size fixed for this fit. A different view aspect ratio leaves space around the fitted game. Use `TextureFilter.Point` for pixel art.

## Iteration and diagnostics

- Only one GodotNode may be active. Wait for `unloadAsync` completion before replacing it; use the serial `GodotPlayer` helper for explicit project switching. Do not assume `running === false` means unload completed.
- `restart()` reloads a scene and retains Autoloads. To validate project settings, changed scripts, or a fresh project state, stop/unload and relaunch the host entry.
- Keep atlas region size and TileSet cell size in source pixels (for example 16). Enlarge the TileMapLayer once and put collisions/actors in the resulting design grid. Increasing only TileSet cell size leaves gaps between small textures. Inspect selected tiles themselves; do not infer their meaning from file size, average color, or uncertain visual-model coordinates. Prefer labeled, enlarged individual PNGs when atlas row/column selection is ambiguous, and verify the actual rendered result.
- For generated levels, independently check consistent row widths and reachability from spawn to all collectibles/exits. Build success and a connected grid do not establish correct terrain art, collision alignment or gameplay.
- `enterEntryAsync` success does not mean Godot is ready for input. Wait for `GodotNode.running` before `sendKey`/pointer events. For repeatable gameplay tests use observed positions/state with bounded input steps; fixed key durations can drift or lose initial events during startup. Keep test telemetry opt-in, and never teleport or directly set game state to claim an input test passed.
- Use build diagnostics for script/resource errors. Godot errors, warnings and `printerr()` messages are forwarded to Dora's engine/Web IDE log with a `[Godot]` prefix; error callbacks preserve file, line and function when provided. Normal `print()` output and complete script backtraces are not part of this bridge. The bounded queue reports dropped records on overflow. Static queries/compiler/import services retain their own diagnostics instead of reporting them as live game failures. Older runtime libraries without the optional logging API retain the previous `lastError` behavior; rebuild the bundled runtime to enable forwarding.
- Godot API signatures are distinct from Dora APIs. Use `search_dora_doc` with `docType="godot-api"` and `programmingLanguage="gdscript"` for the offline API reference matching the bundled source version. Search a class or `Class.member`; inherited members resolve to the declaring class. Read results with `read_file` using the exact `@dora-doc/godot-api/...` path. English originals are returned for Chinese requests. Read `@dora-doc/godot-api/README.md` for hosting boundaries. Documentation availability does not establish runtime or backend support.
