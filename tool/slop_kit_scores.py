#!/usr/bin/env python3
"""Sukoon UI v35 — per-kit slop scores: where is the slop living?

tool/slop_history.py judges degradation per screenshot file. This
tool aggregates the same ledger per kit, so a release can answer
"which kit is getting louder?" instead of scanning 281 rows:

  * Every screenshot filename is mapped to exactly one bucket by
    the ordered keyword table below (first match wins): the three
    new v35 kits (local-ai / privacy / offline), the hubs and
    smart buckets, then the twelve interactive kits shipped
    across v30-v33 (health/travel/food, education/finance/
    productivity, social/commerce/media, news/sports/real-estate).
    A file matching nothing lands in `unmapped`, counted and
    listed with the same statistics — never silently dropped.
  * Per kit, for the latest measured run: file count, mean and
    max severity score, worst file, ship-gate breaches, and the
    trend vs the previous measured run (improved / stable /
    degraded / insufficient). Score = slop_report.severity from
    the history ledger; higher is worse.
  * Degradation alert (exit 1) when a kit's mean jumps by
    >= --mean-threshold (default 2.0; a kit mean moving 2 points
    is a real shift, where the per-file threshold is 5), or when
    any file crosses the ship gate (--ship-gate, default 5.0 —
    the audit gate is <= 5/30, and on the committed v33/v34
    ledgers severity <= 5 separates passed (max 3.268) from
    failed (min > 10) exactly). "Crosses" means it was at or
    under the gate in the previous measured run and is over it
    now, or it is newly measured already over the gate
    (gate_breach_new). A file that was already over the gate and
    stays over is a listed breach, not a new alert — the history
    gate already owns that regression.
  * Baseline-estimate points (score_kind != measured) are
    excluded from every mean/max/trend, exactly as in
    slop_history.py, and counted per kit so the exclusion is
    visible. A kit with no measured files in the latest run, or
    none in the previous run, reports `insufficient` — never a
    fake clean bill. With fewer than two measured runs every
    trend is insufficient and the verdict says so.
  * --screenshots DIR scores a fresh directory with
    slop_checker.analyze_image + slop_report.severity and treats
    it as the latest run (label it with --label, e.g. v35),
    judged against the latest measured run in the history. The
    history file is only read, never written; recording the run
    stays slop_history.py's job.

Keyword mapping notes (documented because it is a judgement):
matching is by whole filename token (split on non-alphanumerics,
numeric prefix ignored) or by hyphenated phrase, never by raw
substring — so `18-paywall.png` is not finance (`pay` token) and
`21-smarthome.png` is not smart. Precedence is deliberate:
v35 kits first, then hubs (`233-smart-hub.png` is a hub), then
smart (`184-smart-learning.png` is a smart feature, not the
education kit), then the twelve kits in release order. Ambiguous
families are declared in the table: sleep -> health, maps ->
travel, recipe -> food, wallet/banking/bank/pay/transactions/
budget/earn -> finance, calendar -> productivity, chat/duet ->
social, shop/store/checkout -> commerce, music/podcast/radio/
audiobook/lyrics/karaoke -> media, seat -> sports. Numeric
ranges are intentionally not used: release blocks mix kits,
smart screens, templates and hubs (242-249 holds a hub, three
kits, smart screens and templates), so a range would misclassify
what the keywords get right.

Exit codes: 0 = no degradation alerts (insufficient data still
exits 0 but says so in the verdict — it is not a clean bill),
1 = degradation alert in some kit (including unmapped),
2 = bad input (unreadable history, duplicate basenames in
--screenshots, unreadable PNGs, bad parameters).

Usage:
  python3 tool/slop_kit_scores.py [--history tool/slop_history.json]
  python3 tool/slop_kit_scores.py --screenshots DIR --label v35
  python3 tool/slop_kit_scores.py --json
"""
import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_history as sh  # noqa: E402

VERSION = "35.0.0"
SCHEMA = "sukoon-slop-kit-scores/1"
DEFAULT_MEAN_THRESHOLD = 2.0
DEFAULT_STABLE_EPSILON = 0.5
DEFAULT_SHIP_GATE = 5.0

# Ordered kit table: (id, Arabic label, phrases, tokens).
# First match wins; see the module docstring for precedence.
KITS = [
    ("local-ai", "ذكاء محلي", ("local-ai", "on-device"),
     ("llm", "ondevice")),
    ("privacy", "خصوصية", (), ("privacy", "consent", "permissions")),
    ("offline", "بدون نت", (), ("offline", "download", "downloads")),
    ("hubs", "مراكز", (), ("hub",)),
    ("smart", "ذكي", (), ("smart",)),
    ("health", "صحة", (), ("health", "sleep")),
    ("travel", "سفر", (), ("travel", "maps")),
    ("food", "أكل", (), ("food", "recipe")),
    ("education", "تعليم", (), ("education", "learning")),
    ("finance", "مالية", (),
     ("finance", "wallet", "banking", "bank", "pay",
      "transactions", "budget", "earn")),
    ("productivity", "إنتاجية", (),
     ("productivity", "tasks", "focus", "calendar")),
    ("social", "اجتماعي", (), ("social", "chat", "duet")),
    ("commerce", "تجارة", (), ("commerce", "shop", "store", "checkout")),
    ("media", "ميديا", (),
     ("media", "music", "podcast", "radio", "audiobook",
      "lyrics", "karaoke")),
    ("news", "أخبار", (), ("news",)),
    ("sports", "رياضة", (), ("sports", "seat")),
    ("real-estate", "عقارات", ("real-estate",), ("estate",)),
]
UNMAPPED = ("unmapped", "غير مصنّف", (), ())
KIT_IDS = [k[0] for k in KITS] + ["unmapped"]
_LABELS = {k[0]: k[1] for k in KITS + [UNMAPPED]}

_TOKEN_RE = re.compile(r"[^a-z0-9]+")


def kit_for_file(name):
    """Map a screenshot filename to its kit id (or 'unmapped').

    Whole-token / hyphenated-phrase matching on the lowercased
    stem; the numeric prefix is just another token and matches
    nothing. First kit in KITS order that matches wins.
    """
    stem = os.path.basename(str(name)).lower()
    if stem.endswith(".png"):
        stem = stem[:-4]
    tokens = {t for t in _TOKEN_RE.split(stem) if t}
    for kit_id, _label, phrases, words in KITS:
        if any(p in stem for p in phrases):
            return kit_id
        if tokens.intersection(words):
            return kit_id
    return "unmapped"


def _is_measured(point):
    # Mirrors slop_history: any score_kind other than 'measured'
    # (or a missing legacy kind) is an estimate.
    kind = point.get("score_kind")
    return kind is None or kind == "measured"


def _round3(value):
    return round(value, 3) if value is not None else None


# Arabic number rendering, mirrored in the Dart model so both
# sides print byte-identical summary lines for the same fixture.
_AR_DIGITS = "٠١٢٣٤٥٦٧٨٩"


def arabic_digits(value):
    sign = "−" if value < 0 else ""
    return sign + "".join(_AR_DIGITS[int(d)] for d in str(abs(value)))


def arabic_decimal(value):
    """One-decimal Arabic number: 2.5 -> '٢٫٥', 3.0 -> '٣'."""
    whole, _, frac = f"{value:.1f}".partition(".")
    if frac == "0":
        return arabic_digits(int(whole))
    return f"{arabic_digits(int(whole))}٫{arabic_digits(int(frac))}"


def _signed_arabic_decimal(value):
    return ("+" if value > 0 else "") + arabic_decimal(value)


_TREND_AR = {
    "improved": "بيتحسّن",
    "stable": "ثابت",
    "degraded": "بيتدهور",
    "insufficient": "لسه مفيش قياس سابق كفاية للحكم",
}


def _kit_summary_line_ar(kit):
    label = kit["label_ar"]
    if kit["files"] == 0:
        return (f"{label}: مفيش ملفات مقاسة في آخر قياس — "
                f"{_TREND_AR['insufficient']}.")
    line = (f"{label}: متوسط {arabic_decimal(kit['mean'])} "
            f"(أعلى {arabic_decimal(kit['max'])}، "
            f"{arabic_digits(kit['files'])} ملفات) — "
            f"{_TREND_AR[kit['trend']]}")
    if kit["delta_mean"] is not None:
        line += f"، التغيّر {_signed_arabic_decimal(kit['delta_mean'])}"
    line += "."
    if kit["alert"]:
        line += " تنبيه تدهور."
    return line


def _validate(mean_threshold, stable_epsilon, ship_gate):
    for name, value in (("mean_threshold", mean_threshold),
                        ("stable_epsilon", stable_epsilon),
                        ("ship_gate", ship_gate)):
        if value is None or value != value or value in (
                float("inf"), float("-inf")) or value < 0:
            raise ValueError(f"{name} must be finite and >= 0")


def analyze_kits(runs, mean_threshold=DEFAULT_MEAN_THRESHOLD,
                 stable_epsilon=DEFAULT_STABLE_EPSILON,
                 ship_gate=DEFAULT_SHIP_GATE, sample=False):
    """Per-kit report over history `runs` (entries shape).

    Only runs holding at least one measured point take part: the
    last is the latest run, the one before it the previous run.
    Estimates inside those runs are excluded and counted.
    """
    _validate(mean_threshold, stable_epsilon, ship_gate)
    measured_runs = []
    for entry in sorted(runs, key=lambda e: sh.version_key(e["version"])):
        measured = {n: p for n, p in entry["files"].items()
                    if _is_measured(p)}
        if measured:
            measured_runs.append((entry, measured))
    latest_entry, latest = (measured_runs[-1] if measured_runs
                            else (None, {}))
    prev_entry, previous = (measured_runs[-2]
                            if len(measured_runs) >= 2 else (None, {}))

    def bucket(files):
        grouped = {kit_id: {} for kit_id in KIT_IDS}
        estimates = {kit_id: 0 for kit_id in KIT_IDS}
        for name, point in files.items():
            kit_id = kit_for_file(name)
            if _is_measured(point):
                grouped[kit_id][name] = float(point["score"])
            else:
                estimates[kit_id] += 1
        return grouped, estimates

    latest_by_kit, latest_estimates = bucket(
        latest_entry["files"] if latest_entry else {})
    prev_by_kit, prev_estimates = bucket(
        prev_entry["files"] if prev_entry else {})

    kits = []
    for kit_id in KIT_IDS:
        scores = latest_by_kit[kit_id]
        prev_scores = prev_by_kit[kit_id]
        mean = (sum(scores.values()) / len(scores)) if scores else None
        prev_mean = (sum(prev_scores.values()) / len(prev_scores)
                     if prev_scores else None)
        delta = (mean - prev_mean
                 if mean is not None and prev_mean is not None else None)
        if delta is None:
            trend = "insufficient"
        elif delta > stable_epsilon:
            trend = "degraded"
        elif delta < -stable_epsilon:
            trend = "improved"
        else:
            trend = "stable"
        worst = (max(scores, key=lambda n: (scores[n], n))
                 if scores else None)
        breaches = [{"file": n, "score": _round3(scores[n])}
                    for n in sorted(scores) if scores[n] > ship_gate]
        crossings = []
        for name in sorted(scores):
            if scores[name] <= ship_gate:
                continue
            if name in previous:
                if float(previous[name]["score"]) <= ship_gate:
                    crossings.append({
                        "file": name,
                        "previous_score": _round3(
                            float(previous[name]["score"])),
                        "score": _round3(scores[name]),
                        "kind": "gate_crossing",
                    })
            else:
                crossings.append({
                    "file": name,
                    "previous_score": None,
                    "score": _round3(scores[name]),
                    "kind": "gate_breach_new",
                })
        reasons = []
        if delta is not None and delta >= mean_threshold:
            reasons.append("mean_jump")
        if any(c["kind"] == "gate_crossing" for c in crossings):
            reasons.append("gate_crossing")
        if any(c["kind"] == "gate_breach_new" for c in crossings):
            reasons.append("gate_breach_new")
        kit = {
            "kit": kit_id,
            "label_ar": _LABELS[kit_id],
            "files": len(scores),
            "file_scores": {n: _round3(scores[n]) for n in sorted(scores)},
            "mean": _round3(mean),
            "max": _round3(scores[worst]) if worst else None,
            "worst_file": worst,
            "previous_files": len(prev_scores),
            "previous_mean": _round3(prev_mean),
            "delta_mean": _round3(delta),
            "trend": trend,
            "alert": bool(reasons),
            "reasons": reasons,
            "gate_breaches": breaches,
            "gate_crossings": crossings,
            "estimate_files": latest_estimates[kit_id],
            "previous_estimate_files": prev_estimates[kit_id],
        }
        kit["summary_line_ar"] = _kit_summary_line_ar(kit)
        kits.append(kit)

    alerts = [k["kit"] for k in kits if k["alert"]]
    by_trend = {t: [k["kit"] for k in kits if k["trend"] == t]
                for t in ("improved", "stable", "degraded",
                          "insufficient")}
    latest_version = latest_entry["version"] if latest_entry else None
    previous_version = prev_entry["version"] if prev_entry else None
    unmapped_files = kits[-1]["files"]
    if latest_version is None:
        verdict_en = ("No measured runs yet: per-kit slop scores "
                      "are insufficient, not clean.")
        verdict_ar = ("لسه مفيش قياسات حقيقية — درجات المجموعات "
                      "غير كافية للحكم، مش نضيفة.")
    elif alerts:
        verdict_en = (
            f"Per-kit slop {latest_version} vs "
            f"{previous_version or 'no previous run'}: degradation "
            f"alert in {len(alerts)} kit(s): {', '.join(alerts)}.")
        verdict_ar = (
            f"درجات السلوب لكل مجموعة: آخر قياس {latest_version} "
            f"مقابل {previous_version or 'مفيش قياس سابق'} — "
            f"تنبيهات تدهور: {arabic_digits(len(alerts))} "
            f"({ '، '.join(_LABELS[a] for a in alerts) })، "
            f"ملفات غير مصنّفة: {arabic_digits(unmapped_files)} "
            f"من {arabic_digits(len(latest))}.")
    else:
        verdict_en = (
            f"Per-kit slop {latest_version} vs "
            f"{previous_version or 'no previous run'}: no kit "
            f"degradation alerts"
            + (" (trends insufficient: fewer than two measured "
               "runs)." if previous_version is None else "."))
        verdict_ar = (
            f"درجات السلوب لكل مجموعة: آخر قياس {latest_version} "
            f"مقابل {previous_version or 'مفيش قياس سابق'} — "
            f"مفيش تنبيهات تدهور، ملفات غير مصنّفة: "
            f"{arabic_digits(unmapped_files)} من "
            f"{arabic_digits(len(latest))}.")
    if sample:
        verdict_ar = "عينة معلنة للعرض — " + verdict_ar
        verdict_en = "Declared sample — " + verdict_en
    return {
        "schema": SCHEMA,
        "version": VERSION,
        "sample": sample,
        "latest_version": latest_version,
        "previous_version": previous_version,
        "config": {
            "mean_threshold": mean_threshold,
            "stable_epsilon": stable_epsilon,
            "ship_gate": ship_gate,
        },
        "kits": kits,
        "summary": {
            "files_latest": len(latest),
            "files_previous": len(previous),
            "mapped": len(latest) - unmapped_files,
            "unmapped": unmapped_files,
            "estimates_excluded_latest": sum(latest_estimates.values()),
            "estimates_excluded_previous": sum(prev_estimates.values()),
            "alerts": alerts,
            "degraded": by_trend["degraded"],
            "improved": by_trend["improved"],
            "stable": by_trend["stable"],
            "insufficient": by_trend["insufficient"],
            "gate_passed": not alerts,
            "verdict_en": verdict_en,
            "verdict_ar": verdict_ar,
        },
        "summary_lines_ar": [verdict_ar] + [
            k["summary_line_ar"] for k in kits if k["files"] > 0],
        "errors": [],
    }


def score_screenshots(directory):
    """Score every PNG under `directory` as one measured run.

    Returns (files, errors, ignored_non_png). Duplicate basenames
    raise ValueError: the ledger identity is the basename, so two
    files with one name would silently overwrite each other.
    """
    import slop_checker as sc
    import slop_report as sr

    if not os.path.isdir(directory):
        raise ValueError(f"screenshots dir not found: {directory}")
    paths = []
    ignored = 0
    for root, _dirs, names in os.walk(directory):
        for name in sorted(names):
            if name.lower().endswith(".png"):
                paths.append(os.path.join(root, name))
            else:
                ignored += 1
    seen = {}
    for path in paths:
        base = os.path.basename(path)
        if base in seen:
            raise ValueError(
                f"duplicate basename {base!r}: {seen[base]} and {path}")
        seen[base] = path
    files, errors = {}, []
    for path in paths:
        base = os.path.basename(path)
        try:
            result = sc.analyze_image(path)
        except Exception as exc:  # unreadable PNG: counted, not hidden
            errors.append({"file": base, "error": str(exc)})
            continue
        files[base] = {
            "score": sr.severity(result),
            "passed": result["passed"],
            "score_kind": "measured",
            "findings_count": len(result["findings"]),
            "findings": result["findings"],
        }
    return files, errors, ignored


def render_human(report):
    lines = [report["summary"]["verdict_en"], ""]
    header = (f"{'kit':<14} {'files':>5} {'mean':>7} {'max':>7} "
              f"{'prev':>7} {'delta':>7}  trend        alert")
    lines.append(header)
    lines.append("-" * len(header))
    for kit in report["kits"]:
        def fmt(value):
            return f"{value:7.3f}" if value is not None else "      -"
        lines.append(
            f"{kit['kit']:<14} {kit['files']:>5} {fmt(kit['mean'])} "
            f"{fmt(kit['max'])} {fmt(kit['previous_mean'])} "
            f"{fmt(kit['delta_mean'])}  {kit['trend']:<12} "
            f"{','.join(kit['reasons']) if kit['alert'] else '-'}")
        if kit["worst_file"]:
            lines.append(f"{'':<14} worst: {kit['worst_file']} "
                         f"({kit['max']:.3f}); gate breaches: "
                         f"{len(kit['gate_breaches'])}; estimates "
                         f"excluded: {kit['estimate_files']}")
    s = report["summary"]
    lines += ["",
              f"files latest/previous: {s['files_latest']}/"
              f"{s['files_previous']}; mapped {s['mapped']}, "
              f"unmapped {s['unmapped']}; estimates excluded "
              f"{s['estimates_excluded_latest']} latest / "
              f"{s['estimates_excluded_previous']} previous",
              report["summary"]["verdict_ar"]]
    for error in report["errors"]:
        lines.append(f"ERROR {error['file']}: {error['error']}")
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Per-kit slop scores from the history ledger.")
    parser.add_argument("--history",
                        default=os.path.join(
                            os.path.dirname(os.path.abspath(__file__)),
                            "slop_history.json"))
    parser.add_argument("--screenshots",
                        help="score this dir as the latest run")
    parser.add_argument("--label", default="screenshots",
                        help="version label for --screenshots run")
    parser.add_argument("--mean-threshold", type=float,
                        default=DEFAULT_MEAN_THRESHOLD)
    parser.add_argument("--stable-epsilon", type=float,
                        default=DEFAULT_STABLE_EPSILON)
    parser.add_argument("--ship-gate", type=float,
                        default=DEFAULT_SHIP_GATE)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    try:
        history = sh.load_history(args.history)
        runs = list(history["entries"])
        errors, ignored = [], 0
        if args.screenshots:
            if not args.label.strip():
                raise ValueError("--label must not be empty")
            if any(e["version"] == args.label for e in runs):
                raise ValueError(
                    f"label {args.label!r} already in history; "
                    "recording stays slop_history.py's job")
            files, errors, ignored = score_screenshots(args.screenshots)
            if not files and not errors:
                raise ValueError(
                    f"no PNGs under {args.screenshots}")
            # The fresh run is latest by construction; give it a
            # sort key after every history entry by analysing it
            # against the history separately.
            report = analyze_kits(
                runs + [{"version": _fresh_label(runs, args.label),
                         "files": files}],
                mean_threshold=args.mean_threshold,
                stable_epsilon=args.stable_epsilon,
                ship_gate=args.ship_gate)
            report["latest_version"] = args.label
            report["summary"]["verdict_en"] = report["summary"][
                "verdict_en"].replace(
                    _fresh_label(runs, args.label), args.label)
            report["summary"]["verdict_ar"] = report["summary"][
                "verdict_ar"].replace(
                    _fresh_label(runs, args.label), args.label)
        else:
            report = analyze_kits(
                runs, mean_threshold=args.mean_threshold,
                stable_epsilon=args.stable_epsilon,
                ship_gate=args.ship_gate)
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2
    report["errors"] = errors
    report["summary"]["ignored_non_png"] = ignored
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(render_human(report))
        if ignored:
            print(f"ignored non-PNG files: {ignored}")
    if errors:
        return 2
    return 0 if report["summary"]["gate_passed"] else 1


def _fresh_label(runs, label):
    """A parseable version label sorting after every history run.

    The fresh screenshots run has no ledger version yet; internally
    it borrows `v<max+1>` so analyze_kits orders it last, and the
    caller restores the user's --label in the report. If the label
    itself parses as a version after all history, it is used as-is.
    """
    keys = [sh.version_key(e["version"]) for e in runs]
    try:
        if not keys or sh.version_key(label) > max(keys):
            return label
    except ValueError:
        pass
    major = max((k[0] for k in keys), default=0)
    return f"v{major + 1}.999"


if __name__ == "__main__":
    sys.exit(main())
