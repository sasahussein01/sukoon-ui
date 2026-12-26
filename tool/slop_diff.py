#!/usr/bin/env python3
"""Sukoon UI v31 slop visual diff — PR screenshot comparison.

Compares two PNG directories (baseline vs current, matched by
relative path, recursively) and answers the PR question the plain
slop gate cannot: *did this change introduce new slop, or just
change pixels?*

Per matched pair it reports:
  * changed-pixel ratio (share of pixels whose largest channel
    delta exceeds --pixel-tolerance; dimension changes count the
    non-overlapping area as changed);
  * mean colour shift (per-channel delta + Euclidean distance);
  * saturation shift and the other slop_checker metric deltas
    (gradient score, accent buckets, saturated share, contrast,
    whitespace);
  * a new-slop verdict combining tool/slop_checker.py heuristics:
    a finding *category* present in current but absent in baseline
    is new slop (numbers inside a finding string may move without
    the category being new — a legacy screen that stays legacy in
    the same way is not a regression, exactly like the baseline
    philosophy in tool/slop_report.py). A large saturation or
    gradient jump that lands beyond the mode threshold is also
    flagged even if the category somehow already existed.

Added screenshots must pass the checker on their own (they have no
baseline to hide behind); removed screenshots fail the gate unless
--allow-removed (deleting a screen can be intentional, but it is
never silent). Unreadable PNGs fail with the decode error named.

Verdicts: unchanged / ok (small change) / changed-review (large
change, no new slop — a human should look, gate passes) /
still-legacy (failing before and after in the same categories) /
new-slop (fail) / added / added-slop (fail) / removed (fail
unless allowed) / error (fail).

Stdlib only: PNG decoding and heuristics are reused from
tool/slop_checker.py (itself stdlib, optional PIL fast path).

v31 adds the CI evidence a reviewer actually looks at: shaded
diff PNGs (unchanged pixels desaturated/dimmed, changed pixels
blended toward sage — or red when the pair is new slop;
added area sage, removed area red-hatched), in
overlay or side-by-side (baseline | shaded) form, plus a PR
comment Markdown generator (marker-tagged for in-place updates,
summary + per-file tables, new-slop vs baseline-known sections,
diff-image references). GitHub cannot embed artifact images in a
comment, so without --image-base-url the comment references the
diff paths inside the uploaded artifact instead of faking an
<img>; with a base URL (externally hosted diffs) it embeds them.

Usage:
  python3 tool/slop_diff.py baseline_dir current_dir
  python3 tool/slop_diff.py baseline_dir current_dir --json
  python3 tool/slop_diff.py baseline_dir current_dir \
      --md diff-report.md --allow-removed
  python3 tool/slop_diff.py baseline_dir current_dir \
      --diff-dir slop-diff-images --diff-mode side-by-side \
      --pr-comment slop-diff-comment.md --artifact-name slop-diff
  # No baseline screenshots on the base branch yet: every current
  # screenshot is judged as "added" and the comment says so.
  python3 tool/slop_diff.py missing_dir current_dir \
      --allow-missing-baseline --pr-comment slop-diff-comment.md

Exit codes: 0 gate passes, 1 new slop / added-slop / removed /
error, 2 bad input (missing directory).
"""
import argparse
import json
import math
import os
import struct
import sys
import zlib
from urllib.parse import quote

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402

# A pixel counts as changed when its largest channel delta exceeds
# this. 16/255 ignores antialiasing/compression shimmer while
# catching any real repaint.
DEFAULT_PIXEL_TOLERANCE = 16
# At or below this changed ratio a clean pair is just "ok"; above
# it the change is large enough that a human should eyeball it
# ("changed-review", still passing without new slop).
SMALL_CHANGE_RATIO = 0.05
# Saturation / gradient jumps this large are slop-shaped even
# before they cross a threshold; they fail only when the landing
# value is beyond the mode threshold (see _new_slop_reasons).
SATURATION_JUMP = 0.08
GRADIENT_JUMP = 0.15
# Cap sampled pixels for the pair diff so full-size screenshots
# stay fast in pure Python; small images are compared exactly.
MAX_DIFF_SAMPLES = 200000

FAILING_VERDICTS = {"new-slop", "added-slop", "removed", "error"}
NEW_SLOP_VERDICTS = {"new-slop", "added-slop"}

# Marker the CI workflow searches for to update (not duplicate)
# the PR comment on every push.
PR_COMMENT_MARKER = "<!-- sukoon-slop-diff -->"
# GitHub caps issue/PR comments at 65536 chars; stay under it.
PR_COMMENT_MAX_CHARS = 60000

# Shaded-diff palette (Sukoon sage family + one alarm red).
DIFF_SAGE = (94, 148, 110)       # changed, not slop
DIFF_RED = (214, 48, 49)         # changed + new slop / removed
DIFF_GUTTER = (62, 92, 72)       # side-by-side separator
DIFF_BACKGROUND = (243, 239, 227)  # cream padding
DIFF_MODES = ("overlay", "side-by-side")
# Colour encodes the verdict, not the delta size: sage = changed
# on a passing pair, red = changed on a failing (new-slop) pair.
# Delta drives blend strength only, so a big clean repaint stays
# sage and never cries wolf.


# ---------------------------------------------------------------- discovery

def find_pngs(root):
    """{relative_path: full_path} for every PNG under root.

    Relative paths use forward slashes so baseline/current match
    across platforms and reports read the same everywhere.
    """
    found = {}
    if os.path.isfile(root):
        if root.lower().endswith(".png"):
            found[os.path.basename(root)] = root
        return found
    for dirpath, _dirs, names in os.walk(root):
        for name in names:
            if name.lower().endswith(".png"):
                full = os.path.join(dirpath, name)
                rel = os.path.relpath(full, root).replace(os.sep, "/")
                found[rel] = full
    return found


# ---------------------------------------------------------------- metrics

def finding_category(finding):
    """Stable category of a slop_checker finding string.

    Finding strings embed measured numbers ("mean saturation
    0.31 > 0.25 ..."), so identity across baseline/current must be
    by kind, not by exact text.
    """
    prefixes = (
        ("accent colors", "accent-colors"),
        ("mean saturation", "mean-saturation"),
        ("gradient-ish", "gradient"),
        ("dark glow", "dark-glow"),
        ("luminance contrast", "contrast"),
        ("whitespace", "whitespace"),
        ("emoji-like", "emoji-like"),
        ("equal-card-stack", "equal-card-stack"),
    )
    for prefix, category in prefixes:
        if finding.startswith(prefix):
            return category
    return finding.split(":")[0].strip().lower().replace(" ", "-")


def _mean_color(pixels, step):
    n = 0
    sr = sg = sb = 0
    for r, g, b in pixels[::step]:
        sr += r
        sg += g
        sb += b
        n += 1
    if n == 0:
        return (0.0, 0.0, 0.0)
    return (sr / n, sg / n, sb / n)


def pixel_diff(baseline_path, current_path,
               pixel_tolerance=DEFAULT_PIXEL_TOLERANCE):
    """Changed-pixel ratio + mean colour shift for one pair.

    Same-size pairs compare pixel to pixel (deterministically
    subsampled when huge). Different sizes compare the overlap
    and count every non-overlapping pixel as changed, so a
    resize can never masquerade as a small change.
    """
    bw, bh, bpix = sc.read_png(baseline_path)
    cw, ch, cpix = sc.read_png(current_path)
    overlap_w, overlap_h = min(bw, cw), min(bh, ch)
    overlap = overlap_w * overlap_h
    total = max(bw * bh, cw * ch)
    step = max(1, overlap // MAX_DIFF_SAMPLES)
    changed = 0
    sampled = 0
    max_delta = 0
    delta_sum = 0.0
    for i in range(0, overlap, step):
        y, x = divmod(i, overlap_w)
        br, bg, bb = bpix[y * bw + x]
        cr, cg, cb = cpix[y * cw + x]
        delta = max(abs(cr - br), abs(cg - bg), abs(cb - bb))
        if delta > pixel_tolerance:
            changed += 1
        if delta > max_delta:
            max_delta = delta
        delta_sum += delta
        sampled += 1
    # Non-overlap area is changed by definition; scale the sampled
    # overlap estimate back to full overlap pixels.
    changed_overlap = (changed / sampled * overlap) if sampled else 0.0
    changed_pixels = changed_overlap + (total - overlap)
    b_mean = _mean_color(bpix, max(1, len(bpix) // MAX_DIFF_SAMPLES))
    c_mean = _mean_color(cpix, max(1, len(cpix) // MAX_DIFF_SAMPLES))
    channel_delta = [round(c_mean[i] - b_mean[i], 2) for i in range(3)]
    mean_shift = math.sqrt(sum(d * d for d in channel_delta))
    return {
        "baseline_size": [bw, bh],
        "current_size": [cw, ch],
        "dimension_changed": (bw, bh) != (cw, ch),
        "changed_pixel_ratio": round(changed_pixels / total, 6)
        if total else 0.0,
        "mean_abs_channel_delta": round(delta_sum / sampled, 3)
        if sampled else 0.0,
        "max_channel_delta": max_delta,
        "baseline_mean_color": [round(v, 2) for v in b_mean],
        "current_mean_color": [round(v, 2) for v in c_mean],
        "mean_color_delta_rgb": channel_delta,
        # Euclidean distance in RGB space, 0..~441; also as a
        # 0..1 share of the full diagonal for quick reading.
        "mean_color_shift": round(mean_shift, 3),
        "mean_color_shift_ratio": round(mean_shift / (255 * math.sqrt(3)), 6),
        "sampled_pixels": sampled,
        "pixel_tolerance": pixel_tolerance,
    }


def _metric_deltas(baseline, current):
    keys = ("mean_saturation", "gradient_score", "accent_hue_buckets",
            "saturated_share", "contrast_p05_p995", "whitespace_ratio",
            "distinct_coarse_colors")
    deltas = {}
    for key in keys:
        b, c = baseline.get(key), current.get(key)
        if isinstance(b, (int, float)) and isinstance(c, (int, float)):
            deltas[key] = round(c - b, 4)
    return deltas


def _new_slop_reasons(baseline, current, deltas):
    """Why current is new slop relative to baseline (possibly [])."""
    reasons = []
    base_categories = {finding_category(f)
                       for f in baseline.get("findings", [])}
    for finding in current.get("findings", []):
        if finding_category(finding) not in base_categories:
            reasons.append(f"new finding: {finding}")
    # A loud jump that lands beyond threshold is a regression in
    # degree even when the category already existed (e.g. a legacy
    # screen made much louder). Landing beyond threshold is
    # required, so a calm screen getting slightly warmer is fine.
    limits = current.get("thresholds") or {}
    sat_limit = limits.get("mean_saturation")
    if (sat_limit is not None
            and deltas.get("mean_saturation", 0) > SATURATION_JUMP
            and current.get("mean_saturation", 0) > sat_limit
            and not any("mean saturation" in r for r in reasons)):
        reasons.append(
            f"saturation jump {deltas['mean_saturation']:+.3f} to "
            f"{current['mean_saturation']:.3f} (limit {sat_limit})")
    grad_limit = limits.get("gradient_score")
    if (grad_limit is not None
            and deltas.get("gradient_score", 0) > GRADIENT_JUMP
            and current.get("gradient_score", 0) > grad_limit
            and not any("gradient" in r for r in reasons)):
        reasons.append(
            f"gradient jump {deltas['gradient_score']:+.3f} to "
            f"{current['gradient_score']:.3f} (limit {grad_limit})")
    return reasons


# ---------------------------------------------------------------- classify

def record_classification(record):
    """PR-facing bucket: new-slop / baseline-known / legacy-fixed /
    added-clean / removed / error / clean.

    Baseline-known is the grandfathered case: the baseline already
    failed the checker and the current screen fails in no new
    category (still-legacy, or byte-identical legacy). It is
    listed in the PR comment but never fails the gate; only
    new-slop does. A legacy screen that now passes is
    legacy-fixed, so the comment can credit the rebuild.
    """
    verdict = record.get("verdict")
    if verdict in NEW_SLOP_VERDICTS:
        return "new-slop"
    if verdict in ("removed", "error"):
        return verdict
    if verdict == "added":
        return "added-clean"
    baseline = record.get("baseline") or {}
    current = record.get("current") or {}
    if baseline.get("passed") is False:
        return "legacy-fixed" if current.get("passed") else "baseline-known"
    return "clean"


def is_new_slop(record):
    return record_classification(record) == "new-slop"


def is_baseline_known(record):
    return record_classification(record) == "baseline-known"


# ---------------------------------------------------------------- compare

def compare_pair(name, baseline_path, current_path,
                 pixel_tolerance=DEFAULT_PIXEL_TOLERANCE):
    """Full diff record for one matched pair."""
    try:
        diff = pixel_diff(baseline_path, current_path, pixel_tolerance)
        baseline = sc.analyze_image(baseline_path)
        current = sc.analyze_image(current_path)
    except (ValueError, OSError) as exc:
        return {"file": name, "verdict": "error", "error": str(exc),
                "reasons": [str(exc)], "classification": "error",
                "new_slop": False, "baseline_known": False}
    deltas = _metric_deltas(baseline, current)
    reasons = _new_slop_reasons(baseline, current, deltas)
    ratio = diff["changed_pixel_ratio"]
    if reasons:
        verdict = "new-slop"
    elif ratio == 0 and not diff["dimension_changed"]:
        verdict = "unchanged"
    elif not current["passed"]:
        # Failing after, no new categories: legacy staying legacy.
        verdict = "still-legacy"
    elif ratio <= SMALL_CHANGE_RATIO:
        verdict = "ok"
    else:
        verdict = "changed-review"
    record = {
        "file": name,
        "verdict": verdict,
        **diff,
        "saturation_shift": deltas.get("mean_saturation"),
        "metric_deltas": deltas,
        "baseline": _slim(baseline),
        "current": _slim(current),
        "reasons": reasons,
    }
    record["classification"] = record_classification(record)
    record["new_slop"] = record["classification"] == "new-slop"
    record["baseline_known"] = record["classification"] == "baseline-known"
    return record


def _slim(analysis):
    """The checker fields a PR reader needs, without thresholds."""
    keys = ("width", "height", "mode", "mean_saturation",
            "gradient_score", "accent_hue_buckets", "saturated_share",
            "contrast_p05_p995", "whitespace_ratio", "findings",
            "passed")
    return {k: analysis.get(k) for k in keys}


def compare_dirs(baseline_dir, current_dir,
                 pixel_tolerance=DEFAULT_PIXEL_TOLERANCE,
                 allow_removed=False, baseline_missing=False):
    """Compare two screenshot dirs. Returns (records, summary).

    baseline_missing records that the base branch had no baseline
    screenshots at all (so every current file is "added" and no
    pixel diff was possible); reports must say so rather than
    imply a comparison happened.
    """
    baseline = find_pngs(baseline_dir)
    current = find_pngs(current_dir)
    records = []
    for name in sorted(set(baseline) | set(current)):
        if name in baseline and name in current:
            records.append(compare_pair(
                name, baseline[name], current[name], pixel_tolerance))
        elif name in current:
            try:
                analysis = sc.analyze_image(current[name])
                verdict = "added" if analysis["passed"] else "added-slop"
                records.append({
                    "file": name, "verdict": verdict,
                    "changed_pixel_ratio": 1.0,
                    "saturation_shift": None,
                    "current": _slim(analysis),
                    "reasons": list(analysis["findings"])
                    if verdict == "added-slop" else [],
                    "classification": "new-slop"
                    if verdict == "added-slop" else "added-clean",
                    "new_slop": verdict == "added-slop",
                    "baseline_known": False,
                })
            except (ValueError, OSError) as exc:
                records.append({"file": name, "verdict": "error",
                                "error": str(exc), "reasons": [str(exc)],
                                "classification": "error",
                                "new_slop": False,
                                "baseline_known": False})
        else:
            records.append({
                "file": name, "verdict": "removed",
                "changed_pixel_ratio": 1.0,
                "saturation_shift": None,
                "reasons": [] if allow_removed else [
                    "screenshot removed (pass --allow-removed if "
                    "the screen is intentionally gone)"],
                "classification": "removed",
                "new_slop": False, "baseline_known": False,
            })
    counts = {}
    for record in records:
        counts[record["verdict"]] = counts.get(record["verdict"], 0) + 1
    failing = [r for r in records
               if r["verdict"] in FAILING_VERDICTS
               and not (allow_removed and r["verdict"] == "removed")]
    summary = {
        "total": len(records),
        "counts": counts,
        "failing": [r["file"] for r in failing],
        "gate_passed": not failing,
        "allow_removed": allow_removed,
        "pixel_tolerance": pixel_tolerance,
        "baseline_missing": baseline_missing,
        "new_slop_files": [r["file"] for r in records if is_new_slop(r)],
        "baseline_known_files": [r["file"] for r in records
                                 if is_baseline_known(r)],
        "legacy_fixed_files": [
            r["file"] for r in records
            if record_classification(r) == "legacy-fixed"],
    }
    return records, summary



# ---------------------------------------------------------------- diff images

def _write_png_rgb(path, width, height, pixels):
    """Write [(r,g,b), ...] row-major as an RGB PNG (stdlib only)."""
    raw = bytearray()
    for y in range(height):
        raw.append(0)  # filter: none
        row = pixels[y * width:(y + 1) * width]
        raw.extend(b"".join(bytes(px) for px in row))

    def chunk(ctype, payload):
        return (struct.pack(">I", len(payload)) + ctype + payload
                + struct.pack(">I",
                              zlib.crc32(ctype + payload) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(bytes(raw), 6))
           + chunk(b"IEND", b""))
    parent = os.path.dirname(os.path.abspath(path))
    os.makedirs(parent, exist_ok=True)
    with open(path, "wb") as fh:
        fh.write(png)
    return path


def _blend(px, target, alpha):
    return tuple(round(px[i] * (1 - alpha) + target[i] * alpha)
                 for i in range(3))


def _dimmed(px):
    """Unchanged pixel: desaturated and lightened so changes pop."""
    gray = round(0.299 * px[0] + 0.587 * px[1] + 0.114 * px[2])
    value = round(gray + (255 - gray) * 0.45)
    return (value, value, value)


def _shade_pair_pixel(base_px, cur_px, delta, pixel_tolerance, failing):
    if delta <= pixel_tolerance:
        return _dimmed(cur_px)
    target = DIFF_RED if failing else DIFF_SAGE
    # Stronger blend for larger deltas; always clearly tinted.
    alpha = 0.45 + 0.40 * min(1.0, delta / 255.0)
    return _blend(cur_px, target, alpha)


def _shaded_overlay(bw, bh, bpix, cw, ch, cpix,
                    pixel_tolerance, failing):
    """Shaded canvas over max(baseline, current) dimensions.

    Returns (width, height, pixels, changed_pixels). Area present
    only in current shades sage (added), only in baseline shades
    red with a diagonal hatch (removed) — a resize reads at a
    glance instead of looking like a repaint.
    """
    width, height = max(bw, cw), max(bh, ch)
    pixels = []
    changed = 0
    for y in range(height):
        for x in range(width):
            in_base = x < bw and y < bh
            in_cur = x < cw and y < ch
            if in_base and in_cur:
                base_px = bpix[y * bw + x]
                cur_px = cpix[y * cw + x]
                delta = max(abs(cur_px[i] - base_px[i]) for i in range(3))
                if delta > pixel_tolerance:
                    changed += 1
                pixels.append(_shade_pair_pixel(
                    base_px, cur_px, delta, pixel_tolerance, failing))
            elif in_cur:
                changed += 1
                pixels.append(_blend(cpix[y * cw + x], DIFF_SAGE, 0.55))
            else:
                changed += 1
                px = _blend(bpix[y * bw + x], DIFF_RED, 0.55)
                if (x + y) % 8 < 2:  # hatch: removed, not repainted
                    px = _blend(px, (0, 0, 0), 0.35)
                pixels.append(px)
    return width, height, pixels, changed


def write_diff_image(baseline_path, current_path, out_path,
                     pixel_tolerance=DEFAULT_PIXEL_TOLERANCE,
                     verdict=None, mode="side-by-side", max_width=None):
    """Write one shaded diff PNG for a matched pair.

    mode="overlay": single shaded canvas (see _shaded_overlay).
    mode="side-by-side": baseline | gutter | shaded current, so a
    reviewer sees the original next to what changed. verdict in
    FAILING_VERDICTS shades changed pixels red; otherwise sage.
    max_width downscales the preview by integer sampling (metrics
    in the report are always full-resolution; only the picture is
    sampled). Returns metadata dict. Stdlib only.
    """
    if mode not in DIFF_MODES:
        raise ValueError(f"unknown diff mode {mode!r} (want {DIFF_MODES})")
    if max_width is not None and max_width <= 0:
        raise ValueError("max_width must be positive")
    bw, bh, bpix = sc.read_png(baseline_path)
    cw, ch, cpix = sc.read_png(current_path)
    failing = verdict in FAILING_VERDICTS
    ow, oh, overlay, changed = _shaded_overlay(
        bw, bh, bpix, cw, ch, cpix, pixel_tolerance, failing)
    total = ow * oh
    if mode == "overlay":
        width, height, pixels = ow, oh, overlay
    else:
        gutter = 8
        width, height = bw + gutter + ow, oh
        pixels = []
        for y in range(height):
            for x in range(bw):
                pixels.append(bpix[y * bw + x] if y < bh
                              else DIFF_BACKGROUND)
            pixels.extend([DIFF_GUTTER] * gutter)
            pixels.extend(overlay[y * ow:(y + 1) * ow])
    scale_step = 1
    if max_width is not None and width > max_width:
        scale_step = -(-width // max_width)  # ceil
        sampled = []
        for y in range(0, height, scale_step):
            for x in range(0, width, scale_step):
                sampled.append(pixels[y * width + x])
        width = -(-width // scale_step)
        height = -(-height // scale_step)
        pixels = sampled
    _write_png_rgb(out_path, width, height, pixels)
    return {
        "path": out_path, "mode": mode,
        "width": width, "height": height,
        "baseline_size": [bw, bh], "current_size": [cw, ch],
        "changed_pixels": changed,
        "changed_pixel_ratio": round(changed / total, 6) if total else 0.0,
        "scale_step": scale_step,
    }


def write_single_shaded_image(path, out_path, target,
                              max_width=None):
    """Tinted preview for an added (sage) / removed (red) screen."""
    if max_width is not None and max_width <= 0:
        raise ValueError("max_width must be positive")
    width, height, pixels = sc.read_png(path)
    pixels = [_blend(px, target, 0.5) for px in pixels]
    scale_step = 1
    if max_width is not None and width > max_width:
        scale_step = -(-width // max_width)
        pixels = [pixels[y * width + x]
                  for y in range(0, height, scale_step)
                  for x in range(0, width, scale_step)]
        width = -(-width // scale_step)
        height = -(-height // scale_step)
    _write_png_rgb(out_path, width, height, pixels)
    return {"path": out_path, "mode": "single", "width": width,
            "height": height, "changed_pixels": None,
            "changed_pixel_ratio": 1.0, "scale_step": scale_step}


def diff_image_relpath(name):
    """home.png -> home.diff.png (subdirectories preserved)."""
    stem = name[:-4] if name.lower().endswith(".png") else name
    return stem + ".diff.png"


def generate_diff_images(records, baseline_dir, current_dir, out_dir,
                         mode="side-by-side",
                         pixel_tolerance=DEFAULT_PIXEL_TOLERANCE,
                         include_unchanged=False, max_width=None):
    """Generate shaded diffs for records; annotate each record.

    Unchanged pairs are skipped unless include_unchanged (they are
    pure artifact weight). Added screens get a sage single preview
    (red when added-slop), removed screens a red one, errors are
    recorded as diff_error instead of aborting the whole report.
    Sets record["diff_image"] to the path relative to out_dir (or
    None) and returns the list of generated entries.
    """
    if mode not in DIFF_MODES:
        raise ValueError(f"unknown diff mode {mode!r} (want {DIFF_MODES})")
    baseline = find_pngs(baseline_dir)
    current = find_pngs(current_dir)
    os.makedirs(out_dir, exist_ok=True)
    entries = []
    for record in records:
        name, verdict = record["file"], record["verdict"]
        record["diff_image"] = None
        if verdict == "error":
            continue
        if verdict == "unchanged" and not include_unchanged:
            continue
        rel = diff_image_relpath(name)
        out_path = os.path.join(out_dir, *rel.split("/"))
        try:
            if name in baseline and name in current:
                meta = write_diff_image(
                    baseline[name], current[name], out_path,
                    pixel_tolerance=pixel_tolerance, verdict=verdict,
                    mode=mode, max_width=max_width)
            elif name in current:
                meta = write_single_shaded_image(
                    current[name], out_path,
                    DIFF_RED if verdict == "added-slop" else DIFF_SAGE,
                    max_width=max_width)
            elif name in baseline:
                meta = write_single_shaded_image(
                    baseline[name], out_path, DIFF_RED,
                    max_width=max_width)
            else:
                continue
        except (ValueError, OSError) as exc:
            record["diff_error"] = str(exc)
            continue
        record["diff_image"] = rel
        entries.append({"file": name, "diff_image": rel,
                        "verdict": verdict, **meta, "path": out_path})
    return entries


# ---------------------------------------------------------------- reports

def human_report(records, summary):
    lines = []
    for r in records:
        ratio = r.get("changed_pixel_ratio")
        ratio_text = f"{ratio:.1%}" if isinstance(ratio, float) else "—"
        sat = r.get("saturation_shift")
        sat_text = f" sat{sat:+.3f}" if isinstance(sat, float) else ""
        shift = r.get("mean_color_shift")
        shift_text = f" meanShift={shift:.1f}" if isinstance(shift, float) \
            else ""
        dim = " DIM-CHANGED" if r.get("dimension_changed") else ""
        lines.append(f"[{r['verdict']}] {r['file']} "
                     f"changed={ratio_text}{sat_text}{shift_text}{dim}")
        for reason in r.get("reasons", []):
            lines.append(f"  - {reason}")
    counts = ", ".join(f"{k}={v}" for k, v in sorted(summary["counts"].items()))
    lines.append(f"screenshots: {summary['total']} ({counts})")
    lines.append("RESULT: " + ("PASS (no new slop)"
                               if summary["gate_passed"]
                               else "FAIL (new slop / removed / error)"))
    return "\n".join(lines)


def markdown_report(records, summary, title="Slop visual diff"):
    lines = [
        f"## {title}",
        "",
        ("Gate: **PASS** — no new slop."
         if summary["gate_passed"] else
         f"Gate: **FAIL** — {len(summary['failing'])} file(s): "
         + ", ".join(f"`{f}`" for f in summary["failing"])),
        "",
        "| file | verdict | changed | saturation shift | mean colour shift |",
        "| --- | --- | ---: | ---: | ---: |",
    ]
    for r in records:
        ratio = r.get("changed_pixel_ratio")
        sat = r.get("saturation_shift")
        shift = r.get("mean_color_shift")
        lines.append(
            f"| `{r['file']}` | {r['verdict']} | "
            f"{ratio:.1%} | " if isinstance(ratio, float) else
            f"| `{r['file']}` | {r['verdict']} | — | ")
        lines[-1] += (
            f"{sat:+.3f} | " if isinstance(sat, float) else "— | ")
        lines[-1] += (
            f"{shift:.1f} |" if isinstance(shift, float) else "— |")
    reasons = [(r["file"], reason) for r in records
               for reason in r.get("reasons", [])]
    if reasons:
        lines += ["", "### Reasons", ""]
        lines += [f"- `{name}`: {reason}" for name, reason in reasons]
    lines += [
        "",
        "Heuristics from `tool/slop_checker.py`; a finding category "
        "already failing in baseline is legacy, not new slop. Added "
        "screenshots must pass on their own.",
        "",
    ]
    return "\n".join(lines)


_VERDICT_ORDER = {"new-slop": 0, "added-slop": 1, "error": 2,
                  "removed": 3, "changed-review": 4, "still-legacy": 5,
                  "added": 6, "ok": 7, "unchanged": 8}
_CLASS_LABEL = {"new-slop": "NEW SLOP", "baseline-known": "baseline-known",
                "legacy-fixed": "legacy fixed", "added-clean": "added (clean)",
                "removed": "removed", "error": "error", "clean": "clean"}


def _md_cell(text):
    return str(text).replace("|", "\\|").replace("`", "'")


def _fmt_ratio(record):
    ratio = record.get("changed_pixel_ratio")
    return f"{ratio:.1%}" if isinstance(ratio, float) else "—"


def _fmt_signed(value, digits=3):
    return f"{value:+.{digits}f}" if isinstance(value, float) else "—"


def pr_comment_markdown(records, summary, diff_images=None,
                        artifact_name="slop-diff", run_url=None,
                        diff_ref_prefix="", image_base_url=None,
                        baseline_missing=None, max_rows=60,
                        title="Slop visual diff"):
    """PR comment Markdown: summary, per-file verdicts, evidence.

    Starts with PR_COMMENT_MARKER so CI can find and update the
    same comment on each push. Diff images are referenced by
    their path inside the uploaded artifact (GitHub cannot embed
    artifact files in a comment); pass image_base_url when the
    diffs are hosted somewhere linkable and they are embedded
    instead. Baseline-known slop (already failing on the base
    branch, no new category) is listed separately from new slop
    and does not fail the gate. When baseline_missing, the
    comment says plainly that no pixel comparison happened.
    Output is capped under GitHub's comment size limit.
    """
    if baseline_missing is None:
        baseline_missing = bool(summary.get("baseline_missing"))
    diff_by_file = {}
    for entry in diff_images or []:
        diff_by_file[entry["file"]] = entry["diff_image"]
    for record in records:  # records annotated by generate_diff_images
        if record.get("diff_image"):
            diff_by_file.setdefault(record["file"], record["diff_image"])

    def diff_ref(record):
        rel = diff_by_file.get(record["file"])
        if not rel:
            return "—"
        if image_base_url:
            url = image_base_url.rstrip("/") + "/" + quote(rel)
            return f"[diff]({url})"
        prefix = (diff_ref_prefix.strip("/") + "/") if diff_ref_prefix else ""
        return f"`{_md_cell(prefix + rel)}`"

    counts = summary.get("counts", {})
    new_slop = [r for r in records if is_new_slop(r)]
    known = [r for r in records if is_baseline_known(r)]
    fixed = [r for r in records
             if record_classification(r) == "legacy-fixed"]
    lines = [PR_COMMENT_MARKER, f"## {title}", ""]
    if summary["total"] == 0:
        lines += [
            "No screenshots found on either side — nothing was "
            "compared. This is **not** evidence the UI is clean; "
            "commit screenshots under `screenshots/` (or "
            "`docs/screenshots/`) to enable the visual diff.", ""]
    elif summary["gate_passed"]:
        lines += ["Gate: **PASS** — no new slop introduced.", ""]
    else:
        lines += [
            f"Gate: **FAIL** — {len(summary['failing'])} file(s) "
            "need attention: "
            + ", ".join(f"`{_md_cell(f)}`" for f in summary["failing"]),
            ""]
    if baseline_missing and summary["total"]:
        lines += [
            "> **No baseline screenshots on the base branch.** No "
            "pixel diff was possible, so every current screenshot "
            "was judged as newly added and had to pass the slop "
            "checker on its own. Once screenshots land on the base "
            "branch, this comment becomes a true before/after diff.",
            ""]
    lines += [
        "| metric | count |", "| --- | ---: |",
        f"| screenshots compared | {summary['total']} |",
        f"| unchanged | {counts.get('unchanged', 0)} |",
        f"| small change (ok) | {counts.get('ok', 0)} |",
        f"| large change, no new slop (review) "
        f"| {counts.get('changed-review', 0)} |",
        f"| baseline-known slop (grandfathered, not failing) "
        f"| {len(known)} |",
        f"| legacy fixed by this PR | {len(fixed)} |",
        f"| **new slop (fails gate)** | **{len(new_slop)}** |",
        f"| added clean | {counts.get('added', 0)} |",
        f"| removed | {counts.get('removed', 0)} |",
        f"| errors | {counts.get('error', 0)} |",
        "",
    ]
    if records:
        ordered = sorted(
            records,
            key=lambda r: (_VERDICT_ORDER.get(r["verdict"], 9), r["file"]))
        lines += [
            "| file | verdict | class | changed | saturation shift "
            "| mean colour shift | diff image |",
            "| --- | --- | --- | ---: | ---: | ---: | --- |",
        ]
        for r in ordered[:max_rows]:
            shift = r.get("mean_color_shift")
            lines.append(
                f"| `{_md_cell(r['file'])}` | {r['verdict']} | "
                f"{_CLASS_LABEL[record_classification(r)]} | "
                f"{_fmt_ratio(r)} | "
                f"{_fmt_signed(r.get('saturation_shift'))} | "
                f"{shift:.1f} | {diff_ref(r)} |"
                if isinstance(shift, float) else
                f"| `{_md_cell(r['file'])}` | {r['verdict']} | "
                f"{_CLASS_LABEL[record_classification(r)]} | "
                f"{_fmt_ratio(r)} | "
                f"{_fmt_signed(r.get('saturation_shift'))} | "
                f"— | {diff_ref(r)} |")
        if len(ordered) > max_rows:
            lines.append(
                f"| _… {len(ordered) - max_rows} more file(s) in the "
                f"`{artifact_name}` artifact JSON_ | | | | | | |")
        lines.append("")
    if new_slop:
        lines += ["### New slop (fails the gate)", ""]
        for r in new_slop:
            lines.append(f"- `{_md_cell(r['file'])}` ({r['verdict']}, "
                         f"{_fmt_ratio(r)} changed)")
            lines += [f"  - {_md_cell(reason)}"
                      for reason in r.get("reasons", [])]
        lines.append("")
    other_reasons = [(r["file"], reason) for r in records
                     if not is_new_slop(r)
                     for reason in r.get("reasons", [])]
    if other_reasons:
        lines += ["### Other findings (removed / errors)", ""]
        lines += [f"- `{_md_cell(name)}`: {_md_cell(reason)}"
                  for name, reason in other_reasons]
        lines.append("")
    if known:
        lines += [
            "### Baseline-known slop (not a regression)", "",
            "These already failed the checker on the base branch "
            "and gained no new finding category, so they do not "
            "fail the gate. Rebuild the screen to clear it; never "
            "add a new screenshot to the baseline to silence one.",
            ""]
        for r in known:
            cats = sorted({finding_category(f) for f in
                           (r.get("baseline") or {}).get("findings", [])})
            lines.append(f"- `{_md_cell(r['file'])}` ({r['verdict']})"
                         + (f" — known: {', '.join(cats)}" if cats else ""))
        lines.append("")
    if fixed:
        lines += ["### Legacy fixed", ""]
        lines += [f"- `{_md_cell(r['file'])}` passed the checker "
                  "after failing in baseline." for r in fixed]
        lines.append("")
    embedded = [(r, diff_by_file[r["file"]]) for r in records
                if r["file"] in diff_by_file] if image_base_url else []
    if embedded:
        lines += ["### Diff images", "",
                  "Changed pixels shaded sage (red = new slop / "
                  "removed); unchanged pixels dimmed.", ""]
        for r, rel in embedded[:10]:
            url = image_base_url.rstrip("/") + "/" + quote(rel)
            lines += [f"**`{_md_cell(r['file'])}`** — {r['verdict']}",
                      "", f"![diff {_md_cell(r['file'])}]({url})", ""]
        if len(embedded) > 10:
            lines += [f"_… {len(embedded) - 10} more diff image(s) "
                      "linked in the table above._", ""]
    elif diff_by_file:
        where = f"the `{artifact_name}` artifact"
        if run_url:
            where += f" ([workflow run]({run_url}))"
        lines += [
            f"Diff images ({len(diff_by_file)} shaded PNG(s), sage = "
            "changed, red = new slop / removed, unchanged dimmed) "
            f"are in {where} — GitHub cannot embed artifact images "
            "in a comment, so paths are listed in the table above.",
            ""]
    lines += [
        "Heuristics from `tool/slop_checker.py` via "
        "`tool/slop_diff.py`; a finding category already failing "
        "in baseline is legacy, not new slop. Added screenshots "
        "must pass on their own. Pixel tolerance "
        f"{summary.get('pixel_tolerance', DEFAULT_PIXEL_TOLERANCE)}/255.",
        "",
    ]
    text = "\n".join(lines)
    if len(text) > PR_COMMENT_MAX_CHARS:
        text = (text[:PR_COMMENT_MAX_CHARS]
                + "\n\n_Comment truncated; full report in the "
                f"`{artifact_name}` artifact._\n")
    return text


def json_report(records, summary):
    return {"summary": summary, "results": records}


# ---------------------------------------------------------------- CLI

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("baseline_dir", help="baseline screenshots dir")
    parser.add_argument("current_dir", help="current screenshots dir")
    parser.add_argument("--json", action="store_true",
                        help="print the JSON report instead of human text")
    parser.add_argument("--md", default=None,
                        help="also write a Markdown PR report here")
    parser.add_argument("--pixel-tolerance", type=int,
                        default=DEFAULT_PIXEL_TOLERANCE,
                        help="max channel delta still counted unchanged "
                             f"(default {DEFAULT_PIXEL_TOLERANCE})")
    parser.add_argument("--allow-removed", action="store_true",
                        help="removed screenshots do not fail the gate")
    parser.add_argument("--diff-dir", default=None,
                        help="write shaded diff PNGs into this dir")
    parser.add_argument("--diff-mode", choices=DIFF_MODES,
                        default="side-by-side",
                        help="diff image layout (default side-by-side)")
    parser.add_argument("--diff-all", action="store_true",
                        help="also emit diff images for unchanged pairs")
    parser.add_argument("--diff-max-width", type=int, default=None,
                        help="downscale diff previews to at most "
                             "this width (metrics stay full-res)")
    parser.add_argument("--pr-comment", default=None,
                        help="write PR comment Markdown here "
                             "(marker-tagged for CI updates)")
    parser.add_argument("--artifact-name", default="slop-diff",
                        help="CI artifact holding the diff images, "
                             "named in the PR comment")
    parser.add_argument("--run-url", default=None,
                        help="workflow run URL linked from the comment")
    parser.add_argument("--image-base-url", default=None,
                        help="base URL where diff images are hosted; "
                             "embeds them in the PR comment instead "
                             "of referencing the artifact")
    parser.add_argument("--allow-missing-baseline", action="store_true",
                        help="baseline dir may not exist / be empty: "
                             "judge current screenshots as added and "
                             "say so in the report")
    parser.add_argument("--baseline-missing", action="store_true",
                        help="label the baseline as missing even if "
                             "an empty dir was passed (CI use)")
    args = parser.parse_args(argv)
    if not os.path.exists(args.current_dir):
        print(f"error: {args.current_dir} does not exist",
              file=sys.stderr)
        return 2
    baseline_missing = args.baseline_missing
    if not os.path.exists(args.baseline_dir):
        if not args.allow_missing_baseline:
            print(f"error: {args.baseline_dir} does not exist",
                  file=sys.stderr)
            return 2
        baseline_missing = True
    elif args.allow_missing_baseline and not find_pngs(args.baseline_dir):
        baseline_missing = True
    records, summary = compare_dirs(
        args.baseline_dir, args.current_dir,
        pixel_tolerance=args.pixel_tolerance,
        allow_removed=args.allow_removed,
        baseline_missing=baseline_missing)
    diff_images = []
    if args.diff_dir:
        diff_images = generate_diff_images(
            records, args.baseline_dir, args.current_dir, args.diff_dir,
            mode=args.diff_mode, pixel_tolerance=args.pixel_tolerance,
            include_unchanged=args.diff_all,
            max_width=args.diff_max_width)
    if args.md:
        with open(args.md, "w", encoding="utf-8") as fh:
            fh.write(markdown_report(records, summary))
    if args.pr_comment:
        prefix = (os.path.basename(os.path.normpath(args.diff_dir))
                  if args.diff_dir else "")
        with open(args.pr_comment, "w", encoding="utf-8") as fh:
            fh.write(pr_comment_markdown(
                records, summary, diff_images=diff_images,
                artifact_name=args.artifact_name, run_url=args.run_url,
                diff_ref_prefix=prefix,
                image_base_url=args.image_base_url))
    if args.json:
        payload = json_report(records, summary)
        if args.diff_dir:
            payload["diff_images"] = diff_images
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        print(human_report(records, summary))
        if args.diff_dir:
            print(f"diff images: {len(diff_images)} written to "
                  f"{args.diff_dir} ({args.diff_mode})")
        if baseline_missing:
            print("note: no baseline screenshots — current files "
                  "judged as added, no pixel diff performed")
    return 0 if summary["gate_passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
