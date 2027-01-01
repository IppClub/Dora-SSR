# Godot upstream provenance

This directory vendors the **Godot 4.8-stable** runtime sources plus Dora integration changes registered in `Tools/Godot/vendor/SOURCE_DELTA.json`.

- Repository: <https://github.com/godotengine/godot>
- Tag: `4.8-stable`
- Commit: `6b1d9928daae3867beddb1110a99468b4b09cf34`
- Archive: <https://codeload.github.com/godotengine/godot/tar.gz/refs/tags/4.8-stable>
- Archive SHA-256: `74132e9628bb6ca0875109f10db5ac919b7e458b35d532f09e26a3194146021d`
- Imported: 2027-01-01; upstream files: **14,470**
- Godot license: [`LICENSE.txt`](LICENSE.txt); third-party notices: [`COPYRIGHT.txt`](COPYRIGHT.txt).

`UPSTREAM.json` pins these inputs. The source auditor compares the archive with the exact upstream Git tree and reconstructs the registered Dora delta with zero fuzz/offset. The registry lists 1,166 omitted upstream resources (documentation and editor translations, a translation template and editor SVG icons). The auditor verifies their original bytes against upstream before excluding them from the runtime inventory. The Git text/EOL policy is pinned by its digest across all upstream paths. Runtime and platform acceptance are tracked separately in `Tools/Godot/TRACKING.md`.
