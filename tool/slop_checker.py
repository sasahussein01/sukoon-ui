#!/usr/bin/env python3
"""Sukoon UI v28 slop checker — heuristics, honestly labelled.

Two halves:

1. Image analysis on screenshots (pure stdlib PNG decoder, no PIL):
   - saturation profile (mean / p95) — slop screens are loud;
   - gradient-ish variance: smooth multi-hue fields (blobs/glow)
     raise the count of mid-saturation hue buckets with soft edges;
   - accent color count: distinct saturated hue buckets above a
     pixel share — one accent (sage) + gold seed should be ~2;
   - contrast: darkest vs lightest luminance percentiles;
   - whitespace ratio: share of near-background pixels;
   - emoji-like color clusters: many small, highly saturated,
     multi-hue blobs (a heuristic flag, not emoji detection);
   - equal-card-stack: >=3 wide horizontal bands (rows mostly
     non-background) of near-equal height — the identical-pills
     stack from docs/ANTI_SLOP.md item 5 / rule 2;
   - dark-mode calibration: a dark screenshot (low mean + border
     luminance) is judged with dark thresholds (THRESHOLDS below).
     Dark sage/olive surfaces inflate HSV saturation, so the mean-
     saturation bar rises; in exchange the gradient bar drops and
     a saturated-pixel-share "dark glow" check is added, so a calm
     dark archive passes while dark glow/gradient slop still fails.

2. Code checks on Dart sources:
   - letterSpacing in a TextStyle near Arabic text (breaks joining);
   - gradient text hints (ShaderMask / foreground Paint gradient);
   - nested-card hints (Card inside Card / Container decoration
     stacks) — counted, not proven;
   - hype phrases (Arabic + English) from docs/ANTI_SLOP.md;
   - glow hints (BoxShadow with colored blur / spread);
   - equal-card-stack: >=3 same-height (>=48) Container/SizedBox/
     Card blocks among the literal children of one Column/ListView,
     or one such template repeated by List.generate/itemCount.

Output: human report or --json. Exit 1 when any check fails its
threshold, so CI can gate. Heuristics flag screens for a human
audit (15-item model in docs/ANTI_SLOP.md); they do not replace it.

Usage:
  python3 tool/slop_checker.py screenshots/*.png
  python3 tool/slop_checker.py --code example/lib lib/src/sukoon/v27
  python3 tool/slop_checker.py --json shot.png --code example/lib
"""
import argparse
import colorsys
import json
import math
import os
import re
import struct
import sys
import zlib
from collections import Counter

# ---------------------------------------------------------------- PNG decode

def read_png(path):
    """Decode an 8-bit RGB/RGBA/gray PNG to (w, h, [(r,g,b), ...]).

    Stdlib only. Supports color types 0, 2, 6 and filters 0-4,
    non-interlaced (what golden tests and screenshot tools emit).
    Raises ValueError on anything else instead of guessing.
    """
    try:
        from PIL import Image  # optional fast path; stdlib fallback below
        with Image.open(path) as img:
            rgb = img.convert("RGB")
            return rgb.width, rgb.height, list(rgb.getdata())
    except ImportError:
        pass
    with open(path, "rb") as fh:
        data = fh.read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: not a PNG")
    pos = 8
    width = height = bit_depth = color_type = None
    idat = bytearray()
    palette = None
    while pos + 8 <= len(data):
        (length,) = struct.unpack(">I", data[pos:pos + 4])
        ctype = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + length]
        if ctype == b"IHDR":
            width, height, bit_depth, color_type = struct.unpack(
                ">IIBB", chunk[:10])
            interlace = chunk[12]
            if interlace:
                raise ValueError(f"{path}: interlaced PNG not supported")
        elif ctype == b"PLTE":
            palette = [tuple(chunk[i:i + 3]) for i in range(0, len(chunk), 3)]
        elif ctype == b"IDAT":
            idat.extend(chunk)
        elif ctype == b"IEND":
            break
        pos += 12 + length
    if width is None:
        raise ValueError(f"{path}: missing IHDR")
    if bit_depth != 8:
        raise ValueError(f"{path}: bit depth {bit_depth} not supported")
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}.get(color_type)
    if channels is None:
        raise ValueError(f"{path}: color type {color_type} not supported")
    raw = zlib.decompress(bytes(idat))
    stride = width * channels
    pixels = []
    prev = bytearray(stride)
    offset = 0
    for _y in range(height):
        ftype = raw[offset]
        offset += 1
        row = bytearray(raw[offset:offset + stride])
        offset += stride
        if ftype == 1:
            for i in range(channels, stride):
                row[i] = (row[i] + row[i - channels]) & 0xFF
        elif ftype == 2:
            for i in range(stride):
                row[i] = (row[i] + prev[i]) & 0xFF
        elif ftype == 3:
            for i in range(stride):
                left = row[i - channels] if i >= channels else 0
                row[i] = (row[i] + ((left + prev[i]) >> 1)) & 0xFF
        elif ftype == 4:
            for i in range(stride):
                a = row[i - channels] if i >= channels else 0
                b = prev[i]
                c = prev[i - channels] if i >= channels else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                row[i] = (row[i] + pred) & 0xFF
        elif ftype != 0:
            raise ValueError(f"{path}: unknown filter {ftype}")
        prev = row
        for x in range(width):
            i = x * channels
            if color_type == 6 or color_type == 2:
                pixels.append((row[i], row[i + 1], row[i + 2]))
            elif color_type == 0 or color_type == 4:
                pixels.append((row[i], row[i], row[i]))
            elif color_type == 3:
                pixels.append(palette[row[i]])
    return width, height, pixels


def write_png(path, width, height, pixel_fn):
    """Tiny PNG writer for test fixtures (RGB, filter 0)."""
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        for x in range(width):
            raw.extend(pixel_fn(x, y))

    def chunk(ctype, payload):
        return (struct.pack(">I", len(payload)) + ctype + payload
                + struct.pack(">I", zlib.crc32(ctype + payload) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(bytes(raw)))
           + chunk(b"IEND", b""))
    with open(path, "wb") as fh:
        fh.write(png)
    return path

# ---------------------------------------------------------------- image checks

def _luminance(r, g, b):
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0


# Calibrated thresholds per mode (v28). Light values are the v27
# calibration (214-225 PASS, 179/198 FAIL). Dark: mean saturation
# rises because dark sage/olive surfaces sit at HSV s~=0.29-0.37
# even when calm (v28 dark archive measures 0.366, satShare 0); gradient drops and saturated_share (pixels with
# s>0.5, v>0.2) is gated, because glow on black dilutes mean
# saturation with background while covering a large saturated area.
# Legacy dark glow screens 08/13/99 measure saturated_share
# 0.23-0.35; calm dark 48 measures 0.009 — bar at 0.12.
THRESHOLDS = {
    "light": {"mean_saturation": 0.25, "gradient_score": 0.55,
              "accent_hue_buckets": 3, "contrast": 4.5,
              "whitespace_ratio": 0.18, "saturated_share": None},
    "dark": {"mean_saturation": 0.40, "gradient_score": 0.50,
             "accent_hue_buckets": 3, "contrast": 4.5,
             "whitespace_ratio": 0.18, "saturated_share": 0.12},
}
# Dark when both the whole frame and the page background (border)
# are dark. Border, not most-common color: on 198 the dark pills
# cover 57% of pixels, so most-common is the card color, while the
# border is still the cream page. 198 therefore stays "light" and
# is caught by the equal-card-stack check, not dark calibration.
DARK_MEAN_LUMINANCE = 0.35
DARK_BACKGROUND_LUMINANCE = 0.30

# Equal-card-stack (image): a band is a run of rows where >=45% of
# sampled pixels differ from the page background (a wide solid
# card; sparse ledger text never reaches 45%). Bands shorter than
# max(18px, 3.5% of height) are text/rules, taller than 30% are
# heroes/panels. >=3 bands within +-6% height = identical stack
# (ANTI_SLOP rule 2 bans 3+ identical siblings). Calibration:
# 214-225 have zero bands; 198 has 6 bands of exactly 216px;
# 179 has only 2 equal bands (354px) and fails on saturation.
STACK_ROW_COVERAGE = 0.45
STACK_MIN_BANDS = 3
STACK_HEIGHT_TOLERANCE = 0.06


def _border_background(width, height, pixels):
    """Page background as the most common coarse color on the frame
    border. Returns ((r,g,b) coarse buckets, luminance)."""
    border = []
    for x in range(0, width, 4):
        border.append(pixels[x])
        border.append(pixels[(height - 1) * width + x])
    for y in range(0, height, 4):
        border.append(pixels[y * width])
        border.append(pixels[y * width + width - 1])
    bg = Counter((r >> 4, g >> 4, b >> 4) for r, g, b in border) \
        .most_common(1)[0][0]
    lum = _luminance(bg[0] * 16 + 8, bg[1] * 16 + 8, bg[2] * 16 + 8)
    return bg, lum


def _equal_card_bands(width, height, pixels, bg):
    """Wide non-background horizontal bands + largest equal-height
    cluster. Rows/cols are subsampled on large screenshots; band
    heights are reported in original pixels (approximate)."""
    row_step = max(1, height // 1000)
    col_step = max(1, width // 400)
    min_band = max(18.0, height * 0.035)
    max_band = height * 0.30
    bands = []
    start = None
    rows = list(range(0, height, row_step)) + [height]
    for y in rows:
        coverage = 0.0
        if y < height:
            row = pixels[y * width:(y + 1) * width:col_step]
            diff = sum(
                1 for r, g, b in row
                if abs((r >> 4) - bg[0]) + abs((g >> 4) - bg[1])
                + abs((b >> 4) - bg[2]) >= 3)
            coverage = diff / len(row) if row else 0.0
        if coverage >= STACK_ROW_COVERAGE and start is None:
            start = y
        elif coverage < STACK_ROW_COVERAGE and start is not None:
            band_h = y - start
            if min_band <= band_h <= max_band:
                bands.append(band_h)
            start = None
    # Largest cluster of heights within tolerance of each other.
    best = []
    for h in bands:
        tol = max(4.0, h * STACK_HEIGHT_TOLERANCE)
        cluster = [b for b in bands if abs(b - h) <= tol]
        if len(cluster) > len(best):
            best = cluster
    return {
        "band_heights_px": bands,
        "equal_band_count": len(best),
        "equal_band_height_px": (round(sum(best) / len(best))
                                 if best else None),
        "flagged": len(best) >= STACK_MIN_BANDS,
    }


def analyze_image(path, sample_step=None):
    """Heuristic slop metrics for one screenshot. See module docstring."""
    width, height, pixels = read_png(path)
    total = len(pixels)
    # Sample large screenshots deterministically (every Nth pixel).
    step = sample_step or max(1, total // 60000)
    sample = pixels[::step]
    n = len(sample)

    sats = []
    hues = Counter()          # saturated hue buckets (12 x 30deg)
    lums = []
    color_counts = Counter()
    saturated = 0             # s>0.5, v>0.2: glow/confetti pixels
    for r, g, b in sample:
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        sats.append(s)
        lums.append(_luminance(r, g, b))
        color_counts[(r >> 4, g >> 4, b >> 4)] += 1
        if s > 0.5 and v > 0.2:
            saturated += 1
        if s > 0.28 and 0.15 < v < 0.98:
            hues[int(h * 12) % 12] += 1
    saturated_share = saturated / n
    mean_lum = sum(lums) / n
    border_bg, border_lum = _border_background(width, height, pixels)
    mode = ("dark" if mean_lum <= DARK_MEAN_LUMINANCE
            and border_lum <= DARK_BACKGROUND_LUMINANCE else "light")
    limits = THRESHOLDS[mode]
    stack = _equal_card_bands(width, height, pixels, border_bg)
    sats_sorted = sorted(sats)
    lums_sorted = sorted(lums)
    mean_sat = sum(sats) / n
    p95_sat = sats_sorted[int(n * 0.95)]
    # Accent buckets: hue buckets holding >0.4% of sampled pixels.
    accent_buckets = {k: c for k, c in hues.items() if c / n > 0.004}
    # Background = most common coarse color; whitespace = its share
    # plus near-identical luminance neighbours.
    bg, bg_count = color_counts.most_common(1)[0]
    whitespace = bg_count / n
    # Gradient-ish: many distinct coarse colors + high mean saturation
    # in smooth fields. Solid-surface screens have few coarse colors.
    distinct = len(color_counts)
    gradient_score = min(1.0, distinct / 160.0) * (0.4 + 0.6 * min(1.0, mean_sat * 2.2))
    # Contrast: p0.5 vs p99.5 luminance ratio (WCAG-ish, heuristic).
    # p2/p98 misses dark text on calm screens where ink is <2% of
    # pixels — calibrated on v27 screenshots (docs/ANTI_SLOP.md).
    lo = lums_sorted[int(n * 0.005)] + 0.05
    hi = lums_sorted[int(n * 0.995)] + 0.05
    contrast = hi / lo
    # Emoji-like clusters: small saturated multi-hue presence. Many
    # accent buckets each tiny = icon/emoji confetti, not one accent.
    tiny_buckets = sum(1 for c in hues.values() if 0.0005 < c / n <= 0.004)
    emoji_like = tiny_buckets >= 5 and len(accent_buckets) >= 4

    findings = []
    if len(accent_buckets) > limits["accent_hue_buckets"]:
        findings.append(
            f"accent colors: {len(accent_buckets)} saturated hue buckets "
            f"(>0.4% each) — one accent + gold seed expected")
    if mean_sat > limits["mean_saturation"]:
        findings.append(
            f"mean saturation {mean_sat:.2f} > "
            f"{limits['mean_saturation']} ({mode}) — loud screen")
    if gradient_score > limits["gradient_score"]:
        findings.append(
            f"gradient-ish variance {gradient_score:.2f} > "
            f"{limits['gradient_score']} ({mode}, {distinct} coarse "
            f"colors) — blobs/gradient fields?")
    if (limits["saturated_share"] is not None
            and saturated_share > limits["saturated_share"]):
        findings.append(
            f"dark glow: {saturated_share:.0%} saturated pixels "
            f"(s>0.5) > {limits['saturated_share']:.0%} — glow/blob "
            f"field on dark, not a calm dark surface")
    if contrast < limits["contrast"]:
        findings.append(f"luminance contrast p0.5/p99.5 {contrast:.1f}:1 < 4.5:1")
    if whitespace < limits["whitespace_ratio"]:
        findings.append(
            f"whitespace/background share {whitespace:.0%} — crowded")
    if emoji_like:
        findings.append(
            "emoji-like color clusters: many tiny saturated hue buckets")
    if stack["flagged"]:
        findings.append(
            f"equal-card-stack: {stack['equal_band_count']} wide bands "
            f"of ~{stack['equal_band_height_px']}px (bands "
            f"{stack['band_heights_px']}) — identical cards/pills, "
            f"use asymmetric spans or ledger rows")
    return {
        "file": path,
        "width": width,
        "height": height,
        "mode": mode,
        "mean_luminance": round(mean_lum, 3),
        "background_luminance": round(border_lum, 3),
        "mean_saturation": round(mean_sat, 3),
        "p95_saturation": round(p95_sat, 3),
        "saturated_share": round(saturated_share, 3),
        "accent_hue_buckets": len(accent_buckets),
        "distinct_coarse_colors": distinct,
        "gradient_score": round(gradient_score, 3),
        "contrast_p05_p995": round(contrast, 2),
        "whitespace_ratio": round(whitespace, 3),
        "emoji_like_clusters": emoji_like,
        "equal_card_stack": stack,
        "thresholds": limits,
        "findings": findings,
        "passed": not findings,
    }

# ---------------------------------------------------------------- code checks

ARABIC_RE = re.compile(r"[\u0600-\u06FF]")
HYPE_PHRASES = [
    "تجربة رائعة", "كل ما تحتاجه", "ثورة في", "الأفضل على الإطلاق",
    "supercharge", "revolutionize", "game-changer", "seamless experience",
    "unlock the power", "elevate your",
]
GRADIENT_TEXT_RE = re.compile(
    r"ShaderMask|foreground:\s*Paint\(\)[^)]*shader|createShader")
LETTER_SPACING_RE = re.compile(r"letterSpacing:\s*(-?[0-9.]+)")
GLOW_RE = re.compile(
    r"BoxShadow\([^)]*(blurRadius:\s*(2[4-9]|[3-9][0-9])|spreadRadius:\s*[1-9])",
    re.S)
CARD_RE = re.compile(r"\b(Card|Container|SukoonGlassCard|_dark|_Panel)\s*\(")

# Equal-card-stack (code): >=3 card-ish blocks with the same explicit
# height (>=48, so spacers/rules don't count; heights within 2px)
# among the literal children of one Column/ListView/Wrap, or one
# such template repeated >=3 times by List.generate / itemCount.
# Ledger rows (SukoonSpecimenRow, ListTile, Row) are deliberately
# not card-ish: repeated ledger rows are the anti-slop pattern.
STACK_MIN_HEIGHT = 48
STACK_MIN_BLOCKS = 3
STACK_WIDGET_RE = re.compile(
    r"\b(Container|Card|SizedBox|\w*Card|\w*Panel|_dark)\s*\(")
HEIGHT_RE = re.compile(r"\bheight:\s*([0-9]+(?:\.[0-9]+)?)\b")
CHILDREN_RE = re.compile(r"\bchildren:\s*(?:<[^>]*>)?\s*\[")
GENERATE_RE = re.compile(r"\bList\.generate\(\s*([0-9]+)\s*,")
ITEM_COUNT_RE = re.compile(r"\bitemCount:\s*([0-9]+)\b")


def _scan_bracket(text, start):
    """Index just past the bracket matching text[start] ('[' or '('),
    skipping Dart strings and comments. len(text) if unbalanced."""
    pairs = {"[": "]", "(": ")", "{": "}"}
    stack = [pairs[text[start]]]
    i = start + 1
    while i < len(text) and stack:
        ch = text[i]
        if text.startswith("//", i):
            nl = text.find("\n", i)
            i = len(text) if nl < 0 else nl
        elif text.startswith("/*", i):
            end = text.find("*/", i + 2)
            i = len(text) if end < 0 else end + 2
        elif ch in "'\"":
            quote = ch * 3 if text.startswith(ch * 3, i) else ch
            i += len(quote)
            while i < len(text) and not text.startswith(quote, i):
                i += 2 if text[i] == "\\" else 1
            i += len(quote)
        elif ch in pairs:
            stack.append(pairs[ch])
            i += 1
        elif ch == stack[-1]:
            stack.pop()
            i += 1
        else:
            i += 1
    return i


def _split_top_level(body, base_offset):
    """Split a children-list body on top-level commas.
    Returns [(offset, element_text), ...]."""
    elements = []
    depth = 0
    start = 0
    i = 0
    while i < len(body):
        ch = body[i]
        if body.startswith("//", i):
            nl = body.find("\n", i)
            i = len(body) if nl < 0 else nl
            continue
        if ch in "'\"":
            quote = ch * 3 if body.startswith(ch * 3, i) else ch
            i += len(quote)
            while i < len(body) and not body.startswith(quote, i):
                i += 2 if body[i] == "\\" else 1
            i += len(quote)
            continue
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == "," and depth == 0:
            elements.append((base_offset + start, body[start:i]))
            start = i + 1
        i += 1
    if body[start:].strip():
        elements.append((base_offset + start, body[start:]))
    return elements


def _element_card_height(element):
    """Explicit card height of one children element, or None.
    A bare SizedBox spacer (no child) is spacing, not a card."""
    widget = STACK_WIDGET_RE.search(element)
    if not widget:
        return None
    if widget.group(1) == "SizedBox" and "child:" not in element:
        return None
    for m in HEIGHT_RE.finditer(element):
        height = float(m.group(1))
        if height >= STACK_MIN_HEIGHT:
            return height
    return None


def _equal_card_stack_findings(text):
    findings = []

    def report(offset, count, height, where):
        findings.append({
            "line": text[:offset].count("\n") + 1,
            "kind": "equal-card-stack",
            "detail": f"{count} same-height ({height:g}px) card blocks "
                      f"{where} — identical siblings; use asymmetric "
                      f"spans or ledger rows"})

    # Literal children: [...] of a Column/ListView/Wrap/Row. Only
    # vertical stacks count, so require the enclosing widget name
    # shortly before `children:` to not be a Row.
    for m in CHILDREN_RE.finditer(text):
        before = text[max(0, m.start() - 400):m.start()]
        owner = None
        for name in ("Column", "ListView", "Wrap", "Row"):
            idx = before.rfind(name + "(")
            if idx >= 0 and (owner is None or idx > owner[0]):
                owner = (idx, name)
        if owner and owner[1] == "Row":
            continue
        open_idx = m.end() - 1
        close_idx = _scan_bracket(text, open_idx)
        body = text[open_idx + 1:close_idx - 1]
        heights = []          # (offset, height)
        for offset, element in _split_top_level(body, open_idx + 1):
            height = _element_card_height(element)
            if height is not None:
                heights.append((offset, height))
        for _offset, height in heights:
            same = [(o, h) for o, h in heights if abs(h - height) <= 2]
            if len(same) >= STACK_MIN_BLOCKS:
                report(same[0][0], len(same), height,
                       "in one children list")
                break
    # One template repeated at runtime: List.generate(n, ...) or a
    # builder with itemCount: n, whose card has an explicit height.
    for regex in (GENERATE_RE, ITEM_COUNT_RE):
        for m in regex.finditer(text):
            count = int(m.group(1))
            if count < STACK_MIN_BLOCKS:
                continue
            window = text[m.start():m.start() + 1200]
            height = _element_card_height(window)
            if height is not None:
                report(m.start(), count, height,
                       "from one repeated template")
    # De-duplicate (generate inside a children list can double-report).
    seen = set()
    unique = []
    for finding in findings:
        key = (finding["line"], finding["detail"])
        if key not in seen:
            seen.add(key)
            unique.append(finding)
    return unique


def analyze_code_file(path):
    with open(path, encoding="utf-8", errors="replace") as fh:
        text = fh.read()
    lines = text.split("\n")
    findings = []

    for i, line in enumerate(lines, 1):
        m = LETTER_SPACING_RE.search(line)
        if m and float(m.group(1)) != 0:
            window = "\n".join(lines[max(0, i - 6):i + 6])
            if ARABIC_RE.search(window):
                findings.append({
                    "line": i, "kind": "arabic-letter-spacing",
                    "detail": f"letterSpacing {m.group(1)} near Arabic text "
                              f"(breaks joining)"})
    for m in GRADIENT_TEXT_RE.finditer(text):
        line = text[:m.start()].count("\n") + 1
        findings.append({"line": line, "kind": "gradient-text-hint",
                         "detail": "ShaderMask/gradient foreground — "
                                   "headlines are one solid color"})
    for phrase in HYPE_PHRASES:
        if phrase.lower() in text.lower():
            line = text.lower()[:text.lower().index(phrase.lower())].count("\n") + 1
            findings.append({"line": line, "kind": "hype-copy",
                             "detail": f"hype phrase: {phrase}"})
    for m in GLOW_RE.finditer(text):
        line = text[:m.start()].count("\n") + 1
        findings.append({"line": line, "kind": "glow-hint",
                         "detail": "large blur/spread shadow — glow?"})
    # Nested-card hint: a Card/Container opener inside another within
    # 12 lines with a decoration — counted as a hint, not proof.
    card_lines = [i for i, l in enumerate(lines, 1) if CARD_RE.search(l)]
    nested = 0
    for a, b in zip(card_lines, card_lines[1:]):
        if b - a <= 6 and "decoration" in "\n".join(lines[a:b + 4]):
            nested += 1
    if nested >= 4:
        findings.append({
            "line": card_lines[0] if card_lines else 1,
            "kind": "nested-cards-hint",
            "detail": f"{nested} card/container nestings within 6 lines — "
                      f"cards in cards?"})
    findings.extend(_equal_card_stack_findings(text))
    return {"file": path, "findings": findings, "passed": not findings}


def analyze_code(paths):
    files = []
    for path in paths:
        if os.path.isdir(path):
            for root, _dirs, names in os.walk(path):
                if "build" in root.split(os.sep):
                    continue
                for name in sorted(names):
                    if name.endswith(".dart"):
                        files.append(os.path.join(root, name))
        elif path.endswith(".dart"):
            files.append(path)
    return [analyze_code_file(f) for f in files]

# ---------------------------------------------------------------- CLI

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("images", nargs="*", help="screenshot PNGs")
    parser.add_argument("--code", nargs="*", default=[],
                        help="Dart files/dirs to check")
    parser.add_argument("--json", action="store_true", help="JSON report")
    args = parser.parse_args(argv)
    if not args.images and not args.code:
        parser.error("give screenshot PNGs and/or --code paths")

    images = []
    for path in args.images:
        try:
            images.append(analyze_image(path))
        except (ValueError, OSError) as exc:
            images.append({"file": path, "error": str(exc), "passed": False,
                           "findings": [str(exc)]})
    code = analyze_code(args.code) if args.code else []
    passed = all(i["passed"] for i in images) and all(c["passed"] for c in code)

    if args.json:
        print(json.dumps({"images": images, "code": code,
                          "passed": passed}, ensure_ascii=False, indent=2))
    else:
        for img in images:
            status = "PASS" if img["passed"] else "SLOP?"
            print(f"[{status}] {img['file']}")
            if "width" in img:
                stack = img["equal_card_stack"]
                stack_note = (
                    f" stack={stack['equal_band_count']}x"
                    f"{stack['equal_band_height_px']}px"
                    if stack["equal_band_count"] >= 2 else "")
                print(f"  {img['width']}x{img['height']} "
                      f"mode={img['mode']} "
                      f"meanLum={img['mean_luminance']} "
                      f"sat={img['mean_saturation']} "
                      f"satShare={img['saturated_share']} "
                      f"accents={img['accent_hue_buckets']} "
                      f"gradient={img['gradient_score']} "
                      f"contrast={img['contrast_p05_p995']}:1 "
                      f"whitespace={img['whitespace_ratio']:.0%}"
                      f"{stack_note}")
            for finding in img["findings"]:
                print(f"  - {finding}")
        for entry in code:
            if entry["passed"]:
                continue
            print(f"[SLOP?] {entry['file']}")
            for finding in entry["findings"]:
                print(f"  - line {finding['line']} "
                      f"[{finding['kind']}] {finding['detail']}")
        checked = len(code)
        bad = sum(1 for c in code if not c["passed"])
        if checked:
            print(f"code: {checked - bad}/{checked} files clean")
        print("RESULT:", "PASS" if passed else "FAIL (see findings)")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
