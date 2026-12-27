#!/usr/bin/env python3
"""Sukoon slop code checker — static Dart anti-slop gate.

Scans Dart source for the moves that make generated UI look
generated, and reports each finding with a concrete fix and a
score. Gate: score <= 5 (of 30) passes, same as the design audit.

Usage:
    python3 tool/slop_code_checker.py lib/ example/lib/
    python3 tool/slop_code_checker.py --json path/to/file.dart
    python3 tool/slop_code_checker.py --max-score 5 lib/

Exit code 0 = pass, 1 = over gate, 2 = usage error.
Original Sukoon tooling; no third-party code.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import asdict, dataclass
from pathlib import Path

ARABIC = re.compile(r"[\u0600-\u06FF]")
EMOJI = re.compile(
    "[\U0001F300-\U0001FAFF\u2600-\u27BF\uFE0F]"
)
COLOR_LITERAL = re.compile(r"Color\(0x[0-9A-Fa-f]{6,8}\)")
GRADIENT = re.compile(r"\b(LinearGradient|RadialGradient|SweepGradient)\s*\(")
GLOW_SHADOW = re.compile(
    r"BoxShadow\((?P<body>(?:[^()]|\([^()]*\))*)\)", re.DOTALL
)
BLUR = re.compile(r"blurRadius:\s*([0-9]+(?:\.[0-9]+)?)")
COLORED_SHADOW = re.compile(
    r"color:\s*(?!Colors\.black|Colors\.transparent|Color\(0x[0-9A-Fa-f]{2}000000\))"
)
CARD = re.compile(r"\bCard\s*\(")
LETTER_SPACING = re.compile(r"letterSpacing:\s*(-?[0-9.]+)")
FAKE_METRIC = re.compile(
    r"['\"][^'\"]*(\+\d{2,}%|\d{2,}k\+?\s*(users|مستخدم)|"
    r"98%|99\.9%|4\.9\s*★|⭐\s*4\.)[^'\"]*['\"]"
)
NEON = re.compile(
    r"Color\(0xFF(00FF[0-9A-F]{2}|FF00FF|00FFFF|39FF14|FF1493)\)",
    re.IGNORECASE,
)


@dataclass
class Finding:
    file: str
    line: int
    rule: str
    points: int
    message: str
    fix: str


def _line_of(text: str, pos: int) -> int:
    return text.count("\n", 0, pos) + 1


def check_source(path: str, text: str) -> list[Finding]:
    findings: list[Finding] = []

    def add(pos, rule, points, message, fix):
        findings.append(Finding(path, _line_of(text, pos), rule,
                                points, message, fix))

    # Gradients: the #1 generated-UI tell.
    for m in GRADIENT.finditer(text):
        add(m.start(), "gradient", 3,
            f"{m.group(1)} — gradients are slop in Sukoon identity.",
            "Use a solid surface from SukoonSurfaces / one hue world "
            "(SukoonHueWorld tint/surface).")

    # Glow: colored shadow with a large blur.
    for m in GLOW_SHADOW.finditer(text):
        body = m.group("body")
        blur = BLUR.search(body)
        if blur and float(blur.group(1)) >= 16 and COLORED_SHADOW.search(body):
            add(m.start(), "glow", 3,
                f"Colored BoxShadow blur {blur.group(1)} reads as glow.",
                "Drop the shadow or use a hairline border + surface "
                "level (SukoonSmartCard). No glow, ever.")

    # Neon literals.
    for m in NEON.finditer(text):
        add(m.start(), "neon", 2,
            f"Neon literal {m.group(0)}.",
            "Route accents through SukoonAccentGuard.clampAccent "
            "or use the world's primary.")

    # Equal card stacks: 3+ Card( in one file region.
    cards = list(CARD.finditer(text))
    if len(cards) >= 3:
        add(cards[2].start(), "equal-cards", 2,
            f"{len(cards)} Card widgets — equal card stacks flatten "
            "hierarchy.",
            "Use a ledger (hairline rows), a shelf "
            "(SukoonSectionShelf) or one hero + quiet rows.")

    # Emoji as icons / in UI strings.
    for m in EMOJI.finditer(text):
        add(m.start(), "emoji-icon", 2,
            "Emoji in UI source — emoji are not icons.",
            "Use Icons.* or SukoonBrandIcon real logos.")

    # Many distinct raw colors = no token discipline / many accents.
    colors = {c.group(0).lower() for c in COLOR_LITERAL.finditer(text)}
    if len(colors) > 8:
        first = COLOR_LITERAL.search(text)
        add(first.start() if first else 0, "many-colors", 2,
            f"{len(colors)} distinct Color(0x..) literals — palette "
            "is not coming from tokens.",
            "Pick ONE SukoonHueWorld; surfaces from SukoonSurfaces, "
            "one clamped accent, gold seed micro only.")

    # Letter-spacing near Arabic strings (breaks Arabic shaping).
    for m in LETTER_SPACING.finditer(text):
        window = text[max(0, m.start() - 400): m.end() + 400]
        if ARABIC.search(window):
            add(m.start(), "arabic-letter-spacing", 2,
                "letterSpacing near Arabic text breaks letter joining.",
                "Remove letterSpacing; use SukoonType scale "
                "(Arabic line-height, zero tracking).")

    # Fake metrics / invented social proof.
    for m in FAKE_METRIC.finditer(text):
        add(m.start(), "fake-metric", 2,
            f"Possible invented metric: {m.group(0)[:60]}",
            "Show only numbers computed from data on screen; "
            "label demo data as demo.")

    # Cards inside cards (rough nesting heuristic).
    if re.search(r"Card\([^)]*child:\s*(?:Column|Padding|Container)"
                 r"[^)]*Card\(", text, re.DOTALL):
        m = CARD.search(text)
        add(m.start() if m else 0, "cards-in-cards", 2,
            "Card nested inside a Card.",
            "One surface level per region; inner content sits on "
            "hairlines, not another card.")

    # Fake system bars: the phone draws its own status/navigation
    # bars; drawing a copy duplicates them on screen (v72 bug).
    for m in re.finditer(r"SukoonSimulatedSystemBars\s*\(", text):
        window = text[m.start():m.start() + 300]
        before = text[max(0, m.start() - 300):m.start()]
        if "enabled: true" in window and "illustration" not in before \
                and "test" not in path:
            add(m.start(), "fake-system-bars", 5,
                "Simulated system bars enabled in app code — they "
                "duplicate the phone's real bars.",
                "Leave enabled at its default (screenshot builds "
                "only, --dart-define=SUKOON_SIMULATE_SYSTEM_BARS="
                "true). Real bars: SukoonSystemBars transparent.")
    if ("Icons.wifi" in text and "signal_cellular" in text
            and "9:41" in text
            and "sukoonSimulateSystemBarsForScreenshots" not in text
            and "class SukoonSimulatedSystemBars" not in text):
        add(text.index("9:41"), "fake-system-bars", 5,
            "Hand-drawn status bar (clock + signal + wifi) in app "
            "code duplicates the phone's real status bar.",
            "Delete it; use SukoonEdgeScaffold behind the real "
            "transparent bars. Gate screenshot mocks behind "
            "sukoonSimulateSystemBarsForScreenshots.")

    return findings


def collect(paths: list[str]) -> list[Path]:
    files: list[Path] = []
    for p in paths:
        path = Path(p)
        if path.is_dir():
            files.extend(sorted(path.rglob("*.dart")))
        elif path.suffix == ".dart" and path.exists():
            files.append(path)
    return files


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("paths", nargs="+", help="Dart files or directories")
    ap.add_argument("--json", action="store_true", help="JSON output")
    ap.add_argument("--max-score", type=int, default=5,
                    help="gate: score must be <= this (default 5)")
    args = ap.parse_args(argv)

    files = collect(args.paths)
    if not files:
        print("no .dart files found", file=sys.stderr)
        return 2

    all_findings: list[Finding] = []
    for f in files:
        all_findings.extend(
            check_source(str(f), f.read_text(encoding="utf-8",
                                             errors="replace")))
    score = min(30, sum(f.points for f in all_findings))
    passed = score <= args.max_score

    if args.json:
        print(json.dumps({
            "score": score,
            "max_score": 30,
            "gate": args.max_score,
            "passed": passed,
            "files": len(files),
            "findings": [asdict(f) for f in all_findings],
        }, ensure_ascii=False, indent=2))
    else:
        for f in all_findings:
            print(f"{f.file}:{f.line} [{f.rule} +{f.points}] {f.message}")
            print(f"    fix: {f.fix}")
        verdict = "PASS" if passed else "FAIL — redesign, do not ship"
        print(f"\nslop score {score}/30 (gate <={args.max_score}) "
              f"across {len(files)} file(s): {verdict}")
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
