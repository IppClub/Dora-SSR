"""Exercise the scene CLI against a dedicated, already running Dora instance.

Example: python Tools/Tests/test_runtime_scene.py --dora /path/to/Dora.exe
         --asset /path/to/test-assets --port 8876 --output /tmp/scene-results
The test starts/stops its own temporary project and requests screenshots.
"""

import argparse
import json
from pathlib import Path
import subprocess
import tempfile
import time
import urllib.request


SCENE = r"""_ENV = Dora
import global

root = Node!
root.tag = "inspector-fixture"
root\addTo Director.entry

makeBox = (tag, x, color) ->
    with DrawNode!
        .tag = tag
        .position = Vec2 x, 220
        .size = Size 100, 80
        \drawPolygon {Vec2(0, 0), Vec2(100, 0), Vec2(100, 80), Vec2(0, 80)}, Color color
        \addTo root

moving = makeBox "moving", 240, 0xffff4444
hidden = makeBox "hidden", 380, 0xff44ff44
hidden.visible = false
cover = makeBox "cover", 240, 0xff4488ff
cover.order = 1
replacement = Node!
replacement.tag = "replace-me"
replacement\addTo root

branch = Node!
branch.tag = "branch"
branch\addTo root
with Node!
    .tag = "leaf"
    \addTo branch

-- Retain the visible fixture wrappers, as typical game callbacks do.
root\schedule ->
    return moving == nil or hidden == nil or cover == nil
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dora", required=True)
    parser.add_argument("--asset", required=True)
    parser.add_argument("--port", type=int, default=8876)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    output = Path(args.output).resolve()
    output.mkdir(parents=True, exist_ok=True)
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    checks = []

    def post(route, body):
        request = urllib.request.Request(
            f"http://127.0.0.1:{args.port}{route}",
            json.dumps(body).encode(),
            {"Content-Type": "application/json", "Sec-Fetch-Site": "same-origin"},
        )
        with opener.open(request, timeout=30) as response:
            raw = response.read()
        return json.loads(raw), raw

    def check(condition, description):
        if not condition:
            raise AssertionError(description)
        checks.append(description)

    status, _ = post("/status", {})
    check(Path(status["assetPath"]).resolve() == Path(args.asset).resolve(),
          "Service uses the dedicated test asset directory")
    check(not status["running"]["running"], "Test instance has no running project")

    with tempfile.TemporaryDirectory(prefix="dora-scene-test-") as directory:
        project = Path(directory)
        (project / "init.yue").write_text(SCENE, encoding="utf-8")

        def cli(*arguments, success=True):
            process = subprocess.run(
                [args.dora, "--asset", args.asset, "cli", *arguments,
                 "-p", str(project), "--port", str(args.port), "--json"],
                capture_output=True, text=True, encoding="utf-8", timeout=45,
            )
            try:
                result = json.loads(process.stdout)
            except ValueError as error:
                raise AssertionError((arguments, process.stdout, process.stderr)) from error
            check(process.returncode == (0 if success else 1), f"Exit code: {arguments}")
            check(result["success"] == success, f"JSON success: {arguments}")
            return result.get("result") if success else result

        def inspect(**options):
            arguments = ["scene", "inspect"]
            for key, value in options.items():
                arguments += ["--" + key.replace("_", "-"), str(value)]
            return cli(*arguments)

        def find(snapshot, tag):
            return next(node for node in snapshot["nodes"] if node["tag"] == tag)

        def change(snapshot, node, property_name, value, success=True, **overrides):
            body = {"root": snapshot["root"], "snapshotId": snapshot["snapshotId"],
                    "runId": snapshot["runId"], "path": node["path"], "id": node["id"],
                    "property": property_name, "value": value}
            body.update(overrides)
            (project / "change.json").write_text(json.dumps(body), encoding="utf-8")
            return cli("scene", "set", "--input", str(project / "change.json"), success=success)

        def command(code):
            # /command is a YueScript REPL; load the Lua fixture actions explicitly.
            repl = "assert(load(" + json.dumps(code) + ', "scene-test", "t", Dora))!'
            result, _ = post("/command", {"code": repl, "log": False})
            check(result["success"], "Runtime test command accepted")
            time.sleep(0.15)

        def capture(name):
            target = output / (name + ".tga")
            target.unlink(missing_ok=True)
            command("App:saveScreenshot(" + json.dumps(str(target).replace("\\", "/")) + ")")
            deadline = time.monotonic() + 5
            while not target.exists() and time.monotonic() < deadline:
                time.sleep(0.1)
            check(target.exists(), f"Captured {name}")

        try:
            check(cli("scene", "inspect", success=False)["code"] == "NOT_RUNNING", "Reject idle scene")
            cli("build", "-f", "init.yue", "--lang", "yue")
            cli("run")
            time.sleep(0.3)
            scene = inspect()
            check(not scene["truncated"], "Small scene is complete")
            moving, hidden = find(scene, "moving"), find(scene, "hidden")
            check(moving["x"] == 240 and moving["width"] == 100 and not hidden["visible"],
                  "Read actual node coordinates, dimensions and visibility")
            capture("before")
            check(change(scene, moving, "x", 100)["value"] == 100, "Change x")
            check(change(scene, hidden, "visible", True)["value"] is True, "Change visible")
            check(change(scene, moving, "showDebug", True)["value"] is True, "Change showDebug")
            capture("after")
            current = inspect()
            check(find(current, "moving")["x"] == 100 and find(current, "hidden")["visible"],
                  "Changes survive subsequent frames")

            branch = find(current, "branch")
            subtree = inspect(path=branch["path"])
            check([n["tag"] for n in subtree["nodes"]] == ["branch", "leaf"], "Read selected subtree")
            check(inspect(max_nodes=2)["truncated"], "Node limit reports truncation")
            shallow = inspect(max_depth=0)
            check(shallow["returnedNodeCount"] == 1 and shallow["truncated"], "Depth limit reports truncation")
            for root in ("ui", "ui3D", "post"):
                check(inspect(root=root)["root"] == root, f"Inspect {root}")

            scene = inspect()
            moving = find(scene, "moving")
            for prop, value, code in (("width", -1, "INVALID_ARGUMENT"),
                                      ("opacity", 2, "INVALID_ARGUMENT"),
                                      ("visible", "false", "INVALID_ARGUMENT"),
                                      ("order", 0.5, "INVALID_ARGUMENT"),
                                      ("x", 1e39, "INVALID_ARGUMENT"),
                                      ("tag", "no", "INVALID_PROPERTY")):
                check(change(scene, moving, prop, value, success=False)["code"] == code,
                      f"Reject invalid {prop}")
            bad, _ = post("/runtime/scene", {"projectRoot": str(project.parent)})
            check(bad["code"] == "PROJECT_MISMATCH", "Reject a different project")
            for path in ("entry/../1", "entry//1", "entry/0", "entry/1/"):
                check(cli("scene", "inspect", "--path", path, success=False)["code"] == "INVALID_ARGUMENT",
                      "Reject malformed path")
            check(cli("scene", "inspect", "--max-nodes", "bad", success=False)["code"] == "INVALID_ARGUMENT",
                  "Reject malformed CLI limit")
            for fields in ({"maxNodes": False}, {"maxDepth": False}, {"root": False}, {"path": False}):
                invalid, _ = post("/runtime/scene", {"projectRoot": str(project), **fields})
                check(invalid["code"] == "INVALID_ARGUMENT", "Reject incorrect query field types")

            scene = inspect()
            retired = find(scene, "replace-me")
            command('local p = Director.entry:getChildByTag("inspector-fixture"); '
                    'p:getChildByTag("replace-me"):removeFromParent(); collectgarbage(); '
                    'local n = Node(); n.tag = "replacement"; p:addChild(n)')
            rejected = change(scene, retired, "x", 999, success=False)
            check(rejected["code"] in ("STALE_NODE", "NODE_NOT_FOUND"), "Reject deleted/replaced node")
            check(find(inspect(), "replacement")["x"] != 999, "Replacement was not modified")

            scene = inspect()
            moving = find(scene, "moving")
            for _ in range(8):
                inspect(max_nodes=1)
            check(change(scene, moving, "x", 999, success=False)["code"] == "STALE_NODE", "Evict old snapshots")

            command('local p = Director.entry:getChildByTag("inspector-fixture"); '
                    'local many = Node(); many.tag = "many"; p:addChild(many); '
                    'for i=1,400 do local n=Node(); n.tag=string.rep(string.char(1),512); many:addChild(n) end')
            many = find(inspect(max_depth=2), "many")
            bounded, raw = post("/runtime/scene", {"projectRoot": str(project), "path": many["path"], "maxNodes": 256})
            check(bounded["truncated"] and bounded["returnedNodeCount"] < 256 and len(raw) <= 128 * 1024,
                  "Bound escaped JSON output to 128 KiB")

            scene = inspect()
            moving = find(scene, "moving")
            cli("run")
            check(change(scene, moving, "x", 999, success=False)["code"] == "STALE_NODE", "Reject previous run")
        finally:
            cli("stop")

    (output / "checks.json").write_text(json.dumps(checks, indent=2), encoding="utf-8")
    print(f"Passed {len(checks)} checks. Screenshots and results: {output}")


if __name__ == "__main__":
    main()
