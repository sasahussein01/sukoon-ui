#!/usr/bin/env python3
"""Tests + generated fixtures for tool/slop_pr_images.py (v32).

Fixtures are generated with slop_checker.write_png, never
committed binaries: calm screen, small repaint, slop-ified
screen, added / removed / unchanged screenshots. Publishing is
exercised for real against a local bare git remote (orphan
branch, force-push, SHA URLs) and with a fake runner for token
redaction — never against GitHub. Stdlib only.
Run: python3 tool/test_slop_pr_images.py
"""
import colorsys
import hashlib
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_diff as sd  # noqa: E402
import slop_pr_images as spi  # noqa: E402

W, H = 240, 360
REPO = "sasahussein01/sukoon-ui"
SECRET = "ghp_TESTSECRET_do_not_leak_0123456789"


def calm_pixel(x, y):
    if 20 <= x < 90 and 20 <= y < 44:
        return (0x3E, 0x5C, 0x48)          # sage accent
    if 100 <= x < 108 and 24 <= y < 32:
        return (0xC9, 0xA8, 0x6A)          # gold seed (tiny)
    if y % 28 < 6 and 20 <= x < 200 and y > 70:
        return (0x15, 0x23, 0x1A)          # ink ledger lines
    return (0xF3, 0xEF, 0xE3)              # cream whitespace


def small_change_pixel(x, y):
    if 20 <= x < 60 and 300 <= y < 324:
        return (0x3E, 0x5C, 0x48)
    return calm_pixel(x, y)


def slop_pixel(x, y):
    t = (x + y) / 480.0
    r, g, b = colorsys.hsv_to_rgb(0.72 - 0.18 * t, 0.85, 0.95)
    if (x // 24 + y // 24) % 3 == 0 and x % 24 < 14 and y % 24 < 14:
        hue = ((x // 24) * 7 + (y // 24) * 3) % 12 / 12.0
        r, g, b = colorsys.hsv_to_rgb(hue, 0.95, 1.0)
    return (int(r * 255), int(g * 255), int(b * 255))


class SlopPrImages(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp(prefix="slop-pr-images-")
        self.before = os.path.join(self.root, "before")
        self.after = os.path.join(self.root, "after")
        self.out = os.path.join(self.root, "out")
        os.makedirs(self.before)
        os.makedirs(self.after)

    def tearDown(self):
        shutil.rmtree(self.root, ignore_errors=True)

    def write(self, directory, name, pixel_fn):
        path = os.path.join(directory, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        return sc.write_png(path, W, H, pixel_fn)

    def plan(self, **kwargs):
        kwargs.setdefault("now", "2026-12-26T00:00:00+00:00")
        return spi.build_plan(self.before, self.after, 42, REPO,
                              out_dir=self.out, **kwargs)

    def entry(self, manifest, name):
        return next(f for f in manifest["files"] if f["file"] == name)

    # ---------------------------------------------------------- naming / URLs

    def test_branch_and_raw_urls(self):
        self.assertEqual(spi.branch_name(42), "slop-images/pr-42")
        # Slash branch must be spelled refs/heads/... (unambiguous).
        self.assertEqual(
            spi.raw_url(REPO, "slop-images/pr-42",
                        "pr-42/diff/home.diff.png"),
            "https://raw.githubusercontent.com/sasahussein01/"
            "sukoon-ui/refs/heads/slop-images/pr-42/"
            "pr-42/diff/home.diff.png")
        sha = "a" * 40
        self.assertEqual(
            spi.raw_url(REPO, sha, "pr-42/before/my screen.png"),
            f"https://raw.githubusercontent.com/{REPO}/{sha}/"
            "pr-42/before/my%20screen.png")

    def test_validation_rejects_trickery(self):
        for bad in ("", "owner", "owner/name/extra", "../name",
                    "owner/na me", "owner/name.git", "https://x/y"):
            with self.assertRaises(ValueError, msg=bad):
                spi.validate_repo_slug(bad)
        with self.assertRaises(ValueError):
            spi.validate_pr_number(0)
        self.assertEqual(spi.validate_pr_number(0, allow_zero=True), 0)
        with self.assertRaises(ValueError):
            spi.raw_url(REPO, "main", "../escape.png")
        with self.assertRaises(ValueError):
            spi.branch_name(1, prefix="../evil")

    # ---------------------------------------------------------- plan / staging

    def test_plan_stages_before_after_diff_and_manifest(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", small_change_pixel)
        self.write(self.before, "same.png", calm_pixel)
        self.write(self.after, "same.png", calm_pixel)
        manifest = self.plan()
        self.assertEqual(manifest["branch"], "slop-images/pr-42")
        self.assertFalse(manifest["published"])
        self.assertIsNone(manifest["commit_sha"])
        self.assertTrue(manifest["summary"]["gate_passed"])
        home = self.entry(manifest, "home.png")
        self.assertEqual(home["verdict"], "ok")
        self.assertEqual(manifest["image_count"], 3)
        for kind, branch_path in (
                ("before", "pr-42/before/home.png"),
                ("after", "pr-42/after/home.png"),
                ("diff", "pr-42/diff/home.diff.png")):
            image = home["images"][kind]
            self.assertEqual(image["branch_path"], branch_path)
            self.assertTrue(os.path.isfile(image["local_path"]))
            self.assertIn("/refs/heads/slop-images/pr-42/", image["raw_url"])
            with open(image["local_path"], "rb") as fh:
                self.assertEqual(
                    image["sha256"],
                    hashlib.sha256(fh.read()).hexdigest())
            self.assertEqual(image["bytes"],
                             os.path.getsize(image["local_path"]))
        # Diff PNG is a real decodable overlay at screenshot size.
        w, h, _ = sc.read_png(home["images"]["diff"]["local_path"])
        self.assertEqual((w, h), (W, H))
        # Unchanged pair counted, not staged (branch weight).
        same = self.entry(manifest, "same.png")
        self.assertEqual(same["verdict"], "unchanged")
        self.assertEqual(same["images"],
                         {"before": None, "after": None, "diff": None})
        # Scores carried for both sides.
        self.assertTrue(home["scores"]["before"]["passed"])
        self.assertIn("mean_saturation", home["scores"]["after"])
        # Branch tree: README + branch manifest + marker.
        publish_dir = manifest["publish_dir"]
        for rel in ("README.md", "pr-42/manifest.json",
                    spi.GENERATED_MARKER):
            self.assertTrue(os.path.isfile(os.path.join(publish_dir, rel)),
                            rel)
        with open(os.path.join(publish_dir, "pr-42/manifest.json"),
                  encoding="utf-8") as fh:
            self.assertEqual(json.load(fh)["pr_number"], 42)
        # Publish plan preview names the token env, never a value.
        preview = "\n".join(manifest["publish_plan"]["commands_preview"])
        self.assertIn("HEAD:refs/heads/slop-images/pr-42", preview)
        self.assertNotIn(SECRET, json.dumps(manifest))

    def test_plan_added_removed_and_include_unchanged(self):
        self.write(self.before, "gone.png", calm_pixel)
        self.write(self.after, "fresh.png", calm_pixel)
        self.write(self.before, "same.png", calm_pixel)
        self.write(self.after, "same.png", calm_pixel)
        manifest = self.plan(allow_removed=True, include_unchanged=True)
        fresh, gone = (self.entry(manifest, "fresh.png"),
                       self.entry(manifest, "gone.png"))
        self.assertEqual(fresh["verdict"], "added")
        self.assertIsNone(fresh["images"]["before"])
        self.assertIsNotNone(fresh["images"]["after"])
        self.assertIsNotNone(fresh["images"]["diff"])
        self.assertEqual(gone["verdict"], "removed")
        self.assertIsNotNone(gone["images"]["before"])
        self.assertIsNone(gone["images"]["after"])
        self.assertIsNotNone(gone["images"]["diff"])
        same = self.entry(manifest, "same.png")
        self.assertIsNotNone(same["images"]["diff"])

    def test_plan_refuses_foreign_publish_dir_and_nested_out(self):
        self.write(self.after, "home.png", calm_pixel)
        foreign = os.path.join(self.out, "publish")
        os.makedirs(foreign)
        with open(os.path.join(foreign, "keep.txt"), "w") as fh:
            fh.write("mine")
        with self.assertRaises(ValueError):
            self.plan()
        self.assertTrue(os.path.isfile(os.path.join(foreign, "keep.txt")))
        with self.assertRaises(ValueError):
            spi.build_plan(self.before, self.after, 1, REPO,
                           out_dir=os.path.join(self.after, "out"))

    # ---------------------------------------------------------- comment

    def test_comment_embeds_table_scores_and_marker(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", slop_pixel)   # new slop
        manifest = self.plan()
        md = spi.render_comment(manifest, run_url="https://ci.example/1")
        self.assertTrue(md.startswith(sd.PR_COMMENT_MARKER))
        self.assertIn("Gate: **FAIL**", md)
        self.assertIn("| file | before | after | diff (shaded) |", md)
        home = self.entry(manifest, "home.png")
        for kind in ("before", "after", "diff"):
            self.assertIn(f'<img src="{home["images"][kind]["raw_url"]}"',
                          md)
            self.assertIn(f'alt="{kind} home.png"', md)
        self.assertIn("### Scores (slop_checker heuristics", md)
        self.assertIn("saturation", md)
        self.assertIn("### New slop (fails the gate)", md)
        self.assertIn("Dry-run preview — images not published yet", md)
        self.assertIn("https://ci.example/1", md)
        self.assertLess(len(md), spi.PR_COMMENT_MAX_CHARS)
        # After publish: SHA URLs, no dry-run warning.
        spi.apply_published_ref(manifest, "b" * 40)
        md = spi.render_comment(manifest)
        self.assertNotIn("Dry-run preview", md)
        self.assertIn(f"/{REPO}/{'b' * 40}/pr-42/diff/home.diff.png", md)
        self.assertIn("immutable SHA URLs", md)

    def test_comment_missing_baseline_is_honest(self):
        self.write(self.after, "fresh.png", calm_pixel)
        manifest = spi.build_plan(
            os.path.join(self.root, "missing"), self.after, 7, REPO,
            out_dir=self.out, baseline_missing=True)
        md = spi.render_comment(manifest)
        self.assertIn("No baseline screenshots on the base branch", md)
        self.assertIn("before", md)
        self.assertIsNone(self.entry(manifest, "fresh.png")
                          ["images"]["before"])

    # ---------------------------------------------------------- CLI dry-run

    def run_cli(self, argv, env=None):
        out, err = io.StringIO(), io.StringIO()
        with mock.patch.dict(os.environ, env or {}, clear=False):
            with redirect_stdout(out), redirect_stderr(err):
                code = spi.main(argv)
        return code, out.getvalue(), err.getvalue()

    def test_cli_dry_run_never_pushes_and_leaks_no_token(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", small_change_pixel)
        code, out, _ = self.run_cli(
            [self.before, self.after, "--pr", "42", "--repo", REPO,
             "--out-dir", self.out, "--dry-run"],
            env={spi.DEFAULT_TOKEN_ENV: SECRET})
        self.assertEqual(code, 0)
        self.assertIn("dry-run:", out)
        self.assertIn("nothing pushed", out)
        self.assertNotIn(SECRET, out)
        with open(os.path.join(self.out, "manifest.json"),
                  encoding="utf-8") as fh:
            manifest_text = fh.read()
        with open(os.path.join(self.out, "comment.md"),
                  encoding="utf-8") as fh:
            comment = fh.read()
        self.assertNotIn(SECRET, manifest_text + comment)
        self.assertFalse(json.loads(manifest_text)["published"])
        self.assertTrue(comment.startswith(sd.PR_COMMENT_MARKER))

    def test_cli_new_slop_exit_1_but_evidence_written(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", slop_pixel)
        code, out, _ = self.run_cli(
            [self.before, self.after, "--pr", "42", "--repo", REPO,
             "--out-dir", self.out])
        self.assertEqual(code, 1)
        self.assertIn("RESULT: FAIL", out)
        self.assertTrue(os.path.isfile(os.path.join(self.out, "comment.md")))

    def test_cli_bad_input_exit_2(self):
        self.write(self.after, "home.png", calm_pixel)
        for argv in (
                [self.before, self.after, "--pr", "42",
                 "--repo", "not-a-slug", "--out-dir", self.out],
                [self.before, self.after, "--pr", "0", "--repo", REPO,
                 "--out-dir", self.out, "--publish"],
                [os.path.join(self.root, "nope"), self.after,
                 "--pr", "42", "--repo", REPO, "--out-dir", self.out]):
            code, _, err = self.run_cli(argv)
            self.assertEqual(code, 2, argv)
            self.assertIn("error:", err)
        code, out, _ = self.run_cli(
            [os.path.join(self.root, "nope"), self.after, "--pr", "42",
             "--repo", REPO, "--out-dir", self.out,
             "--allow-missing-before"])
        self.assertEqual(code, 0)  # calm screen judged as added

    def test_cli_publish_without_token_exit_3(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", small_change_pixel)
        env = {spi.DEFAULT_TOKEN_ENV: ""}
        code, _, err = self.run_cli(
            [self.before, self.after, "--pr", "42", "--repo", REPO,
             "--out-dir", self.out, "--publish"], env=env)
        self.assertEqual(code, 3)
        self.assertIn(spi.DEFAULT_TOKEN_ENV, err)
        self.assertIn("do", err)  # do-not-post guidance present

    # ---------------------------------------------------------- publish

    def test_publish_token_only_via_env_and_errors_redacted(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", small_change_pixel)
        manifest = self.plan()
        calls = []

        def fake_runner(argv, cwd, env):
            calls.append((list(argv), dict(env)))
            if argv[1] == "rev-parse":
                return subprocess.CompletedProcess(argv, 0, "c" * 40, "")
            if argv[1] == "push":
                # Simulate git echoing the secret back at us.
                return subprocess.CompletedProcess(
                    argv, 1, "", f"auth failed for {SECRET}")
            return subprocess.CompletedProcess(argv, 0, "", "")

        with self.assertRaises(spi.PublishError) as ctx:
            spi.publish(manifest, runner=fake_runner,
                        environ={spi.DEFAULT_TOKEN_ENV: SECRET})
        self.assertNotIn(SECRET, str(ctx.exception))
        self.assertIn("***", str(ctx.exception))
        for argv, env in calls:
            self.assertNotIn(SECRET, " ".join(argv))
        push_env = calls[-1][1]
        self.assertIn("GIT_CONFIG_VALUE_0", push_env)
        self.assertNotIn(SECRET, push_env["GIT_CONFIG_VALUE_0"])

    @unittest.skipUnless(shutil.which("git"), "git not available")
    def test_publish_to_local_bare_remote_orphan_force(self):
        self.write(self.before, "home.png", calm_pixel)
        self.write(self.after, "home.png", small_change_pixel)
        bare = os.path.join(self.root, "remote.git")
        subprocess.run(["git", "init", "-q", "--bare", bare], check=True)

        def git(*args):
            return subprocess.run(["git", "-C", bare, *args], check=True,
                                  capture_output=True, text=True).stdout

        for attempt in (1, 2):  # second run force-pushes, still 1 commit
            code, out, _ = self.run_cli(
                [self.before, self.after, "--pr", "42", "--repo", REPO,
                 "--out-dir", self.out, "--publish",
                 "--remote-url", bare],
                env={spi.DEFAULT_TOKEN_ENV: SECRET})
            self.assertEqual(code, 0, out)
            self.assertIn("published 3 image(s) to orphan branch "
                          "slop-images/pr-42", out)
            self.assertNotIn(SECRET, out)
            self.assertEqual(
                git("rev-list", "--count",
                    "slop-images/pr-42").strip(), "1")
            commit = git("cat-file", "-p", "slop-images/pr-42^{commit}")
            self.assertNotIn("\nparent ", commit)  # orphan: no parent
            tree = git("ls-tree", "-r", "--name-only",
                       "slop-images/pr-42")
            for rel in ("README.md", "pr-42/manifest.json",
                        "pr-42/before/home.png", "pr-42/after/home.png",
                        "pr-42/diff/home.diff.png"):
                self.assertIn(rel, tree)
            with open(os.path.join(self.out, "manifest.json"),
                      encoding="utf-8") as fh:
                manifest = json.load(fh)
            self.assertTrue(manifest["published"])
            sha = git("rev-parse", "slop-images/pr-42").strip()
            self.assertEqual(manifest["commit_sha"], sha)
            self.assertIn(f"/{REPO}/{sha}/pr-42/diff/home.diff.png",
                          self.entry(manifest, "home.png")
                          ["images"]["diff"]["raw_url"])
            with open(os.path.join(self.out, "comment.md"),
                      encoding="utf-8") as fh:
                comment = fh.read()
            self.assertIn(sha, comment)
            self.assertNotIn(SECRET, comment)


if __name__ == "__main__":
    unittest.main(verbosity=2)
