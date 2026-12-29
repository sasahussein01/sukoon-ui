#!/usr/bin/env python3
"""Fail if install instructions point at a stale Sukoon release ref.

An agent copying the install snippet must get the current release
(pubspec.yaml version), not an old tag from before anti-slop/patterns.
Historical version-history lines (changelog-style bullets and version
section headings) are exempt: they describe the past, not install steps.

Usage: python3 tool/check_install_refs.py [--fix]
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Files an agent reads first; every non-historical ref in them must be current.
ENTRY_FILES = [
    "AGENTS.md", "CLAUDE.md", "GEMINI.md",
    ".cursor/rules/sukoon-anti-slop.mdc",
    ".github/muse-instructions.md",
    "README.md", "AI_AGENT_GUIDE.md", "llms.txt", "DESIGN.md",
    "docs/ANTI_SLOP.md", "example/README.md",
    "templates/README.md", "templates/AGENTS.md",
    "skills/README.md", "skills/SUKOON_AGENT_PLAYBOOK.md",
]

REF = re.compile(r"(ref[: ]\s*)v\d+\.\d+\.\d+")
HISTORICAL = re.compile(r"^\s*(>\s*v\d|##\s*v\d|-\s*v\d+[:.])")
VERSION_LINE = re.compile(r"^(- Version:\s*)\d+\.\d+\.\d+")


def current_version() -> str:
    for line in (ROOT / "pubspec.yaml").read_text(encoding="utf-8").splitlines():
        if line.startswith("version:"):
            return line.split(":", 1)[1].strip()
    raise SystemExit("pubspec.yaml has no version")


def snippet_files():
    """Docs/package READMEs: only indented yaml `ref:` lines are install steps."""
    files = [p for p in (ROOT / "docs").glob("*.md")
             if not re.fullmatch(r"V\d+.*\.md", p.name)]
    files += list((ROOT / "packages").glob("*/README.md"))
    return sorted(files)


def scan(fix: bool):
    want = "v" + current_version()
    problems = []

    def check(path: Path, entry: bool):
        text = path.read_text(encoding="utf-8")
        out = []
        changed = False
        for i, line in enumerate(text.splitlines(), 1):
            new = line
            if not HISTORICAL.match(line):
                if entry:
                    new = REF.sub(lambda m: m.group(1) + want, new)
                    new = VERSION_LINE.sub(
                        lambda m: m.group(1) + want[1:], new)
                elif re.match(r"^\s+ref:\s*v\d", line) or "تبعية git `ref:" in line:
                    new = REF.sub(lambda m: m.group(1) + want, new)
            if new != line:
                changed = True
                if not fix:
                    problems.append(
                        f"{path.relative_to(ROOT)}:{i}: stale install ref "
                        f"(want {want}): {line.strip()[:100]}")
            out.append(new)
        if fix and changed:
            path.write_text("\n".join(out) + "\n", encoding="utf-8")
            problems.append(f"fixed {path.relative_to(ROOT)}")

    for rel in ENTRY_FILES:
        p = ROOT / rel
        if p.exists():
            check(p, entry=True)
    for p in snippet_files():
        if p.relative_to(ROOT).as_posix() not in ENTRY_FILES:
            check(p, entry=False)
    return want, problems


if __name__ == "__main__":
    fix = "--fix" in sys.argv
    want, problems = scan(fix)
    for p in problems:
        print(p)
    if problems and not fix:
        print(f"\nFAIL: install refs must point at {want} "
              f"(pubspec version). Run: python3 tool/check_install_refs.py --fix")
        sys.exit(1)
    print(f"OK: all install refs point at {want}")
