"""Run texture API and rendering checks against a built native Dora executable."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import uuid
from PIL import Image, ImageChops

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("executable", type=Path)
parser.add_argument("output", type=Path)
parser.add_argument("--cover", type=Path, help="An actual downloaded static WebP cover")
parser.add_argument("--godot-library", type=Path, help="Also check coexistence with an existing Godot runtime")
args = parser.parse_args()
root = args.output.resolve()
(root / "Script").mkdir(parents=True, exist_ok=True)
for name in ("result.txt", "screen.tga", "control.png.render.png", "lossless.webp.render.png", "godot-check.json", "atompie-cover.png"):
    (root / name).unlink(missing_ok=True)
here = Path(__file__).resolve().parent
subprocess.run([sys.executable, str(here / "fixtures.py"), str(root)], check=True)
shutil.copyfile(here / "runtime.lua", root / "Script/init.lua")
if args.cover:
    shutil.copyfile(args.cover, root / "atompie-cover.png")
executable = args.executable.resolve()
if sys.platform == "win32":
    shutil.copyfile(executable, root / "Dora.exe")
    for library in executable.parent.glob("*.dll"):
        shutil.copyfile(library, root / library.name)
    (root / "dora-game-id").write_text(uuid.uuid4().hex)
    executable = root / "Dora.exe"
env = os.environ.copy()
env.pop("DORA_WEBP_TEST_GODOT", None)
if args.godot_library:
    env["DORA_GODOT_LIBRARY"] = str(args.godot_library.resolve())
    env["DORA_WEBP_TEST_GODOT"] = "1"
with (root / "engine.log").open("w", encoding="utf-8") as log:
    subprocess.run([str(executable), "--asset", str(root)], stdout=log, stderr=log, env=env, timeout=60, check=True)
assert (root / "result.txt").exists(), (root / "engine.log").read_text(encoding="utf-8", errors="replace")[-6000:]
assert (root / "result.txt").read_text() == "passed", (root / "result.txt").read_text()
png = Image.open(root / "control.png.render.png").convert("RGBA")
webp = Image.open(root / "lossless.webp.render.png").convert("RGBA")
assert png.getbbox(), "empty GPU readback"
assert ImageChops.difference(png, webp).getextrema() == ((0, 0),) * 4, "PNG/WebP rendering differs"
Image.open(root / "screen.tga").save(root / "screen.png")
if args.godot_library:
    assert json.loads((root / "godot-check.json").read_text())["success"], "Godot coexistence"
print("PASS: sync, async, unload/reload, Texture2D, Sprite, invalid inputs, PNG/JPG and GPU readback")
print(root / "screen.png")
