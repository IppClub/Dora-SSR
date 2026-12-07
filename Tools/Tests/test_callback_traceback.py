#!/usr/bin/env python3
"""Exercise native callback tracebacks. Requires a matching Dora compiler service."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import uuid

ROOT = Path(__file__).resolve().parents[2]
TS_CALLBACK = '''import { Director, Node } from "Dora";
const node = Node();
Director.entry.addChild(node);
let frames = 0;
node.schedule(() => {
    frames += 1;
    if (frames === 10) {
        error("TRACEBACK_TS_CALLBACK");
    }
    return false;
});
'''
TS_SYNC = '''export function fail() {
    error("TRACEBACK_TS_SYNC");
}
'''
LUA = r'''
local D = Dora
local root = D.Content.assetPath
local config = require("json").decode(D.Content:load(root .. "/config.json"))
D.Content.searchPaths = {config.assets .. "/Script/Lib", config.project}
local messages = {}
local debugTable, traceback = debug, debug.traceback
local listener = D.Node()
D.Director.entry:addChild(listener)
listener:gslot("ScriptError", function(message)
    messages[#messages + 1] = message
    rawset(_G, "debug", debugTable)
    debug.traceback = traceback
end)
local function schedule(callback)
    local node = D.Node()
    D.Director.entry:addChild(node)
    node:schedule(callback)
end
local function fail(message)
    schedule(function() error(message) end)
end
local sync = require(config.project .. "/sync-error").fail
local ok, syncTrace = xpcall(sync, function(err) return debug.traceback(err, 2) end)
assert(not ok)
require(config.project .. "/async-error")
local frame = 0
D.Director.systemScheduler:schedule(function()
    frame = frame + 1
    if frame == 30 then
        schedule(coroutine.create(sync))
    elseif frame == 60 then
        schedule(require(config.project .. "/lua-error"))
    elseif frame == 90 then
        fail(setmetatable({}, {__tostring = function() return "TRACEBACK_OBJECT" end}))
    elseif frame == 120 then
        fail(setmetatable({}, {__tostring = function() error("broken tostring") end}))
    elseif frame == 150 then
        debug.traceback = function() error("broken mapper") end
        fail("TRACEBACK_MAPPER_FAILURE")
    elseif frame == 180 then
        rawset(_G, "debug", nil)
        fail("TRACEBACK_DEBUG_MISSING")
    elseif frame == 210 then
        debug.traceback = function() return {} end
        fail("TRACEBACK_MAPPER_NON_STRING")
    elseif frame == 240 then
        D.Content:save(root .. "/result.json", require("json").encode({
            sync = syncTrace, messages = messages,
        }))
        D.App.devMode = false
        D.App:shutdown()
        return true
    end
    return false
end)
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("executable", type=Path)
    parser.add_argument("--assets", type=Path, default=ROOT / "Assets")
    parser.add_argument("--port", default="8866")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    executable = args.executable.resolve()
    assets = args.assets.resolve()
    env = {k: v for k, v in os.environ.items() if k.lower() not in {
        "http_proxy", "https_proxy", "all_proxy", "no_proxy"}}
    directory = args.output or Path(tempfile.mkdtemp(prefix="dora-callback-trace-"))
    directory.mkdir(parents=True, exist_ok=True)
    # Keep modules outside the asset root, with a path exceeding Lua's short_src limit.
    project = directory / "external-typescript-project-with-a-long-source-path"
    project.mkdir()
    (project / "async-error.ts").write_text(TS_CALLBACK, encoding="utf-8")
    (project / "sync-error.ts").write_text(TS_SYNC, encoding="utf-8")
    (project / "init.ts").write_text("export {};\n", encoding="utf-8")
    command = [str(executable), "--asset", str(assets), "cli", "build", "--lang", "ts",
               "-p", str(project), "--port", args.port, "--timeout", "90", "--json"]
    build = subprocess.run(command, env=env, capture_output=True, text=True, timeout=100)
    (directory / "build.stdout.json").write_text(build.stdout, encoding="utf-8")
    assert build.returncode == 0, (build.returncode, build.stdout, build.stderr)
    assert json.loads(build.stdout)["success"], build.stdout
    for name in ("async-error", "sync-error"):
        assert (project / f"{name}.lua").is_file(), name
    (project / "lua-error.lua").write_text(
        'return function()\n    error("TRACEBACK_LUA_CALLBACK")\nend\n', encoding="utf-8")
    runtime = directory / "runtime"
    (runtime / "Script").mkdir(parents=True)
    (runtime / "Script/init.lua").write_text(LUA, encoding="utf-8")
    (runtime / "config.json").write_text(json.dumps({
        "assets": assets.as_posix(), "project": project.resolve().as_posix(),
    }), encoding="utf-8")
    # An exported-game ID gives this instance its own lock and writable directory.
    if os.name == "nt":
        runtime_executable = runtime / executable.name
        shutil.copy2(executable, runtime_executable)
        for dll in executable.parent.glob("*.dll"):
            shutil.copy2(dll, runtime / dll.name)
        (runtime / "dora-game-id").write_text(uuid.uuid4().hex, encoding="ascii")
    else:
        runtime_executable = executable
    with (directory / "engine.log").open("w", encoding="utf-8") as log:
        subprocess.run([str(runtime_executable), "--asset", str(runtime)], env=env,
                       cwd=runtime, stdout=log, stderr=log, timeout=45, check=True)
    result_path = runtime / "result.json"
    assert result_path.is_file(), (directory / "engine.log").read_text(encoding="utf-8")[-6000:]
    result = json.loads(result_path.read_text(encoding="utf-8"))
    messages = result["messages"]
    assert len(messages) == 8, messages
    assert re.search(r"sync-error\.ts['\"]?:2\b", result["sync"]), result["sync"]
    for token, position in (("TRACEBACK_TS_CALLBACK", r"async-error\.ts['\"]?:8\b"),
                            ("TRACEBACK_TS_SYNC", r"sync-error\.ts['\"]?:2\b"),
                            ("TRACEBACK_LUA_CALLBACK", r"lua-error.*:2\b")):
        message = next(m for m in messages if token in m)
        assert re.search(position, message), message
    for token in ("TRACEBACK_OBJECT", "Lua error (message formatting failed)",
                  "TRACEBACK_MAPPER_FAILURE", "TRACEBACK_DEBUG_MISSING",
                  "TRACEBACK_MAPPER_NON_STRING"):
        assert any(token in m for m in messages), (token, messages)
    log = (directory / "engine.log").read_text(encoding="utf-8")
    for message in messages:
        assert message.strip() in log, message
    print(f"PASS: TS/Lua callback positions, coroutine errors and formatter fallbacks; {directory}")


if __name__ == "__main__":
    main()
