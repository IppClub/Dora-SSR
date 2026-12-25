import re
import unittest
from pathlib import Path
from unittest.mock import patch

from ci_targets import ALL, PLATFORMS, diff, select, targets


class TargetTests(unittest.TestCase):
    def test_fast_suites_do_not_need_platform_builds(self):
        for path in ("Docs/docs/start.md", "Studio/apps/web/src/App.tsx",
                     "Tools/dora-dora/src/App.tsx", "Assets/Script/Dev/WebServer.yue"):
            self.assertEqual(targets(path), set(), path)

    def test_representative_and_shared(self):
        self.assertEqual(targets("Source/Node/Node.cpp"), {"linux-quick"})
        mixed = ["Source/Node/Node.cpp", "Source/Godot/GodotNode.h"]
        self.assertEqual(select("push", paths=mixed), sorted(PLATFORMS))
        self.assertEqual(targets("Source/Node/Node.h"), PLATFORMS)
        self.assertEqual(targets("Source/Godot/GodotRuntimeGL.cpp"), PLATFORMS)
        for path in ("xmake.lua", "Projects/xmake/engine.lua", "unknown/build.json"):
            self.assertEqual(targets(path), ALL, path)

    def test_platforms(self):
        for path, expected in {
            "Projects/macOS/main.mm": {"macos"},
            "Projects/Windows/main.cpp": {"windows"},
            "Projects/Android/settings.gradle": {"android"},
            "Projects/iOS/main.mm": {"ios"},
            "Projects/Web/web-loader.js": {"web"},
            "Source/Godot/GodotRuntimeMetal.mm": {"macos", "ios"},
            "Source/Godot/GodotRuntimeD3D12.cpp": {"windows"},
            "Projects/packaging/appimage/build.sh": {"linux-appimage"},
        }.items():
            self.assertEqual(targets(path), expected, path)

    @patch("subprocess.run")
    @patch("subprocess.check_output", return_value=b"Projects/Windows/a b\0Projects/macOS/a b\0")
    def test_move_between_platforms(self, output, fetch):
        paths = diff("base", "head")
        self.assertIn("--no-renames", output.call_args.args[0])
        for event in ("push", "pull_request"):
            self.assertEqual(select(event, paths=paths), ["macos", "windows"])

    def test_no_base(self):
        self.assertEqual(select("push", paths=diff("0" * 40, "head")), sorted(ALL))

    def test_manual_full_checks(self):
        self.assertEqual(set(select("workflow_dispatch")), ALL | {"full"})

    def test_tag_release_only_requires_packages(self):
        workflows = Path(__file__).resolve().parents[1] / "workflows"
        release = (workflows / "release.yml").read_text()
        jobs = dict(re.findall(r"^  ([\w-]+):\n((?:    .*\n|\n)*)", release.split("\njobs:\n")[1], re.M))
        tag = "github.event_name == 'push' && github.ref_type == 'tag'"
        for name in ("engine-tests", "godot", "ios", "web"):
            self.assertNotIn(name, jobs)
            self.assertNotIn(f"uses: ./.github/workflows/{name}.yml", release)
        publish = jobs["publish"]
        needs = re.search(r"needs: \[(.+)\]", publish).group(1)
        self.assertEqual(set(needs.split(", ")), {"web-assets", "macos", "windows", "android", "linux"})
        self.assertIn(f"if: {tag} && success()", publish)
        self.assertIn("contents: write", publish)
        self.assertEqual(release.count("contents: write"), 1)
        self.assertIn("softprops/action-gh-release", publish)
        self.assertIn("Update Homebrew cask", publish)

    def test_incremental_checks(self):
        workflows = Path(__file__).resolve().parents[1] / "workflows"
        for name, path in (("engine-tests", "Source/**"), ("godot", "Source/Godot/**")):
            source = (workflows / f"{name}.yml").read_text()
            push, pr = source.split("  push:")[1].split("  pull_request:")
            for trigger in (push, pr.split("  workflow_dispatch:")[0]):
                self.assertIn(path, trigger)
                self.assertNotIn("tags:", trigger)
        for event in ("push", "pull_request"):
            self.assertEqual(select(event, ["Projects/iOS/main.mm", "Projects/Web/web-loader.js"]), ["ios", "web"])

    def test_apple_runner_capacity(self):
        workflows = Path(__file__).resolve().parents[1] / "workflows"
        for lane, native, mixed in (("desktop", "macos", "godot"), ("mobile", "ios", "web")):
            matrix = (workflows / f"{native}.yml").read_text()
            self.assertIn("max-parallel: 1", matrix)
            for name in (native, mixed):
                jobs = (workflows / f"{name}.yml").read_text().split("jobs:", 1)[1]
                group = next(line for line in jobs.splitlines() if "group:" in line)
                self.assertIn(f"apple-{lane}", group)
                self.assertIn("github.run_id || github.sha", group)
                if name == mixed:
                    self.assertIn("matrix.os == 'macos-26'", group)
                    self.assertIn(f"'{name}-linux'", group)

    def test_workflow_targets(self):
        workflows = Path(__file__).resolve().parents[1] / "workflows"
        ci = (workflows / "ci.yml").read_text()
        self.assertNotIn("  schedule:", ci)
        self.assertIn("if: github.ref_type != 'tag'", ci)
        self.assertIn("  workflow_dispatch:", ci)
        for name in ALL | {"engine-tests", "studio", "ui", "godot", "webbuilder", "static"}:
            self.assertIn(f"uses: ./.github/workflows/{name}.yml", ci)
            source = (workflows / f"{name}.yml").read_text()
            self.assertIn("  workflow_call:", source)
            self.assertIn("  workflow_dispatch:", source)
        self.assertNotIn("uses: ./.github/workflows/release.yml", ci)
        self.assertIn("verify_only: true", ci)
