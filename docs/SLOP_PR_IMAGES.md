# Slop PR images — embedded before / after / diff in the PR comment (v32)

`tool/slop_diff.py` could shade diff PNGs and write a PR comment,
but GitHub cannot embed workflow-**artifact** images in a comment,
so the comment could only list paths inside the artifact.
`tool/slop_pr_images.py` closes that gap with an **images branch**:
the before/after/diff PNGs are pushed to a disposable orphan
branch and the comment embeds them with real `<img>` tags.

> **Honesty box.** This was built and tested locally: generated
> PNG fixtures, unit tests, and a real orphan force-push to a
> local bare git remote (`tool/test_slop_pr_images.py`). It has
> **not** been run against real GitHub from the dev environment.
> The first same-repo PR that touches screenshots is the live
> test; if publishing fails there, the workflow keeps the old
> artifact-path comment instead of posting broken embeds.

## How it works

```
base screenshots ─┐
                  ├─ slop_checker heuristics (both sides)
PR screenshots ───┘   + slop_diff verdicts + shaded diff PNGs
                              │
              stage <out-dir>/publish/  (exact branch tree)
                              │
        manifest.json (plan)  +  comment.md (embedded table)
                              │
        --publish only: one orphan commit, force-push
              └─► branch slop-images/pr-<n>
                              │
        comment/manifest rewritten with commit-SHA raw URLs
                              │
        CI upserts the one marker-tagged PR comment via gh
                              │
        PR closed ─► cleanup job deletes slop-images/pr-<n>
```

Verdicts and gating are unchanged from `tool/slop_diff.py`: a
finding **category** new vs baseline is new slop and fails;
baseline-known legacy is listed, not gating; added screenshots
must pass the checker alone; removed screenshots fail unless
`--allow-removed`. Diff shading: unchanged dimmed, changed
**sage**, red = new slop / removed area (overlay mode by
default, since before/after are embedded as their own columns;
`--diff-mode side-by-side` is available).

## Branch layout

One orphan branch per PR, one generated commit, force-pushed on
every run — it can never accumulate history and must never be
merged:

```
slop-images/pr-42
├── README.md                  (generated-branch warning)
└── pr-42/
    ├── manifest.json          (plan copy, branch URLs)
    ├── before/home.png
    ├── after/home.png
    └── diff/home.diff.png
```

Unchanged pairs are counted in the summary but not staged
(branch weight) unless `--include-unchanged`. Staged copies wider
than `--image-max-width` (default 1200) are downscaled by integer
sampling; metrics are always full-resolution.

URLs: before publishing, the manifest predicts
`https://raw.githubusercontent.com/<owner>/<repo>/refs/heads/slop-images/pr-42/pr-42/diff/home.diff.png`
(the `refs/heads/` spelling is unambiguous for a branch name
containing `/`). After a successful push, the **local** manifest
and comment are rewritten to immutable commit-SHA URLs
(`.../<owner>/<repo>/<sha>/pr-42/...`), so a later force-push
cannot swap images under an existing comment and the CDN cannot
serve a stale copy. The manifest copy *on* the branch keeps the
branch URLs — the SHA cannot be known before the commit exists.

## CLI

```bash
# Dry-run (default): stage tree + manifest + comment preview.
# Never pushes, never even reads the token. The preview comment
# says plainly that its embeds will 404 until published.
python3 tool/slop_pr_images.py baseline_dir current_dir \
    --pr 42 --repo owner/name

# Publish the orphan branch (token from the named env var):
SLOP_IMAGES_TOKEN=... python3 tool/slop_pr_images.py \
    baseline_dir current_dir --pr 42 --repo owner/name --publish

# No baseline screenshots on the base branch yet:
python3 tool/slop_pr_images.py missing_dir current_dir \
    --pr 42 --repo owner/name --allow-missing-before
```

Key flags: `--out-dir` (default `slop-pr-images/`, holds
`publish/`, `manifest.json`, `comment.md`), `--manifest`,
`--comment`, `--token-env` (default `SLOP_IMAGES_TOKEN`),
`--branch-prefix` (default `slop-images`), `--diff-mode`,
`--pixel-tolerance`, `--allow-removed`, `--allow-missing-before`,
`--include-unchanged`, `--image-max-width`, `--image-width`
(`<img width>`, default 240), `--max-rows` (default 25 embedded
rows), `--run-url`, `--json`, `--remote-url` (mirror / local bare
repo for tests). `--repo` defaults to `$GITHUB_REPOSITORY`.
`--pr 0` is a dry-run preview only and can never publish.

Exit codes: `0` gate passes · `1` new slop / added-slop /
removed / error (images and comment are still produced and, with
`--publish`, pushed first, so the failing comment shows the
evidence) · `2` bad input · `3` publish failed (do **not** post
the comment as embedded evidence; it is left as a dry-run
preview).

## Token & safety

- Publishing happens **only** behind explicit `--publish`.
  `--dry-run` is the default.
- The token is read from the environment variable named by
  `--token-env` (default **`SLOP_IMAGES_TOKEN`**; the workflow
  sets it from `github.token`). It is never hardcoded, printed,
  written to the manifest/comment, or put in git's argv — it
  reaches git only through `GIT_CONFIG_*` environment
  extraheader, and any git error output is redacted before it is
  shown. A missing token for an https remote refuses to push.
- The staged `publish/` dir is cleared between runs only if it
  carries this tool's marker file; a foreign directory is refused
  rather than deleted. `--out-dir` inside the before/after dir is
  refused (staged images would be re-compared next run).
- Repo slug, PR number, branch prefix and branch paths are
  validated; `..`/absolute paths cannot escape the branch tree.

## Manifest (publish plan)

`manifest.json` is both the plan and the record: `schema_version`,
`repo`, `pr_number`, `branch`, `url_ref` (branch → commit SHA),
`published`, `commit_sha`, `baseline_missing`, the slop-diff
`summary`, and per-file entries with `verdict`, `classification`,
`changed_pixel_ratio`, checker `scores` for before/after
(saturation, gradient, accents, saturated share, contrast,
whitespace, findings, passed), `reasons`, and `images.before /
after / diff`, each with `branch_path`, `local_path`, `raw_url`,
`sha256`, `bytes`, `width`, `height` (or `null` for the missing
side of an added/removed screen). `publish_plan` records the
strategy, remote, refspec, token **env var name** (never a value)
and a redacted command preview.

## Comment anatomy

First line is the same marker `tool/slop_diff.py` uses
(`<!-- sukoon-slop-diff -->`), so CI finds and **updates the one
comment in place** on every push — the embedded version replaces
the artifact-only version, never stacks. Then: gate verdict,
counts line, the embedded **before | after | diff** image table
(worst verdicts first), a scores table (before → after), new-slop
reasons, baseline-known list, and an evidence footer naming the
branch/commit. Output is capped under GitHub's 65 536-char
comment limit by shedding embedded rows first. A dry-run or
missing-baseline comment says so in a banner — a preview or an
added-only judgement is never dressed up as a before/after diff.

## Workflow wiring (`.github/workflows/slop-diff.yml`)

On PRs touching screenshots or the slop tooling: unit tests
(diff + PR images) → resolve baseline/current dirs → checker
scores on current screenshots (informational; the diff gates on
new categories) → slop diff + artifact comment → **publish step**
(same-repo PRs only) runs this tool with `--publish` and swaps in
the embedded comment on exit 0/1, keeps the artifact comment on
exit 2/3 → artifact upload (images, manifest, both comments,
reports) → `gh` comment upsert → final gate step. Permissions:
`contents: write` (orphan branch push/delete only) +
`pull-requests: write`. `workflow_dispatch` runs a `--pr 0`
dry-run preview. A cleanup job deletes `slop-images/pr-<n>` when
the PR closes.

**Fork PRs:** the token is read-only, so publishing and
commenting are skipped; the artifact + step summary carry the
report, and the workflow says so. This is a GitHub limitation,
not a silent failure.

## Limitations & troubleshooting

- **Not yet live-tested on GitHub** (see honesty box). Watch the
  first same-repo screenshot PR: branch created, comment embeds
  render, second push updates the same comment, close deletes
  the branch.
- **Private repos:** `raw.githubusercontent.com` embeds may not
  render for every viewer of a private repo; this repo is public.
  The artifact fallback still works either way.
- **Branch protection:** if a ruleset protects `slop-images/*`
  or forbids force-pushes, publishing fails with exit 3 and the
  artifact comment is kept. Exclude `slop-images/*` from
  protection — it is generated content.
- **404 embeds:** the branch was deleted (PR closed), publishing
  failed, or you are viewing a dry-run preview. Re-run the
  workflow or check the manifest's `published`/`commit_sha`.
- **Stale branch after close:** if the paths filter kept the
  workflow from triggering on close, delete `slop-images/pr-<n>`
  by hand. Safe: generated content only.
- **Large screenshots:** staged copies downscale past 1200 px
  wide; raise/lower with `--image-max-width` (`0` = never).

## Python API

```python
import slop_pr_images as spi
manifest = spi.build_plan(before, after, pr=42, repo="owner/name",
                          out_dir="slop-pr-images")   # no push
md = spi.render_comment(manifest)                     # dry-run banner
result = spi.publish(manifest)  # token from $SLOP_IMAGES_TOKEN
md = spi.render_comment(manifest)                     # SHA URLs now
```

Also: `branch_name(pr)`, `raw_url(repo, ref, branch_path)`,
`validate_repo_slug`, `validate_pr_number`,
`apply_published_ref(manifest, sha)`, `redact(text, secrets)`,
`PublishError`. Tests: `python3 tool/test_slop_pr_images.py`
(and keep `python3 tool/test_slop_diff.py` green).
