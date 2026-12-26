#!/usr/bin/env python3
"""Tests + generated fixtures for tool/slop_diff.py (v31).

Fixtures are generated with slop_checker.write_png, never committed
binaries: a calm solid screen (one sage accent, whitespace, ink
ledger lines), the same screen with a small repaint, a slop-ified
version (purple gradient + multi-hue confetti), plus added /
removed / resized screenshots. v31 adds shaded diff-image and
PR-comment coverage (sage/red overlay + side-by-side, artifact
references vs embedded images, baseline-known vs new slop,
missing-baseline honesty). Stdlib only.
Run: python3 tool/test_slop_diff.py
"""
import colorsys
import io
import json
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_diff as sd  # noqa: E402

W, H = 240, 360


def calm_pixel(x, y):
    if 20 <= x < 90 and 20 <= y < 44:
        return (0x3E, 0x5C, 0x48)          # sage accent
    if 100 <= x < 108 and 24 <= y < 32:
        return (0xC9, 0xA8, 0x6A)          # gold seed (tiny)
    if y % 28 < 6 and 20 <= x < 200 and y > 70:
        return (0x15, 0x23, 0x1A)          # ink ledger lines
    return (0xF3, 0xEF, 0xE3)              # cream whitespace


def small_change_pixel(x, y):
    # One ledger line moves / repaints: ~1-2% of pixels change,
    # palette and calmness unchanged.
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


class SlopDiff(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp(prefix="slop-diff-")
        self.base = os.path.join(self.root, "baseline")
        self.cur = os.path.join(self.root, "current")
        os.makedirs(self.base)
        os.makedirs(self.cur)

    def write(self, directory, name, pixel_fn, w=W, h=H):
        path = os.path.join(directory, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        return sc.write_png(path, w, h, pixel_fn)

    def record(self, records, name):
        return next(r for r in records if r["file"] == name)

    def test_identical_pair_is_unchanged_and_passes(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", calm_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        r = self.record(records, "home.png")
        self.assertEqual(r["verdict"], "unchanged")
        self.assertEqual(r["changed_pixel_ratio"], 0.0)
        self.assertEqual(r["mean_color_shift"], 0.0)
        self.assertEqual(r["saturation_shift"], 0.0)
        self.assertTrue(summary["gate_passed"])

    def test_small_change_is_ok_with_measured_ratio(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", small_change_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        r = self.record(records, "home.png")
        self.assertEqual(r["verdict"], "ok")
        self.assertGreater(r["changed_pixel_ratio"], 0.0)
        self.assertLessEqual(r["changed_pixel_ratio"],
                             sd.SMALL_CHANGE_RATIO)
        self.assertGreater(r["mean_color_shift"], 0.0)
        self.assertLess(abs(r["saturation_shift"]), 0.05)
        self.assertTrue(summary["gate_passed"])

    def test_slop_ified_pair_is_new_slop_and_fails(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", slop_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        r = self.record(records, "home.png")
        self.assertEqual(r["verdict"], "new-slop")
        self.assertGreater(r["changed_pixel_ratio"], 0.5)
        self.assertGreater(r["saturation_shift"], sd.SATURATION_JUMP)
        self.assertTrue(r["reasons"])
        self.assertFalse(summary["gate_passed"])
        self.assertEqual(summary["failing"], ["home.png"])

    def test_legacy_staying_legacy_is_not_new_slop(self):
        # Same slop both sides (numbers may be identical here; the
        # category logic is what matters): not a regression.
        self.write(self.base, "old.png", slop_pixel)
        self.write(self.cur, "old.png", slop_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        self.assertEqual(self.record(records, "old.png")["verdict"],
                         "unchanged")
        self.assertTrue(summary["gate_passed"])

    def test_added_clean_passes_added_slop_fails(self):
        self.write(self.cur, "new-calm.png", calm_pixel)
        self.write(self.cur, "new-slop.png", slop_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        self.assertEqual(self.record(records, "new-calm.png")["verdict"],
                         "added")
        self.assertEqual(self.record(records, "new-slop.png")["verdict"],
                         "added-slop")
        self.assertFalse(summary["gate_passed"])

    def test_removed_fails_unless_allowed(self):
        self.write(self.base, "gone.png", calm_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        self.assertEqual(self.record(records, "gone.png")["verdict"],
                         "removed")
        self.assertFalse(summary["gate_passed"])
        _records, summary = sd.compare_dirs(
            self.base, self.cur, allow_removed=True)
        self.assertTrue(summary["gate_passed"])

    def test_dimension_change_counts_non_overlap(self):
        self.write(self.base, "home.png", calm_pixel, w=240, h=360)
        self.write(self.cur, "home.png", calm_pixel, w=240, h=300)
        records, _summary = sd.compare_dirs(self.base, self.cur)
        r = self.record(records, "home.png")
        self.assertTrue(r["dimension_changed"])
        self.assertEqual(r["baseline_size"], [240, 360])
        self.assertEqual(r["current_size"], [240, 300])
        # 60 of 360 rows are non-overlap: at least 1/6 changed.
        self.assertGreaterEqual(r["changed_pixel_ratio"], 60 / 360 - 0.01)

    def test_nested_paths_match_by_relative_name(self):
        self.write(self.base, "v30/home.png", calm_pixel)
        self.write(self.cur, "v30/home.png", calm_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        self.assertEqual([r["file"] for r in records], ["v30/home.png"])
        self.assertTrue(summary["gate_passed"])

    def test_cli_exit_codes_and_json(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", calm_pixel)
        out = io.StringIO()
        with redirect_stdout(out):
            code = sd.main([self.base, self.cur, "--json"])
        self.assertEqual(code, 0)
        payload = json.loads(out.getvalue())
        self.assertTrue(payload["summary"]["gate_passed"])
        self.assertEqual(payload["results"][0]["verdict"], "unchanged")

        self.write(self.cur, "home.png", slop_pixel)
        out = io.StringIO()
        with redirect_stdout(out):
            code = sd.main([self.base, self.cur])
        self.assertEqual(code, 1)
        self.assertIn("[new-slop] home.png", out.getvalue())
        self.assertIn("RESULT: FAIL", out.getvalue())

        self.assertEqual(sd.main(["/no/such/dir", self.cur]), 2)

    def test_markdown_report_names_failing_file(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", slop_pixel)
        records, summary = sd.compare_dirs(self.base, self.cur)
        md = sd.markdown_report(records, summary)
        self.assertIn("Gate: **FAIL**", md)
        self.assertIn("`home.png`", md)
        self.assertIn("new-slop", md)


class SlopDiffImages(unittest.TestCase):
    """Shaded diff PNGs: read back and check actual pixels."""

    def setUp(self):
        self.root = tempfile.mkdtemp(prefix="slop-diff-img-")
        self.base = os.path.join(self.root, "baseline")
        self.cur = os.path.join(self.root, "current")
        self.out = os.path.join(self.root, "diffs")
        os.makedirs(self.base)
        os.makedirs(self.cur)

    def write(self, directory, name, pixel_fn, w=120, h=160):
        path = os.path.join(directory, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        return sc.write_png(path, w, h, pixel_fn)

    def test_overlay_shades_changed_sage_and_dims_unchanged(self):
        base = self.write(self.base, "home.png", calm_pixel, w=W, h=H)
        cur = self.write(self.cur, "home.png", small_change_pixel,
                         w=W, h=H)
        out = os.path.join(self.out, "home.diff.png")
        meta = sd.write_diff_image(base, cur, out, verdict="ok",
                                   mode="overlay")
        self.assertEqual((meta["width"], meta["height"]), (W, H))
        self.assertGreater(meta["changed_pixels"], 0)
        w, _h, pixels = sc.read_png(out)
        changed = pixels[310 * w + 40]  # repainted sage block
        self.assertGreater(changed[1], changed[0])  # sage, not red
        unchanged = pixels[350 * w + 230]  # cream corner
        self.assertEqual(unchanged[0], unchanged[1])  # desaturated
        self.assertEqual(unchanged[1], unchanged[2])

    def test_overlay_changed_pixel_is_sage_not_red_when_clean(self):
        base = self.write(self.base, "a.png",
                          lambda x, y: (243, 239, 227))
        cur = self.write(self.cur, "a.png",
                         lambda x, y: (62, 92, 72) if x < 40
                         else (243, 239, 227))
        out = os.path.join(self.out, "a.diff.png")
        sd.write_diff_image(base, cur, out, verdict="ok", mode="overlay")
        w, _h, pixels = sc.read_png(out)
        changed = pixels[10 * w + 10]
        self.assertGreater(changed[1], changed[0])  # sage: green-led
        self.assertGreater(changed[1], changed[2])

    def test_new_slop_verdict_shades_changed_red(self):
        base = self.write(self.base, "a.png",
                          lambda x, y: (243, 239, 227))
        cur = self.write(self.cur, "a.png",
                         lambda x, y: (62, 92, 72) if x < 40
                         else (243, 239, 227))
        out = os.path.join(self.out, "a.diff.png")
        sd.write_diff_image(base, cur, out, verdict="new-slop",
                            mode="overlay")
        w, _h, pixels = sc.read_png(out)
        changed = pixels[10 * w + 10]
        self.assertGreater(changed[0], changed[1])  # red-led
        self.assertGreater(changed[0], changed[2])

    def test_side_by_side_layout_and_gutter(self):
        base = self.write(self.base, "a.png", calm_pixel)
        cur = self.write(self.cur, "a.png", calm_pixel)
        out = os.path.join(self.out, "a.diff.png")
        meta = sd.write_diff_image(base, cur, out, verdict="unchanged",
                                   mode="side-by-side")
        self.assertEqual(meta["width"], 120 + 8 + 120)
        self.assertEqual(meta["changed_pixels"], 0)
        w, _h, pixels = sc.read_png(out)
        self.assertEqual(pixels[5 * w + 121], sd.DIFF_GUTTER)
        # Left panel is the untouched baseline (sage accent block).
        self.assertEqual(pixels[30 * w + 30], (0x3E, 0x5C, 0x48))
        # Right panel is dimmed/desaturated.
        right = pixels[30 * w + 128 + 30]
        self.assertEqual(right[0], right[1])

    def test_dimension_change_added_sage_removed_red_hatch(self):
        base = self.write(self.base, "a.png",
                          lambda x, y: (243, 239, 227), w=100, h=100)
        cur = self.write(self.cur, "a.png",
                         lambda x, y: (243, 239, 227), w=100, h=140)
        out = os.path.join(self.out, "a.diff.png")
        meta = sd.write_diff_image(base, cur, out, verdict="ok",
                                   mode="overlay")
        self.assertEqual((meta["width"], meta["height"]), (100, 140))
        self.assertEqual(meta["changed_pixels"], 100 * 40)
        w, _h, pixels = sc.read_png(out)
        added = pixels[120 * w + 50]  # only in current: sage tint
        self.assertGreater(added[1], added[0])
        # Reverse: only in baseline -> red tint.
        meta = sd.write_diff_image(cur, base, out, verdict="ok",
                                   mode="overlay")
        w, _h, pixels = sc.read_png(out)
        removed = pixels[120 * w + 50]
        self.assertGreater(removed[0], removed[1])

    def test_max_width_downscales_preview(self):
        base = self.write(self.base, "a.png", calm_pixel, w=400, h=200)
        cur = self.write(self.cur, "a.png", calm_pixel, w=400, h=200)
        out = os.path.join(self.out, "a.diff.png")
        meta = sd.write_diff_image(base, cur, out, mode="overlay",
                                   max_width=100)
        self.assertLessEqual(meta["width"], 100)
        self.assertEqual(meta["scale_step"], 4)
        with self.assertRaises(ValueError):
            sd.write_diff_image(base, cur, out, mode="triptych")
        with self.assertRaises(ValueError):
            sd.write_diff_image(base, cur, out, max_width=0)

    def test_generate_diff_images_skips_unchanged_and_covers_all(self):
        self.write(self.base, "same.png", calm_pixel, w=W, h=H)
        self.write(self.cur, "same.png", calm_pixel, w=W, h=H)
        self.write(self.base, "sub/home.png", calm_pixel, w=W, h=H)
        self.write(self.cur, "sub/home.png", small_change_pixel, w=W, h=H)
        self.write(self.cur, "new.png", calm_pixel, w=W, h=H)
        self.write(self.base, "gone.png", calm_pixel, w=W, h=H)
        records, _summary = sd.compare_dirs(self.base, self.cur)
        entries = sd.generate_diff_images(records, self.base, self.cur,
                                          self.out)
        by_file = {e["file"]: e for e in entries}
        self.assertNotIn("same.png", by_file)  # unchanged: skipped
        self.assertEqual(by_file["sub/home.png"]["diff_image"],
                         "sub/home.diff.png")
        self.assertTrue(os.path.isfile(
            os.path.join(self.out, "sub", "home.diff.png")))
        self.assertIn("new.png", by_file)      # added: sage preview
        self.assertIn("gone.png", by_file)     # removed: red preview
        rec = next(r for r in records if r["file"] == "sub/home.png")
        self.assertEqual(rec["diff_image"], "sub/home.diff.png")
        # include_unchanged emits the identical pair too.
        entries = sd.generate_diff_images(
            records, self.base, self.cur, self.out,
            include_unchanged=True)
        self.assertIn("same.png", {e["file"] for e in entries})


class SlopPrComment(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp(prefix="slop-pr-")
        self.base = os.path.join(self.root, "baseline")
        self.cur = os.path.join(self.root, "current")
        os.makedirs(self.base)
        os.makedirs(self.cur)

    def write(self, directory, name, pixel_fn, w=W, h=H):
        path = os.path.join(directory, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        return sc.write_png(path, w, h, pixel_fn)

    def mixed_records(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", slop_pixel)       # new slop
        self.write(self.base, "old.png", slop_pixel)
        self.write(self.cur, "old.png", slop_pixel)        # baseline-known
        self.write(self.base, "fixed.png", slop_pixel)
        self.write(self.cur, "fixed.png", calm_pixel)      # legacy fixed
        return sd.compare_dirs(self.base, self.cur)

    def test_classification_baseline_known_vs_new_slop(self):
        records, summary = self.mixed_records()
        by_file = {r["file"]: r for r in records}
        self.assertEqual(by_file["home.png"]["classification"], "new-slop")
        self.assertTrue(by_file["home.png"]["new_slop"])
        self.assertEqual(by_file["old.png"]["classification"],
                         "baseline-known")
        self.assertTrue(by_file["old.png"]["baseline_known"])
        self.assertEqual(by_file["fixed.png"]["classification"],
                         "legacy-fixed")
        self.assertEqual(summary["new_slop_files"], ["home.png"])
        self.assertEqual(summary["baseline_known_files"], ["old.png"])
        self.assertEqual(summary["legacy_fixed_files"], ["fixed.png"])
        self.assertFalse(summary["gate_passed"])

    def test_pr_comment_structure_and_artifact_references(self):
        records, summary = self.mixed_records()
        out_dir = os.path.join(self.root, "slop-diff-images")
        entries = sd.generate_diff_images(records, self.base, self.cur,
                                          out_dir)
        md = sd.pr_comment_markdown(
            records, summary, diff_images=entries,
            artifact_name="slop-diff",
            run_url="https://github.example/run/1",
            diff_ref_prefix="slop-diff-images")
        self.assertTrue(md.startswith(sd.PR_COMMENT_MARKER))
        self.assertIn("Gate: **FAIL**", md)
        self.assertIn("| metric | count |", md)
        self.assertIn("baseline-known slop (grandfathered", md)
        self.assertIn("### New slop (fails the gate)", md)
        self.assertIn("### Baseline-known slop (not a regression)", md)
        self.assertIn("`old.png`", md)
        self.assertIn("### Legacy fixed", md)
        # Artifact path reference, honestly not an embedded image.
        self.assertIn("`slop-diff-images/home.diff.png`", md)
        self.assertIn("cannot embed artifact images", md)
        self.assertNotIn("![diff", md)
        self.assertLessEqual(len(md), sd.PR_COMMENT_MAX_CHARS + 200)

    def test_pr_comment_embeds_when_image_base_url_given(self):
        records, summary = self.mixed_records()
        entries = sd.generate_diff_images(
            records, self.base, self.cur,
            os.path.join(self.root, "diffs"))
        md = sd.pr_comment_markdown(
            records, summary, diff_images=entries,
            image_base_url="https://cdn.example/diffs/")
        self.assertIn("[diff](https://cdn.example/diffs/home.diff.png)",
                      md)
        self.assertIn("![diff home.png]"
                      "(https://cdn.example/diffs/home.diff.png)", md)

    def test_pr_comment_no_baseline_is_honest(self):
        self.write(self.cur, "new-calm.png", calm_pixel)
        self.write(self.cur, "new-slop.png", slop_pixel)
        records, summary = sd.compare_dirs(
            os.path.join(self.root, "missing"), self.cur,
            baseline_missing=True)
        md = sd.pr_comment_markdown(records, summary)
        self.assertIn("No baseline screenshots on the base branch", md)
        self.assertIn("No pixel diff was possible", md)
        self.assertIn("NEW SLOP", md)  # added-slop still fails
        self.assertFalse(summary["gate_passed"])

    def test_pr_comment_empty_is_not_a_clean_bill(self):
        records, summary = sd.compare_dirs(self.base, self.cur,
                                           baseline_missing=True)
        md = sd.pr_comment_markdown(records, summary)
        self.assertIn("nothing was compared", md)
        self.assertIn("not** evidence", md)
        self.assertTrue(summary["gate_passed"])

    def test_cli_diff_dir_pr_comment_and_missing_baseline(self):
        self.write(self.base, "home.png", calm_pixel)
        self.write(self.cur, "home.png", small_change_pixel)
        diff_dir = os.path.join(self.root, "slop-diff-images")
        comment = os.path.join(self.root, "comment.md")
        out = io.StringIO()
        with redirect_stdout(out):
            code = sd.main([self.base, self.cur, "--json",
                            "--diff-dir", diff_dir,
                            "--diff-mode", "overlay",
                            "--pr-comment", comment,
                            "--run-url", "https://github.example/r/1"])
        self.assertEqual(code, 0)
        payload = json.loads(out.getvalue())
        self.assertEqual(len(payload["diff_images"]), 1)
        self.assertTrue(os.path.isfile(
            os.path.join(diff_dir, "home.diff.png")))
        with open(comment, encoding="utf-8") as fh:
            md = fh.read()
        self.assertTrue(md.startswith(sd.PR_COMMENT_MARKER))
        self.assertIn("`slop-diff-images/home.diff.png`", md)
        # Missing baseline: error without the flag, added-judged with.
        self.assertEqual(
            sd.main([os.path.join(self.root, "nope"), self.cur]), 2)
        out = io.StringIO()
        with redirect_stdout(out):
            code = sd.main([os.path.join(self.root, "nope"), self.cur,
                            "--allow-missing-baseline",
                            "--pr-comment", comment])
        self.assertEqual(code, 0)  # home.png is calm as an added file
        with open(comment, encoding="utf-8") as fh:
            self.assertIn("No baseline screenshots", fh.read())
        self.assertIn("no baseline screenshots", out.getvalue())



if __name__ == "__main__":
    unittest.main(verbosity=2)
