"""Run on Windows with an unpacked dual-backend Dora distribution and a new scratch directory."""
from contextlib import closing
import http.client
import json
import os
from pathlib import Path
import shutil
import socket
import sqlite3
import subprocess
import sys
import time
import uuid

dist, work = (Path(p).resolve() for p in sys.argv[1:])
assert sys.platform == "win32" and (dist / "OpenGL/dora_godot.dll").is_file()
assert not (dist / "dora-game-id").exists()
work.mkdir(parents=True)
root = work / "app"
shutil.copytree(dist, root)
game_id = uuid.uuid4().hex
(root / "dora-game-id").write_text(game_id, encoding="ascii")
prefs = Path(os.environ["APPDATA"]) / "IppClub" / ("DoraGame-" + game_id)
prefs.mkdir(parents=True)
legacy = prefs / "renderer.txt"
legacy.write_text("opengl", encoding="ascii")
print("Test settings", prefs, flush=True)


def post(route="engine-settings", **body):
    conn = http.client.HTTPConnection("127.0.0.1", 8866, timeout=5)
    try:
        conn.request("POST", "/" + route, json.dumps(body), {
            "Content-Type": "application/json", "Origin": "http://127.0.0.1:8866",
            "Sec-Fetch-Site": "same-origin"})
        res = conn.getresponse()
        assert res.status == 200, res.read()
        return json.load(res)
    finally:
        conn.close()


def wait_for(check, process):
    for _ in range(200):
        assert process.poll() is None, process.returncode
        try:
            if check():
                return
        except (ConnectionRefusedError, sqlite3.OperationalError):
            pass
        time.sleep(0.15)
    raise TimeoutError(str(check))


def saved():
    with closing(sqlite3.connect((prefs / "dora.db").as_uri() + "?mode=ro", uri=True)) as db:
        return dict(db.execute("SELECT name,value_str FROM Config WHERE name IN "
                               "('windowsRenderer','godotRenderingMethod')"))


project = work / "game"
project.mkdir()
(project / "project.godot").write_text('config_version=5\n[rendering]\nrenderer/rendering_method="mobile"\n')
(project / "test.gd").write_text("extends Node\n")


def launch(name, backend, method, active, new=None, args=()):
    with socket.socket() as sock:
        assert sock.connect_ex(("127.0.0.1", 8866)) != 0, "Close the running Dora editor first"
    with (work / (name + ".log")).open("wb") as log:
        process = subprocess.Popen([root / "Dora.exe", *args], cwd=root, stdout=log,
                                   stderr=subprocess.STDOUT, env={k: v for k, v in os.environ.items()
                                                                if not k.startswith("DORA_GODOT_")})
        try:
            wait_for(lambda: (prefs / "dora.db").exists() and
                     post(action="read", embedded=True).get("window"), process)
            state = post(action="read", embedded=True)["window"]
            print(name, state, flush=True)
            assert state["renderer"] == backend and state["godotRenderingMethod"] == method
            assert state["activeRenderer"].startswith(active)
            assert "renderer" not in post(action="read", embedded=False).get("window", {})
            for action in ("renderer", "godotRenderingMethod"):
                assert not post(action=action, embedded=True, value="invalid")["success"]
                assert not post(action=action, embedded=False, value="auto")["success"]
            wait_for(lambda: saved() == {"windowsRenderer": backend, "godotRenderingMethod": method}, process)
            assert not state.get("activeGodotRenderingMethod")
            check = f'GodotNode\\checkCodeAsync "{project.as_posix()}", "{project.as_posix()}/test.gd", "extends Node", -> nil'
            assert post("command", code=check, log=False)["success"]
            actual = "gl_compatibility" if active == "OpenGL" else "forward_plus" if method == "forward_plus" else "mobile"
            wait_for(lambda: post(action="read", embedded=True)["window"].get("activeGodotRenderingMethod") == actual, process)
            if new:
                backend, method = new
                # Hold a second reader across a write, as a concurrent settings check can do.
                if name == "restart":
                    with closing(sqlite3.connect((prefs / "dora.db").as_uri() + "?mode=ro", uri=True)) as reader:
                        reader.execute("BEGIN")
                        reader.execute("SELECT * FROM Config").fetchall()
                        assert post(action="godotRenderingMethod", value="mobile", embedded=True)["success"]
                        time.sleep(0.1)
                    wait_for(lambda: saved().get("godotRenderingMethod") == "mobile", process)
                for action, value in zip(("renderer", "godotRenderingMethod"), new):
                    assert post(action=action, value=value, embedded=True)["success"]
                wait_for(lambda: saved() == {"windowsRenderer": backend, "godotRenderingMethod": method}, process)
                assert post(action="read", embedded=True)["window"]["activeRenderer"] == state["activeRenderer"]
            assert post(action="read", embedded=True)["window"]["activeGodotRenderingMethod"] == actual
            probe = work / (name + ".txt")
            assert post("command", code=f'Content\\save "{probe.as_posix()}", GodotNode.renderingMethod', log=False)["success"]
            wait_for(probe.is_file, process)
            assert probe.read_text() == method
            assert legacy.read_text() == "opengl"
            # Leave editor mode before shutdown to avoid the interactive quit dialog.
            post("command", code="App.devMode = false\nthread ->\n  sleep 0.2\n  App\\shutdown!", log=False)
            assert process.wait(timeout=20) == 0
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()
            if (prefs / "log.txt").exists():
                shutil.copyfile(prefs / "log.txt", work / (name + "-engine.log"))


launch("migration", "opengl", "auto", "OpenGL", ("d3d12", "forward_plus"))
launch("restart", "d3d12", "forward_plus", "Direct3D 12", ("opengl", "gl_compatibility"))
launch("override", "opengl", "gl_compatibility", "Direct3D 12", args=("--renderer", "d3d12"))
launch("restore", "opengl", "gl_compatibility", "OpenGL")
print("PASS migration, both restart directions, temporary override, Config and GodotNode")
