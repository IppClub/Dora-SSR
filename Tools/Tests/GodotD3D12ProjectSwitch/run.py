"""Run the production Windows D3D12 host against isolated project-switch fixtures."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import uuid


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def retained_pixels(path):
    data = path.read_bytes()
    _, _, image_type, _, _, _, _, _, width, height, bits, descriptor = struct.unpack("<BBBHHBHHHHBB", data[:18])
    assert image_type == 2 and bits in (24, 32), "expected uncompressed screenshot TGA"
    stride = bits // 8
    start = 18 + data[0]
    rows = [data[start + y * width * stride:start + (y + 1) * width * stride] for y in range(height)]
    if not descriptor & 32:
        rows.reverse()
    left, right = int(width / 2 - 350), int(width / 2 - 90)
    top, bottom = int(height / 2 - 70), int(height / 2 + 70)
    return b"".join(row[left * stride:right * stride] for row in rows[top:bottom])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--binary", type=Path, required=True)
    parser.add_argument("--runtime-library", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--timeout", type=int, default=120)
    parser.add_argument("--expect-unload-failure", action="store_true")
    parser.add_argument("--hide-project-extension", action="store_true",
                        help="simulate a library without the optional lifecycle export in the isolated DLL copy")
    args = parser.parse_args()
    assert os.name == "nt", "this harness requires Windows D3D12"
    root = args.output.resolve()
    root.mkdir(parents=True, exist_ok=False)
    repo = Path(__file__).resolve().parents[3]
    binary, library = args.binary.resolve(), args.runtime_library.resolve()
    shutil.copy2(binary, root / "Dora.exe")
    shutil.copy2(library, root / "dora_godot.dll")
    if args.hide_project_extension:
        assert args.expect_unload_failure
        target = root / "dora_godot.dll"
        data = target.read_bytes()
        old = b"dora_godot_get_project_api\0"
        assert data.count(old) == 1, "expected one lifecycle export name"
        target.write_bytes(data.replace(old, b"dora_godot_get_project_apx\0"))
    if args.expect_unload_failure:
        (root / "expect-unload-failure").touch()
    wa = binary.parent / "wa.dll"
    if wa.is_file():
        shutil.copy2(wa, root / wa.name)
    (root / "dora-game-id").write_text(uuid.uuid4().hex, encoding="ascii")
    (root / "Script/Lib").mkdir(parents=True)
    shutil.copy2(Path(__file__).with_name("init.lua"), root / "Script/init.lua")
    shutil.copy2(repo / "Assets/Script/Lib/GodotPlayer.lua", root / "Script/Lib/GodotPlayer.lua")
    shutil.copy2(repo / "Assets/gamecontrollerdb.txt", root / "gamecontrollerdb.txt")
    for project in ("A", "B"):
        shutil.copytree(repo / "Tools/Godot/examples/2d", root / project)
        (root / project / ".godot").mkdir(exist_ok=True)
        (root / project / ".godot/global_script_class_cache.cfg").write_text("list=[]\n")
        script = root / project / "main.gd"
        script.write_text(script.read_text().replace("Godot 2D inside Dora", "Switch test: " + project))
    env = dict(os.environ)
    env.pop("DORA_GODOT_LIBRARY", None)
    env.pop("DORA_GODOT_D3D12_WARP", None)
    with (root / "stdout.log").open("w") as stdout, (root / "stderr.log").open("w") as stderr:
        process = subprocess.Popen([str(root / "Dora.exe")], cwd=root, env=env, stdout=stdout, stderr=stderr,
                                   creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            code = process.wait(args.timeout)
        except subprocess.TimeoutExpired:
            process.terminate()
            process.wait(10)
            raise AssertionError("test timed out; inspect isolated logs")
    events = json.loads((root / "events.json").read_text())
    assert code == 0, f"Dora exited with {code}"
    assert events[-1]["stage"] == "result" and events[-1]["detail"]["ok"], events[-1]
    switches = [event["detail"] for event in events if event["stage"] == "switch"]
    if args.expect_unload_failure:
        assert len(switches) == 2 and switches[0]["ok"] and not switches[1]["ok"], switches
        cancellations = [event["detail"]["ok"] for event in events if event["stage"] == "cancelled-legacy-before-boot"]
        assert cancellations == [True], "pre-boot cancellation requires no lifecycle export"
    else:
        assert len(switches) == 5 and all(item["ok"] for item in switches), switches
        for stage in ("cancelled-before-boot", "cancelled-after-unload", "closed"):
            matches = [event for event in events if event["stage"] == stage]
            assert len(matches) == 1 and matches[0]["detail"]["ok"], f"missing successful {stage} callback"
        assert any(event["stage"] == "resized" for event in events), "resize was not verified"
    log = (root / "stdout.log").read_text(errors="replace")
    assert "Initialized at feature level" in log and "D3D12" in log, "verify actual D3D12 adapter in stdout.log"
    counts = [int(value) for value in re.findall(r"GodotRuntime D3D12 shared resources: live=(\d+)", log)]
    if not args.expect_unload_failure:
        assert counts and counts[-1] == 0, f"shared resources did not drain: {counts}"
        assert max(counts) <= 5, f"unexpected retained resource growth: {counts}"
        baseline = retained_pixels(root / "retained-baseline.tga")
        assert len(set(baseline)) > 8, "retained texture screenshot is blank"
        for name in ("switch-2", "switch-3", "switch-4", "switch-5", "retained-after-close"):
            assert retained_pixels(root / (name + ".tga")) == baseline, f"retained texture changed at {name}"
    result = {"passed": True, "binary_sha256": digest(binary), "runtime_sha256": digest(library),
              "switches": switches, "resource_counts": counts,
              "expected_unload_failure": args.expect_unload_failure,
              "hidden_project_extension": args.hide_project_extension,
              "retained_texture_pixels_equal": not args.expect_unload_failure}
    (root / "verification.json").write_text(json.dumps(result, indent=2))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
