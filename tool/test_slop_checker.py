#!/usr/bin/env python3
"""Tests + synthetic fixtures for tool/slop_checker.py (v28).

Fixtures are generated, not committed binaries: a calm solid screen
(one sage accent, whitespace, dark text), a slop screen (purple
gradient + multi-hue confetti), equal/asymmetric card stacks
(image + Dart), a calm dark archive screen, a dark glow screen,
and Dart snippets for code checks. Stdlib only.
Run: python3 tool/test_slop_checker.py
"""
import colorsys
import math
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402


def calm_pixel(x, y):
    # Cream background, ink text bars, one sage accent block, gold seed.
    if 20 <= x < 90 and 20 <= y < 44:
        return (0x3E, 0x5C, 0x48)          # sage accent
    if 100 <= x < 108 and 24 <= y < 32:
        return (0xC9, 0xA8, 0x6A)          # gold seed (tiny)
    if y % 28 < 6 and 20 <= x < 200 and y > 70:
        return (0x15, 0x23, 0x1A)          # ink ledger lines
    return (0xF3, 0xEF, 0xE3)              # cream whitespace


def slop_pixel(x, y):
    # Purple-blue gradient field + saturated confetti squares.
    t = (x + y) / 480.0
    r, g, b = colorsys.hsv_to_rgb(0.72 - 0.18 * t, 0.85, 0.95)
    if (x // 24 + y // 24) % 3 == 0 and x % 24 < 14 and y % 24 < 14:
        hue = ((x // 24) * 7 + (y // 24) * 3) % 12 / 12.0
        r, g, b = colorsys.hsv_to_rgb(hue, 0.95, 1.0)
    return (int(r * 255), int(g * 255), int(b * 255))


CREAM = (0xF3, 0xEF, 0xE3)
DARK_CARD = (0x1C, 0x2B, 0x21)      # dark sage surface


def _stack_pixel(heights, gap=12, top=36):
    """Cream page with wide dark cards of the given heights."""
    spans = []
    y = top
    for h in heights:
        spans.append((y, y + h))
        y += h + gap

    def pixel(x, yy):
        if 20 <= x < 220 and any(a <= yy < b for a, b in spans):
            # One cream text bar per card, off-centre.
            if any(yy - a == 10 for a, _b in spans) and x < 150:
                return CREAM
            return DARK_CARD
        return CREAM
    return pixel


def dark_calm_pixel(x, y):
    # Dark archive: near-black sage page, asymmetric solid surfaces,
    # cream ledger text, one sage accent, one gold seed. No glow.
    if 20 <= x < 220:
        for a, b in ((36, 128), (144, 192), (212, 280)):
            if a <= y < b:
                if y - a == 12 and x < 160:
                    return CREAM            # text bar
                return (0x1B, 0x26, 0x1E)   # dark sage surface
    if 20 <= x < 76 and 300 <= y < 324:
        return (0x3E, 0x5C, 0x48)           # sage accent
    if 200 <= x < 208 and 304 <= y < 312:
        return (0xC9, 0xA8, 0x6A)           # gold seed
    if y % 24 < 4 and 20 <= x < 180 and y > 330:
        return CREAM
    return (0x10, 0x18, 0x12)               # dark page


def dark_glow_pixel(x, y):
    # Near-black page + two smooth saturated glow blobs (purple/cyan).
    base = (0x0C, 0x0A, 0x14)
    glow = 0.0
    hue = 0.78
    for cx, cy, h in ((70, 110, 0.78), (180, 250, 0.52)):
        d2 = ((x - cx) / 95.0) ** 2 + ((y - cy) / 95.0) ** 2
        strength = math.exp(-d2 * 1.6)
        if strength > glow:
            glow, hue = strength, h
    if glow < 0.04:
        return base
    r, g, b = colorsys.hsv_to_rgb(hue, 0.9, 0.25 + 0.7 * glow)
    return tuple(
        int(base[i] * (1 - glow) + c * 255 * glow)
        for i, c in enumerate((r, g, b)))


class ImageChecks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = tempfile.mkdtemp(prefix="slop-fixtures-")
        cls.calm = sc.write_png(
            os.path.join(cls.dir, "calm.png"), 240, 360, calm_pixel)
        cls.slop = sc.write_png(
            os.path.join(cls.dir, "slop.png"), 240, 360, slop_pixel)
        cls.equal_stack = sc.write_png(
            os.path.join(cls.dir, "equal-stack.png"), 240, 360,
            _stack_pixel([56, 56, 56, 56]))
        cls.asymmetric = sc.write_png(
            os.path.join(cls.dir, "asymmetric.png"), 240, 360,
            _stack_pixel([92, 40, 64, 32]))
        cls.dark_calm = sc.write_png(
            os.path.join(cls.dir, "dark-calm.png"), 240, 360,
            dark_calm_pixel)
        cls.dark_glow = sc.write_png(
            os.path.join(cls.dir, "dark-glow.png"), 240, 360,
            dark_glow_pixel)

    def test_png_roundtrip(self):
        w, h, pixels = sc.read_png(self.calm)
        self.assertEqual((w, h), (240, 360))
        self.assertEqual(len(pixels), 240 * 360)
        self.assertEqual(pixels[0], (0xF3, 0xEF, 0xE3))

    def test_calm_screen_passes(self):
        result = sc.analyze_image(self.calm)
        self.assertTrue(result["passed"], result["findings"])
        self.assertLessEqual(result["accent_hue_buckets"], 3)
        self.assertGreater(result["whitespace_ratio"], 0.4)
        self.assertGreater(result["contrast_p05_p995"], 4.5)

    def test_slop_screen_fails(self):
        result = sc.analyze_image(self.slop)
        self.assertFalse(result["passed"])
        joined = " ".join(result["findings"])
        self.assertTrue(
            "accent" in joined or "saturation" in joined
            or "gradient" in joined, joined)
        self.assertGreater(result["gradient_score"], 0.15)

    def test_equal_card_stack_image_fails(self):
        result = sc.analyze_image(self.equal_stack)
        self.assertFalse(result["passed"], result["findings"])
        self.assertTrue(result["equal_card_stack"]["flagged"])
        self.assertGreaterEqual(
            result["equal_card_stack"]["equal_band_count"], 4)
        self.assertIn("equal-card-stack", " ".join(result["findings"]))

    def test_asymmetric_stack_image_passes(self):
        result = sc.analyze_image(self.asymmetric)
        self.assertFalse(result["equal_card_stack"]["flagged"],
                         result["equal_card_stack"])
        self.assertTrue(result["passed"], result["findings"])

    def test_dark_calm_archive_passes(self):
        result = sc.analyze_image(self.dark_calm)
        self.assertEqual(result["mode"], "dark", result)
        self.assertLess(result["mean_luminance"], 0.35)
        # Dark sage surfaces inflate HSV saturation past the light
        # bar; the calibrated dark bar must absorb that.
        self.assertGreater(result["mean_saturation"], 0.25)
        self.assertLessEqual(
            result["mean_saturation"],
            result["thresholds"]["mean_saturation"])
        self.assertTrue(result["passed"], result["findings"])

    def test_dark_glow_fails(self):
        result = sc.analyze_image(self.dark_glow)
        self.assertEqual(result["mode"], "dark", result)
        self.assertFalse(result["passed"])
        joined = " ".join(result["findings"])
        self.assertTrue(
            "dark glow" in joined or "gradient" in joined
            or "saturation" in joined, joined)
        self.assertGreater(result["saturated_share"], 0.12)

    def test_light_mode_reported(self):
        result = sc.analyze_image(self.calm)
        self.assertEqual(result["mode"], "light")
        self.assertEqual(result["thresholds"]["mean_saturation"], 0.25)


class CodeChecks(unittest.TestCase):
    def _check(self, source):
        with tempfile.NamedTemporaryFile(
                "w", suffix=".dart", delete=False, encoding="utf-8") as fh:
            fh.write(source)
            path = fh.name
        try:
            return sc.analyze_code_file(path)
        finally:
            os.unlink(path)

    def test_arabic_letter_spacing_flagged(self):
        result = self._check(
            "Text('مركز الإشعارات', style: TextStyle(letterSpacing: 1.6))\n")
        kinds = [f["kind"] for f in result["findings"]]
        self.assertIn("arabic-letter-spacing", kinds)

    def test_latin_letter_spacing_ok(self):
        result = self._check(
            "Text('SUKOON UI V27', style: TextStyle(letterSpacing: 1.6))\n"
            + "\n" * 8)
        kinds = [f["kind"] for f in result["findings"]]
        self.assertNotIn("arabic-letter-spacing", kinds)

    def test_gradient_text_and_hype_flagged(self):
        result = self._check(
            "// تجربة رائعة\n"
            "ShaderMask(shaderCallback: (r) => gradient.createShader(r))\n")
        kinds = [f["kind"] for f in result["findings"]]
        self.assertIn("gradient-text-hint", kinds)
        self.assertIn("hype-copy", kinds)

    def test_equal_card_stack_code_fails(self):
        card = ("Container(height: 96, decoration: BoxDecoration("
                "color: ink), child: Text('قرار'))")
        source = ("Column(children: [\n"
                  + ",\n".join("  " + card for _ in range(4))
                  + ",\n])\n")
        result = self._check(source)
        kinds = [f["kind"] for f in result["findings"]]
        self.assertIn("equal-card-stack", kinds)
        self.assertFalse(result["passed"])

    def test_asymmetric_stack_code_passes(self):
        source = (
            "Column(children: [\n"
            "  Container(height: 128, decoration: d, child: Text('بطل')),\n"
            "  SizedBox(height: 12),\n"
            "  Container(height: 64, decoration: d, child: Text('سطر')),\n"
            "  Card(child: SizedBox(height: 88, child: Text('ثاني'))),\n"
            "  Container(height: 56, decoration: d, child: Text('أخير')),\n"
            "])\n")
        result = self._check(source)
        kinds = [f["kind"] for f in result["findings"]]
        self.assertNotIn("equal-card-stack", kinds)

    def test_repeated_template_code_fails(self):
        for source in (
            "ListView.builder(itemCount: 6, itemBuilder: (c, i) => "
            "Container(height: 96, decoration: d, child: Text('$i')))\n",
            "Column(children: List.generate(5, (i) => "
            "Container(height: 80, decoration: d, child: Text('$i'))))\n",
        ):
            result = self._check(source)
            kinds = [f["kind"] for f in result["findings"]]
            self.assertIn("equal-card-stack", kinds, source)

    def test_ledger_rows_and_spacers_pass(self):
        # Repeated ledger rows are the anti-slop pattern, and equal
        # spacers are rhythm, not cards.
        source = (
            "Column(children: [\n"
            + "".join(
                "  SukoonSpecimenRow(label: 'سطر', value: '٩٠٠٠'),\n"
                "  SizedBox(height: 12),\n" for _ in range(5))
            + "])\n")
        result = self._check(source)
        kinds = [f["kind"] for f in result["findings"]]
        self.assertNotIn("equal-card-stack", kinds)

    def test_clean_v27_style_code_passes(self):
        result = self._check(
            "Text('الإيجار ٩٠٠٠ يُحوَّل الخميس ٩ صباحًا',\n"
            "  style: TextStyle(fontSize: 15, height: 1.8))\n")
        self.assertTrue(result["passed"], result["findings"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
