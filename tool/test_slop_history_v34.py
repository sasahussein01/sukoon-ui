#!/usr/bin/env python3
"""Tests for the v34 measurement-run extension of
tool/slop_history.py: appending a real run from a screenshots
dir, trends/degradation vs prior *measured* points, estimate
exclusion, new/missing files, duplicate/corrupt protection,
append-only ordering, and the --record-run/--analyze-run CLI.
The pre-v34 behaviour stays covered by tool/test_slop_history.py.
Run: python3 tool/test_slop_history_v34.py
"""
import copy
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_history as sh  # noqa: E402
from test_slop_checker import calm_pixel, slop_pixel  # noqa: E402
from test_slop_history import history_of, status_of  # noqa: E402


def run_file(run, name):
    return next(f for f in run["files"] if f["file"] == name)


class AnalyzeRun(unittest.TestCase):
    def test_v34_vs_prior_measured_new_and_missing(self):
        history = history_of({
            # Estimate 0 -> v33 2 -> v34 12: alert on the
            # measured Δ only; the estimate never enters it.
            "bad.png": [("v28-baseline", 0.0, "baseline-estimate"),
                        ("v33", 2.0), ("v34", 12.0)],
            "good.png": [("v33", 9.0), ("v34", 2.0)],
            # First measured point in v34, estimate before it:
            # new + insufficient, however loud the score is.
            "new.png": [("v28-baseline", 0.0, "baseline-estimate"),
                        ("v34", 50.0)],
            "brand-new.png": [("v34", 1.0)],
            # Measured in v33, absent in v34: missing, no alert.
            "gone.png": [("v33", 30.0)],
            # Estimate-only and absent: tracked separately.
            "legacy.png": [("v28-baseline", 40.0,
                            "baseline-estimate")],
        })
        run = sh.analyze_measurement_run(history, "v34")
        s = run["summary"]
        self.assertEqual(s["files_recorded"], 4)
        self.assertEqual(s["continuing"], 2)
        self.assertEqual(s["new_measured"], 2)
        self.assertEqual(s["prior_estimate_only"], 1)
        self.assertEqual(s["missing_measured"], ["gone.png"])
        self.assertEqual(s["missing_estimate_only"], ["legacy.png"])
        self.assertEqual(s["alerts"], 1)
        self.assertFalse(s["gate_passed"])
        self.assertAlmostEqual(s["mean_delta_vs_prior"], 1.5)
        self.assertEqual(s["worst_regression"],
                         {"file": "bad.png", "delta_vs_prior": 10.0})
        self.assertEqual(s["best_improvement"],
                         {"file": "good.png", "delta_vs_prior": -7.0})
        bad = run_file(run, "bad.png")
        self.assertEqual(bad["status"], "alert")
        self.assertEqual(bad["reasons"], ["threshold"])
        self.assertEqual(bad["prior_measured_version"], "v33")
        self.assertEqual(bad["delta_vs_prior"], 10.0)
        self.assertEqual(bad["window_versions"], ["v33", "v34"])
        new = run_file(run, "new.png")
        self.assertEqual(new["status"], "insufficient")
        self.assertTrue(new["is_new_measured"])
        self.assertTrue(new["prior_estimate_only"])
        self.assertIsNone(new["delta_vs_prior"])
        self.assertEqual(run_file(run, "good.png")["status"],
                         "improving")

    def test_trend_creep_across_three_measured_runs(self):
        history = history_of({
            "creep.png": [("v32", 1.0), ("v33", 3.0),
                          ("v34", 5.0)],
            # Any non-measured kind is an estimate, not only
            # the baseline seed kind.
            "odd.png": [("v33", 0.0, "estimated"),
                        ("v34", 50.0)],
        })
        run = sh.analyze_measurement_run(history, "v34")
        creep = run_file(run, "creep.png")
        self.assertEqual(creep["status"], "alert")
        self.assertEqual(creep["reasons"], ["trend"])
        self.assertAlmostEqual(creep["slope_per_version"], 2.0)
        self.assertEqual(run_file(run, "odd.png")["status"],
                         "insufficient")
        # The whole-ledger analysis excludes it the same way.
        whole = sh.analyze_history(history)
        self.assertEqual(status_of(whole, "odd.png")["status"],
                         "insufficient")

    def test_later_versions_do_not_contaminate_a_run(self):
        history = history_of({
            "a.png": [("v33", 1.0), ("v34", 2.0), ("v35", 40.0)],
        })
        run34 = sh.analyze_measurement_run(history, "v34")
        self.assertTrue(run34["summary"]["gate_passed"])
        self.assertEqual(run_file(run34, "a.png")["delta_vs_prior"],
                         1.0)
        self.assertFalse(
            sh.analyze_measurement_run(history, "v35")
            ["summary"]["gate_passed"])

    def test_unknown_version_and_bad_params_raise(self):
        history = history_of({"a.png": [("v33", 1.0)]})
        with self.assertRaises(ValueError):
            sh.analyze_measurement_run(history, "v34")
        with self.assertRaises(ValueError):
            sh.analyze_measurement_run(history, "v33", window=1)
        with self.assertRaises(ValueError):
            sh.analyze_measurement_run(history, "v33", threshold=-1)


class RecordRunFromDir(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="slop-history-v34-")
        self.shots = os.path.join(self.dir, "sukoon-ui-v34-shots")
        os.makedirs(self.shots)
        self.history_path = os.path.join(self.dir, "history.json")

    def _shot(self, name, pixel, subdir=None):
        folder = os.path.join(self.shots, subdir) if subdir \
            else self.shots
        os.makedirs(folder, exist_ok=True)
        sc.write_png(os.path.join(folder, name), 240, 360, pixel)

    def _seeded_history(self):
        """v28 estimate + v33 measured, like the committed ledger."""
        history = history_of({
            "01-home.png": [("v28-baseline", 0.0,
                             "baseline-estimate"),
                            ("v33", 1.0)],
            "02-gone.png": [("v33", 3.0)],
        })
        return history

    def test_record_run_appends_measured_points_and_alerts(self):
        self._shot("01-home.png", slop_pixel)   # degrades vs v33
        self._shot("03-new.png", calm_pixel)    # first measurement
        history = self._seeded_history()
        run = sh.record_measurement_run(
            history, "v34", self.shots, jobs=1)
        entry = history["entries"][-1]
        self.assertEqual(entry["version"], "v34")
        self.assertEqual(entry["source"], "sukoon-ui-v34-shots")
        self.assertEqual(sorted(entry["files"]),
                         ["01-home.png", "03-new.png"])
        for point in entry["files"].values():
            self.assertEqual(point["score_kind"], "measured")
            self.assertIn("gradient_score", point["metrics"])
        s = run["summary"]
        self.assertEqual((s["continuing"], s["new_measured"]), (1, 1))
        self.assertEqual(s["missing_measured"], ["02-gone.png"])
        self.assertEqual(s["alerts"], 1)
        self.assertFalse(s["gate_passed"])
        home = run_file(run, "01-home.png")
        self.assertEqual(home["prior_measured_version"], "v33")
        self.assertGreater(home["delta_vs_prior"], 5)
        # Round-trips through the ledger file unchanged.
        sh.save_history(self.history_path, history)
        loaded = sh.load_history(self.history_path)
        self.assertEqual(
            [e["version"] for e in loaded["entries"]],
            ["v28-baseline", "v33", "v34"])
        self.assertEqual(
            sh.analyze_measurement_run(loaded, "v34")["summary"]
            ["alerts"], 1)

    def test_calm_run_passes_and_reports_improvement(self):
        history = history_of({"01-home.png": [("v33", 30.0)]})
        self._shot("01-home.png", calm_pixel)
        run = sh.record_measurement_run(
            history, "v34", self.shots, jobs=1)
        self.assertTrue(run["summary"]["gate_passed"])
        self.assertEqual(run_file(run, "01-home.png")["status"],
                         "improving")
        self.assertIn("RUN RESULT: PASS", sh.human_run_report(run))
        self.assertIn("قياس", sh.human_run_report(run))

    def test_append_only_ordering_and_replace_latest(self):
        history = self._seeded_history()
        self._shot("01-home.png", calm_pixel)
        # Backfill / re-record without replace / older-than-latest
        # replace all refuse; the ledger stays untouched.
        before = copy.deepcopy(history)
        for version, replace in [("v32", False), ("v33", False),
                                 ("v30", True)]:
            with self.assertRaises(ValueError, msg=version):
                sh.record_measurement_run(
                    history, version, self.shots, jobs=1,
                    replace=replace)
        self.assertEqual(history, before)
        sh.record_measurement_run(history, "v34", self.shots,
                                  jobs=1)
        # Now v33 is mid-ledger: replacing it would rewrite the
        # trend v34 was judged against, so it refuses.
        with self.assertRaises(ValueError):
            sh.record_measurement_run(history, "v33", self.shots,
                                      jobs=1, replace=True)
        # Re-recording the latest run with --replace is allowed.
        self._shot("01-home.png", slop_pixel)
        run = sh.record_measurement_run(
            history, "v34", self.shots, jobs=1, replace=True)
        self.assertEqual(
            [e["version"] for e in history["entries"]],
            ["v28-baseline", "v33", "v34"])
        self.assertEqual(run["summary"]["alerts"], 1)

    def test_duplicate_basename_and_corrupt_png_abort_cleanly(self):
        history = self._seeded_history()
        before = copy.deepcopy(history)
        self._shot("01-home.png", calm_pixel)
        self._shot("01-home.png", slop_pixel, subdir="nested")
        with self.assertRaises(ValueError) as ctx:
            sh.record_measurement_run(history, "v34", self.shots,
                                      jobs=1)
        self.assertIn("duplicate screenshot", str(ctx.exception))
        self.assertEqual(history, before)
        # The plain --record path is protected the same way.
        with self.assertRaises(ValueError):
            sh.record_dir(history, "v34", self.shots, jobs=1)
        self.assertEqual(history, before)
        # Corrupt PNG: never recorded as a measured score.
        os.remove(os.path.join(self.shots, "nested", "01-home.png"))
        with open(os.path.join(self.shots, "09-broken.png"),
                  "wb") as fh:
            fh.write(b"not a png at all")
        with self.assertRaises(ValueError) as ctx:
            sh.record_measurement_run(history, "v34", self.shots,
                                      jobs=1)
        self.assertIn("unreadable", str(ctx.exception))
        self.assertEqual(history, before)

    def test_missing_or_empty_dir_raises(self):
        history = sh.empty_history()
        with self.assertRaises(ValueError):
            sh.record_measurement_run(
                history, "v34", os.path.join(self.dir, "nope"),
                jobs=1)
        with self.assertRaises(ValueError):
            sh.record_measurement_run(history, "v34", self.shots,
                                      jobs=1)  # no PNGs yet
        self.assertEqual(history["entries"], [])


class CliV34(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="slop-history-v34-cli-")
        self.shots = os.path.join(self.dir, "shots")
        os.makedirs(self.shots)
        self.history_path = os.path.join(self.dir, "history.json")
        history = history_of({
            "01-home.png": [("v28-baseline", 0.0,
                             "baseline-estimate"),
                            ("v33", 1.0)],
            "02-gone.png": [("v33", 3.0)],
        })
        sh.save_history(self.history_path, history)

    def test_record_run_then_analyze_run_exit_codes(self):
        sc.write_png(os.path.join(self.shots, "01-home.png"),
                     240, 360, slop_pixel)
        sc.write_png(os.path.join(self.shots, "03-new.png"),
                     240, 360, calm_pixel)
        report = os.path.join(self.dir, "report.json")
        md = os.path.join(self.dir, "report.md")
        code = sh.main(["--history", self.history_path,
                        "--record-run", self.shots,
                        "--version", "v34", "--jobs", "1",
                        "--json", report, "--md", md])
        self.assertEqual(code, 1)  # degradation vs v33
        with open(report, encoding="utf-8") as fh:
            payload = json.load(fh)
        run = payload["measurement_run"]["summary"]
        self.assertEqual(run["version"], "v34")
        self.assertEqual(run["missing_measured"], ["02-gone.png"])
        self.assertEqual(run["new_measured"], 1)
        # Pre-v34 top-level shape is still there.
        self.assertIn("summary", payload)
        self.assertIn("files", payload)
        with open(md, encoding="utf-8") as fh:
            self.assertIn("Measurement run v34", fh.read())
        loaded = sh.load_history(self.history_path)
        self.assertEqual([e["version"] for e in loaded["entries"]],
                         ["v28-baseline", "v33", "v34"])
        # Re-judging the recorded run gates the same way, and a
        # tolerant threshold silences it.
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--analyze-run", "v34"]), 1)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--analyze-run", "v34", "--threshold", "100",
             "--slope-threshold", "100"]), 0)
        # Duplicate run without --replace, unknown run, flag
        # conflicts: all bad input.
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--record-run", self.shots, "--version", "v34",
             "--jobs", "1"]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--analyze-run", "v99"]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--record", self.shots, "--record-run", self.shots,
             "--version", "v35", "--jobs", "1"]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--analyze-run", "v34", "--record-run", self.shots,
             "--version", "v35", "--jobs", "1"]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--record-run", self.shots, "--jobs", "1"]), 2)

    def test_calm_record_run_passes_despite_missing_file(self):
        sc.write_png(os.path.join(self.shots, "01-home.png"),
                     240, 360, calm_pixel)
        code = sh.main(["--history", self.history_path,
                        "--record-run", self.shots,
                        "--version", "v34", "--jobs", "1"])
        self.assertEqual(code, 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
