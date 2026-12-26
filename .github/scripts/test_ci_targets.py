import json
import subprocess
from textwrap import dedent
import re
import unittest
from pathlib import Path
from unittest.mock import patch

from ci_targets import ALL, PLATFORMS, apple_checks, diff, select, targets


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

    def test_shared_apple_checks(self):
        cases = [
            (["Source/Render/Renderer.cpp"], ["godot", "ios", "macos"]),
            ([".github/scripts/check-ios.sh"], ["ios"]),
            ([".github/scripts/apple-workspace.sh"], ["ios", "macos"]),
            ([".github/workflows/godot.yml"], ["godot"]),
            (["Source/Godot/Windows.cpp"], []),
            (["Projects/Web/web-loader.js"], []),
            (None, ["godot", "ios", "macos"]),
        ]
        for event in ("push", "pull_request"):
            for paths, expected in cases:
                with self.subTest(event=event, paths=paths):
                    self.assertEqual(apple_checks(select(event, paths), paths), expected)
        self.assertEqual(apple_checks(select("workflow_dispatch"), None), [])
        self.assertEqual(apple_checks(ALL, [], "[skip ios]"), ["macos"])
        self.assertEqual(apple_checks(ALL, None, "[skip ci]"), [])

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


class CapacityRecoveryTests(unittest.TestCase):
    def test_only_unassigned_jobs_on_current_revision_are_retried(self):
        workflow = (Path(__file__).resolve().parents[1] / "workflows/retry-capacity.yml").read_text()
        self.assertIn("github.event.workflow_run.run_attempt < 3", workflow)
        self.assertIn("github.event.workflow_run.event == 'push'", workflow)
        self.assertNotIn("actions/checkout", workflow)
        # Exercise the actual shell and jq filters without a token or network.
        script = dedent(workflow.split("        run: |\n", 1)[1])
        fixtures = r"""
        RUN_ID=1 ATTEMPT=1 GITHUB_REPOSITORY=org/repo
        gh() {
          case "$*" in
            *--method*) echo "POST $4" ;;
            *--paginate*) echo "$jobs_json" | jq -r "$5" ;;
            *annotations*) echo "$annotations" | jq -r "$4" ;;
            *branches/main*) echo mainsha ;;
            *) echo "$run_json" ;;
          esac
        }
        """
        job = dict(conclusion="cancelled", runner_name="", steps=[], check_run_url="checks/123")
        run = dict(path=".github/workflows/ci.yml", head_sha="mainsha", head_branch="main",
                   run_attempt=1, status="completed", conclusion="failure")
        reason = "The job was not acquired by Runner of type hosted even after multiple attempts"
        for jobs, source, message, retry in [
            ([job, {"conclusion": "success"}], run, reason, True),
            ([job], dict(run, path=".github/workflows/godot.yml"), reason, True),
            ([job, {"conclusion": "failure"}], run, reason, False),
            ([dict(job, runner_name="allocated")], run, reason, False),
            ([job], run, "Cancelled by user", False),
            ([job], dict(run, head_sha="old"), reason, False),
            ([job], dict(run, run_attempt=2), reason, False),
            ([job], dict(run, path=".github/workflows/release.yml"), reason, False),
        ]:
            with self.subTest(jobs=jobs, source=source, message=message):
                output = subprocess.check_output(["bash", "-c", fixtures + script], text=True, env={
                    "jobs_json": json.dumps({"jobs": jobs}),
                    "annotations": json.dumps([dict(annotation_level="failure", message=message)]),
                    "run_json": json.dumps(source),
                })
                self.assertEqual("POST repos/org/repo/actions/runs/1/rerun-failed-jobs" in output, retry)
