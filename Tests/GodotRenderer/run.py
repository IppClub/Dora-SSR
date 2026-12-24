"""Desktop integration: python3 run.py path/to/Dora metal|d3d12|opengl output-dir"""
from pathlib import Path
import json
import os
import re
import subprocess
import sys
from PIL import Image, ImageChops

exe, backend, root = sys.argv[1:]
exe, root = Path(exe).resolve(), Path(root).resolve()
assert backend in ("metal", "d3d12", "opengl")
gl = backend == "opengl"
compat = "gl_compatibility"
cases = [
    ("project", compat if gl else "forward_plus", "auto", compat if gl else "forward_plus"),
    ("override", "mobile", compat if gl else "forward_plus", compat if gl else "forward_plus"),
    ("fallback", compat if gl else "mobile", "forward_plus" if gl else compat, compat if gl else "mobile"),
]
cases.extend([
    ("container", "mobile", "auto", compat if gl else "mobile"),
    ("check", "forward_plus", compat if gl else "mobile", compat if gl else "mobile"),
])
if not gl:
    cases.append(("retained", "mobile", "forward_plus", "mobile"))
    cases.append(("mobile", "forward_plus", "mobile", "mobile"))

for name, project_method, override, expected in cases:
    work = root / name
    project = work / "game"
    project.mkdir(parents=True)
    (work / "Script").mkdir()
    (project / "project.godot").write_text(f'''config_version=5
[application]
config/name="Dora renderer test"
run/main_scene="res://main.tscn"
[rendering]
renderer/rendering_method="{project_method}"
''')
    (project / "main.tscn").write_text('''[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://main.gd" id="1"]
[sub_resource type="BoxMesh" id="Box"]
[node name="Test" type="Node3D"]
script = ExtResource("1")
[node name="Cube" type="MeshInstance3D" parent="."]
mesh = SubResource("Box")
rotation = Vector3(0.4, 0.65, 0.1)
[node name="Camera" type="Camera3D" parent="."]
position = Vector3(0, 0, 2.3)
current = true
[node name="Light" type="DirectionalLight3D" parent="."]
rotation = Vector3(-0.5, -0.6, 0)
light_energy = 2.0
''')
    (project / "main.gd").write_text(f'''extends Node3D
func _ready():
    var probe = FileAccess.open({json.dumps((work / "method.txt").as_posix(), ensure_ascii=False)}, FileAccess.WRITE)
    probe.store_line(RenderingServer.get_current_rendering_method())
    probe.store_line(RenderingServer.get_current_rendering_driver_name())
    probe.close()
func _process(dt):
    $Cube.rotate_y(dt)
''')
    (work / "Script/init.lua").write_text(f'''local D = Dora
local out = {json.dumps(work.as_posix(), ensure_ascii=False)}
local G = D.GodotNode
print("RENDERER START " .. out)
assert(G.renderingMethod == "auto")
G.renderingMethod = "{override}"
assert(G.renderingMethod == "{override}")
local scenario = "{name}"
local game = out .. "/game"
D.thread(function()
local function service(start)
    local reply
    start(function(ok, text)
        assert(ok and text:match('"success"%s*:%s*true'), text)
        reply = text
    end)
    G.renderingMethod = "auto"
    while not reply do D.sleep(0.02) end
    G.renderingMethod = "{override}"
end
if scenario == "check" or scenario == "retained" then
    if scenario == "retained" then G.renderingMethod = "auto" end
    service(function(done)
        G:checkCodeAsync(game, game .. "/main.gd", D.Content:load(game .. "/main.gd"), done)
    end)
end
if scenario == "container" or scenario == "check" then
    service(function(done)
        G:importProjectAsync(scenario == "container" and out or game, done)
    end)
end
assert(D.Director:beginGameCapture())
local g = assert(G(out .. "/game", "", 640, 360, 3))
G.renderingMethod = "auto" -- queued startup must use the original snapshot
g:addTo(D.Director.entry)
local age, phase, done = 0, 0, 0
D.Director.ui:schedule(function(dt)
    if g then
        if g.lastError ~= "" then print(g.lastError) D.App:shutdown() return true end
        if not g.running then return false end
    end
    age = age + math.min(dt, 0.1)
    if phase == done and phase < 2 and age > 0.5 + phase * 0.8 then
        phase = phase + 1
        assert(D.Director:captureGameAsync(out .. "/" .. phase .. ".png", function(ok)
            assert(ok)
            done = done + 1
        end))
    end
    if done == 2 and g then g:removeFromParent() g = nil end
    if done == 2 and age > 2.2 then
        D.Director:endGameCapture()
        -- Windows GUI builds may not inherit a console.
        D.Content:save(out .. "/result.txt", D.Content.appPath)
        D.App:shutdown()
        return true
    end
    return false
end)
end)
''', encoding="utf-8")
    args = [exe, "--asset", work]
    if sys.platform == "win32":
        args.extend(["--renderer", backend])
    with (work / "run.log").open("wb") as log:
        subprocess.run(args, cwd=exe.parent, env={k: v for k, v in os.environ.items()
                       if not k.startswith("DORA_GODOT_")}, stdout=log, stderr=subprocess.STDOUT,
                       check=True, timeout=90)
    app = Path((work / "result.txt").read_text(encoding="utf-8"))
    method, driver = (work / "method.txt").read_text().splitlines()
    assert method == expected and driver.startswith(backend), (method, driver)
    text = "".join(path.read_text(encoding="utf-8", errors="replace")
                   for path in (app / "log.1.txt", app / "log.txt") if path.exists())
    _, marker, text = text.rpartition("RENDERER START " + work.as_posix())
    assert marker, "Missing per-run log marker"
    (work / "engine.log").write_text(text, encoding="utf-8")
    assert not any(int(n) for n in re.findall(r"gpuErrors=(\d+)", text)), text[-2500:]
    assert ("[Renderer] Requested" in text) == (name in ("fallback", "retained") or (gl and name == "container")), text[-2500:]
    if name == "fallback":
        assert "restart Dora" in text
        if sys.platform == "win32":
            assert ("--renderer d3d12" if gl else "--renderer opengl") in text
    a, b = [Image.open(work / f"{i}.png").convert("RGB") for i in (1, 2)]
    assert ImageChops.difference(a, b).getbbox(), "static output"
    print(f"PASS {name}: {project_method} / {override} -> {expected}", flush=True)
