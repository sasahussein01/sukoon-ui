#!/usr/bin/env python3
"""Sukoon UI v29 slop report — CI gate over ALL screenshots + PR report.

Scans a screenshots directory (every PNG, recursively), scores each
file with tool/slop_checker.py's heuristics, and emits:

  * a Markdown report suitable for a PR comment: summary counts,
    worst offenders, and a per-file table (file, verdict,
    saturation, gradient, contrast, equal-card stacks);
  * a JSON report with the full metrics per file.

Baseline / allowlist (tool/slop_baseline.json): legacy screenshots
(pre-v26 era) are known to fail today's heuristics. Listing them in
the baseline means the gate fails only on NEW regressions; the
report still shows them, verdict ``legacy-known``, with their
findings — they are grandfathered, not hidden. A baseline entry
whose file now passes is reported as ``pass`` and counted as a
stale baseline entry (safe to prune). A baseline entry whose file
is missing is also stale, not an error.

Verdicts:
  pass          heuristics clean (baseline or not)
  legacy-known  failing, but listed in the baseline with a reason
  fail          failing and NOT in the baseline — a new regression

Exit code: 1 when any file verdict is ``fail``, else 0. Usage:

  python3 tool/slop_report.py screenshots \
      --baseline tool/slop_baseline.json \
      --md slop-report.md --json slop-report.json

  # Regenerate the baseline from a screenshots dir, grandfathering
  # only failing files whose numeric prefix is below 226 (the v28
  # set 226-233 must pass on its own):
  python3 tool/slop_report.py ../sukoon-ui-v28-screenshots \
      --write-baseline tool/slop_baseline.json --legacy-below 226
"""
import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402

BASELINE_VERSION = 1
LEGACY_REASON = (
    "legacy screenshot from before the v26 anti-slop rebuild; "
    "known to fail current heuristics, grandfathered until rebuilt"
)


# ---------------------------------------------------------------- baseline

def load_baseline(path):
    """Read a baseline file -> {filename: reason}. Missing file = {}.

    Accepts the canonical {"entries": [{"file": ..., "reason": ...}]}
    shape and a plain {filename: reason} mapping, so hand edits in
    either style keep working. Keys are basenames: screenshots move
    between dirs (repo screenshots/ vs the marathon archive), the
    filename is the identity.
    """
    if not path or not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as fh:
        data = json.load(fh)
    entries = {}
    if isinstance(data, dict) and isinstance(data.get("entries"), list):
        for entry in data["entries"]:
            if isinstance(entry, dict) and entry.get("file"):
                entries[os.path.basename(entry["file"])] = (
                    entry.get("reason") or LEGACY_REASON)
    elif isinstance(data, dict):
        for name, reason in data.items():
            entries[os.path.basename(name)] = (
                reason if isinstance(reason, str) else LEGACY_REASON)
    return entries


def write_baseline(path, results, legacy_below=None, source=None):
    """Write baseline entries for failing files (optionally only
    those with a numeric filename prefix below ``legacy_below``).
    Returns the entries written. Deterministic: sorted by filename,
    no timestamps, so regeneration is diff-stable."""
    entries = []
    for result in sorted(results, key=lambda r: r["name"]):
        if result["passed"]:
            continue
        if legacy_below is not None:
            prefix = numeric_prefix(result["name"])
            if prefix is None or prefix >= legacy_below:
                continue
        entries.append({
            "file": result["name"],
            "reason": LEGACY_REASON,
            "findings": result.get("findings", []),
        })
    payload = {
        "version": BASELINE_VERSION,
        "note": (
            "Known-legacy screenshots grandfathered by the slop gate. "
            "The gate fails only on failures NOT listed here. Prune "
            "an entry when its screen is rebuilt and passes; never "
            "add a new screenshot here to silence a regression."
        ),
        "generated_from": source,
        "legacy_below": legacy_below,
        "entries": entries,
    }
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    return entries


def numeric_prefix(name):
    m = re.match(r"(\d+)", name)
    return int(m.group(1)) if m else None


# ---------------------------------------------------------------- scanning

def find_pngs(root):
    """All PNGs under root (or root itself if it is a PNG), sorted."""
    if os.path.isfile(root):
        return [root] if root.lower().endswith(".png") else []
    found = []
    for dirpath, _dirs, names in os.walk(root):
        for name in names:
            if name.lower().endswith(".png"):
                found.append(os.path.join(dirpath, name))
    return sorted(found, key=lambda p: (numeric_prefix(os.path.basename(p))
                                         is None,
                                         numeric_prefix(os.path.basename(p))
                                         or 0,
                                         os.path.basename(p)))


def _analyze_one(path):
    try:
        result = sc.analyze_image(path)
    except (ValueError, OSError) as exc:
        result = {"file": path, "passed": False,
                  "findings": [str(exc)], "error": str(exc)}
    result["name"] = os.path.basename(path)
    result["severity"] = severity(result)
    return result


def scan(root, baseline=None, jobs=None):
    """Score every PNG under root and classify against baseline.

    Returns (results, summary). Each result is the checker's metric
    dict plus name/verdict/baseline_reason; unreadable PNGs become
    failing results with an ``error`` instead of aborting the scan.
    Full-size screenshots take ~2s each in the pure-Python metrics,
    so scanning is parallel by default (``jobs`` workers, order
    preserved); pass jobs=1 for a serial scan.
    """
    paths = find_pngs(root)
    if jobs is None:
        jobs = min(4, os.cpu_count() or 1)
    if jobs > 1 and len(paths) > 1:
        try:
            import multiprocessing
            with multiprocessing.Pool(jobs) as pool:
                results = pool.map(_analyze_one, paths)
        except Exception:
            results = [_analyze_one(p) for p in paths]
    else:
        results = [_analyze_one(p) for p in paths]
    return classify(results, baseline)


def classify(results, baseline):
    """Attach verdicts to already-scored results (no re-scan, so
    --write-baseline can gate on the same pass it generated from)."""
    baseline = baseline or {}
    for result in results:
        reason = baseline.get(result["name"])
        result["in_baseline"] = reason is not None
        result["baseline_reason"] = reason
        if result["passed"]:
            result["verdict"] = "pass"
        elif reason is not None:
            result["verdict"] = "legacy-known"
        else:
            result["verdict"] = "fail"
    seen = {r["name"] for r in results}
    summary = {
        "total": len(results),
        "pass": sum(1 for r in results if r["verdict"] == "pass"),
        "legacy_known": sum(1 for r in results
                            if r["verdict"] == "legacy-known"),
        "fail": sum(1 for r in results if r["verdict"] == "fail"),
        "baseline_entries": len(baseline),
        "stale_baseline": sorted(
            name for name in baseline
            if name not in seen
            or next(r for r in results if r["name"] == name)["passed"]),
    }
    summary["gate_passed"] = summary["fail"] == 0
    return results, summary


def severity(result):
    """Rough offender ranking: findings first, then loudness.
    Only used to order the worst-offenders list, not as a verdict."""
    score = len(result.get("findings", [])) * 10.0
    score += result.get("mean_saturation", 0) * 4
    score += result.get("gradient_score", 0) * 3
    score += result.get("saturated_share", 0) * 5
    stack = result.get("equal_card_stack") or {}
    if stack.get("flagged"):
        score += 5
    return round(score, 3)


def worst_offenders(results, limit=10):
    """Failing files (new regressions first), worst severity first."""
    failing = [r for r in results if not r["passed"]]
    failing.sort(key=lambda r: (r["verdict"] != "fail", -r["severity"],
                                r["name"]))
    return failing[:limit]


# ---------------------------------------------------------------- reports

def _fmt(value, spec=".2f"):
    return format(value, spec) if isinstance(value, (int, float)) else "—"


def _stack_cell(result):
    stack = result.get("equal_card_stack") or {}
    count = stack.get("equal_band_count", 0)
    if count >= 2:
        return f"{count}×{stack.get('equal_band_height_px')}px"
    return "—"


def markdown_report(results, summary, title="Slop gate report"):
    lines = [
        f"## {title}",
        "",
        ("Gate: **PASS** — no new regressions."
         if summary["gate_passed"] else
         f"Gate: **FAIL** — {summary['fail']} new regression(s) "
         "not in the baseline."),
        "",
        "| total | pass | legacy-known | fail (new) |",
        "| ---: | ---: | ---: | ---: |",
        f"| {summary['total']} | {summary['pass']} | "
        f"{summary['legacy_known']} | {summary['fail']} |",
        "",
    ]
    if summary["stale_baseline"]:
        lines += [
            f"Stale baseline entries (now passing or missing, safe "
            f"to prune): {', '.join(summary['stale_baseline'])}",
            "",
        ]
    offenders = worst_offenders(results)
    if offenders:
        lines += ["### Worst offenders", ""]
        for r in offenders:
            findings = "; ".join(r.get("findings", [])) or "—"
            lines.append(
                f"- `{r['name']}` ({r['verdict']}, "
                f"severity {r['severity']}): {findings}")
        lines.append("")
    lines += [
        "### All screenshots",
        "",
        "| file | verdict | saturation | gradient | contrast | stacks |",
        "| --- | --- | ---: | ---: | ---: | --- |",
    ]
    for r in results:
        contrast = r.get("contrast_p05_p995")
        lines.append(
            f"| `{r['name']}` | {r['verdict']} | "
            f"{_fmt(r.get('mean_saturation'))} | "
            f"{_fmt(r.get('gradient_score'))} | "
            f"{_fmt(contrast, '.1f') + ':1' if contrast else '—'} | "
            f"{_stack_cell(r)} |")
    lines += [
        "",
        "Heuristics from `tool/slop_checker.py` (docs/ANTI_SLOP.md); "
        "`legacy-known` files are grandfathered in "
        "`tool/slop_baseline.json` and still listed above. The gate "
        "fails only on `fail` verdicts.",
        "",
    ]
    return "\n".join(lines)


def json_report(results, summary):
    return {"summary": summary, "results": results}


# ---------------------------------------------------------------- CLI

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("screenshots_dir",
                        help="directory scanned recursively for PNGs")
    parser.add_argument("--baseline", default=None,
                        help="baseline JSON (default: "
                             "tool/slop_baseline.json if present)")
    parser.add_argument("--md", default=None,
                        help="write the Markdown PR report here")
    parser.add_argument("--json", default=None, dest="json_path",
                        help="write the JSON report here")
    parser.add_argument("--write-baseline", default=None,
                        help="regenerate the baseline at this path "
                             "from failing files, then gate with it")
    parser.add_argument("--jobs", type=int, default=None,
                        help="parallel scan workers (default: up to 4)")
    parser.add_argument("--legacy-below", type=int, default=None,
                        help="with --write-baseline: only grandfather "
                             "failing files with numeric prefix below N")
    args = parser.parse_args(argv)

    if not os.path.exists(args.screenshots_dir):
        print(f"error: {args.screenshots_dir} does not exist",
              file=sys.stderr)
        return 2

    baseline_path = args.baseline
    if baseline_path is None:
        default = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                               "slop_baseline.json")
        baseline_path = default if os.path.exists(default) else None

    if args.write_baseline:
        # Scan bare first so the baseline is built from raw verdicts,
        # then re-classify against the fresh baseline for the gate.
        raw_results, _ = scan(args.screenshots_dir, jobs=args.jobs)
        entries = write_baseline(
            args.write_baseline, raw_results,
            legacy_below=args.legacy_below,
            source=os.path.basename(
                os.path.normpath(args.screenshots_dir)))
        print(f"baseline: wrote {len(entries)} legacy entries to "
              f"{args.write_baseline}")
        baseline = load_baseline(args.write_baseline)
        results, summary = classify(raw_results, baseline)
    else:
        baseline = load_baseline(baseline_path)
        results, summary = scan(args.screenshots_dir, baseline, jobs=args.jobs)
    report_md = markdown_report(results, summary)
    if args.md:
        with open(args.md, "w", encoding="utf-8") as fh:
            fh.write(report_md)
    if args.json_path:
        with open(args.json_path, "w", encoding="utf-8") as fh:
            json.dump(json_report(results, summary), fh,
                      ensure_ascii=False, indent=2)
            fh.write("\n")

    print(f"screenshots: {summary['total']}  pass: {summary['pass']}  "
          f"legacy-known: {summary['legacy_known']}  "
          f"fail (new): {summary['fail']}")
    for r in worst_offenders(results, limit=5):
        print(f"  [{r['verdict']}] {r['name']}: "
              f"{'; '.join(r.get('findings', []))}")
    if summary["stale_baseline"]:
        print(f"stale baseline entries: "
              f"{len(summary['stale_baseline'])} (safe to prune)")
    print("RESULT:", "PASS" if summary["gate_passed"]
          else "FAIL (new regressions, see report)")
    return 0 if summary["gate_passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
