#!/usr/bin/env python3
"""Tests for tool/slop_history.py (v33): version ordering, ledger
record/seed/save/load, threshold + trend degradation alerts,
estimate exclusion, bilingual reports, CLI exit codes.
Fixtures generated like tool/test_slop_report.py. Stdlib only.
Run: python3 tool/test_slop_history.py
"""
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_history as sh  # noqa: E402
from test_slop_checker import calm_pixel, slop_pixel  # noqa: E402


def history_of(series):
    """Build a history dict from {file: [(version, score), ...]}.
    A score tuple (score, kind) marks a non-measured point."""
    entries = {}
    for name, points in series.items():
        for point in points:
            version, score = point[0], point[1]
            kind = point[2] if len(point) > 2 else "measured"
            entries.setdefault(version, {})[name] = {
                "score": score, "passed": score < 10,
                "score_kind": kind, "findings_count": 0,
                "findings": [], "metrics": None}
    return {"version": 1, "entries": [
        {"version": v, "source": "test", "files": files}
        for v, files in entries.items()]}


def status_of(analysis, name):
    return next(f for f in analysis["files"] if f["file"] == name)


class VersionKey(unittest.TestCase):
    def test_ordering(self):
        labels = ["v33", "v28", "v28-baseline", "v6.1", "32.0.0",
                  "v6", "v9.1"]
        self.assertEqual(
            sorted(labels, key=sh.version_key),
            ["v6", "v6.1", "v9.1", "v28-baseline", "v28",
             "32.0.0", "v33"])

    def test_bad_label_raises(self):
        for bad in ["latest", "v", "33-rc1", "", "ci-abc"]:
            with self.assertRaises(ValueError):
                sh.version_key(bad)


class Slope(unittest.TestCase):
    def test_least_squares(self):
        self.assertAlmostEqual(sh.trend_slope([0, 1, 2, 3]), 1.0)
        self.assertAlmostEqual(sh.trend_slope([3, 2, 1]), -1.0)
        self.assertAlmostEqual(sh.trend_slope([5, 5, 5]), 0.0)
        self.assertAlmostEqual(sh.trend_slope([0, 2, 1]), 0.5)
        self.assertEqual(sh.trend_slope([]), 0.0)
        self.assertEqual(sh.trend_slope([7]), 0.0)


class Analysis(unittest.TestCase):
    def test_threshold_alert_two_points(self):
        a = sh.analyze_history(history_of(
            {"a.png": [("v31", 2.0), ("v32", 9.0)]}))
        f = status_of(a, "a.png")
        self.assertEqual(f["status"], "alert")
        self.assertEqual(f["reasons"], ["threshold"])  # no trend w/ 2
        self.assertEqual(f["delta_window"], 7.0)
        self.assertFalse(a["summary"]["gate_passed"])
        self.assertIn("بيتدهور", f["verdict_ar"])

    def test_exact_threshold_alerts_below_does_not(self):
        a = sh.analyze_history(history_of({
            "exact.png": [("v31", 0.0), ("v32", 5.0)],
            "under.png": [("v31", 0.0), ("v32", 4.9)],
        }))
        self.assertEqual(status_of(a, "exact.png")["status"], "alert")
        self.assertEqual(status_of(a, "under.png")["status"], "stable")

    def test_trend_alert_slow_creep(self):
        # +2/version never trips Δ>=5 inside a 3-window (Δ=4),
        # but the positive slope must still alert.
        a = sh.analyze_history(history_of(
            {"creep.png": [("v30", 1.0), ("v31", 3.0),
                           ("v32", 5.0), ("v33", 7.0)]}))
        f = status_of(a, "creep.png")
        self.assertEqual(f["status"], "alert")
        self.assertEqual(f["reasons"], ["trend"])
        self.assertEqual(f["window_versions"], ["v31", "v32", "v33"])
        self.assertAlmostEqual(f["slope_per_version"], 2.0)

    def test_both_reasons(self):
        a = sh.analyze_history(history_of(
            {"bad.png": [("v31", 0.0), ("v32", 4.0), ("v33", 9.0)]}))
        self.assertEqual(status_of(a, "bad.png")["reasons"],
                         ["threshold", "trend"])

    def test_slope_threshold_can_tolerate_creep(self):
        a = sh.analyze_history(
            history_of({"c.png": [("v31", 1.0), ("v32", 2.0),
                                  ("v33", 3.0)]}),
            slope_threshold=1.5)
        self.assertEqual(status_of(a, "c.png")["status"], "stable")

    def test_improving_and_stable(self):
        a = sh.analyze_history(history_of({
            "better.png": [("v31", 20.0), ("v32", 12.0),
                           ("v33", 3.0)],
            "flat.png": [("v31", 3.0), ("v32", 3.0), ("v33", 3.0)],
            # Spike then recovery: slope 0, Δ 0 -> not an alert.
            "spike.png": [("v31", 3.0), ("v32", 30.0),
                          ("v33", 3.0)],
        }))
        self.assertEqual(status_of(a, "better.png")["status"],
                         "improving")
        self.assertEqual(status_of(a, "flat.png")["status"], "stable")
        self.assertEqual(status_of(a, "spike.png")["status"], "stable")
        self.assertTrue(a["summary"]["gate_passed"])

    def test_window_limits_lookback(self):
        series = {"a.png": [("v29", 0.0), ("v30", 20.0),
                            ("v31", 20.0), ("v32", 20.0)]}
        wide = sh.analyze_history(history_of(series), window=4)
        narrow = sh.analyze_history(history_of(series), window=3)
        self.assertEqual(status_of(wide, "a.png")["status"], "alert")
        self.assertNotEqual(status_of(narrow, "a.png")["status"],
                            "alert")

    def test_insufficient_and_estimate_excluded(self):
        a = sh.analyze_history(history_of({
            "one.png": [("v33", 50.0)],
            # Estimate 0 -> measured 50 would be a fake Δ; the
            # estimate must not feed the maths.
            "seeded.png": [("v28-baseline", 0.0, "baseline-estimate"),
                           ("v33", 50.0)],
            "gone.png": [("v28-baseline", 30.0, "baseline-estimate")],
        }))
        for name in ["one.png", "seeded.png", "gone.png"]:
            self.assertEqual(status_of(a, name)["status"],
                             "insufficient", name)
        self.assertEqual(a["summary"]["insufficient"], 3)
        self.assertTrue(a["summary"]["gate_passed"])
        seeded = status_of(a, "seeded.png")
        self.assertEqual(len(seeded["points"]), 2)  # shown, not used
        self.assertEqual(seeded["measured_points"], 1)

    def test_missing_versions_use_present_points_only(self):
        a = sh.analyze_history(history_of({
            "a.png": [("v30", 1.0), ("v33", 9.0)],
            "b.png": [("v31", 1.0), ("v32", 1.0), ("v33", 1.0)],
        }))
        self.assertEqual(status_of(a, "a.png")["status"], "alert")
        self.assertEqual(a["summary"]["versions"],
                         ["v30", "v31", "v32", "v33"])
        self.assertEqual(a["summary"]["latest_version"], "v33")

    def test_alerts_sorted_worst_first(self):
        a = sh.analyze_history(history_of({
            "small.png": [("v32", 0.0), ("v33", 6.0)],
            "big.png": [("v32", 0.0), ("v33", 25.0)],
        }))
        self.assertEqual([f["file"] for f in a["alerts"]],
                         ["big.png", "small.png"])

    def test_invalid_params(self):
        with self.assertRaises(ValueError):
            sh.analyze_history(history_of({}), window=1)
        with self.assertRaises(ValueError):
            sh.analyze_history(history_of({}), threshold=-1)

    def test_empty_history(self):
        a = sh.analyze_history(sh.empty_history())
        self.assertEqual(a["summary"]["files_tracked"], 0)
        self.assertTrue(a["summary"]["gate_passed"])
        self.assertIsNone(a["summary"]["mean_latest_score"])


class RecordSeedIo(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="slop-history-")
        self.shots = os.path.join(self.dir, "shots")
        os.makedirs(self.shots)
        sc.write_png(os.path.join(self.shots, "226-calm.png"),
                     240, 360, calm_pixel)
        sc.write_png(os.path.join(self.shots, "300-slop.png"),
                     240, 360, slop_pixel)
        self.history_path = os.path.join(self.dir, "history.json")

    def _baseline(self):
        path = os.path.join(self.dir, "baseline.json")
        with open(path, "w", encoding="utf-8") as fh:
            json.dump({
                "version": 1,
                "generated_from": "sukoon-ui-v28-screenshots",
                "entries": [
                    {"file": "01-home.png", "reason": "legacy",
                     "findings": ["gradient-ish variance"]},
                    {"file": "05-music.png", "reason": "legacy",
                     "findings": ["loud", "gradient"]},
                ]}, fh)
        return path

    def test_record_dir_scores_and_metrics(self):
        history = sh.empty_history()
        entry = sh.record_dir(history, "v33", self.shots, jobs=1)
        self.assertEqual(sorted(entry["files"]),
                         ["226-calm.png", "300-slop.png"])
        calm = entry["files"]["226-calm.png"]
        slop = entry["files"]["300-slop.png"]
        self.assertTrue(calm["passed"])
        self.assertFalse(slop["passed"])
        self.assertGreater(slop["score"], calm["score"] + 10)
        self.assertEqual(slop["score_kind"], "measured")
        self.assertIn("gradient_score", slop["metrics"])
        self.assertEqual(entry["source"], "shots")

    def test_duplicate_version_needs_replace(self):
        history = sh.empty_history()
        sh.record_dir(history, "v33", self.shots, jobs=1)
        with self.assertRaises(ValueError):
            sh.record_dir(history, "v33", self.shots, jobs=1)
        sh.record_dir(history, "v33", self.shots, jobs=1,
                      replace=True)
        self.assertEqual(len(history["entries"]), 1)

    def test_record_empty_dir_raises(self):
        empty = os.path.join(self.dir, "empty")
        os.makedirs(empty)
        with self.assertRaises(ValueError):
            sh.record_dir(sh.empty_history(), "v33", empty, jobs=1)

    def test_seed_from_baseline(self):
        history = sh.empty_history()
        entry = sh.seed_from_baseline(history, self._baseline())
        self.assertEqual(entry["version"], "v28-baseline")
        self.assertEqual(entry["files"]["01-home.png"]["score"], 10.0)
        self.assertEqual(entry["files"]["05-music.png"]["score"], 20.0)
        point = entry["files"]["01-home.png"]
        self.assertEqual(point["score_kind"], "baseline-estimate")
        self.assertIsNone(point["metrics"])
        with self.assertRaises(ValueError):
            sh.seed_from_baseline(history, self._baseline())
        with self.assertRaises(ValueError):
            sh.seed_from_baseline(history,
                                  os.path.join(self.dir, "nope.json"))

    def test_save_load_roundtrip_deterministic(self):
        history = sh.empty_history()
        sh.seed_from_baseline(history, self._baseline())
        sh.record_dir(history, "v33", self.shots, jobs=1)
        sh.save_history(self.history_path, history)
        with open(self.history_path, encoding="utf-8") as fh:
            first = fh.read()
        loaded = sh.load_history(self.history_path)
        self.assertEqual([e["version"] for e in loaded["entries"]],
                         ["v28-baseline", "v33"])
        sh.save_history(self.history_path, loaded)
        with open(self.history_path, encoding="utf-8") as fh:
            self.assertEqual(fh.read(), first)  # diff-stable

    def test_load_validation(self):
        with self.assertRaises(ValueError):
            sh.load_history(self.history_path)  # missing
        self.assertEqual(
            sh.load_history(self.history_path, missing_ok=True),
            sh.empty_history())
        for payload in ["not json", '{"entries": {}}',
                        '{"entries": [{"version": "x", "files": {}}]}',
                        '{"entries": [{"version": "v1", "files": '
                        '{"a.png": {"score": "high"}}}]}',
                        '{"entries": [{"version": "v1", "files": {}},'
                        ' {"version": "v1", "files": {}}]}']:
            with open(self.history_path, "w", encoding="utf-8") as fh:
                fh.write(payload)
            with self.assertRaises(ValueError, msg=payload):
                sh.load_history(self.history_path)


class ReportsAndCli(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="slop-history-cli-")
        self.history_path = os.path.join(self.dir, "history.json")
        history = history_of({
            "bad.png": [("v32", 1.0), ("v33", 12.0)],
            "good.png": [("v32", 9.0), ("v33", 2.0)],
        })
        sh.save_history(self.history_path, history)

    def test_bilingual_reports(self):
        analysis = sh.analyze_history(
            sh.load_history(self.history_path))
        human = sh.human_report(analysis)
        self.assertIn("سجل درجات السلوب", human)
        self.assertIn("[ALERT] bad.png", human)
        self.assertIn("RESULT: FAIL", human)
        md = sh.markdown_report(analysis)
        self.assertIn("تنبيهات التدهور", md)
        self.assertIn("`bad.png`", md)
        self.assertIn("بيتحسّن", md)
        payload = sh.json_report(analysis)
        json.dumps(payload)  # serialisable
        self.assertEqual(payload["summary"]["alerts"], 1)

    def test_cli_exit_codes(self):
        # Alert in the ledger -> 1; reports written.
        md = os.path.join(self.dir, "report.md")
        js = os.path.join(self.dir, "report.json")
        code = sh.main(["--history", self.history_path,
                        "--md", md, "--json", js])
        self.assertEqual(code, 1)
        with open(js, encoding="utf-8") as fh:
            self.assertEqual(json.load(fh)["summary"]["alerts"], 1)
        with open(md, encoding="utf-8") as fh:
            self.assertIn("Slop history", fh.read())
        # A huge threshold + slope tolerance silences this alert.
        code = sh.main(["--history", self.history_path,
                        "--threshold", "100",
                        "--slope-threshold", "100"])
        self.assertEqual(code, 0)
        # Missing history / bad params -> 2.
        self.assertEqual(sh.main(
            ["--history", os.path.join(self.dir, "nope.json")]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path, "--window", "1"]), 2)
        self.assertEqual(sh.main(
            ["--history", self.history_path,
             "--record", self.dir]), 2)  # no --version

    def test_cli_record_then_gate(self):
        shots = os.path.join(self.dir, "shots")
        os.makedirs(shots)
        sc.write_png(os.path.join(shots, "226-calm.png"),
                     240, 360, calm_pixel)
        fresh = os.path.join(self.dir, "fresh.json")
        # First record: one measured point, insufficient, exit 0.
        code = sh.main(["--history", fresh, "--record", shots,
                        "--version", "v33", "--jobs", "1"])
        self.assertEqual(code, 0)
        # Same version again without --replace -> 2.
        code = sh.main(["--history", fresh, "--record", shots,
                        "--version", "v33", "--jobs", "1"])
        self.assertEqual(code, 2)
        # Replace the screen with slop and record v34: degrades.
        sc.write_png(os.path.join(shots, "226-calm.png"),
                     240, 360, slop_pixel)
        code = sh.main(["--history", fresh, "--record", shots,
                        "--version", "v34", "--jobs", "1"])
        self.assertEqual(code, 1)
        loaded = sh.load_history(fresh)
        self.assertEqual([e["version"] for e in loaded["entries"]],
                         ["v33", "v34"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
