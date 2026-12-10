#!/usr/bin/env python3
"""Exercise the real desktop CLI debugger using authored TSX and in-engine compilation."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("executable", type=Path)
    args = parser.parse_args()
    executable = str(args.executable.resolve())
    env = {k: v for k, v in os.environ.items() if k.lower() not in {"http_proxy", "https_proxy", "all_proxy", "no_proxy"}}

    def cli(*arguments, success=True):
        result = subprocess.run([executable, "--asset", str(ROOT / "Assets"), "cli", *map(str, arguments), "--json"],
                                env=env, capture_output=True, text=True, encoding="utf-8", timeout=210)
        response = json.loads(result.stdout)
        assert response["success"] == success, (arguments, response, result.stderr)
        assert (result.returncode == 0) == success, (arguments, result.returncode)
        return response.get("result", response)

    def wait(session, state):
        deadline = time.monotonic() + 10
        while time.monotonic() < deadline:
            result = cli("debug", "status", "--session", session)
            if result["state"] == state:
                return result
            assert result["state"] != "failed", result
            time.sleep(0.05)
        raise AssertionError(f"session {session} did not reach {state}")

    source = Path(__file__).with_name("CLI_source_breakpoints.tsx")
    lines = source.read_text(encoding="utf-8").splitlines()
    damage_line = next(i for i, line in enumerate(lines, 1) if "BREAK_DAMAGE" in line)
    result_line = next(i for i, line in enumerate(lines, 1) if "BREAK_RESULT" in line)
    build_root = ROOT / "Assets/Script/Lib/Agent"
    with tempfile.TemporaryDirectory(prefix="DebugTests", dir=build_root) as staging:
        staged = Path(staging) / source.name
        shutil.copyfile(source, staged)
        # TSX must be transpiled by the running engine, never a host-side substitute.
        cli("build", "--lang", "ts", "-f", staged, "-p", build_root, "--timeout", 180)
        compiled = staged.with_suffix(".lua").read_bytes()
    with tempfile.TemporaryDirectory(prefix="dora-source-breakpoints-") as directory:
        project = Path(directory)
        (project / source.with_suffix(".lua").name).write_bytes(compiled)
        shutil.copyfile(source, project / source.name)
        session = None
        try:
            for mode in ("entry", "callback", "coroutine", "protected", "loop"):
                (project / "debug-mode.txt").write_text(mode, encoding="utf-8")
                (project / "debug-cleanup.txt").unlink(missing_ok=True)
                (project / "debug-result.txt").unlink(missing_ok=True)
                started = cli("debug", "start", "-p", project, "--entry", source.with_suffix(".lua").name,
                              "--break", f"{source.name}:{damage_line}")
                session = started["session"]
                paused = wait(session, "paused")
                assert paused["line"] == damage_line, paused
                assert len(paused["breakpoints"]) == 1 and paused["breakpoints"][0]["line"] == damage_line, paused
                cli("debug", "start", "-p", project, "--entry", source.with_suffix(".lua").name, success=False)
                cli("run", "-p", project, "--entry", source.with_suffix(".lua").name, "--timeout", 3, success=False)
                # A second process can read the same retained pause; neither query blocks the other.
                with ThreadPoolExecutor(max_workers=2) as executor:
                    stacks = list(executor.map(lambda _: cli("debug", "stack", "--session", session), range(2)))
                assert all(stack["entries"] for stack in stacks), stacks
                stack = stacks[0]
                frame = next(frame for frame in stack["entries"] if frame["line"] == damage_line)
                variables = cli("debug", "variables", "--session", session, "--pause", paused["pause"], "--frame", frame["frame"])
                hp = next(item for item in variables["entries"] if item["name"] == "hp")
                assert hp["value"]["value"] == 100, hp
                scene = next(item for item in variables["entries"] if item["name"] == "scene")["value"]
                assert scene["type"] == "userdata" and not scene["expandable"], scene
                assert scene["class"], scene
                inventory = next(item for item in variables["entries"] if item["name"] == "inventory")
                reference = inventory["value"]["reference"]
                page = cli("debug", "variables", "--session", session, "--pause", paused["pause"],
                           "--reference", reference, "--start", 0, "--count", 100)
                cyclic = next(item for item in page["entries"] if item["key"].get("value") == "self")
                assert cyclic["value"]["reference"] == reference
                added = cli("debug", "break", "add", "--session", session, "--file", source.name, "--line", result_line)
                cli("debug", "continue", "--session", session)
                paused_again = wait(session, "paused")
                assert paused_again["line"] == result_line, paused_again
                cli("debug", "variables", "--session", session, "--pause", paused["pause"], "--frame", frame["frame"], success=False)
                if mode == "loop":
                    cli("debug", "break", "remove", "--session", session, "--id", added["breakpoint"])
                    registered = cli("debug", "status", "--session", session)["breakpoints"]
                    assert all(point["id"] != added["breakpoint"] for point in registered), registered
                    cli("debug", "continue", "--session", session)
                    repeated = wait(session, "paused")
                    assert repeated["line"] == damage_line and repeated["pause"] != paused_again["pause"], repeated
                    values = cli("debug", "variables", "--session", session, "--pause", repeated["pause"], "--frame", 0)
                    assert next(item for item in values["entries"] if item["name"] == "hp")["value"]["value"] == 85
                if mode == "protected":
                    cli("stop")
                else:
                    cli("debug", "stop", "--session", session)
                wait(session, "stopped")
                session = None
                assert not (project / "debug-cleanup.txt").exists(), "project Cleanup callback ran during stop"
                assert not (project / "debug-getter.txt").exists(), "inspection called project code"
                assert not (project / "debug-after-pcall.txt").exists(), "pcall resumed business after stop"
                assert not (project / "debug-handler.txt").exists(), "project error handler ran during stop"
                if mode == "loop":
                    assert (project / "debug-result.txt").read_text() == "85"
                else:
                    assert not (project / "debug-result.txt").exists(), "business continued after stop"
                print(f"{mode}: pause, stack, variables, dynamic breakpoints, continue, stop and cleanup passed")
            # Ordinary runs retain their normal project cleanup behavior.
            (project / "debug-mode.txt").write_text("entry", encoding="utf-8")
            (project / "debug-result.txt").unlink(missing_ok=True)
            cli("run", "-p", project, "--entry", source.with_suffix(".lua").name)
            deadline = time.monotonic() + 10
            while not (project / "debug-result.txt").exists() and time.monotonic() < deadline:
                time.sleep(0.05)
            assert (project / "debug-result.txt").read_text() == "85"
            cli("debug", "start", "-p", project, "--entry", source.with_suffix(".lua").name, success=False)
            cli("stop")
            assert (project / "debug-cleanup.txt").exists(), "ordinary run lost its Cleanup callback"
            print("ordinary run and cleanup passed")
        finally:
            if session:
                cli("debug", "stop", "--session", session)


if __name__ == "__main__":
    main()
