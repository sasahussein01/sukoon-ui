#!/usr/bin/env python3
"""Sukoon UI v32 slop PR images — embedded before/after/diff comment.

GitHub cannot embed workflow-artifact images in a PR comment, so
tool/slop_diff.py could only list diff paths inside the artifact.
This tool closes that gap with the standard images-branch trick:

  1. Compare before/after screenshot dirs with tool/slop_diff.py
     (which runs the tool/slop_checker.py heuristics on both
     sides: new finding categories fail, baseline-known legacy
     does not) and generate shaded diff PNGs (overlay: unchanged
     dimmed, changed sage, new-slop/removed red).
  2. Stage an exact orphan-branch tree under <out-dir>/publish/:
         pr-<n>/before/<rel>.png
         pr-<n>/after/<rel>.png
         pr-<n>/diff/<rel>.diff.png
         pr-<n>/manifest.json
         README.md            (generated-branch warning)
  3. Write a publish plan / manifest JSON (branch
     ``slop-images/pr-<n>``, per-file branch paths, predicted
     raw.githubusercontent.com URLs, sha256 + sizes, checker
     scores, verdicts) and render the PR comment Markdown with an
     embedded before | after | diff image table, a scores table,
     and the same marker tool/slop_diff.py uses, so CI updates
     the one comment in place instead of stacking new ones.
  4. Publish ONLY behind an explicit --publish: a fresh orphan
     commit is force-pushed to slop-images/pr-<n> (the branch is
     disposable generated content, never merged; one commit per
     PR, so it cannot grow history). The token is read from the
     environment variable named by --token-env (default
     SLOP_IMAGES_TOKEN; the workflow sets it from github.token)
     and is passed to git via GIT_CONFIG_* environment
     extraheader — never in argv, never printed, never written
     to the manifest/comment. After a successful push the local
     manifest + comment are rewritten with immutable commit-SHA
     raw URLs, so the embedded images cannot be swapped under
     the comment by a later push and are not CDN-cached stale.

--dry-run is the default and never pushes (it does not even read
the token): it stages the tree, manifest and a comment preview
that says plainly the image URLs will 404 until published.

Honesty: this was built and unit-tested locally (generated PNG
fixtures, a local bare git remote for the orphan push). It has
NOT been run against real GitHub from here; the workflow wiring
(.github/workflows/slop-diff.yml) is the first real exercise.
Fork PRs get a read-only token, so publishing/commenting is
skipped there and the artifact report remains the evidence.

Usage:
  # Dry-run plan + comment preview (default; never pushes):
  python3 tool/slop_pr_images.py baseline_dir current_dir \
      --pr 42 --repo owner/name
  # Publish the orphan branch, then comment.md embeds SHA URLs:
  SLOP_IMAGES_TOKEN=... python3 tool/slop_pr_images.py \
      baseline_dir current_dir --pr 42 --repo owner/name --publish
  # No baseline on the base branch yet (added-judged, said so):
  python3 tool/slop_pr_images.py missing_dir current_dir \
      --pr 42 --repo owner/name --allow-missing-before

Exit codes: 0 gate passes, 1 new slop / added-slop / removed /
error (images + comment are still produced/published first, so
the failing comment shows the evidence), 2 bad input,
3 publish failed (comment must not be posted as if embedded).
Stdlib only; PNG work is reused from slop_diff / slop_checker.
"""
import argparse
import base64
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from urllib.parse import quote

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slop_checker as sc  # noqa: E402
import slop_diff as sd  # noqa: E402

SCHEMA_VERSION = 1
# Same marker as slop_diff: the embedded-images comment replaces
# the artifact-only comment in place, one comment per PR total.
PR_COMMENT_MARKER = sd.PR_COMMENT_MARKER
PR_COMMENT_MAX_CHARS = sd.PR_COMMENT_MAX_CHARS
DEFAULT_BRANCH_PREFIX = "slop-images"
DEFAULT_TOKEN_ENV = "SLOP_IMAGES_TOKEN"
DEFAULT_OUT_DIR = "slop-pr-images"
DEFAULT_IMAGE_WIDTH = 240        # <img width> in the comment
DEFAULT_MAX_ROWS = 25            # embedded rows before "+N more"
DEFAULT_IMAGE_MAX_WIDTH = 1200   # downscale staged copies beyond this
RAW_HOST = "https://raw.githubusercontent.com"
GITHUB_HOST = "https://github.com"
GENERATED_MARKER = ".slop-pr-images-generated"

_REPO_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*/"
                      r"[A-Za-z0-9][A-Za-z0-9_.-]*$")
_ENV_NAME_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
_SHA_RE = re.compile(r"^[0-9a-f]{40}$")
_VERDICT_ORDER = {"new-slop": 0, "added-slop": 1, "error": 2,
                  "removed": 3, "changed-review": 4, "still-legacy": 5,
                  "added": 6, "ok": 7, "unchanged": 8}
_CLASS_LABEL = {"new-slop": "NEW SLOP", "baseline-known": "baseline-known",
                "legacy-fixed": "legacy fixed", "added-clean": "added (clean)",
                "removed": "removed", "error": "error", "clean": "clean"}


class PublishError(RuntimeError):
    """Publish step failed; message is always token-redacted."""


# ---------------------------------------------------------------- validation

def validate_repo_slug(slug):
    """'owner/name' or raise ValueError. No URL/path trickery."""
    if not slug or not _REPO_RE.match(slug) or ".." in slug:
        raise ValueError(f"repo must look like 'owner/name', got {slug!r}")
    owner, name = slug.split("/")
    if name.endswith(".git"):
        raise ValueError("repo slug must not end in .git")
    return owner, name


def validate_pr_number(pr, allow_zero=False):
    """PR number as int > 0 (0 only for a dry-run preview)."""
    try:
        pr = int(pr)
    except (TypeError, ValueError):
        raise ValueError(f"PR number must be an integer, got {pr!r}")
    if pr < 0 or (pr == 0 and not allow_zero):
        raise ValueError("PR number must be > 0"
                         + (" (0 = dry-run preview)" if allow_zero else ""))
    return pr


def branch_name(pr, prefix=DEFAULT_BRANCH_PREFIX):
    """slop-images/pr-<n> — one disposable orphan branch per PR."""
    prefix = prefix.strip("/")
    if not prefix or ".." in prefix or not re.match(
            r"^[A-Za-z0-9][A-Za-z0-9_./-]*$", prefix):
        raise ValueError(f"bad branch prefix {prefix!r}")
    return f"{prefix}/pr-{validate_pr_number(pr, allow_zero=True)}"


def raw_url(repo, ref, branch_path):
    """raw.githubusercontent.com URL for a file on a ref.

    A branch ref containing '/' is spelled refs/heads/<branch>:
    the bare form owner/repo/slop-images/pr-42/... is ambiguous
    about where the ref ends and the path begins. A commit SHA
    (post-publish) is used verbatim and is immutable.
    """
    validate_repo_slug(repo)
    _check_branch_path(branch_path)
    if _SHA_RE.match(ref) or ref.startswith("refs/"):
        ref_part = "/".join(quote(seg) for seg in ref.split("/"))
    elif "/" in ref:
        ref_part = "refs/heads/" + "/".join(
            quote(seg) for seg in ref.split("/"))
    else:
        ref_part = quote(ref)
    path_part = "/".join(quote(seg) for seg in branch_path.split("/"))
    return f"{RAW_HOST}/{repo}/{ref_part}/{path_part}"


def _check_branch_path(path):
    if (not path or path.startswith("/") or "\\" in path
            or any(seg in ("", ".", "..") for seg in path.split("/"))):
        raise ValueError(f"unsafe branch path {path!r}")
    return path


def redact(text, secrets):
    """Replace every secret (and its base64 auth form) with ***."""
    out = str(text)
    for secret in secrets:
        if secret:
            out = out.replace(secret, "***")
            basic = base64.b64encode(
                f"x-access-token:{secret}".encode()).decode()
            out = out.replace(basic, "***")
    return out


# ---------------------------------------------------------------- staging

def _sha256_file(path):
    digest = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(65536), b""):
            digest.update(block)
    return digest.hexdigest()


def _stage_copy(src, dest, max_width):
    """Copy a screenshot into the publish tree, downscaling wide
    ones by integer sampling (re-encoded via slop_diff's writer)
    so the orphan branch stays small. Returns (width, height)
    when decoded for downscale, else (None, None)."""
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    if max_width:
        width, height, pixels = sc.read_png(src)
        if width > max_width:
            step = -(-width // max_width)
            sampled = [pixels[y * width + x]
                       for y in range(0, height, step)
                       for x in range(0, width, step)]
            new_w, new_h = -(-width // step), -(-height // step)
            sd._write_png_rgb(dest, new_w, new_h, sampled)
            return new_w, new_h
    shutil.copyfile(src, dest)
    return None, None


def _image_entry(kind, rel, branch_path, local_path, repo, ref,
                 width=None, height=None):
    return {
        "kind": kind,                      # before | after | diff
        "file": rel,
        "branch_path": branch_path,
        "local_path": local_path,
        "raw_url": raw_url(repo, ref, branch_path),
        "sha256": _sha256_file(local_path),
        "bytes": os.path.getsize(local_path),
        "width": width,
        "height": height,
    }


def _scores(side):
    """Checker scores for one side of a record (or None)."""
    if not side:
        return None
    return {
        "passed": side.get("passed"),
        "mean_saturation": side.get("mean_saturation"),
        "gradient_score": side.get("gradient_score"),
        "accent_hue_buckets": side.get("accent_hue_buckets"),
        "saturated_share": side.get("saturated_share"),
        "contrast_p05_p995": side.get("contrast_p05_p995"),
        "whitespace_ratio": side.get("whitespace_ratio"),
        "findings": list(side.get("findings") or []),
    }


def _prepare_publish_dir(out_dir):
    """Fresh <out-dir>/publish, refusing to delete a directory
    this tool did not generate (marker file proves ownership)."""
    publish_dir = os.path.join(out_dir, "publish")
    if os.path.isdir(publish_dir) and os.listdir(publish_dir):
        if not os.path.isfile(os.path.join(publish_dir, GENERATED_MARKER)):
            raise ValueError(
                f"{publish_dir} exists and was not generated by this "
                "tool (no marker file); refusing to clear it — "
                "pick another --out-dir")
        shutil.rmtree(publish_dir)
    os.makedirs(publish_dir, exist_ok=True)
    with open(os.path.join(publish_dir, GENERATED_MARKER), "w",
              encoding="utf-8") as fh:
        fh.write("generated by tool/slop_pr_images.py — safe to delete\n")
    return publish_dir


def build_plan(before_dir, after_dir, pr, repo, out_dir=DEFAULT_OUT_DIR,
               branch_prefix=DEFAULT_BRANCH_PREFIX, diff_mode="overlay",
               pixel_tolerance=sd.DEFAULT_PIXEL_TOLERANCE,
               allow_removed=False, baseline_missing=False,
               include_unchanged=False,
               image_max_width=DEFAULT_IMAGE_MAX_WIDTH, now=None):
    """Compare, generate diffs, stage the orphan tree, manifest.

    Returns the manifest dict (also the publish plan). Nothing is
    pushed here; see publish(). Unchanged pairs are counted but
    not staged unless include_unchanged (branch weight). Added
    screens stage after+diff, removed stage before+diff, errors
    stage nothing and are listed with their decode error.
    """
    validate_repo_slug(repo)
    pr = validate_pr_number(pr, allow_zero=True)
    branch = branch_name(pr, branch_prefix)
    out_abs = os.path.abspath(out_dir)
    for label, directory in (("before", before_dir), ("after", after_dir)):
        dir_abs = os.path.abspath(directory)
        if out_abs == dir_abs or out_abs.startswith(dir_abs + os.sep):
            raise ValueError(
                f"--out-dir {out_dir} is inside the {label} dir; "
                "staged images would be re-compared next run")
    records, summary = sd.compare_dirs(
        before_dir, after_dir, pixel_tolerance=pixel_tolerance,
        allow_removed=allow_removed, baseline_missing=baseline_missing)
    publish_dir = _prepare_publish_dir(out_dir)
    pr_root = os.path.join(publish_dir, f"pr-{pr}")
    # Shaded diffs straight into the publish tree (overlay by
    # default: before/after are embedded separately, so the diff
    # cell should be the shaded canvas alone, not side-by-side).
    diff_entries = sd.generate_diff_images(
        records, before_dir, after_dir, os.path.join(pr_root, "diff"),
        mode=diff_mode, pixel_tolerance=pixel_tolerance,
        include_unchanged=include_unchanged, max_width=image_max_width)
    diff_by_file = {e["file"]: e for e in diff_entries}
    before_pngs = sd.find_pngs(before_dir)
    after_pngs = sd.find_pngs(after_dir)

    files = []
    for record in records:
        name, verdict = record["file"], record["verdict"]
        staged = (verdict != "error"
                  and (include_unchanged or verdict != "unchanged"))
        images = {"before": None, "after": None, "diff": None}
        if staged:
            for kind, source in (("before", before_pngs.get(name)),
                                 ("after", after_pngs.get(name))):
                if source is None:
                    continue
                branch_path = f"pr-{pr}/{kind}/{name}"
                local = os.path.join(publish_dir, *branch_path.split("/"))
                width, height = _stage_copy(source, local, image_max_width)
                if width is None:
                    side = record.get("baseline" if kind == "before"
                                      else "current") or {}
                    width, height = side.get("width"), side.get("height")
                images[kind] = _image_entry(
                    kind, name, branch_path, local, repo, branch,
                    width, height)
            diff = diff_by_file.get(name)
            if diff:
                branch_path = f"pr-{pr}/diff/{diff['diff_image']}"
                images["diff"] = _image_entry(
                    "diff", name, branch_path, diff["path"], repo, branch,
                    diff.get("width"), diff.get("height"))
        files.append({
            "file": name,
            "verdict": verdict,
            "classification": record.get("classification")
            or sd.record_classification(record),
            "changed_pixel_ratio": record.get("changed_pixel_ratio"),
            "dimension_changed": bool(record.get("dimension_changed")),
            "saturation_shift": record.get("saturation_shift"),
            "mean_color_shift": record.get("mean_color_shift"),
            "reasons": list(record.get("reasons") or []),
            "error": record.get("error"),
            "scores": {"before": _scores(record.get("baseline")),
                       "after": _scores(record.get("current"))},
            "images": images,
        })

    manifest = {
        "schema_version": SCHEMA_VERSION,
        "tool": "tool/slop_pr_images.py",
        "generated_at": (now or datetime.now(timezone.utc)).isoformat()
        if not isinstance(now, str) else now,
        "repo": repo,
        "pr_number": pr,
        "branch": branch,
        "branch_path_prefix": f"pr-{pr}/",
        "url_ref": branch,          # -> commit SHA after publish
        "published": False,
        "commit_sha": None,
        "baseline_missing": baseline_missing,
        "diff_mode": diff_mode,
        "pixel_tolerance": pixel_tolerance,
        "out_dir": out_dir,
        "publish_dir": publish_dir,
        "summary": summary,
        "files": files,
        "image_count": sum(1 for f in files
                           for img in f["images"].values() if img),
        "publish_plan": {
            "strategy": "orphan branch, single generated commit, "
                        "force-push; never merge, safe to delete",
            "remote": f"{GITHUB_HOST}/{repo}.git",
            "refspec": f"HEAD:refs/heads/{branch}",
            "token_env": DEFAULT_TOKEN_ENV,
            "commands_preview": [
                "git init <tmp> && git symbolic-ref HEAD "
                f"refs/heads/{branch}",
                f"cp -r {publish_dir}/. <tmp>/",
                "git add -A && git commit -m "
                f"'slop images for PR #{pr} (generated)'",
                "git push --force "
                f"{GITHUB_HOST}/{repo}.git HEAD:refs/heads/{branch}"
                "  # auth via env extraheader, token never in argv",
            ],
        },
    }
    with open(os.path.join(publish_dir, "README.md"), "w",
              encoding="utf-8") as fh:
        fh.write(
            "# Generated slop PR images — do not merge\n\n"
            f"Orphan branch `{branch}` written by "
            "`tool/slop_pr_images.py` so the PR comment can embed "
            "before/after/diff screenshots. One generated commit, "
            "force-pushed on every run; safe to delete when the "
            "PR closes (the workflow does). See "
            "docs/SLOP_PR_IMAGES.md on the main branch.\n")
    # Branch copy of the manifest (pre-publish branch URLs; the
    # local manifest is rewritten with SHA URLs after publishing,
    # which cannot be known before the commit exists).
    os.makedirs(pr_root, exist_ok=True)
    with open(os.path.join(pr_root, "manifest.json"), "w",
              encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    return manifest


def apply_published_ref(manifest, commit_sha):
    """Rewrite every raw_url to the immutable commit SHA."""
    if not _SHA_RE.match(commit_sha or ""):
        raise ValueError(f"bad commit sha {commit_sha!r}")
    manifest["published"] = True
    manifest["commit_sha"] = commit_sha
    manifest["url_ref"] = commit_sha
    for entry in manifest["files"]:
        for image in entry["images"].values():
            if image:
                image["raw_url"] = raw_url(
                    manifest["repo"], commit_sha, image["branch_path"])
    return manifest


# ---------------------------------------------------------------- comment

def _md_cell(text):
    return str(text).replace("|", "\\|").replace("`", "'")


def _img_cell(image, alt, width):
    if not image:
        return "—"
    return (f'<img src="{html.escape(image["raw_url"], quote=True)}" '
            f'width="{width}" alt="{html.escape(alt, quote=True)}">')


def _fmt_ratio(entry):
    ratio = entry.get("changed_pixel_ratio")
    return f"{ratio:.1%}" if isinstance(ratio, float) else "—"


def _fmt_pair(before, after, fmt="{:.3f}"):
    def one(value):
        return fmt.format(value) if isinstance(value, (int, float)) else "—"
    return f"{one(before)} → {one(after)}"


def render_comment(manifest, max_rows=DEFAULT_MAX_ROWS,
                   image_width=DEFAULT_IMAGE_WIDTH, run_url=None):
    """PR comment Markdown: marker, gate, embedded image table
    (before | after | diff), scores table, reasons. Capped under
    GitHub's comment limit by shedding embedded rows first.
    A dry-run manifest renders an explicit not-published warning
    so a preview is never mistaken for working embeds."""
    rows = max_rows
    while True:
        text = _render_comment(manifest, rows, image_width, run_url)
        if len(text) <= PR_COMMENT_MAX_CHARS or rows <= 1:
            return text
        rows = max(1, rows // 2)


def _render_comment(manifest, max_rows, image_width, run_url):
    summary = manifest["summary"]
    counts = summary.get("counts", {})
    files = manifest["files"]
    ordered = sorted(files, key=lambda f: (
        _VERDICT_ORDER.get(f["verdict"], 9), f["file"]))
    shown = [f for f in ordered
             if any(f["images"].values())][:max_rows]
    hidden = sum(1 for f in ordered if any(f["images"].values())) - len(shown)
    new_slop = [f for f in files if f["classification"] == "new-slop"]
    known = [f for f in files if f["classification"] == "baseline-known"]

    lines = [PR_COMMENT_MARKER, "## Slop visual diff — before / after / diff",
             ""]
    if summary["total"] == 0:
        lines += ["No screenshots found on either side — nothing was "
                  "compared. This is **not** evidence the UI is clean; "
                  "commit screenshots under `screenshots/` (or "
                  "`docs/screenshots/`) to enable the visual diff.", ""]
    elif summary["gate_passed"]:
        lines += ["Gate: **PASS** — no new slop introduced.", ""]
    else:
        lines += [f"Gate: **FAIL** — {len(summary['failing'])} file(s) "
                  "need attention: "
                  + ", ".join(f"`{_md_cell(f)}`"
                              for f in summary["failing"]), ""]
    if manifest.get("baseline_missing") and summary["total"]:
        lines += ["> **No baseline screenshots on the base branch.** "
                  "No pixel diff was possible, so every current "
                  "screenshot was judged as newly added and had to "
                  "pass the slop checker on its own; the before "
                  "column is empty until screenshots land on the "
                  "base branch.", ""]
    if not manifest.get("published"):
        lines += ["> **Dry-run preview — images not published yet.** "
                  f"The embeds below point at branch "
                  f"`{manifest['branch']}` and will 404 until "
                  "`tool/slop_pr_images.py --publish` (CI) pushes "
                  "that orphan branch.", ""]
    lines += [
        f"Screenshots: {summary['total']} · unchanged "
        f"{counts.get('unchanged', 0)} · ok {counts.get('ok', 0)} · "
        f"changed-review {counts.get('changed-review', 0)} · "
        f"baseline-known {len(known)} · **new slop "
        f"{len(new_slop)}** · added {counts.get('added', 0)} · "
        f"removed {counts.get('removed', 0)} · errors "
        f"{counts.get('error', 0)}",
        "",
    ]
    if shown:
        lines += [
            "| file | before | after | diff (shaded) |",
            "| --- | --- | --- | --- |",
        ]
        for f in shown:
            label = (f"**`{_md_cell(f['file'])}`**<br>{f['verdict']}"
                     f"<br>{_CLASS_LABEL[f['classification']]}"
                     f"<br>{_fmt_ratio(f)} changed")
            lines.append(
                f"| {label} "
                f"| {_img_cell(f['images']['before'], 'before ' + f['file'], image_width)} "
                f"| {_img_cell(f['images']['after'], 'after ' + f['file'], image_width)} "
                f"| {_img_cell(f['images']['diff'], 'diff ' + f['file'], image_width)} |")
        lines += ["",
                  "Diff shading: unchanged dimmed, changed sage, "
                  "red = new slop / removed area.", ""]
        if hidden > 0:
            lines += [f"_… {hidden} more image row(s) in the manifest "
                      f"on branch `{manifest['branch']}` "
                      f"(`{manifest['branch_path_prefix']}manifest.json`)._",
                      ""]
    scored = [f for f in ordered
              if f["scores"]["before"] or f["scores"]["after"]]
    if scored:
        lines += [
            "### Scores (slop_checker heuristics, before → after)",
            "",
            "| file | verdict | saturation | gradient | accents "
            "| findings |",
            "| --- | --- | ---: | ---: | ---: | ---: |",
        ]
        for f in scored[:max_rows]:
            b, a = f["scores"]["before"] or {}, f["scores"]["after"] or {}
            lines.append(
                f"| `{_md_cell(f['file'])}` | {f['verdict']} "
                f"| {_fmt_pair(b.get('mean_saturation'), a.get('mean_saturation'))} "
                f"| {_fmt_pair(b.get('gradient_score'), a.get('gradient_score'))} "
                f"| {_fmt_pair(b.get('accent_hue_buckets'), a.get('accent_hue_buckets'), '{:.0f}')} "
                f"| {_fmt_pair(len(b.get('findings') or []), len(a.get('findings') or []), '{:.0f}')} |")
        lines.append("")
    if new_slop:
        lines += ["### New slop (fails the gate)", ""]
        for f in new_slop:
            lines.append(f"- `{_md_cell(f['file'])}` ({f['verdict']}, "
                         f"{_fmt_ratio(f)} changed)")
            lines += [f"  - {_md_cell(r)}" for r in f["reasons"]]
        lines.append("")
    other = [(f["file"], r) for f in files
             if f["classification"] != "new-slop" for r in f["reasons"]]
    if other:
        lines += ["### Other findings (removed / errors)", ""]
        lines += [f"- `{_md_cell(n)}`: {_md_cell(r)}" for n, r in other]
        lines.append("")
    if known:
        lines += ["### Baseline-known slop (not a regression)", "",
                  "Already failing on the base branch, no new finding "
                  "category — listed, not gating. Rebuild the screen "
                  "to clear it.", ""]
        lines += [f"- `{_md_cell(f['file'])}` ({f['verdict']})"
                  for f in known]
        lines.append("")
    where = f"images branch `{manifest['branch']}`"
    if manifest.get("commit_sha"):
        where += f" @ `{manifest['commit_sha'][:12]}` (immutable SHA URLs)"
    if run_url:
        where += f" · [workflow run]({run_url})"
    lines += [
        f"Evidence: {where}. Heuristics from `tool/slop_checker.py` "
        "via `tool/slop_diff.py`; a finding category already "
        "failing in baseline is legacy, not new slop. Added "
        "screenshots must pass on their own. Pixel tolerance "
        f"{manifest.get('pixel_tolerance', sd.DEFAULT_PIXEL_TOLERANCE)}/255.",
        "",
    ]
    return "\n".join(lines)


# ---------------------------------------------------------------- publish

def _default_runner(argv, cwd, env):
    return subprocess.run(argv, cwd=cwd, env=env, capture_output=True,
                          text=True, timeout=300)


def publish(manifest, token_env=DEFAULT_TOKEN_ENV, remote_url=None,
            runner=None, environ=None,
            git_name="github-actions[bot]",
            git_email="41898282+github-actions[bot]@users.noreply.github.com"):
    """Force-push the staged tree as one orphan commit.

    Explicit opt-in only (CLI --publish). Token comes from the
    env var named token_env and reaches git solely through
    GIT_CONFIG_* extraheader env — not argv, logs, or files.
    remote_url overrides the GitHub remote (mirrors / local bare
    repo in tests); a non-https remote needs no token.
    Returns {branch, commit_sha, remote, pushed}.
    """
    pr = validate_pr_number(manifest["pr_number"])  # 0 cannot publish
    repo = manifest["repo"]
    validate_repo_slug(repo)
    branch = manifest["branch"]
    publish_dir = manifest["publish_dir"]
    if not os.path.isdir(publish_dir):
        raise PublishError(f"publish dir {publish_dir} missing — "
                           "build the plan first")
    if not _ENV_NAME_RE.match(token_env or ""):
        raise PublishError(f"bad token env var name {token_env!r}")
    environ = os.environ if environ is None else environ
    remote = remote_url or f"{GITHUB_HOST}/{repo}.git"
    token = environ.get(token_env) or ""
    if remote.startswith("https://") and not token:
        raise PublishError(
            f"no token in env var {token_env} — set it (CI: "
            f"{token_env}: ${{{{ github.token }}}}) or use --dry-run; "
            "refusing to push unauthenticated")
    runner = runner or _default_runner
    env = dict(environ)
    env["GIT_TERMINAL_PROMPT"] = "0"
    if token and remote.startswith("https://"):
        basic = base64.b64encode(
            f"x-access-token:{token}".encode()).decode()
        env["GIT_CONFIG_COUNT"] = "1"
        env["GIT_CONFIG_KEY_0"] = "http.https://github.com/.extraheader"
        env["GIT_CONFIG_VALUE_0"] = f"AUTHORIZATION: basic {basic}"

    def run(argv, cwd):
        result = runner(argv, cwd=cwd, env=env)
        if result.returncode != 0:
            detail = redact((result.stderr or result.stdout or "").strip(),
                            [token])
            raise PublishError(
                f"{' '.join(argv[:3])}… failed "
                f"(exit {result.returncode}): {detail[-500:]}")
        return (result.stdout or "").strip()

    with tempfile.TemporaryDirectory(prefix="slop-pr-images-") as tmp:
        run(["git", "init", "-q", "."], tmp)
        run(["git", "symbolic-ref", "HEAD", f"refs/heads/{branch}"], tmp)
        run(["git", "config", "user.name", git_name], tmp)
        run(["git", "config", "user.email", git_email], tmp)
        shutil.copytree(publish_dir, tmp, dirs_exist_ok=True)
        run(["git", "add", "-A"], tmp)
        run(["git", "commit", "-q", "-m",
             f"slop images for PR #{pr} (generated, do not merge)"], tmp)
        sha = run(["git", "rev-parse", "HEAD"], tmp)
        run(["git", "push", "--force", remote,
             f"HEAD:refs/heads/{branch}"], tmp)
    if not _SHA_RE.match(sha):
        raise PublishError(f"unexpected commit sha from git: {sha!r}")
    apply_published_ref(manifest, sha)
    return {"branch": branch, "commit_sha": sha,
            "remote": redact(remote, [token]), "pushed": True}


# ---------------------------------------------------------------- CLI

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("before_dir", help="baseline screenshots dir")
    parser.add_argument("after_dir", help="current screenshots dir")
    parser.add_argument("--pr", type=int, required=True,
                        help="PR number (0 = dry-run preview only)")
    parser.add_argument("--repo", default=os.environ.get("GITHUB_REPOSITORY"),
                        help="owner/name (default: $GITHUB_REPOSITORY)")
    parser.add_argument("--out-dir", default=DEFAULT_OUT_DIR,
                        help=f"staging dir (default {DEFAULT_OUT_DIR})")
    parser.add_argument("--manifest", default=None,
                        help="manifest JSON path "
                             "(default <out-dir>/manifest.json)")
    parser.add_argument("--comment", default=None,
                        help="PR comment Markdown path "
                             "(default <out-dir>/comment.md)")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true",
                      help="stage + plan + preview only; never push "
                           "(default)")
    mode.add_argument("--publish", action="store_true",
                      help="force-push the orphan images branch "
                           "(token from --token-env)")
    parser.add_argument("--token-env", default=DEFAULT_TOKEN_ENV,
                        help="env var holding the push token "
                             f"(default {DEFAULT_TOKEN_ENV}; never "
                             "printed or written to disk)")
    parser.add_argument("--remote-url", default=None,
                        help="override push remote (mirror / local "
                             "bare repo for tests)")
    parser.add_argument("--branch-prefix", default=DEFAULT_BRANCH_PREFIX,
                        help=f"images branch prefix "
                             f"(default {DEFAULT_BRANCH_PREFIX})")
    parser.add_argument("--diff-mode", choices=sd.DIFF_MODES,
                        default="overlay",
                        help="diff layout (default overlay)")
    parser.add_argument("--pixel-tolerance", type=int,
                        default=sd.DEFAULT_PIXEL_TOLERANCE)
    parser.add_argument("--allow-removed", action="store_true")
    parser.add_argument("--allow-missing-before", action="store_true",
                        help="before dir may not exist / be empty: "
                             "judge after screenshots as added")
    parser.add_argument("--include-unchanged", action="store_true",
                        help="stage images for unchanged pairs too")
    parser.add_argument("--image-max-width", type=int,
                        default=DEFAULT_IMAGE_MAX_WIDTH,
                        help="downscale staged images beyond this "
                             "width (0 = never)")
    parser.add_argument("--image-width", type=int,
                        default=DEFAULT_IMAGE_WIDTH,
                        help="<img width> in the comment")
    parser.add_argument("--max-rows", type=int, default=DEFAULT_MAX_ROWS,
                        help="max embedded image rows")
    parser.add_argument("--run-url", default=None,
                        help="workflow run URL linked in the comment")
    parser.add_argument("--json", action="store_true",
                        help="print the manifest JSON to stdout")
    args = parser.parse_args(argv)

    try:
        if not args.repo:
            raise ValueError("--repo owner/name is required "
                             "(or set GITHUB_REPOSITORY)")
        validate_repo_slug(args.repo)
        validate_pr_number(args.pr, allow_zero=not args.publish)
        if not os.path.exists(args.after_dir):
            raise ValueError(f"{args.after_dir} does not exist")
        baseline_missing = False
        if not os.path.exists(args.before_dir):
            if not args.allow_missing_before:
                raise ValueError(f"{args.before_dir} does not exist "
                                 "(or pass --allow-missing-before)")
            baseline_missing = True
        elif args.allow_missing_before and not sd.find_pngs(args.before_dir):
            baseline_missing = True
        manifest = build_plan(
            args.before_dir, args.after_dir, args.pr, args.repo,
            out_dir=args.out_dir, branch_prefix=args.branch_prefix,
            diff_mode=args.diff_mode,
            pixel_tolerance=args.pixel_tolerance,
            allow_removed=args.allow_removed,
            baseline_missing=baseline_missing,
            include_unchanged=args.include_unchanged,
            image_max_width=args.image_max_width or None)
        manifest["publish_plan"]["token_env"] = args.token_env
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    manifest_path = args.manifest or os.path.join(args.out_dir,
                                                  "manifest.json")
    comment_path = args.comment or os.path.join(args.out_dir, "comment.md")

    def write_outputs():
        for path, text in (
                (manifest_path,
                 json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"),
                (comment_path,
                 render_comment(manifest, max_rows=args.max_rows,
                                image_width=args.image_width,
                                run_url=args.run_url))):
            parent = os.path.dirname(os.path.abspath(path))
            os.makedirs(parent, exist_ok=True)
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(text)

    write_outputs()  # dry-run plan exists even if publish then fails
    if args.publish:
        try:
            result = publish(manifest, token_env=args.token_env,
                             remote_url=args.remote_url)
        except PublishError as exc:
            print(f"error: publish failed: {exc}", file=sys.stderr)
            print("comment/manifest left as dry-run preview — do "
                  "not post it as embedded evidence", file=sys.stderr)
            return 3
        write_outputs()  # rewrite with immutable SHA URLs
        print(f"published {manifest['image_count']} image(s) to "
              f"orphan branch {result['branch']} @ "
              f"{result['commit_sha'][:12]}")
    else:
        print(f"dry-run: staged {manifest['image_count']} image(s) "
              f"for branch {manifest['branch']} — nothing pushed "
              "(pass --publish with a token in "
              f"${args.token_env} to push)")
    summary = manifest["summary"]
    print(f"screenshots: {summary['total']} "
          f"({', '.join(f'{k}={v}' for k, v in sorted(summary['counts'].items()))})")
    print(f"manifest: {manifest_path}")
    print(f"comment:  {comment_path}")
    print("RESULT: " + ("PASS (no new slop)" if summary["gate_passed"]
                        else "FAIL (new slop / removed / error)"))
    if args.json:
        print(json.dumps(manifest, ensure_ascii=False, indent=2))
    return 0 if summary["gate_passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
