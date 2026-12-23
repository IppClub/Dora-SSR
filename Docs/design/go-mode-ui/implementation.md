# Native Go UI

Go mode uses native Dora nodes for the cartridge feed, project creation, Remix chat and workspace drawers. Images, icon sources and typography are documented in [the visual resource guide](../../../Tools/design/README.md).

![Go mode on Windows: local cartridge and new Remix conversation](preview.png)

## Build and verify

Start Dora with the repository's Assets directory and a working Web IDE compiler. From the repository root, rebuild changed TypeScript and YueScript through the engine. For example:

```sh
Dora cli build --lang ts -p Assets/Script -f Dev/Mobile/Feed.tsx
Dora cli build --lang yue -p Assets -f Script/Dev/Entry.yue
```

Disconnect the Web IDE before running the native interaction fixtures. A connected IDE takes ownership of local input. Run each fixture separately, waiting for its result before starting the next:

| Command | Result under the Dora writable directory |
| --- | --- |
| `xmake test-suite --repo=../Dora-Example --case=go-ui-feed` | `go-ui-feed/results.json` |
| `xmake test-suite --repo=../Dora-Example --case=go-ui-workspace` | `go-ui-workspace/results.json` |
| `xmake test-suite --repo=../Dora-Example --case=go-ui-revision` | `go-ui-revision/revision-results.txt` |
| `xmake test-suite --repo=../Dora-Example --case=go-ui-motion` | `go-ui-motion/motion-results.txt` |
| `xmake test-suite --repo=../Dora-Example --case=go-ui-scroll` | `go-ui-scroll/results.txt` |

The feed fixture exercises catalog and download callbacks with local test data. The revision fixture creates temporary projects, captures frames in portrait and landscape, and exercises draft creation, renaming and model settings. The motion and scroll fixtures exercise gestures, interrupted transitions and reading position. The text reports start with `true` on success. The JSON report records `"status": "passed"`.
