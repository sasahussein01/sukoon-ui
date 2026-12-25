#!/usr/bin/env python3
"""Sukoon UI bundle-size report.

Reports what actually ships: core assets (fonts/emoji/lottie/sounds/
brands), Dart source size per package, and the largest individual
files — so size regressions are visible in review and CI.

Usage:
    python3 tool/bundle_report.py              # human table
    python3 tool/bundle_report.py --markdown   # GitHub summary table
    python3 tool/bundle_report.py --json       # machine-readable
    python3 tool/bundle_report.py --budget-mb 20   # fail if assets > budget

Exit code is non-zero only when --budget-mb is exceeded.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKIP_DIRS = {"build", ".dart_tool", ".git", "node_modules", "__pycache__"}


def human(n: float) -> str:
    for unit in ("B", "KB", "MB", "GB"):
        if abs(n) < 1024 or unit == "GB":
            return f"{n:.0f} {unit}" if unit == "B" else f"{n:.1f} {unit}"
        n /= 1024
    return f"{n} B"


def dir_size(path: Path) -> tuple[int, int]:
    total, count = 0, 0
    if not path.exists():
        return 0, 0
    for f in path.rglob("*"):
        if any(part in SKIP_DIRS for part in f.parts):
            continue
        if f.is_file() and not f.is_symlink():
            total += f.stat().st_size
            count += 1
    return total, count


def collect() -> dict:
    assets: dict[str, dict] = {}
    assets_dir = ROOT / "assets"
    if assets_dir.exists():
        for child in sorted(assets_dir.iterdir()):
            if child.is_dir():
                size, count = dir_size(child)
                assets[child.name] = {"bytes": size, "files": count}
            elif child.is_file():
                assets[child.name] = {"bytes": child.stat().st_size, "files": 1}

    packages: dict[str, dict] = {}
    core_size, core_files = dir_size(ROOT / "lib")
    packages["sukoon_ui (core lib)"] = {"bytes": core_size, "files": core_files}
    pkg_root = ROOT / "packages"
    if pkg_root.exists():
        for child in sorted(pkg_root.iterdir()):
            if not child.is_dir():
                continue
            # Dart packages: lib/ only. Others: src/ or whole dir minus dist.
            target = child / "lib"
            if not target.exists():
                target = child / "src"
            if not target.exists():
                target = child
            size, count = dir_size(target)
            packages[child.name] = {"bytes": size, "files": count}

    largest: list[tuple[int, str]] = []
    for base in (assets_dir, ROOT / "lib"):
        if not base.exists():
            continue
        for f in base.rglob("*"):
            if any(part in SKIP_DIRS for part in f.parts):
                continue
            if f.is_file() and not f.is_symlink():
                largest.append((f.stat().st_size, str(f.relative_to(ROOT))))
    largest.sort(reverse=True)

    return {
        "assets": assets,
        "assets_total_bytes": sum(v["bytes"] for v in assets.values()),
        "packages": packages,
        "largest_files": [
            {"bytes": size, "path": path} for size, path in largest[:15]
        ],
    }


def print_human(data: dict) -> None:
    print("Sukoon UI — bundle report")
    print("=" * 52)
    print("\nAssets (ship inside the app):")
    for name, v in sorted(data["assets"].items(), key=lambda kv: -kv[1]["bytes"]):
        print(f"  {name:<14} {human(v['bytes']):>10}  ({v['files']} files)")
    print(f"  {'TOTAL':<14} {human(data['assets_total_bytes']):>10}")
    print("\nSource per package (lib/src):")
    for name, v in sorted(data["packages"].items(), key=lambda kv: -kv[1]["bytes"]):
        print(f"  {name:<24} {human(v['bytes']):>10}  ({v['files']} files)")
    print("\nLargest files:")
    for item in data["largest_files"]:
        print(f"  {human(item['bytes']):>10}  {item['path']}")


def print_markdown(data: dict) -> None:
    print("## 🌿 Sukoon bundle report\n")
    print("| Assets | Size | Files |")
    print("|---|---:|---:|")
    for name, v in sorted(data["assets"].items(), key=lambda kv: -kv[1]["bytes"]):
        print(f"| {name} | {human(v['bytes'])} | {v['files']} |")
    print(f"| **Total** | **{human(data['assets_total_bytes'])}** | |")
    print("\n| Package source | Size | Files |")
    print("|---|---:|---:|")
    for name, v in sorted(data["packages"].items(), key=lambda kv: -kv[1]["bytes"]):
        print(f"| {name} | {human(v['bytes'])} | {v['files']} |")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--markdown", action="store_true")
    parser.add_argument("--json", action="store_true")
    parser.add_argument(
        "--budget-mb",
        type=float,
        default=None,
        help="Fail if total assets exceed this many MB.",
    )
    args = parser.parse_args()

    data = collect()
    if args.json:
        print(json.dumps(data, indent=2, ensure_ascii=False))
    elif args.markdown:
        print_markdown(data)
    else:
        print_human(data)

    if args.budget_mb is not None:
        limit = args.budget_mb * 1024 * 1024
        if data["assets_total_bytes"] > limit:
            print(
                f"\nBUDGET EXCEEDED: assets {human(data['assets_total_bytes'])}"
                f" > {args.budget_mb} MB",
                file=sys.stderr,
            )
            return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
