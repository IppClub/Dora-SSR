"""Exercise the two real component stagers and distribution checks with PE fixtures."""
import json
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]


def run(script, *args, reject=False):
    result = subprocess.run(["xmake", "lua", ROOT / script, *args], cwd=ROOT,
                            capture_output=True, text=True)
    assert (result.returncode != 0) == reject, result.stdout + result.stderr


with tempfile.TemporaryDirectory() as temporary:
    root = Path(temporary)
    stage = root / "stage"
    dll = root / "dora_godot.dll"
    header = bytearray(128)
    header[:2] = b"MZ"
    struct.pack_into("<I", header, 60, 64)
    header[64:70] = b"PE\0\0\x64\x86"
    for driver in ("d3d12", "wgl"):
        dll.write_bytes(header + driver.encode())
        run("Tools/Godot/package_runtime.lua", "--source", ROOT / "Source/3rdParty/Godot",
            "--library", dll, "--output", root / driver / "package", "--architecture", "x86_64",
            "--build-target", "template_release", "--graphics-backend", driver)
    run("Tools/Godot/build_component.lua", "--platform", "windows", "--arch", "x64",
        "--mode", "release", "--windows-backend", "dual", "--runtime-package", root,
        "--stage-only", "--stage", stage)
    for name in ("Dora.exe", "wa.dll"):
        shutil.copyfile(dll, stage / name)
    package = ["Tools/WindowsPackage/package_windows.lua", "--stage", stage,
               "--output", root / "out", "--version", "1.10.5", "--backend", "dual", "--format", "zip"]
    run(*package)
    with zipfile.ZipFile(root / "out/dora-ssr-v1.10.5-windows-x64.zip") as archive:
        for prefix, driver in [("", "d3d12"), ("OpenGL/", "wgl")]:
            assert archive.read(prefix + dll.name) == header + driver.encode()
            assert json.loads(archive.read(prefix + "GodotRuntimeNotices/manifest.json"))["graphics_backend"] == driver
    gl = stage / "OpenGL" / dll.name
    shutil.copyfile(stage / dll.name, gl)
    run(*package, reject=True)
    gl.unlink()
    run(*package, reject=True)
print("PASS dual Windows ZIP, both notices, swapped and missing DLL rejection")
