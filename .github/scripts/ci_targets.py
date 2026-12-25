"""Select platform builds. Independent test workflows keep their own path filters."""
import json
import os
import subprocess
from pathlib import Path

PLATFORMS = {"linux", "windows", "macos", "ios", "android", "web"}
ALL = PLATFORMS | {"linux-appimage"}
PROJECTS = {
    "Projects/Windows/": "windows", "Projects/macOS/": "macos",
    "Projects/iOS/": "ios", "Projects/Android/": "android",
    "Projects/packaging/windows/": "windows",
    "Projects/Web/": "web", "Projects/packaging/appimage/": "linux-appimage",
    "Projects/xmake/android/": "android", "Projects/xmake/ios/": "ios",
    "Projects/xmake/web/": "web", "Source/Web/": "web",
    "Source/Basic/Windows": "windows", "Source/Basic/Android": "android",
    "Tools/Godot/web/": "web", ".github/scripts/update-macos-cask.rb": "macos",
}


def targets(path):
    for prefix, target in PROJECTS.items():
        if path.startswith(prefix):
            return {target}
    if path == ".github/scripts/test_ci_targets.py":
        return set()
    if path.startswith(".github/workflows/"):
        name = Path(path).stem
        if name in ALL:
            return {name}
        if name == "ci":
            return ALL
        return set()
    if path.startswith(("Source/Godot/", "Tools/Godot/", "Projects/xmake/godot/")):
        name = Path(path).name.lower()
        if "d3d12" in name or "windows" in name:
            return {"windows"}
        if "metal" in name:
            return {"macos", "ios"}
        if "android" in name:
            return {"android"}
        if name.startswith(("godotweb", "web_")):
            return {"web"}
        return PLATFORMS
    if path.startswith(("Source/3rdParty/", "Source/Render/", "Tools/tolua++/",
                        "Tools/dora-rust/", "Tools/dora-wa/", "Source/Wasm/Dora/Godot")):
        return PLATFORMS
    if path.startswith("Source/"):
        if path.endswith((".mm", ".m")):
            return {"macos", "ios"}
        if path.endswith((".cpp", ".c", ".cc", ".lua")):
            return {"linux-quick"}
        return PLATFORMS
    if path.startswith(("Docs/", "Studio/", "Assets/", "Tools/dora-dora/",
                        "Tools/WebBuilder/", "Tests/", "skills/")) or path.endswith((".md", ".txt")):
        return set()
    # Shared build definitions and unrecognized inputs get broad coverage.
    return ALL


def select(event, paths=None):
    if event == "workflow_dispatch":
        return sorted(ALL | {"full"})
    if paths is None:
        return sorted(ALL)
    selected = set()
    for path in paths:
        selected.update(targets(path))
    if "linux" in selected:
        selected.discard("linux-quick")
    return sorted(selected)


def diff(base, sha):
    if not base or base == "0" * 40:
        return None
    # Compare trees, including both sides of moves, without the API's file limit.
    subprocess.run(["git", "fetch", "--no-tags", "--depth=1", "--filter=blob:none",
                    "origin", base], check=True)
    data = subprocess.check_output(["git", "diff", "--no-renames", "--name-only", "-z", base, sha])
    return [os.fsdecode(path) for path in data.split(b"\0") if path]


def main():
    event = os.environ["GITHUB_EVENT_NAME"]
    sha = os.environ["GITHUB_SHA"]
    paths = None
    try:
        if event in ("push", "pull_request"):
            payload = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
            # PR checkouts point to the synthetic merge commit.
            base = payload["before"] if event == "push" else payload["pull_request"]["base"]["sha"]
            paths = diff(base, sha)
    except (subprocess.CalledProcessError, OSError, KeyError) as error:
        print(f"::warning::Cannot establish CI baseline, running all platform builds: {error}")
    result = select(event, paths)
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print("targets=" + json.dumps(result), file=output)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as summary:
        print("### Platform builds", file=summary)
        print(", ".join(result) or "No platform builds selected.", file=summary)


if __name__ == "__main__":
    main()
