#!/usr/bin/env python3
"""Tests for slop_code_checker: good file passes, bad file fails."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from slop_code_checker import check_source, main  # noqa: E402

GOOD = """
import 'package:sukoon_ui/sukoon_ui.dart';
class Home extends StatelessWidget {
  Widget build(c) => SukoonRhythmScaffold(
    world: SukoonHueWorld.sage,
    sections: [SukoonSmartButton(label: 'ابدأ')],
  );
}
"""

BAD = """
class Home extends StatelessWidget {
  Widget build(c) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF00FF41), Color(0xFFFF00FF)]),
      boxShadow: [BoxShadow(color: Color(0xFF00FF41), blurRadius: 32)],
    ),
    child: Column(children: [
      Card(child: Text('🚀 انطلق')),
      Card(child: Text('+250% نمو')),
      Card(child: Text('عنوان', style: TextStyle(letterSpacing: 2))),
      Text('a', style: TextStyle(color: Color(0xFF111111))),
      Text('b', style: TextStyle(color: Color(0xFF222222))),
      Text('c', style: TextStyle(color: Color(0xFF333333))),
      Text('d', style: TextStyle(color: Color(0xFF444444))),
      Text('e', style: TextStyle(color: Color(0xFF555555))),
      Text('f', style: TextStyle(color: Color(0xFF666666))),
      Text('g', style: TextStyle(color: Color(0xFF777777))),
      Text('h', style: TextStyle(color: Color(0xFF888888))),
      Text('i', style: TextStyle(color: Color(0xFF999999))),
    ]),
  );
}
"""


class CheckerTest(unittest.TestCase):
    def rules(self, src):
        return {f.rule for f in check_source("x.dart", src)}

    def test_good_file_passes_clean(self):
        self.assertEqual(check_source("good.dart", GOOD), [])

    def test_bad_file_flags_the_classics(self):
        rules = self.rules(BAD)
        for expected in ["gradient", "glow", "neon", "equal-cards",
                         "emoji-icon", "many-colors",
                         "arabic-letter-spacing", "fake-metric"]:
            self.assertIn(expected, rules)

    def test_fake_system_bars_flagged(self):
        fake = "SukoonSimulatedSystemBars(enabled: true, child: x)"
        self.assertIn("fake-system-bars", self.rules(fake))
        hand = "Text('9:41') Icon(Icons.wifi) Icon(Icons.signal_cellular_alt)"
        self.assertIn("fake-system-bars", self.rules(hand))
        gated = hand + " sukoonSimulateSystemBarsForScreenshots"
        self.assertNotIn("fake-system-bars", self.rules(gated))

    def test_score_gate_exit_codes_and_json(self):
        with tempfile.TemporaryDirectory() as d:
            good = Path(d) / "good.dart"
            bad = Path(d) / "bad.dart"
            good.write_text(GOOD, encoding="utf-8")
            bad.write_text(BAD, encoding="utf-8")
            self.assertEqual(main([str(good)]), 0)
            self.assertEqual(main([str(bad)]), 1)
            out = subprocess.run(
                [sys.executable,
                 str(Path(__file__).parent / "slop_code_checker.py"),
                 "--json", str(bad)],
                capture_output=True, text=True)
            self.assertEqual(out.returncode, 1)
            payload = json.loads(out.stdout)
            self.assertFalse(payload["passed"])
            self.assertGreater(payload["score"], 5)
            self.assertTrue(all("fix" in f for f in payload["findings"]))


if __name__ == "__main__":
    unittest.main()
