#!/usr/bin/env python3
"""Assert every generated file carries the same hex values as tokens.json.

Checks, for every preset x mode x color role (plus seed/accent), that the
hex appears in each generated artifact in that platform's encoding:
  CSS    #RRGGBB          Kotlin  0xFFRRGGBB
  Swift  // #RRGGBB       TS      "#RRGGBB"
  Dart   0xFFRRGGBB
Also checks every glass v5 / island v5 hex (v16 parity) across outputs and
spot-checks the flagship identity values and motion/radius numbers.
Exit code 0 = consistent, 1 = mismatch (details on stdout).
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent
DIST = ROOT / "dist"


def main() -> int:
    tokens = json.loads((ROOT / "tokens.json").read_text(encoding="utf-8"))
    files = {
        "css": (DIST / "sukoon-tokens.css").read_text(encoding="utf-8"),
        "kotlin": (DIST / "SukoonTokens.kt").read_text(encoding="utf-8"),
        "swift": (DIST / "SukoonTokens.swift").read_text(encoding="utf-8"),
        "ts": (DIST / "tokens.ts").read_text(encoding="utf-8"),
        "dart": (DIST / "tokens.dart").read_text(encoding="utf-8"),
    }
    failures: list[str] = []
    checked = 0

    def expect(platform: str, needle: str, what: str) -> None:
        nonlocal checked
        checked += 1
        if needle not in files[platform]:
            failures.append(f"{platform}: missing {needle} ({what})")

    for name, preset in tokens["color"]["presets"].items():
        hexes = {"seed": preset["seed"], "accent": preset["accent"]}
        for mode in ("light", "dark"):
            for role, value in preset[mode].items():
                hexes[f"{mode}.{role}"] = value
        for what, value in hexes.items():
            label = f"{name}.{what}"
            expect("css", value, label)
            expect("ts", f'"{value}"', label)
            expect("swift", f"// {value}", label)
            expect("kotlin", f"0xFF{value[1:]}", label)
            expect("dart", f"0xFF{value[1:]}", label)

    # Flagship identity must stay exact (hand-tuned in sukoon_presets.dart).
    flagship = tokens["color"]["presets"]["sukoon"]["light"]
    assert flagship["surface"] == "#F6F3EC", flagship["surface"]
    assert flagship["onSurface"] == "#15211C", flagship["onSurface"]
    assert flagship["primaryContainer"] == "#C9EAD9"
    assert flagship["tertiary"] == "#B57E24"
    assert tokens["radius"]["petal"] == {
        "topStart": 28, "topEnd": 28, "bottomEnd": 28, "bottomStart": 10,
    }
    assert tokens["motion"]["durationsMs"]["bloom"] == 280
    assert tokens["motion"]["curves"]["bloom"] == "cubic-bezier(0.22, 1.36, 0.36, 1)"
    for needle in ("--sk-radius-petal: 28px 28px 28px 10px",
                   "--sk-motion-bloom: 280ms",
                   "--sk-curve-bloom: cubic-bezier(0.22, 1.36, 0.36, 1)"):
        expect("css", needle, "identity")

    # Glass v5 + Island v5 (v16): every hex must appear in every output.
    def hexes(node):
        if isinstance(node, str) and node.startswith("#") and len(node) == 7:
            yield node.upper()
        elif isinstance(node, dict):
            for v in node.values():
                yield from hexes(v)
        elif isinstance(node, list):
            for v in node:
                yield from hexes(v)

    for value in sorted(set(hexes(tokens["glass"])) | set(hexes(tokens["island"]))):
        expect("css", value, "glass/island")
        expect("ts", f'"{value}"', "glass/island")
        expect("swift", f"// {value}", "glass/island")
        expect("kotlin", value[1:], "glass/island")
        expect("dart", value[1:], "glass/island")
    assert tokens["version"] == "16.0.0", tokens["version"]
    assert tokens["glass"]["blur"] == {"light": 10, "standard": 18, "strong": 26}
    assert tokens["glass"]["seedTint"]["alpha"] == 0.14
    assert tokens["island"]["states"] == ["compact", "expanded", "split"]
    assert len(tokens["island"]["kinds"]) == 10
    assert tokens["island"]["colors"]["background"] == "#0A0D0A"
    for needle in ("--sk-glass-blur-light: 10px", "--sk-glass-blur-strong: 26px",
                   "--sk-island-compact-min-height: 48px",
                   "--sk-island-expanded-width: 420px",
                   "prefers-reduced-transparency"):
        expect("css", needle, "glass/island identity")

    if failures:
        print(f"FAIL: {len(failures)} mismatch(es) out of {checked} checks")
        for line in failures[:40]:
            print(" ", line)
        return 1
    print(f"OK: {checked} hex/identity checks consistent across "
          f"{len(files)} generated files "
          f"({len(tokens['color']['presets'])} presets x light/dark)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
