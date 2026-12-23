# Godot upstream provenance

This directory vendors the **Godot 4.7.2-stable** runtime sources plus Dora integration changes registered in `Tools/Godot/vendor/SOURCE_DELTA.json`.

- Repository: <https://github.com/godotengine/godot>
- Tag: `4.7.2-stable`
- Commit: `ed1daf0bf001b61586d9930840f2f1394092c079`
- Archive: <https://codeload.github.com/godotengine/godot/tar.gz/refs/tags/4.7.2-stable>
- Archive SHA-256: `e954996374cbd1cb5d72e0e3781cc537408e6ce73b010b12c6c2f308a820690a`
- Imported: 2026-11-06; upstream files: **13,989**
- Godot license: [`LICENSE.txt`](LICENSE.txt); third-party notices: [`COPYRIGHT.txt`](COPYRIGHT.txt).

`UPSTREAM.json` pins these inputs. The source auditor compares the archive with the exact upstream Git tree and reconstructs the registered Dora delta with zero fuzz/offset. The registry lists 1,136 omitted upstream resources (documentation and editor translations, a translation template and editor SVG icons). The auditor verifies their original bytes against upstream before excluding them from the runtime inventory. The Git text/EOL policy is pinned by its digest across all upstream paths. Runtime and platform acceptance are tracked separately in `Tools/Godot/TRACKING.md`.
