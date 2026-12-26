#!/usr/bin/env python3
"""Sukoon UI v33 slop history — per-file scores across versions.

The slop gate (tool/slop_report.py) answers "is this screenshot
slop *now*?"; the diff (tool/slop_diff.py) answers "did this PR
add slop?". Neither remembers last release. This tool keeps a
ledger: every recorded version stores, per screenshot file, the
same severity score the report ranks offenders by
(``slop_report.severity``: findings x10 + loudness terms — higher
is worse, 0-ish is calm), its pass/fail, findings and headline
metrics. Analysis then flags *degradation* per file:

  * threshold: the score worsened by >= --threshold (default 5,
    i.e. half a finding) across the last --window versions
    (default 3) the file appears in; or
  * trend: the least-squares slope over that window is positive
    (> --slope-threshold, default 0) across >= 3 points — a slow
    creep that never trips the threshold in one step.

History file (tool/slop_history.json), deterministic and
diff-stable (sorted, no timestamps — same convention as
tool/slop_baseline.json):

  {"version": 1, "score_definition": "...", "entries": [
    {"version": "v33", "source": "sukoon-ui-v33-screenshots",
     "files": {"01-home.png": {"score": 12.3, "passed": false,
       "score_kind": "measured", "findings_count": 1,
       "findings": [...], "metrics": {...}}}}]}

Seeding: --seed-baseline tool/slop_baseline.json turns the legacy
baseline into a first entry (version from its ``generated_from``,
e.g. ``v28-baseline``). The baseline stored findings but no
metrics, so those scores are findings x10 only and marked
``score_kind: baseline-estimate``. Estimates are shown in the
ledger but excluded from delta/slope maths: comparing an estimate
(no loudness term) against a measured score would fabricate
degradation that never happened. A file needs >= 2 measured
points before it can alert; until then it reports
``insufficient`` honestly instead of a fake clean bill.

Usage:
  # Seed once from the baseline + the current screenshots:
  python3 tool/slop_history.py --seed-baseline tool/slop_baseline.json \
      --record ../sukoon-ui-v33-screenshots --version v33

  # Each release: record, then gate on degradation:
  python3 tool/slop_history.py --record screenshots --version v34

  # Just analyse the committed ledger (CI gate):
  python3 tool/slop_history.py --md slop-history.md --json slop-history.json
  python3 tool/slop_history.py --json          # JSON to stdout

Exit codes: 0 = no degradation alerts, 1 = alerts (the history is
still written when recording — the alert is the point), 2 = bad
input (missing/malformed history, missing screenshots dir,
duplicate version without --replace, invalid parameters).
"""
import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_report as sr  # noqa: E402

HISTORY_VERSION = 1
DEFAULT_THRESHOLD = 5.0
DEFAULT_WINDOW = 3
DEFAULT_SLOPE_THRESHOLD = 0.0
SCORE_DEFINITION = (
    "slop_report.severity: findings*10 + mean_saturation*4 + "
    "gradient_score*3 + saturated_share*5 + 5 if equal-card-stack "
    "flagged; higher is worse. Baseline-seeded points are "
    "findings*10 only (score_kind=baseline-estimate) and are "
    "excluded from degradation maths."
)
_METRIC_KEYS = (
    "mode", "mean_saturation", "gradient_score", "saturated_share",
    "accent_hue_buckets", "contrast_p05_p995", "whitespace_ratio",
)


# ---------------------------------------------------------------- versions

_VERSION_RE = re.compile(
    r"^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(-baseline)?$", re.IGNORECASE)


def version_key(version):
    """Sort key for a version label: ``v6.1`` < ``v28-baseline`` <
    ``v28`` < ``33.0.0``. Raises ValueError on anything else, so a
    typo'd label fails loudly instead of sorting somewhere odd."""
    m = _VERSION_RE.match(str(version).strip())
    if not m:
        raise ValueError(
            f"unrecognised version label {version!r} "
            "(expected v33, 33.0.0, v6.1 or v28-baseline)")
    major, minor, patch, baseline = m.groups()
    return (int(major), int(minor or 0), int(patch or 0),
            0 if baseline else 1)


# ---------------------------------------------------------------- history io

def empty_history():
    return {"version": HISTORY_VERSION,
            "score_definition": SCORE_DEFINITION, "entries": []}


def load_history(path, missing_ok=False):
    """Read + validate a history file. Missing file -> empty
    history when ``missing_ok`` (first seed), else ValueError.
    Malformed content always raises ValueError with the reason."""
    if not path or not os.path.exists(path):
        if missing_ok:
            return empty_history()
        raise ValueError(f"history file not found: {path}")
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"cannot read history {path}: {exc}") from exc
    if not isinstance(data, dict) or not isinstance(
            data.get("entries"), list):
        raise ValueError(
            f"history {path}: expected an object with an 'entries' list")
    seen = set()
    for entry in data["entries"]:
        if not isinstance(entry, dict) or not entry.get("version") \
                or not isinstance(entry.get("files"), dict):
            raise ValueError(
                f"history {path}: every entry needs 'version' and "
                "a 'files' object")
        version_key(entry["version"])  # raises on a bad label
        if entry["version"] in seen:
            raise ValueError(
                f"history {path}: duplicate version "
                f"{entry['version']!r}")
        seen.add(entry["version"])
        for name, point in entry["files"].items():
            if not isinstance(point, dict) or not isinstance(
                    point.get("score"), (int, float)):
                raise ValueError(
                    f"history {path}: {entry['version']}/{name} "
                    "has no numeric score")
    data.setdefault("version", HISTORY_VERSION)
    data.setdefault("score_definition", SCORE_DEFINITION)
    data["entries"] = sorted(
        data["entries"], key=lambda e: version_key(e["version"]))
    return data


def save_history(path, history):
    """Write the ledger deterministically: entries in version
    order, files sorted, no timestamps — regeneration is a no-op
    diff unless scores actually changed."""
    history = dict(history)
    history["entries"] = sorted(
        history["entries"], key=lambda e: version_key(e["version"]))
    for entry in history["entries"]:
        entry["files"] = {name: entry["files"][name]
                          for name in sorted(entry["files"])}
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(history, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    return history


# ---------------------------------------------------------------- recording

def score_point(result):
    """One measured ledger point from a slop_report scan result."""
    stack = result.get("equal_card_stack") or {}
    metrics = {k: result.get(k) for k in _METRIC_KEYS}
    metrics["equal_card_stack_flagged"] = bool(stack.get("flagged"))
    return {
        "score": sr.severity(result),
        "passed": bool(result.get("passed")),
        "score_kind": "measured",
        "findings_count": len(result.get("findings", [])),
        "findings": list(result.get("findings", [])),
        "metrics": metrics,
    }


def record_results(history, version, results, source=None,
                   replace=False):
    """Add one version entry from scan results. A duplicate
    version raises ValueError unless ``replace`` — re-recording a
    release silently would rewrite the trend being gated on."""
    version_key(version)
    entries = [e for e in history["entries"]
               if e["version"] != version]
    if len(entries) != len(history["entries"]) and not replace:
        raise ValueError(
            f"version {version!r} already recorded "
            "(pass --replace to re-record it)")
    entry = {
        "version": version,
        "source": source,
        "files": {r["name"]: score_point(r) for r in results},
    }
    history["entries"] = sorted(
        entries + [entry], key=lambda e: version_key(e["version"]))
    return entry


def record_dir(history, version, screenshots_dir, replace=False,
               jobs=None):
    """Scan a screenshots dir (recursively, like the gate) and
    record it as ``version``. Returns the entry."""
    results, _summary = sr.scan(screenshots_dir, jobs=jobs)
    if not results:
        raise ValueError(
            f"no PNG screenshots found under {screenshots_dir}")
    return record_results(
        history, version, results,
        source=os.path.basename(os.path.normpath(screenshots_dir)),
        replace=replace)


def seed_from_baseline(history, baseline_path, replace=False):
    """Seed a ``vNN-baseline`` entry from tool/slop_baseline.json.

    Scores are findings x10 (the baseline kept no metrics) and
    marked ``baseline-estimate``; see the module docstring for why
    estimates never feed the degradation maths."""
    if not os.path.exists(baseline_path):
        raise ValueError(f"baseline file not found: {baseline_path}")
    with open(baseline_path, encoding="utf-8") as fh:
        data = json.load(fh)
    generated = str(data.get("generated_from") or "")
    m = re.search(r"v(\d+)", generated)
    version = f"v{m.group(1)}-baseline" if m else "v0-baseline"
    entries = data.get("entries") if isinstance(data, dict) else None
    if not isinstance(entries, list) or not entries:
        raise ValueError(
            f"baseline {baseline_path}: no entries to seed from")
    files = {}
    for item in entries:
        if not isinstance(item, dict) or not item.get("file"):
            continue
        findings = list(item.get("findings", []))
        files[os.path.basename(item["file"])] = {
            "score": round(len(findings) * 10.0, 3),
            "passed": False,
            "score_kind": "baseline-estimate",
            "findings_count": len(findings),
            "findings": findings,
            "metrics": None,
        }
    if not files:
        raise ValueError(
            f"baseline {baseline_path}: no usable entries")
    kept = [e for e in history["entries"] if e["version"] != version]
    if len(kept) != len(history["entries"]) and not replace:
        raise ValueError(
            f"version {version!r} already recorded "
            "(pass --replace to re-seed it)")
    entry = {"version": version,
             "source": os.path.basename(baseline_path),
             "files": files}
    history["entries"] = sorted(
        kept + [entry], key=lambda e: version_key(e["version"]))
    return entry


# ---------------------------------------------------------------- analysis

def trend_slope(scores):
    """Least-squares slope (score per version step) of a series.
    Fewer than 2 points, or a flat x-axis, slope 0.0."""
    n = len(scores)
    if n < 2:
        return 0.0
    mean_x = (n - 1) / 2.0
    mean_y = sum(scores) / n
    denom = sum((x - mean_x) ** 2 for x in range(n))
    if denom == 0:
        return 0.0
    numer = sum((x - mean_x) * (y - mean_y)
                for x, y in enumerate(scores))
    return numer / denom


def file_series(history):
    """{filename: [points in version order]} across all entries.
    Each point: version, score, passed, score_kind."""
    series = {}
    for entry in sorted(history["entries"],
                        key=lambda e: version_key(e["version"])):
        for name, point in entry["files"].items():
            series.setdefault(name, []).append({
                "version": entry["version"],
                "score": point["score"],
                "passed": bool(point.get("passed")),
                "score_kind": point.get("score_kind", "measured"),
            })
    return series


def _verdicts(status, delta, slope, reasons):
    if status == "alert":
        why_en = " and ".join(
            "worsened past the threshold" if r == "threshold"
            else "creeping up version over version"
            for r in reasons)
        return (f"Degrading: {why_en} "
                f"(Δ {delta:+.1f}, slope {slope:+.2f}/version).",
                "بيتدهور: الدرجة بتسوء "
                f"(التغيّر {delta:+.1f}، والميل {slope:+.2f} لكل نسخة).")
    if status == "improving":
        return (f"Improving (Δ {delta:+.1f} over the window).",
                f"بيتحسّن (التغيّر {delta:+.1f} في آخر نسخ).")
    if status == "stable":
        return ("Stable — no meaningful change.",
                "ثابت — مفيش تغيّر يذكر.")
    return ("Not enough measured versions yet to judge a trend.",
            "لسه مفيش نسخ مقاسة كفاية للحكم على الاتجاه.")


def analyze_file(name, points, threshold=DEFAULT_THRESHOLD,
                 window=DEFAULT_WINDOW,
                 slope_threshold=DEFAULT_SLOPE_THRESHOLD):
    """Degradation verdict for one file's series. Only measured
    points count; the window is the last ``window`` of them."""
    measured = [p for p in points
                if p["score_kind"] != "baseline-estimate"]
    latest = points[-1] if points else None
    base = {
        "file": name,
        "points": points,
        "measured_points": len(measured),
        "latest_version": latest["version"] if latest else None,
        "latest_score": latest["score"] if latest else None,
        "latest_passed": latest["passed"] if latest else None,
        "delta_window": None,
        "slope_per_version": None,
        "reasons": [],
    }
    if len(measured) < 2:
        base["status"] = "insufficient"
        base["verdict_en"], base["verdict_ar"] = _verdicts(
            "insufficient", 0.0, 0.0, [])
        return base
    recent = measured[-window:]
    scores = [p["score"] for p in recent]
    delta = round(scores[-1] - scores[0], 3)
    slope = round(trend_slope(scores), 4)
    reasons = []
    if delta >= threshold:
        reasons.append("threshold")
    # Trend needs >= 3 points: with 2, slope is just the delta
    # restated, and the threshold rule already covers it.
    if len(scores) >= 3 and slope > slope_threshold and delta > 0:
        reasons.append("trend")
    if reasons:
        status = "alert"
    elif delta < 0 or slope < 0:
        status = "improving"
    else:
        status = "stable"
    base.update({
        "status": status,
        "delta_window": delta,
        "slope_per_version": slope,
        "window_versions": [p["version"] for p in recent],
        "reasons": reasons,
    })
    base["verdict_en"], base["verdict_ar"] = _verdicts(
        status, delta, slope, reasons)
    return base


def analyze_history(history, threshold=DEFAULT_THRESHOLD,
                    window=DEFAULT_WINDOW,
                    slope_threshold=DEFAULT_SLOPE_THRESHOLD):
    """Full ledger analysis: per-file verdicts + summary.
    ``alerts`` is the degrading subset, worst delta first."""
    if window < 2:
        raise ValueError("window must be at least 2 versions")
    if threshold < 0:
        raise ValueError("threshold must not be negative")
    series = file_series(history)
    files = [analyze_file(name, series[name], threshold, window,
                          slope_threshold)
             for name in sorted(series)]
    alerts = sorted(
        (f for f in files if f["status"] == "alert"),
        key=lambda f: (-(f["delta_window"] or 0), f["file"]))
    versions = [e["version"] for e in sorted(
        history["entries"], key=lambda e: version_key(e["version"]))]
    latest_scores = [f["latest_score"] for f in files
                     if f["latest_score"] is not None]
    summary = {
        "versions": versions,
        "latest_version": versions[-1] if versions else None,
        "files_tracked": len(files),
        "alerts": len(alerts),
        "improving": sum(1 for f in files
                         if f["status"] == "improving"),
        "stable": sum(1 for f in files if f["status"] == "stable"),
        "insufficient": sum(1 for f in files
                            if f["status"] == "insufficient"),
        "mean_latest_score": (round(sum(latest_scores)
                                    / len(latest_scores), 3)
                              if latest_scores else None),
        "threshold": threshold,
        "window": window,
        "slope_threshold": slope_threshold,
        "gate_passed": not alerts,
    }
    return {"summary": summary, "alerts": alerts, "files": files}


# ---------------------------------------------------------------- reports

def _fmt(value, spec=".1f"):
    return format(value, spec) if isinstance(value, (int, float)) \
        else "—"


def human_report(analysis):
    s = analysis["summary"]
    lines = [
        "Slop history / سجل درجات السلوب عبر النسخ",
        f"versions: {', '.join(s['versions']) or '(none)'}  "
        f"files: {s['files_tracked']}  alerts: {s['alerts']}  "
        f"improving: {s['improving']}  stable: {s['stable']}  "
        f"insufficient data: {s['insufficient']}",
        f"ملفات بتتدهور: {s['alerts']} — بتتحسّن: {s['improving']} "
        f"— ثابتة: {s['stable']} — بيانات غير كافية: "
        f"{s['insufficient']}",
    ]
    for f in analysis["alerts"]:
        lines.append(
            f"  [ALERT] {f['file']}: latest {f['latest_score']} "
            f"({f['latest_version']}), Δ {_fmt(f['delta_window'], '+.1f')} "
            f"over {' → '.join(f['window_versions'])}, "
            f"slope {_fmt(f['slope_per_version'], '+.2f')}/version "
            f"[{', '.join(f['reasons'])}]")
        lines.append(f"          {f['verdict_ar']}")
    if s["insufficient"] and not s["alerts"]:
        lines.append(
            "note: files with <2 measured versions cannot alert "
            "yet — record the next release to start their trend. / "
            "ملحوظة: الملفات اللي ليها أقل من نسختين مقاستين لسه "
            "مش هيظهر لها تنبيه.")
    lines.append(
        "RESULT: " + ("PASS — no degradation alerts / "
                      "تمام — مفيش تدهور"
                      if s["gate_passed"] else
                      "FAIL — degradation alerts above / "
                      "فيه تدهور — شوف التنبيهات فوق"))
    return "\n".join(lines)


def markdown_report(analysis):
    s = analysis["summary"]
    lines = [
        "## Slop history — سجل درجات السلوب عبر النسخ",
        "",
        ("Gate: **PASS** — no file is degrading. / "
         "**تمام** — مفيش ملف بيتدهور."
         if s["gate_passed"] else
         f"Gate: **FAIL** — {s['alerts']} file(s) degrading. / "
         f"**فيه تدهور** — {s['alerts']} ملف درجته بتسوء."),
        "",
        f"Versions / النسخ: {', '.join(s['versions']) or '(none)'} · "
        f"threshold Δ ≥ {s['threshold']} over last {s['window']} "
        f"versions, or slope > {s['slope_threshold']}/version.",
        "",
        "| files | alerts | improving | stable | insufficient |",
        "| ---: | ---: | ---: | ---: | ---: |",
        f"| {s['files_tracked']} | {s['alerts']} | {s['improving']} "
        f"| {s['stable']} | {s['insufficient']} |",
        "",
    ]
    if analysis["alerts"]:
        lines += ["### Degradation alerts — تنبيهات التدهور", ""]
        for f in analysis["alerts"]:
            trail = " → ".join(
                f"{p['version']} {p['score']}" for p in f["points"])
            lines.append(
                f"- `{f['file']}` ({', '.join(f['reasons'])}): "
                f"{trail}. {f['verdict_en']} {f['verdict_ar']}")
        lines.append("")
    lines += [
        "### All tracked files — كل الملفات",
        "",
        "| file | latest | score | Δ window | slope/version | "
        "status | الحكم |",
        "| --- | --- | ---: | ---: | ---: | --- | --- |",
    ]
    for f in analysis["files"]:
        lines.append(
            f"| `{f['file']}` | {f['latest_version'] or '—'} | "
            f"{_fmt(f['latest_score'])} | "
            f"{_fmt(f['delta_window'], '+.1f')} | "
            f"{_fmt(f['slope_per_version'], '+.2f')} | "
            f"{f['status']} | {f['verdict_ar']} |")
    lines += [
        "",
        "Score = `slop_report.severity` (higher is worse). "
        "Baseline-seeded points are estimates (findings ×10) and "
        "never feed the Δ/slope maths. / الدرجة الأعلى أسوأ، "
        "ونقاط البذرة تقديرية ومش بتدخل في حساب التدهور.",
        "",
    ]
    return "\n".join(lines)


def json_report(analysis):
    return {"summary": analysis["summary"],
            "alerts": analysis["alerts"],
            "files": analysis["files"]}


# ---------------------------------------------------------------- CLI

def main(argv=None):
    parser = argparse.ArgumentParser(
        description=__doc__.split("\n")[0])
    parser.add_argument(
        "--history", default=None,
        help="history JSON (default: tool/slop_history.json)")
    parser.add_argument(
        "--record", default=None, metavar="DIR",
        help="scan this screenshots dir and record it")
    parser.add_argument(
        "--version", default=None,
        help="version label for --record (e.g. v33)")
    parser.add_argument(
        "--seed-baseline", default=None, metavar="PATH",
        help="seed a vNN-baseline entry from a slop_baseline.json")
    parser.add_argument(
        "--replace", action="store_true",
        help="allow re-recording an already-recorded version")
    parser.add_argument("--threshold", type=float,
                        default=DEFAULT_THRESHOLD,
                        help="alert when Δ over the window >= this "
                             f"(default {DEFAULT_THRESHOLD})")
    parser.add_argument("--window", type=int, default=DEFAULT_WINDOW,
                        help="versions looked back per file "
                             f"(default {DEFAULT_WINDOW})")
    parser.add_argument("--slope-threshold", type=float,
                        default=DEFAULT_SLOPE_THRESHOLD,
                        help="alert when trend slope/version > this "
                             f"(default {DEFAULT_SLOPE_THRESHOLD})")
    parser.add_argument("--jobs", type=int, default=None,
                        help="parallel scan workers for --record")
    parser.add_argument("--md", default=None,
                        help="write the Markdown report here")
    parser.add_argument("--json", default=None, nargs="?",
                        const="-", dest="json_path",
                        help="write JSON report to PATH, or to "
                             "stdout when no PATH is given")
    args = parser.parse_args(argv)

    history_path = args.history or os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "slop_history.json")
    recording = bool(args.record or args.seed_baseline)
    try:
        if args.record and not args.version:
            raise ValueError("--record needs --version (e.g. v33)")
        if args.record and not os.path.exists(args.record):
            raise ValueError(
                f"screenshots dir does not exist: {args.record}")
        history = load_history(history_path, missing_ok=recording)
        if args.seed_baseline:
            entry = seed_from_baseline(
                history, args.seed_baseline, replace=args.replace)
            print(f"seeded {entry['version']}: "
                  f"{len(entry['files'])} baseline files "
                  "(estimate scores)")
        if args.record:
            entry = record_dir(history, args.version, args.record,
                               replace=args.replace, jobs=args.jobs)
            print(f"recorded {entry['version']}: "
                  f"{len(entry['files'])} screenshots from "
                  f"{entry['source']}")
        if recording:
            save_history(history_path, history)
            print(f"history: wrote {history_path} "
                  f"({len(history['entries'])} version(s))")
        analysis = analyze_history(
            history, threshold=args.threshold, window=args.window,
            slope_threshold=args.slope_threshold)
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    if args.md:
        with open(args.md, "w", encoding="utf-8") as fh:
            fh.write(markdown_report(analysis))
    if args.json_path and args.json_path != "-":
        with open(args.json_path, "w", encoding="utf-8") as fh:
            json.dump(json_report(analysis), fh,
                      ensure_ascii=False, indent=2)
            fh.write("\n")
    if args.json_path == "-":
        print(json.dumps(json_report(analysis),
                         ensure_ascii=False, indent=2))
    else:
        print(human_report(analysis))
    return 0 if analysis["summary"]["gate_passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
