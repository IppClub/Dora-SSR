# Dora CI

For pushes to main and pull requests targeting main, see **Platform CI → changes**
for the selected builds. The selector compares Git trees and includes both paths
when a file moves. If the base is unavailable, all platforms run.

| Change | Platform builds |
| --- | --- |
| Web IDE, Studio, scripts or documentation alone | None |
| Ordinary C/C++ implementation | Linux debug without the bundled Godot component |
| Platform project or recognized backend | The affected platforms |
| Shared native headers, renderer or shared Godot code | Linux, Windows, macOS, iOS, Android and Web |
| AppImage packaging | Linux AppImage |
| Shared build definitions or unrecognized inputs | All platforms including AppImage |

Engine Tests, UI CI, Studio CI, WebBuilder, Docs and Godot Integration retain
independent path filters. For example, a D3D12 bridge change also runs Godot
Integration. Use the standalone Godot Integration run ID for candidate checks.
New pushes supersede ordinary runs for the same ref and target. Linux quick and
full builds have separate groups.

## Hosted macOS capacity

For each push or PR revision, the macOS architecture builds run one at a
time and share a concurrency group with the macOS Godot protocol check.
The iOS matrix runs one configuration at a time in a second group, shared
with the macOS Web build during manual full checks. Linux jobs use separate
groups. Each Apple group has at most two competing producers, since GitHub's
default concurrency queue retains only one pending job.

Manual runs use their run ID so they do not replace branch checks. These
limits apply per revision, not across unrelated PRs or release builds. For Platform CI and Godot Integration on the current main push, GitHub
can retry failed jobs up to twice when every unsuccessful job was cancelled
before starting and has a hosted runner acquisition failure annotation.
Manual cancellations, mixed failures, superseded revisions, PRs and releases
do not trigger automatic retries. After the limit, inspect the annotations
and retry only the affected jobs.

## Full checks and deployment

There is no scheduled build. Dispatch **Platform CI** on a branch to run
all checks without publishing. This includes the Web IDE export, Studio products
and host tests, the full site, AppImage and the extended Web and iOS matrices.
Individual workflows can also be dispatched separately.

A push of a tag matching `v*.*.*` starts **Release**. Publishing GitHub
assets and updating Homebrew require the Web IDE assets, macOS, Windows,
Android and Linux packages and their release checks. Engine Tests, Godot
Integration, iOS and WebAssembly run independently on relevant changes and
during manual full checks. Release neither starts nor waits for those checks.
Manual **Release** runs only validate packages and default to Windows.

Combined Platform CI runs do not publish releases or deploy Pages. To update the hosted
gallery or Studio after engine-only changes, dispatch **Docs** on main.
Changes to Docs, bundled documentation skills or the Docs workflow on main
also rebuild and deploy the site. Documentation PRs compile both locales.

## Checking routing changes

Run `python3 -B -m unittest discover -s .github/scripts` and `actionlint`
at the repository root. Run `xmake test-suite --suite=contract` when changing
test entrypoints or path filters.
