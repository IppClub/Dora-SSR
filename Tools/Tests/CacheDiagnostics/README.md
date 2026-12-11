# Cache diagnostic regression

Use a freshly built engine with this checkout's `Assets`. Compile only this
directory through Dora's in-engine TypeScript compiler, then run `init.lua`:

```sh
Dora --asset /path/to/Dora-SSR/Assets cli build -f /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics/init.ts -p /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics
Dora --asset /path/to/Dora-SSR/Assets cli run -p /path/to/Dora-SSR/Tools/Tests/CacheDiagnostics --entry init.lua
```

Read `cache-diagnostics-test/result.json` under `Content.writablePath`.
`status: passed` confirms valid/corrupt/empty/missing images, unsupported type,
concurrent request identity, retry snapshots, immediate cache hits and the legacy
single/batch boolean contract. The test only writes its fixtures in that folder.
It requires the repository's `Image/logo.png` and performs no network requests.
GPU allocation exhaustion and platform-specific packaged reads require separate
device validation.
