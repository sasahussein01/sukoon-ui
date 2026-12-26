#!/usr/bin/env python3
"""Sukoon UI v34 slop history — per-file scores across versions.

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
``insufficient`` honestly instead of a fake clean bill. Any
point whose ``score_kind`` is not ``measured`` is an estimate
for this purpose, not just ``baseline-estimate``.

Measurement runs (v34): ``--record-run DIR --version v34`` is
the release path. It appends one measured point per screenshot
file in DIR (the run must sort after every recorded version;
``--replace`` may only re-record the latest run — use the older
``--record`` for a deliberate backfill), then judges *that run*
against prior measured points only: per-file Δ vs the previous
measured point, the window Δ/slope alert rules above, which
files are new (no prior measured point — a prior estimate does
not make a file "continuing"), and which previously measured
files are missing from the run. Missing files are listed, never
alerted on stale points, and do not fail the run gate; new
files report ``insufficient``. Duplicate basenames anywhere
under DIR and unreadable PNGs abort the recording with the
ledger untouched, instead of silently overwriting a point or
recording a corrupt file as a measured score.
``--analyze-run v34`` recomputes the same run report from the
committed ledger (later versions never contaminate it) without
writing anything.

Usage:
  # Seed once from the baseline + the current screenshots:
  python3 tool/slop_history.py --seed-baseline tool/slop_baseline.json \
      --record ../sukoon-ui-v33-screenshots --version v33

  # Each release: record a measurement run, gate on its alerts:
  python3 tool/slop_history.py --record-run screenshots --version v34

  # Re-judge a recorded run, or analyse the whole ledger (CI):
  python3 tool/slop_history.py --analyze-run v34 --json
  python3 tool/slop_history.py --md slop-history.md --json slop-history.json
  python3 tool/slop_history.py --json          # JSON to stdout

  # --record (pre-v34) still works unchanged for backfills.

Exit codes: 0 = no degradation alerts, 1 = alerts (the history is
still written when recording — the alert is the point; for
--record-run/--analyze-run the gate is the run's alerts), 2 = bad
input (missing/malformed history, missing screenshots dir,
duplicate version without --replace, duplicate screenshot
basenames, unreadable PNG, invalid parameters).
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
    release silently would rewrite the trend being gated on.
    Empty results, duplicate screenshot basenames (the filename
    is the identity, so a nested copy would silently overwrite
    a point) and unreadable PNGs (scan ``error`` results) also
    raise, before the ledger is touched."""
    version_key(version)
    results = list(results)
    if not results:
        raise ValueError("no screenshot results to record")
    names = [r.get("name") for r in results]
    if not all(names):
        raise ValueError("every scan result needs a screenshot name")
    duplicates = sorted({n for n in names if names.count(n) > 1})
    if duplicates:
        raise ValueError(
            "duplicate screenshot filename(s) "
            f"{', '.join(duplicates)}: the filename is the ledger "
            "identity, so recording would silently overwrite a "
            "measurement point")
    unreadable = sorted(r["name"] for r in results if r.get("error"))
    if unreadable:
        raise ValueError(
            "unreadable screenshot(s) "
            f"{', '.join(unreadable)}: refusing to record a "
            "corrupt file as a measured score")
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
    if not screenshots_dir or not os.path.exists(screenshots_dir):
        raise ValueError(
            f"screenshots dir does not exist: {screenshots_dir}")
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
        name = os.path.basename(item["file"])
        if name in files:
            raise ValueError(
                f"baseline {baseline_path}: duplicate screenshot "
                f"filename {name!r}")
        files[name] = {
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
    points count (any other ``score_kind`` is an estimate); the
    window is the last ``window`` of them."""
    measured = [p for p in points
                if p.get("score_kind", "measured") == "measured"]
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


# ------------------------------------------------------- measurement runs

def _is_measured(point):
    return point.get("score_kind", "measured") == "measured"


def analyze_measurement_run(history, version,
                            threshold=DEFAULT_THRESHOLD,
                            window=DEFAULT_WINDOW,
                            slope_threshold=DEFAULT_SLOPE_THRESHOLD):
    """Judge one recorded version as a measurement run against
    prior *measured* points only.

    Per file in the run: the usual window Δ/slope verdict (series
    truncated at ``version``, so later releases never contaminate
    a re-judged run), Δ vs the previous measured point, and
    whether it is new (no prior measured point; a prior estimate
    is reported via ``prior_estimate_only`` but never feeds the
    maths). Files measured before but absent from the run are
    listed as missing — they cannot alert on stale points.
    Raises ValueError when ``version`` was never recorded."""
    if window < 2:
        raise ValueError("window must be at least 2 versions")
    if threshold < 0:
        raise ValueError("threshold must not be negative")
    run_key = version_key(version)
    entries = sorted(history["entries"],
                     key=lambda e: version_key(e["version"]))
    run_entry = next((e for e in entries
                      if e["version"] == version), None)
    if run_entry is None:
        recorded = ", ".join(e["version"] for e in entries) or "(none)"
        raise ValueError(
            f"version {version!r} is not recorded "
            f"(recorded: {recorded})")
    series = file_series(
        {"entries": [e for e in entries
                     if version_key(e["version"]) <= run_key]})
    files = []
    for name in sorted(run_entry["files"]):
        point = run_entry["files"][name]
        points = series.get(name, [])
        trend = analyze_file(name, points, threshold, window,
                             slope_threshold)
        prior = [p for p in points
                 if version_key(p["version"]) < run_key]
        prior_measured = [p for p in prior if _is_measured(p)]
        previous = prior_measured[-1] if prior_measured else None
        measured_now = _is_measured(point)
        files.append({
            "file": name,
            "score": point["score"],
            "passed": bool(point.get("passed")),
            "score_kind": point.get("score_kind", "measured"),
            "status": trend["status"],
            "reasons": trend["reasons"],
            "delta_window": trend["delta_window"],
            "slope_per_version": trend["slope_per_version"],
            "window_versions": trend.get("window_versions", []),
            "measured_points": trend["measured_points"],
            "prior_measured_version":
                previous["version"] if previous else None,
            "prior_measured_score":
                previous["score"] if previous else None,
            "delta_vs_prior": (
                round(point["score"] - previous["score"], 3)
                if previous is not None and measured_now else None),
            "is_new_measured": measured_now and previous is None,
            "prior_estimate_only": bool(prior) and previous is None,
            "points": points,
            "verdict_en": trend["verdict_en"],
            "verdict_ar": trend["verdict_ar"],
        })
    in_run = set(run_entry["files"])
    prior_measured_names = set()
    prior_any_names = set()
    for entry in entries:
        if version_key(entry["version"]) >= run_key:
            continue
        for name, point in entry["files"].items():
            prior_any_names.add(name)
            if _is_measured(point):
                prior_measured_names.add(name)
    missing_measured = sorted(prior_measured_names - in_run)
    missing_estimate_only = sorted(
        (prior_any_names - prior_measured_names) - in_run)
    alerts = sorted(
        (f for f in files if f["status"] == "alert"),
        key=lambda f: (-(f["delta_window"] or 0), f["file"]))
    continuing = [f for f in files
                  if f["delta_vs_prior"] is not None]
    deltas = [f["delta_vs_prior"] for f in continuing]
    scores = [f["score"] for f in files if _is_measured(f)]
    worst = max(continuing, key=lambda f: f["delta_vs_prior"],
                default=None)
    best = min(continuing, key=lambda f: f["delta_vs_prior"],
               default=None)
    summary = {
        "version": version,
        "source": run_entry.get("source"),
        "files_recorded": len(files),
        "continuing": len(continuing),
        "new_measured": sum(1 for f in files
                            if f["is_new_measured"]),
        "prior_estimate_only": sum(
            1 for f in files if f["prior_estimate_only"]),
        "missing_measured": missing_measured,
        "missing_estimate_only": missing_estimate_only,
        "alerts": len(alerts),
        "improving": sum(1 for f in files
                         if f["status"] == "improving"),
        "stable": sum(1 for f in files if f["status"] == "stable"),
        "insufficient": sum(1 for f in files
                            if f["status"] == "insufficient"),
        "mean_score": (round(sum(scores) / len(scores), 3)
                       if scores else None),
        "mean_delta_vs_prior": (
            round(sum(deltas) / len(deltas), 3) if deltas else None),
        "worst_regression": (
            {"file": worst["file"],
             "delta_vs_prior": worst["delta_vs_prior"]}
            if worst is not None else None),
        "best_improvement": (
            {"file": best["file"],
             "delta_vs_prior": best["delta_vs_prior"]}
            if best is not None else None),
        "threshold": threshold,
        "window": window,
        "slope_threshold": slope_threshold,
        "gate_passed": not alerts,
    }
    return {"summary": summary, "alerts": alerts, "files": files}


def record_measurement_run(history, version, screenshots_dir,
                           replace=False, jobs=None,
                           threshold=DEFAULT_THRESHOLD,
                           window=DEFAULT_WINDOW,
                           slope_threshold=DEFAULT_SLOPE_THRESHOLD):
    """Scan ``screenshots_dir``, append one measured point per
    screenshot file as ``version``, and return the run report
    (``analyze_measurement_run``) against prior measured points.

    Append-only: ``version`` must sort after every recorded
    version, except that ``replace`` may re-record the latest
    run. A mid-ledger rewrite would silently change every later
    trend; use ``record_dir`` for a deliberate backfill. All
    validation happens before the ledger is mutated."""
    run_key = version_key(version)
    entries = sorted(history["entries"],
                     key=lambda e: version_key(e["version"]))
    existing = [e["version"] for e in entries]
    if version in existing and not replace:
        raise ValueError(
            f"version {version!r} already recorded "
            "(pass --replace to re-record it)")
    if entries and run_key <= version_key(entries[-1]["version"]) \
            and not (replace and version == entries[-1]["version"]):
        raise ValueError(
            f"measurement run {version!r} does not append after "
            f"the latest recorded version "
            f"{entries[-1]['version']!r} (use --record for a "
            "backfill, or --replace to re-record the latest run)")
    record_dir(history, version, screenshots_dir,
               replace=replace, jobs=jobs)
    return analyze_measurement_run(
        history, version, threshold=threshold, window=window,
        slope_threshold=slope_threshold)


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


def human_run_report(run):
    s = run["summary"]
    lines = [
        f"Measurement run {s['version']} / قياس {s['version']}: "
        f"{s['files_recorded']} files, {s['continuing']} "
        f"continuing, {s['new_measured']} new, "
        f"{len(s['missing_measured'])} missing, "
        f"alerts: {s['alerts']}, improving: {s['improving']}, "
        f"stable: {s['stable']}, insufficient: {s['insufficient']}",
        f"ملفات مستمرة: {s['continuing']} — جديدة: "
        f"{s['new_measured']} — غايبة عن القياس: "
        f"{len(s['missing_measured'])} — بتتدهور: {s['alerts']}",
    ]
    if s["mean_delta_vs_prior"] is not None:
        lines.append(
            "mean Δ vs prior measured: "
            f"{s['mean_delta_vs_prior']:+.2f} "
            f"(mean score {_fmt(s['mean_score'], '.2f')})")
    for f in run["alerts"]:
        lines.append(
            f"  [ALERT] {f['file']}: {f['prior_measured_score']} "
            f"({f['prior_measured_version']}) → {f['score']} "
            f"({s['version']}), Δ vs prior "
            f"{_fmt(f['delta_vs_prior'], '+.1f')}, Δ window "
            f"{_fmt(f['delta_window'], '+.1f')}, slope "
            f"{_fmt(f['slope_per_version'], '+.2f')}/version "
            f"[{', '.join(f['reasons'])}]")
        lines.append(f"          {f['verdict_ar']}")
    if s["missing_measured"]:
        shown = ", ".join(s["missing_measured"][:8])
        extra = (f" (+{len(s['missing_measured']) - 8} more)"
                 if len(s["missing_measured"]) > 8 else "")
        lines.append(
            f"missing from this run (not alerted): {shown}{extra}")
    lines.append(
        "RUN RESULT: " + ("PASS — no degradation vs prior "
                          "measured points / تمام — مفيش تدهور "
                          "عن آخر قياس"
                          if s["gate_passed"] else
                          "FAIL — degradation alerts above / "
                          "فيه تدهور — شوف التنبيهات فوق"))
    return "\n".join(lines)


def markdown_report(analysis, run=None):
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
    if run is not None:
        rs = run["summary"]
        lines += [
            f"### Measurement run {rs['version']} — قياس "
            f"{rs['version']}",
            "",
            ("Run gate: **PASS** — no degradation vs prior "
             "measured points. / **تمام** — مفيش تدهور عن آخر قياس."
             if rs["gate_passed"] else
             f"Run gate: **FAIL** — {rs['alerts']} file(s) "
             "degrading vs prior measured points. / "
             f"**فيه تدهور** — {rs['alerts']} ملف."),
            "",
            f"{rs['files_recorded']} files recorded · "
            f"{rs['continuing']} continuing · "
            f"{rs['new_measured']} new · "
            f"{len(rs['missing_measured'])} previously measured "
            "missing from this run (listed, not alerted).",
            "",
        ]
        for f in run["alerts"]:
            lines.append(
                f"- `{f['file']}` ({', '.join(f['reasons'])}): "
                f"{f['prior_measured_version']} "
                f"{f['prior_measured_score']} → {rs['version']} "
                f"{f['score']} (Δ vs prior "
                f"{_fmt(f['delta_vs_prior'], '+.1f')}). "
                f"{f['verdict_ar']}")
        if run["alerts"]:
            lines.append("")
    return "\n".join(lines)


def json_report(analysis, run=None):
    report = {"summary": analysis["summary"],
              "alerts": analysis["alerts"],
              "files": analysis["files"]}
    if run is not None:
        report["measurement_run"] = run
    return report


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
        "--record-run", default=None, metavar="DIR",
        help="append a measurement run from this screenshots dir "
             "and gate on degradation vs prior measured points")
    parser.add_argument(
        "--analyze-run", default=None, metavar="VERSION",
        help="re-judge a recorded version as a measurement run "
             "(no writing)")
    parser.add_argument(
        "--version", default=None,
        help="version label for --record/--record-run (e.g. v34)")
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
    recording = bool(args.record or args.record_run
                     or args.seed_baseline)
    run = None
    try:
        if args.record and args.record_run:
            raise ValueError(
                "pass only one of --record and --record-run")
        if args.analyze_run and recording:
            raise ValueError(
                "--analyze-run does not record; drop the "
                "recording flags")
        for flag, shots in (("--record", args.record),
                            ("--record-run", args.record_run)):
            if shots and not args.version:
                raise ValueError(
                    f"{flag} needs --version (e.g. v34)")
            if shots and not os.path.exists(shots):
                raise ValueError(
                    f"screenshots dir does not exist: {shots}")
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
        if args.record_run:
            run = record_measurement_run(
                history, args.version, args.record_run,
                replace=args.replace, jobs=args.jobs,
                threshold=args.threshold, window=args.window,
                slope_threshold=args.slope_threshold)
            print(f"recorded measurement run {args.version}: "
                  f"{run['summary']['files_recorded']} screenshots "
                  f"from {run['summary']['source']}")
        if recording:
            save_history(history_path, history)
            print(f"history: wrote {history_path} "
                  f"({len(history['entries'])} version(s))")
        if args.analyze_run:
            run = analyze_measurement_run(
                history, args.analyze_run,
                threshold=args.threshold, window=args.window,
                slope_threshold=args.slope_threshold)
        analysis = analyze_history(
            history, threshold=args.threshold, window=args.window,
            slope_threshold=args.slope_threshold)
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    if args.md:
        with open(args.md, "w", encoding="utf-8") as fh:
            fh.write(markdown_report(analysis, run=run))
    if args.json_path and args.json_path != "-":
        with open(args.json_path, "w", encoding="utf-8") as fh:
            json.dump(json_report(analysis, run=run), fh,
                      ensure_ascii=False, indent=2)
            fh.write("\n")
    if args.json_path == "-":
        print(json.dumps(json_report(analysis, run=run),
                         ensure_ascii=False, indent=2))
    elif run is not None:
        print(human_run_report(run))
    else:
        print(human_report(analysis))
    gate = (run["summary"]["gate_passed"] if run is not None
            else analysis["summary"]["gate_passed"])
    return 0 if gate else 1


if __name__ == "__main__":
    sys.exit(main())
