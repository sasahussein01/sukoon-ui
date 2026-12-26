#!/usr/bin/env python3
"""Tests for tool/slop_kit_scores.py (v35 per-kit slop scores):
kit mapping precedence, per-kit mean/max/trend, degradation
alerts (mean jump, ship-gate crossing, new-file gate breach),
estimate exclusion, insufficient kits, unmapped counting, JSON
shape, and the --screenshots / CLI exit codes. The shared
fixture mirrors test/v35_slop_test.dart so both sides prove the
same verdicts and the same Arabic summary lines.
Run: python3 tool/test_slop_kit_scores.py
"""
import contextlib
import io
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_kit_scores as ks  # noqa: E402
from test_slop_checker import calm_pixel, slop_pixel  # noqa: E402
from test_slop_history import history_of  # noqa: E402


def shared_runs():
    """The Dart-mirrored fixture: health degrades + crosses the
    gate, finance sits exactly on the stable boundary, hubs
    improve, local-ai is new and already over the gate, privacy
    is new and calm, news was estimate-only before."""
    return history_of({
        "243-health-kit.png": [("v34", 2.0), ("v35", 8.0)],
        "135-sleep-kit.png": [("v34", 4.0), ("v35", 6.0)],
        "252-finance-kit.png": [("v34", 1.0), ("v35", 1.5)],
        "275-v34-hub.png": [("v34", 2.0)],
        "282-v35-hub.png": [("v35", 1.0)],
        "999-mystery.png": [("v34", 3.0), ("v35", 3.2)],
        "267-news-kit.png": [("v34", 40.0, "baseline-estimate"),
                             ("v35", 3.0)],
        "283-local-ai.png": [("v35", 7.0)],
        "284-privacy.png": [("v35", 2.0)],
    })["entries"]


def kit_of(report, kit_id):
    return next(k for k in report["kits"] if k["kit"] == kit_id)


class Mapping(unittest.TestCase):
    def test_twelve_kits_plus_v35_plus_hubs_smart(self):
        cases = {
            "243-health-kit.png": "health",
            "244-travel-kit.png": "travel",
            "245-food-kit.png": "food",
            "251-education-kit.png": "education",
            "252-finance-kit.png": "finance",
            "253-productivity-dark.png": "productivity",
            "259-social-kit.png": "social",
            "260-commerce-kit.png": "commerce",
            "261-media-dark.png": "media",
            "267-news-kit.png": "news",
            "268-sports-kit.png": "sports",
            "269-real-estate-dark.png": "real-estate",
            "283-local-ai.png": "local-ai",
            "284-privacy.png": "privacy",
            "285-offline.png": "offline",
            "275-v34-hub.png": "hubs",
            "180-smart-center.png": "smart",
        }
        for name, kit in cases.items():
            self.assertEqual(ks.kit_for_file(name), kit, name)
        self.assertEqual(len(ks.KIT_IDS), 18)  # 17 buckets + unmapped

    def test_precedence_and_whole_tokens(self):
        # Hub beats smart; smart beats education; token, not
        # substring: paywall is not finance, smarthome not smart.
        self.assertEqual(ks.kit_for_file("233-smart-hub.png"), "hubs")
        self.assertEqual(ks.kit_for_file("184-smart-learning.png"),
                         "smart")
        self.assertEqual(ks.kit_for_file("18-paywall.png"), "unmapped")
        self.assertEqual(ks.kit_for_file("21-smarthome.png"), "unmapped")
        self.assertEqual(ks.kit_for_file("35-pay.png"), "finance")
        self.assertEqual(ks.kit_for_file("135-sleep-kit.png"), "health")
        self.assertEqual(ks.kit_for_file("01-home.png"), "unmapped")


class SharedFixture(unittest.TestCase):
    def setUp(self):
        self.report = ks.analyze_kits(shared_runs())

    def test_health_degrades_and_alerts_both_ways(self):
        health = kit_of(self.report, "health")
        self.assertEqual(health["files"], 2)
        self.assertEqual(health["mean"], 7.0)
        self.assertEqual(health["max"], 8.0)
        self.assertEqual(health["worst_file"], "243-health-kit.png")
        self.assertEqual(health["previous_mean"], 3.0)
        self.assertEqual(health["delta_mean"], 4.0)
        self.assertEqual(health["trend"], "degraded")
        self.assertTrue(health["alert"])
        self.assertEqual(health["reasons"],
                         ["mean_jump", "gate_crossing"])
        self.assertEqual(len(health["gate_breaches"]), 2)
        self.assertEqual(
            [(c["file"], c["previous_score"], c["score"])
             for c in health["gate_crossings"]],
            [("135-sleep-kit.png", 4.0, 6.0),
             ("243-health-kit.png", 2.0, 8.0)])

    def test_trends_boundaries_and_insufficient(self):
        finance = kit_of(self.report, "finance")
        self.assertEqual(finance["delta_mean"], 0.5)  # == epsilon
        self.assertEqual(finance["trend"], "stable")
        self.assertFalse(finance["alert"])
        hubs = kit_of(self.report, "hubs")
        self.assertEqual(hubs["delta_mean"], -1.0)
        self.assertEqual(hubs["trend"], "improved")
        # New kits: insufficient trend, but local-ai breaches the
        # gate on arrival and alerts; calm privacy does not.
        local_ai = kit_of(self.report, "local-ai")
        self.assertEqual(local_ai["trend"], "insufficient")
        self.assertEqual(local_ai["reasons"], ["gate_breach_new"])
        self.assertTrue(local_ai["alert"])
        privacy = kit_of(self.report, "privacy")
        self.assertEqual(privacy["trend"], "insufficient")
        self.assertFalse(privacy["alert"])
        # Empty kit: insufficient, no fake numbers.
        travel = kit_of(self.report, "travel")
        self.assertEqual(travel["files"], 0)
        self.assertIsNone(travel["mean"])
        self.assertEqual(travel["trend"], "insufficient")

    def test_estimates_excluded_and_counted(self):
        news = kit_of(self.report, "news")
        # The v34 estimate (40) never becomes a previous mean.
        self.assertIsNone(news["previous_mean"])
        self.assertEqual(news["previous_estimate_files"], 1)
        self.assertEqual(news["trend"], "insufficient")
        self.assertEqual(
            self.report["summary"]["estimates_excluded_previous"], 1)

    def test_unmapped_counted_never_dropped(self):
        unmapped = kit_of(self.report, "unmapped")
        self.assertEqual(unmapped["files"], 1)
        self.assertEqual(unmapped["mean"], 3.2)
        self.assertEqual(unmapped["trend"], "stable")
        s = self.report["summary"]
        self.assertEqual(s["files_latest"], 8)
        self.assertEqual(s["mapped"] + s["unmapped"], 8)
        self.assertEqual(s["unmapped"], 1)
        self.assertEqual(s["alerts"], ["local-ai", "health"])
        self.assertFalse(s["gate_passed"])

    def test_arabic_lines_exact(self):
        self.assertEqual(
            kit_of(self.report, "health")["summary_line_ar"],
            "صحة: متوسط ٧ (أعلى ٨، ٢ ملفات) — بيتدهور، "
            "التغيّر +٤. تنبيه تدهور.")
        self.assertEqual(
            kit_of(self.report, "finance")["summary_line_ar"],
            "مالية: متوسط ١٫٥ (أعلى ١٫٥، ١ ملفات) — ثابت، "
            "التغيّر +٠٫٥.")
        self.assertEqual(
            self.report["summary"]["verdict_ar"],
            "درجات السلوب لكل مجموعة: آخر قياس v35 مقابل v34 — "
            "تنبيهات تدهور: ٢ (ذكاء محلي، صحة)، ملفات غير "
            "مصنّفة: ١ من ٨.")

    def test_json_shape_round_trip(self):
        blob = json.dumps(self.report, ensure_ascii=False)
        again = json.loads(blob)
        self.assertEqual(again, self.report)
        self.assertEqual(again["schema"], "sukoon-slop-kit-scores/1")
        self.assertEqual(again["config"],
                         {"mean_threshold": 2.0,
                          "stable_epsilon": 0.5, "ship_gate": 5.0})
        self.assertEqual([k["kit"] for k in again["kits"]], ks.KIT_IDS)


class AlertRules(unittest.TestCase):
    def test_mean_jump_exactly_at_threshold_alerts(self):
        runs = history_of({
            "267-news-kit.png": [("v34", 1.0), ("v35", 3.0)],
        })["entries"]
        news = kit_of(ks.analyze_kits(runs), "news")
        self.assertEqual(news["delta_mean"], 2.0)
        self.assertEqual(news["reasons"], ["mean_jump"])
        self.assertTrue(news["alert"])

    def test_already_over_gate_is_breach_not_new_alert(self):
        runs = history_of({
            "267-news-kit.png": [("v34", 20.0), ("v35", 21.0)],
        })["entries"]
        report = ks.analyze_kits(runs)
        news = kit_of(report, "news")
        self.assertEqual(len(news["gate_breaches"]), 1)
        self.assertEqual(news["gate_crossings"], [])
        self.assertEqual(news["trend"], "degraded")  # delta 1 > 0.5
        self.assertFalse(news["alert"])  # but under mean threshold
        self.assertTrue(report["summary"]["gate_passed"])

    def test_single_run_all_insufficient_not_clean(self):
        runs = history_of({
            "267-news-kit.png": [("v35", 1.0)],
        })["entries"]
        report = ks.analyze_kits(runs)
        self.assertIsNone(report["previous_version"])
        self.assertEqual(kit_of(report, "news")["trend"],
                         "insufficient")
        self.assertIn("insufficient", report["summary"]["verdict_en"])

    def test_no_measured_runs(self):
        runs = history_of({
            "267-news-kit.png": [("v28-baseline", 40.0,
                                  "baseline-estimate")],
        })["entries"]
        report = ks.analyze_kits(runs)
        self.assertIsNone(report["latest_version"])
        self.assertIn("not clean", report["summary"]["verdict_en"])
        self.assertEqual(report["summary"]["files_latest"], 0)

    def test_bad_config_rejected(self):
        with self.assertRaises(ValueError):
            ks.analyze_kits([], mean_threshold=-1)
        with self.assertRaises(ValueError):
            ks.analyze_kits([], ship_gate=float("nan"))


class Cli(unittest.TestCase):
    def _write_history(self, tmp, runs):
        path = os.path.join(tmp, "slop_history.json")
        with open(path, "w", encoding="utf-8") as fh:
            json.dump({"version": 1, "entries": runs}, fh)
        return path

    def test_cli_exit_1_on_alert_0_when_calm(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = self._write_history(tmp, shared_runs())
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                code = ks.main(["--history", path, "--json"])
            self.assertEqual(code, 1)
            self.assertEqual(json.loads(out.getvalue())["summary"]
                             ["alerts"], ["local-ai", "health"])
            calm = history_of({
                "267-news-kit.png": [("v34", 2.0), ("v35", 1.0)],
            })["entries"]
            path = self._write_history(tmp, calm)
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(ks.main(["--history", path]), 0)

    def test_cli_bad_history_exit_2(self):
        with tempfile.TemporaryDirectory() as tmp:
            with contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(
                    ks.main(["--history",
                             os.path.join(tmp, "missing.json")]), 2)

    def test_screenshots_dir_scores_and_alerts(self):
        with tempfile.TemporaryDirectory() as tmp:
            history = self._write_history(tmp, history_of({
                "283-local-ai.png": [("v34", 1.0)],
                "284-privacy.png": [("v34", 1.0)],
            })["entries"])
            shots = os.path.join(tmp, "shots")
            os.makedirs(shots)
            # Sloppy local-ai (gate breach crossing), calm privacy,
            # plus a non-PNG that must be counted as ignored.
            sc.write_png(os.path.join(shots, "283-local-ai.png"),
                         240, 320, slop_pixel)
            sc.write_png(os.path.join(shots, "284-privacy.png"),
                         240, 320, calm_pixel)
            with open(os.path.join(shots, "notes.txt"), "w") as fh:
                fh.write("not a screenshot")
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                code = ks.main(["--history", history,
                                "--screenshots", shots,
                                "--label", "v35", "--json"])
            self.assertEqual(code, 1)
            report = json.loads(out.getvalue())
            self.assertEqual(report["latest_version"], "v35")
            self.assertEqual(report["previous_version"], "v34")
            self.assertEqual(report["summary"]["ignored_non_png"], 1)
            local_ai = kit_of(report, "local-ai")
            self.assertGreater(local_ai["mean"], 5.0)
            self.assertIn("gate_crossing", local_ai["reasons"])
            self.assertFalse(kit_of(report, "privacy")["alert"])

    def test_screenshots_duplicate_basename_exit_2(self):
        with tempfile.TemporaryDirectory() as tmp:
            history = self._write_history(tmp, [])
            shots = os.path.join(tmp, "shots")
            os.makedirs(os.path.join(shots, "a"))
            os.makedirs(os.path.join(shots, "b"))
            for sub in ("a", "b"):
                sc.write_png(os.path.join(shots, sub, "283-local-ai.png"),
                             60, 80, calm_pixel)
            with contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(
                    ks.main(["--history", history,
                             "--screenshots", shots]), 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
