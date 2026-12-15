# Cache diagnostic regression

Use a freshly built engine with this checkout's `Assets`. Compile only this
directory through Dora's in-engine TypeScript compiler, then run `init.lua`:

```sh
Dora --asset /path/to/Dora-SSR/Assets cli build -f /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics/init.ts -p /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics
Dora --asset /path/to/Dora-SSR/Assets cli run -p /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics --entry init.lua
```

Read `cache-diagnostics-test/result.json` under `Content.writablePath`.
`status: passed` confirms that `Cache.loadAsync(files, (progress, resourcePath,
diagnostic) => ...)` reports each completion, including repeated paths and
failures. The test checks diagnostic text in the form `[CODE/stage] message`
with ` | caused by [CAUSE/stage] message` for read and decode failures. Success
omits the diagnostic. The test covers concurrent single requests, cache hits,
the original path when callbacks mutate the input list, and diagnostic text
retained across retries. It also covers boolean returns with a one-argument
progress callback or with no callback. Test fixtures live beside `result.json`.
It requires the repository's `Image/logo.png` and performs no network requests.
GPU allocation exhaustion and platform-specific packaged reads require separate
device validation.

For a Web Player run, package the generated `init.lua`, `lualib_bundle.lua` and
`Image/logo.png` with a freshly built single-threaded Player that enables Model3D
(the Web Cache binding requires it). Read `/user/cache-diagnostics-test/result.json`
from the Player filesystem. `platform: Web` and `status: passed` identify the Web
run; its additional checks require cached batch imports to yield between frames.
An empty batch must return without yielding on both desktop and Web.
