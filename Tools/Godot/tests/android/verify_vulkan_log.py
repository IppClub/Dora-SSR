"""Check one complete Android Dora/Godot Vulkan process log, ending after Stop."""
import argparse
from pathlib import Path
import re


def check(log, minimum):
    def require(condition, reason):
        if not condition:
            raise ValueError(reason)

    require("[Renderer] requested=Vulkan, active=Vulkan" in log, "missing host renderer")
    require(not re.search(r"Fatal signal|VK_ERROR_DEVICE_LOST|\[error\] GodotNode:", log), "rendering failure")
    instances = set()
    trees = set()
    counts = []
    idle = []
    pending = None
    closed = 0
    clean = 0
    readers = 0
    mobile = 0
    for line in log.splitlines():
        if "DORA_GODOT_RENDERER " in line:
            require("active=mobile driver=vulkan" in line, line)
            mobile += 1
        if m := re.search(r"DORA_GODOT_PROJECT_ID instance=(\d+) tree=(\d+)", line):
            instances.add(m[1])
            require(m[2] not in trees, "SceneTree reused")
            trees.add(m[2])
        if m := re.search(r"DORA_GODOT_VK shared_images=(\d+) size=(\d+)x(\d+)", line):
            pending = int(m[1])
            require(2 <= pending <= 4 and min(int(m[2]), int(m[3])) > 0, line)
        if m := re.search(r"DORA_GODOT_VK released=(\d+) frames=(\d+)", line):
            require(pending == int(m[1]) and int(m[2]) > 0, line)
            counts.append(int(m[2]))
            pending = None
        if m := re.search(r"DORA_GODOT_VK idle texture_bytes=(\d+) buffer_bytes=(\d+)", line):
            idle.append(tuple(map(int, m.groups())))
        if "DORA_GODOT_PROJECT_CLEAN" in line:
            require(re.search(r"nodes=0\b", line), line)
            # A cold runtime may clean its bootstrap scene before the first project.
            # Its empty tree cannot satisfy a later unload.
            if trees:
                require(clean < len(counts), "cleanup before shared image release")
                clean += 1
        if "GodotRuntime readers:" in line:
            require("pending=0," in line and "gpuErrors=0" in line, line)
            readers += 1
        if m := re.search(r"GodotRuntime client closed: produced=(\d+), completed=(\d+), gpuErrors=(\d+)", line):
            require(m[1] == m[2] and int(m[3]) == 0, line)
            closed += 1
    require(len(instances) == 1, "expected one retained Godot instance")
    require(pending is None and closed >= minimum, "incomplete project run")
    require(closed == len(trees) == len(counts) == len(idle) == clean == readers == mobile,
            "mismatched project, renderer, release or cleanup counts")
    print(f"{closed} projects, {sum(counts)} published frames, idle texture/buffer bytes {idle}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("log", type=Path)
    parser.add_argument("--minimum", type=int, default=2)
    args = parser.parse_args()
    check(args.log.read_text(encoding="utf-8"), args.minimum)
