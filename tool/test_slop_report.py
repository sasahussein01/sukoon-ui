#!/usr/bin/env python3
"""Tests for tool/slop_report.py (v29): directory scan over all
PNGs, baseline/allowlist classification (legacy-known vs new
regression), stale baseline entries, Markdown + JSON PR report,
baseline regeneration with --legacy-below, and CLI exit codes.
Fixtures are generated with the same pixel functions as
tool/test_slop_checker.py. Stdlib only.
Run: python3 tool/test_slop_report.py
"""
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_report as sr  # noqa: E402
from test_slop_checker import calm_pixel, slop_pixel  # noqa: E402


class SlopReport(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="slop-report-")
        self.shots = os.path.join(self.dir, "screenshots")
        os.makedirs(os.path.join(self.shots, "nested"))
        # 226+ style: calm, must pass on its own.
        sc.write_png(os.path.join(self.shots, "226-calm.png"),
                     240, 360, calm_pixel)
        # Legacy slop, grandfathered via baseline.
        sc.write_png(os.path.join(self.shots, "01-legacy-slop.png"),
                     240, 360, slop_pixel)
        # New slop in a nested dir, not in baseline: regression.
        sc.write_png(os.path.join(self.shots, "nested", "300-new-slop.png"),
                     240, 360, slop_pixel)
        # Non-PNG files are ignored.
        with open(os.path.join(self.shots, "notes.txt"), "w") as fh:
            fh.write("not a screenshot")

    def _baseline_file(self, entries):
        path = os.path.join(self.dir, "baseline.json")
        with open(path, "w", encoding="utf-8") as fh:
            json.dump({"version": 1, "entries": entries}, fh)
        return path

    def test_find_pngs_recursive_sorted(self):
        names = [os.path.basename(p) for p in sr.find_pngs(self.shots)]
        self.assertEqual(
            names, ["01-legacy-slop.png", "226-calm.png", "300-new-slop.png"])

    def test_scan_without_baseline_fails_on_all_slop(self):
        results, summary = sr.scan(self.shots, jobs=1)
        self.assertEqual(summary["total"], 3)
        self.assertEqual(summary["pass"], 1)
        self.assertEqual(summary["legacy_known"], 0)
        self.assertEqual(summary["fail"], 2)
        self.assertFalse(summary["gate_passed"])
        verdicts = {r["name"]: r["verdict"] for r in results}
        self.assertEqual(verdicts["226-calm.png"], "pass")
        self.assertEqual(verdicts["01-legacy-slop.png"], "fail")

    def test_baseline_grandfathers_legacy_only(self):
        baseline = {"01-legacy-slop.png": "pre-v26 legacy"}
        results, summary = sr.scan(self.shots, baseline, jobs=1)
        self.assertEqual(summary["legacy_known"], 1)
        self.assertEqual(summary["fail"], 1)  # the new one still fails
        self.assertFalse(summary["gate_passed"])
        legacy = next(r for r in results
                      if r["name"] == "01-legacy-slop.png")
        self.assertEqual(legacy["verdict"], "legacy-known")
        self.assertEqual(legacy["baseline_reason"], "pre-v26 legacy")
        self.assertTrue(legacy["findings"])  # listed, not hidden

    def test_gate_passes_when_only_legacy_fails(self):
        os.remove(os.path.join(self.shots, "nested", "300-new-slop.png"))
        _results, summary = sr.scan(
            self.shots, {"01-legacy-slop.png": "legacy"}, jobs=1)
        self.assertTrue(summary["gate_passed"])
        self.assertEqual(summary["fail"], 0)

    def test_stale_baseline_entries_reported(self):
        baseline = {
            "226-calm.png": "was legacy, now passes",
            "404-missing.png": "file deleted",
        }
        _results, summary = sr.scan(self.shots, baseline, jobs=1)
        self.assertEqual(summary["stale_baseline"],
                         ["226-calm.png", "404-missing.png"])
        # A passing file stays pass even when baselined.
        calm = next(r for r in _results if r["name"] == "226-calm.png")
        self.assertEqual(calm["verdict"], "pass")

    def test_load_baseline_shapes(self):
        canonical = self._baseline_file(
            [{"file": "01-legacy-slop.png", "reason": "old"}])
        self.assertEqual(sr.load_baseline(canonical),
                         {"01-legacy-slop.png": "old"})
        plain = os.path.join(self.dir, "plain.json")
        with open(plain, "w", encoding="utf-8") as fh:
            json.dump({"01-legacy-slop.png": "old"}, fh)
        self.assertEqual(sr.load_baseline(plain),
                         {"01-legacy-slop.png": "old"})
        self.assertEqual(sr.load_baseline(None), {})
        self.assertEqual(
            sr.load_baseline(os.path.join(self.dir, "missing.json")), {})

    def test_write_baseline_legacy_below(self):
        results, _summary = sr.scan(self.shots, jobs=1)
        path = os.path.join(self.dir, "generated-baseline.json")
        entries = sr.write_baseline(path, results, legacy_below=226,
                                    source="screenshots")
        # Only the failing pre-226 file is grandfathered; the calm
        # 226 and the failing 300 are not.
        self.assertEqual([e["file"] for e in entries],
                         ["01-legacy-slop.png"])
        self.assertTrue(entries[0]["findings"])
        loaded = sr.load_baseline(path)
        self.assertIn("01-legacy-slop.png", loaded)
        with open(path, encoding="utf-8") as fh:
            payload = json.load(fh)
        self.assertEqual(payload["legacy_below"], 226)
        # Deterministic: regenerating gives identical bytes.
        with open(path, "rb") as fh:
            first = fh.read()
        sr.write_baseline(path, results, legacy_below=226,
                          source="screenshots")
        with open(path, "rb") as fh:
            self.assertEqual(fh.read(), first)

    def test_markdown_and_json_report(self):
        baseline = {"01-legacy-slop.png": "legacy"}
        results, summary = sr.scan(self.shots, baseline, jobs=1)
        md = sr.markdown_report(results, summary)
        self.assertIn("Gate: **FAIL**", md)
        self.assertIn("| total | pass | legacy-known | fail (new) |", md)
        self.assertIn("### Worst offenders", md)
        self.assertIn("300-new-slop.png", md)
        self.assertIn("| file | verdict | saturation | gradient | "
                      "contrast | stacks |", md)
        self.assertIn("`226-calm.png` | pass", md)
        self.assertIn("`01-legacy-slop.png` | legacy-known", md)
        payload = sr.json_report(results, summary)
        self.assertEqual(payload["summary"]["total"], 3)
        self.assertEqual(len(payload["results"]), 3)
        json.dumps(payload)  # must be JSON-serializable

    def test_worst_offenders_new_regressions_first(self):
        baseline = {"01-legacy-slop.png": "legacy"}
        results, _summary = sr.scan(self.shots, baseline, jobs=1)
        offenders = sr.worst_offenders(results)
        self.assertEqual(offenders[0]["name"], "300-new-slop.png")
        self.assertEqual(offenders[0]["verdict"], "fail")

    def test_unreadable_png_is_a_failure_not_a_crash(self):
        broken = os.path.join(self.shots, "227-broken.png")
        with open(broken, "wb") as fh:
            fh.write(b"not a png")
        results, summary = sr.scan(self.shots, jobs=1)
        entry = next(r for r in results if r["name"] == "227-broken.png")
        self.assertEqual(entry["verdict"], "fail")
        self.assertIn("error", entry)
        self.assertEqual(summary["total"], 4)

    def test_cli_exit_codes_and_outputs(self):
        baseline = self._baseline_file(
            [{"file": "01-legacy-slop.png", "reason": "legacy"}])
        md_path = os.path.join(self.dir, "report.md")
        json_path = os.path.join(self.dir, "report.json")
        code = sr.main([self.shots, "--baseline", baseline,
                        "--md", md_path, "--json", json_path,
                        "--jobs", "1"])
        self.assertEqual(code, 1)  # 300-new-slop is a new regression
        with open(md_path, encoding="utf-8") as fh:
            self.assertIn("Slop gate report", fh.read())
        with open(json_path, encoding="utf-8") as fh:
            self.assertEqual(json.load(fh)["summary"]["fail"], 1)
        # Remove the regression: gate passes, legacy still listed.
        os.remove(os.path.join(self.shots, "nested", "300-new-slop.png"))
        code = sr.main([self.shots, "--baseline", baseline, "--jobs", "1"])
        self.assertEqual(code, 0)
        self.assertEqual(sr.main([os.path.join(self.dir, "nope")]), 2)

    def test_cli_write_baseline_then_gate(self):
        os.remove(os.path.join(self.shots, "nested", "300-new-slop.png"))
        baseline = os.path.join(self.dir, "fresh-baseline.json")
        code = sr.main([self.shots, "--write-baseline", baseline,
                        "--legacy-below", "226", "--jobs", "1"])
        self.assertEqual(code, 0)
        self.assertEqual(list(sr.load_baseline(baseline)),
                         ["01-legacy-slop.png"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
