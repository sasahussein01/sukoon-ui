#!/usr/bin/env python3
"""Generate platform token files from tokens.json (single source of truth).

Pure Python 3 stdlib. Usage:  python3 generate.py
Emits into dist/:
  sukoon-tokens.css   CSS custom properties ([data-sukoon-preset], .dark,
                      prefers-color-scheme)
  SukoonTokens.kt     Kotlin / Jetpack Compose Color + Dp constants
  SukoonTokens.swift  SwiftUI Color + CGFloat constants
  tokens.ts           TypeScript const objects + types
  tokens.dart         Dart Color / double constants (no Flutter import,
                      plain ARGB ints wrapped in a tiny SukoonColor type
                      is avoided — values are `Color(0xFF...)` ready for
                      Flutter; drop the import if you only need ints)
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent
DIST = ROOT / "dist"
HEADER = "GENERATED from tokens.json by generate.py — do not edit by hand."


def kebab(name: str) -> str:
    return re.sub(r"(?<!^)(?=[A-Z])", "-", name).lower()


def pascal(name: str) -> str:
    return name[0].upper() + name[1:]


def load() -> dict:
    return json.loads((ROOT / "tokens.json").read_text(encoding="utf-8"))


# ---------------------------------------------------------------- CSS
def css_vars(scheme: dict, indent: str = "  ") -> str:
    lines = [f"{indent}--sk-{kebab(role)}: {value};" for role, value in scheme.items()]
    return "\n".join(lines)


def gen_css(t: dict) -> str:
    presets = t["color"]["presets"]
    out = [f"/* {HEADER} */", "/* Sukoon UI design tokens — CSS custom properties. */", ""]
    # Non-color tokens on :root
    out.append(":root {")
    for k, v in t["spacing"].items():
        out.append(f"  --sk-space-{k}: {v}px;")
    for k, v in t["radius"].items():
        if isinstance(v, (int, float)):
            out.append(f"  --sk-radius-{k}: {v}px;")
    p = t["radius"]["petal"]
    out.append(
        "  /* Petal: three generous corners, one small seed corner (bottom-start). */"
    )
    out.append(
        f"  --sk-radius-petal: {p['topStart']}px {p['topEnd']}px "
        f"{p['bottomEnd']}px {p['bottomStart']}px;"
    )
    out.append(
        "  --sk-radius-petal-rtl: "
        f"{p['topEnd']}px {p['topStart']}px {p['bottomStart']}px {p['bottomEnd']}px;"
    )
    out.append(f"  --sk-font-family: {t['typography']['fontFamily']['stack']};")
    for name, s in t["typography"]["scale"].items():
        out.append(f"  --sk-type-{kebab(name)}-size: {s['size']}px;")
        out.append(f"  --sk-type-{kebab(name)}-weight: {s['weight']};")
        out.append(f"  --sk-type-{kebab(name)}-line-height: {s['lineHeight']};")
    for k, v in t["motion"]["durationsMs"].items():
        out.append(f"  --sk-motion-{k}: {v}ms;")
    for k, v in t["motion"]["curves"].items():
        out.append(f"  --sk-curve-{k}: {v};")
    out.append("}")
    out.append("")
    # Default preset (sukoon, light) so pages work with no attributes.
    out.append(":root,")
    out.append('[data-sukoon-preset="sukoon"] {')
    out.append(css_vars(presets["sukoon"]["light"]))
    out.append(f"  --sk-seed: {presets['sukoon']['seed']};")
    out.append(f"  --sk-accent: {presets['sukoon']['accent']};")
    out.append("  color-scheme: light;")
    out.append("}")
    for name, preset in presets.items():
        if name != "sukoon":
            out.append(f'\n[data-sukoon-preset="{name}"] {{')
            out.append(css_vars(preset["light"]))
            out.append(f"  --sk-seed: {preset['seed']};")
            out.append(f"  --sk-accent: {preset['accent']};")
            out.append("  color-scheme: light;")
            out.append("}")
    # Explicit dark class / attribute, per preset.
    for name, preset in presets.items():
        sel = (
            ':root.dark, [data-sukoon-preset="sukoon"].dark, '
            '[data-sukoon-preset="sukoon"][data-sukoon-mode="dark"]'
            if name == "sukoon"
            else f'[data-sukoon-preset="{name}"].dark, '
            f'[data-sukoon-preset="{name}"][data-sukoon-mode="dark"]'
        )
        out.append(f"\n{sel} {{")
        out.append(css_vars(preset["dark"]))
        out.append("  color-scheme: dark;")
        out.append("}")
    # System dark when the page has not forced light (.light / data mode).
    out.append("\n@media (prefers-color-scheme: dark) {")
    for name, preset in presets.items():
        base = ":root" if name == "sukoon" else f'[data-sukoon-preset="{name}"]'
        sel = f'{base}:not(.light):not([data-sukoon-mode="light"])'
        if name == "sukoon":
            sel += f', [data-sukoon-preset="sukoon"]:not(.light)' \
                   ':not([data-sukoon-mode="light"])'
        out.append(f"  {sel} {{")
        out.append(css_vars(preset["dark"], indent="    "))
        out.append("    color-scheme: dark;")
        out.append("  }")
    out.append("}")
    out.append("")
    out.append("@media (prefers-reduced-motion: reduce) {")
    out.append("  :root {")
    for k in t["motion"]["durationsMs"]:
        out.append(f"    --sk-motion-{k}: 0ms;")
    out.append("  }")
    out.append("}")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- Kotlin
def gen_kotlin(t: dict) -> str:
    out = [
        f"// {HEADER}",
        "package ui.sukoon.tokens",
        "",
        "import androidx.compose.ui.graphics.Color",
        "import androidx.compose.ui.unit.dp",
        "",
        "/** Sukoon UI design tokens for Android / Jetpack Compose. */",
        "object SukoonTokens {",
    ]
    for name, preset in t["color"]["presets"].items():
        for mode in ("light", "dark"):
            out.append(f"    object {pascal(name)}{pascal(mode)} {{")
            out.append(f"        val seed = Color(0xFF{preset['seed'][1:]})")
            out.append(f"        val accent = Color(0xFF{preset['accent'][1:]})")
            for role, value in preset[mode].items():
                out.append(f"        val {role} = Color(0xFF{value[1:]})")
            out.append("    }")
    out.append("    object Spacing {")
    for k, v in t["spacing"].items():
        out.append(f"        val {k} = {v}.dp")
    out.append("    }")
    out.append("    object Radius {")
    for k, v in t["radius"].items():
        if isinstance(v, (int, float)):
            out.append(f"        val {k} = {v}.dp")
    p = t["radius"]["petal"]
    out.append(
        f"        // Petal corners: topStart/topEnd/bottomEnd/bottomStart"
    )
    for k, v in p.items():
        out.append(f"        val petal{pascal(k)} = {v}.dp")
    out.append("    }")
    out.append("    object Motion {")
    for k, v in t["motion"]["durationsMs"].items():
        out.append(f"        const val {k}Ms = {v}")
    out.append("    }")
    out.append("}")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- Swift
def swift_color(hex_value: str) -> str:
    r, g, b = (int(hex_value[i : i + 2], 16) / 255 for i in (1, 3, 5))
    return f"Color(red: {r:.4f}, green: {g:.4f}, blue: {b:.4f}) // {hex_value}"


def gen_swift(t: dict) -> str:
    out = [
        f"// {HEADER}",
        "import SwiftUI",
        "",
        "/// Sukoon UI design tokens for iOS / SwiftUI.",
        "public enum SukoonTokens {",
    ]
    for name, preset in t["color"]["presets"].items():
        for mode in ("light", "dark"):
            out.append(f"    public enum {pascal(name)}{pascal(mode)} {{")
            out.append(f"        public static let seed = {swift_color(preset['seed'])}")
            out.append(
                f"        public static let accent = {swift_color(preset['accent'])}"
            )
            for role, value in preset[mode].items():
                out.append(f"        public static let {role} = {swift_color(value)}")
            out.append("    }")
    out.append("    public enum Spacing {")
    for k, v in t["spacing"].items():
        out.append(f"        public static let {k}: CGFloat = {v}")
    out.append("    }")
    out.append("    public enum Radius {")
    for k, v in t["radius"].items():
        if isinstance(v, (int, float)):
            out.append(f"        public static let {k}: CGFloat = {v}")
    for k, v in t["radius"]["petal"].items():
        out.append(f"        public static let petal{pascal(k)}: CGFloat = {v}")
    out.append("    }")
    out.append("    public enum Motion {")
    for k, v in t["motion"]["durationsMs"].items():
        out.append(f"        public static let {k}: TimeInterval = {v / 1000:.3f}")
    out.append("    }")
    out.append("}")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- TypeScript
def gen_ts(t: dict) -> str:
    body = json.dumps(
        {
            "presets": t["color"]["presets"],
            "spacing": t["spacing"],
            "radius": t["radius"],
            "typography": t["typography"],
            "motion": t["motion"],
            "elevation": t["elevation"],
            "breakpoints": t["breakpoints"],
        },
        ensure_ascii=False,
        indent=2,
    )
    return (
        f"// {HEADER}\n"
        "/** Sukoon UI design tokens for TypeScript / web. */\n\n"
        f"export const sukoonTokens = {body} as const;\n\n"
        "export type SukoonTokens = typeof sukoonTokens;\n"
        "export type SukoonPresetName = keyof typeof sukoonTokens.presets;\n"
        "export type SukoonColorRole =\n"
        "  keyof (typeof sukoonTokens.presets)['sukoon']['light'];\n"
        "export const sukoonPresetNames = Object.keys(\n"
        "  sukoonTokens.presets,\n"
        ") as SukoonPresetName[];\n"
    )


# ---------------------------------------------------------------- Dart
def gen_dart(t: dict) -> str:
    out = [
        f"// {HEADER}",
        "import 'dart:ui' show Color;",
        "",
        "/// Sukoon UI design tokens for Dart / Flutter.",
        "abstract final class SukoonTokens {",
    ]
    for name, preset in t["color"]["presets"].items():
        for mode in ("light", "dark"):
            cls = f"Sukoon{pascal(name)}{pascal(mode)}"
            out.append(f"  static const {cls} {name}{pascal(mode)} = {cls}();")
    out.append("}")
    out.append("")
    for name, preset in t["color"]["presets"].items():
        for mode in ("light", "dark"):
            cls = f"Sukoon{pascal(name)}{pascal(mode)}"
            out.append(f"final class {cls} {{")
            out.append(f"  const {cls}();")
            out.append(f"  Color get seed => const Color(0xFF{preset['seed'][1:]});")
            out.append(
                f"  Color get accent => const Color(0xFF{preset['accent'][1:]});"
            )
            for role, value in preset[mode].items():
                out.append(f"  Color get {role} => const Color(0xFF{value[1:]});")
            out.append("}")
            out.append("")
    out.append("abstract final class SukoonSpacingTokens {")
    for k, v in t["spacing"].items():
        out.append(f"  static const double {k} = {float(v)};")
    out.append("}")
    out.append("")
    out.append("abstract final class SukoonRadiusTokens {")
    for k, v in t["radius"].items():
        if isinstance(v, (int, float)):
            out.append(f"  static const double {k} = {float(v)};")
    for k, v in t["radius"]["petal"].items():
        out.append(f"  static const double petal{pascal(k)} = {float(v)};")
    out.append("}")
    out.append("")
    out.append("abstract final class SukoonMotionTokens {")
    for k, v in t["motion"]["durationsMs"].items():
        out.append(
            f"  static const Duration {k} = Duration(milliseconds: {v});"
        )
    out.append("}")
    return "\n".join(out) + "\n"


def main() -> int:
    t = load()
    DIST.mkdir(parents=True, exist_ok=True)
    files = {
        "sukoon-tokens.css": gen_css(t),
        "SukoonTokens.kt": gen_kotlin(t),
        "SukoonTokens.swift": gen_swift(t),
        "tokens.ts": gen_ts(t),
        "tokens.dart": gen_dart(t),
    }
    for name, content in files.items():
        (DIST / name).write_text(content, encoding="utf-8")
        print(f"wrote dist/{name} ({content.count(chr(10))} lines)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
