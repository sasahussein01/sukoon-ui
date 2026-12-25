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


def argb(hex_value: str, alpha: float = 1.0) -> str:
    """#RRGGBB + alpha -> 0xAARRGGBB (Kotlin/Dart Color literal)."""
    return f"0x{round(alpha * 255):02X}{hex_value[1:].upper()}"


def fnum(v: float) -> str:
    return ("%g" % v)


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
    # ---- Glass v5 + Island v5 (v16 parity) ----
    g, isl = t["glass"], t["island"]
    out.append("  /* Glass v5: calm frosted matte, no glow. Blur tiers incl. light-glass. */")
    for k, v in g["blur"].items():
        out.append(f"  --sk-glass-blur-{k}: {v}px;")
    out.append(f"  --sk-glass-blur: {g['blur']['standard']}px;")
    out.append(f"  --sk-glass-blur-strong: {g['blur']['strong']}px;")
    out.append(f"  --sk-glass-saturate: {fnum(g['saturate'])};")
    out.append(f"  --sk-glass-contrast: {fnum(g['contrast']['light'])};")
    out.append(f"  --sk-glass-brightness: {fnum(g['brightness']['light'])};")
    for mode in ("light", "dark", "midnight"):
        for role, value in g["colors"][mode].items():
            out.append(f"  --sk-glass-{mode}-{kebab(role)}: {value};")
    la, da = g["alpha"]["light"], g["alpha"]["dark"]
    out.append(f"  --sk-glass-tint-color: {g['colors']['light']['tint']};")
    out.append("  --sk-glass-tint: color-mix(in srgb, var(--sk-glass-tint-color) "
               f"{round(la['tint']*100)}%, transparent);")
    out.append("  --sk-glass-tint-strong: color-mix(in srgb, var(--sk-glass-tint-color) "
               f"{round(la['tintStrong']*100)}%, transparent);")
    out.append("  --sk-glass-tint-soft: color-mix(in srgb, var(--sk-glass-tint-color) "
               f"{round(la['tintSoft']*100)}%, transparent);")
    out.append(f"  --sk-glass-seed: {g['seedTint']['light']};")
    out.append(f"  --sk-glass-seed-dark: {g['seedTint']['dark']};")
    out.append("  --sk-glass-seed-tint: color-mix(in srgb, var(--sk-glass-seed) "
               f"{round(g['seedTint']['alpha']*100)}%, transparent);")
    out.append("  --sk-glass-seed-tint-strong: color-mix(in srgb, var(--sk-glass-seed) "
               f"{round(g['seedTint']['alphaStrong']*100)}%, transparent);")
    out.append(f"  --sk-glass-edge-color: {g['colors']['light']['edge']};")
    out.append(f"  --sk-glass-edge: color-mix(in srgb, var(--sk-glass-edge-color) {round(la['edge']*100)}%, transparent);")
    out.append(f"  --sk-glass-edge-dim-color: {g['colors']['light']['edgeDim']};")
    out.append(f"  --sk-glass-edge-dim: color-mix(in srgb, var(--sk-glass-edge-dim-color) {round(la['edgeDim']*100)}%, transparent);")
    out.append(f"  --sk-glass-ink: {g['colors']['light']['ink']};")
    out.append(f"  --sk-glass-ink-soft: {g['colors']['light']['inkSoft']};")
    out.append(f"  --sk-glass-olive: {g['colors']['light']['olive']};")
    out.append(f"  --sk-glass-olive-deep: {g['colors']['light']['oliveDeep']};")
    gp, gps = g["petal"], g["petalSmall"]
    out.append(f"  --sk-glass-petal: {gp['topStart']}px {gp['topEnd']}px {gp['bottomEnd']}px {gp['bottomStart']}px;")
    out.append(f"  --sk-glass-petal-sm: {gps['topStart']}px {gps['topEnd']}px {gps['bottomEnd']}px {gps['bottomStart']}px;")
    for name, wash in g["backdropWash"].items():
        for role, value in wash.items():
            if isinstance(value, str):
                out.append(f"  --sk-glass-wash-{kebab(name)}-{kebab(role)}: {value};")
    for mode in ("light", "dark", "midnight"):
        for role, value in g["reducedTransparency"][mode].items():
            out.append(f"  --sk-glass-solid-{mode}-{kebab(role)}: {value};")
    out.append("  /* Island v5: one black pill, compact/expanded/split + 10 kinds. */")
    for role, value in isl["colors"].items():
        out.append(f"  --sk-island-{kebab(role)}: {value};")
    out.append(f"  --sk-glass-island: {isl['colors']['background']};")
    out.append(f"  --sk-glass-island-ink: {isl['colors']['ink']};")
    for k, v in isl["sizes"].items():
        out.append(f"  --sk-island-{kebab(k)}: {v}px;")
    out.append(f"  --sk-island-motion: {isl['motionMs']}ms {isl['motionCurve']};")
    out.append(f"  --sk-glass-motion: {isl['motionMs']}ms {isl['motionCurve']};")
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
    # Dark glass retune + reduced-transparency solid fallback (glass v5).
    g = t["glass"]
    out.append("\n.dark, [data-sukoon-mode=\"dark\"] {")
    out.append(f"  --sk-glass-contrast: {fnum(g['contrast']['dark'])};")
    out.append(f"  --sk-glass-brightness: {fnum(g['brightness']['dark'])};")
    out.append(f"  --sk-glass-tint-color: {g['colors']['dark']['tint']};")
    out.append(f"  --sk-glass-ink: {g['colors']['dark']['ink']};")
    out.append(f"  --sk-glass-ink-soft: {g['colors']['dark']['inkSoft']};")
    out.append(f"  --sk-glass-olive: {g['colors']['dark']['olive']};")
    out.append(f"  --sk-glass-olive-deep: {g['colors']['dark']['oliveDeep']};")
    out.append(f"  --sk-glass-seed: {g['seedTint']['dark']};")
    out.append("}")
    out.append("\n@media (prefers-reduced-transparency: reduce) {")
    out.append("  :root {")
    out.append(f"    --sk-glass-tint: {g['reducedTransparency']['light']['solid']};")
    out.append(f"    --sk-glass-tint-strong: {g['reducedTransparency']['light']['solid']};")
    out.append(f"    --sk-glass-tint-soft: {g['reducedTransparency']['light']['solidSoft']};")
    out.append("  }")
    out.append("  .dark, [data-sukoon-mode=\"dark\"] {")
    out.append(f"    --sk-glass-tint: {g['reducedTransparency']['dark']['solid']};")
    out.append(f"    --sk-glass-tint-strong: {g['reducedTransparency']['dark']['solid']};")
    out.append(f"    --sk-glass-tint-soft: {g['reducedTransparency']['dark']['solidSoft']};")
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
    # Glass v5 + Island v5
    g, isl = t["glass"], t["island"]
    out.append("    /** Glass v5 (v16 parity): calm frosted matte, no glow. */")
    out.append("    object Glass {")
    for k, v in g["blur"].items():
        out.append(f"        val blur{pascal(k)} = {v}.dp")
    out.append(f"        const val saturate = {fnum(g['saturate'])}f")
    out.append(f"        const val contrastLight = {fnum(g['contrast']['light'])}f")
    out.append(f"        const val contrastDark = {fnum(g['contrast']['dark'])}f")
    out.append(f"        const val brightnessLight = {fnum(g['brightness']['light'])}f")
    out.append(f"        const val brightnessDark = {fnum(g['brightness']['dark'])}f")
    for mode in ("light", "dark", "midnight"):
        out.append(f"        object {pascal(mode)} {{")
        alphas = g["alpha"]["light" if mode == "light" else "dark"]
        for role, value in g["colors"][mode].items():
            a = alphas["tint"] if role == "tint" else alphas["tintStrong"] if role == "tintStrong" else alphas["edge"] if role == "edge" else alphas["edgeDim"] if role == "edgeDim" else 1.0
            out.append(f"            val {role} = Color({argb(value, a)}) // {value}")
        out.append(f"            val tintSoft = Color({argb(g['colors'][mode]['tint'], alphas['tintSoft'])}) // {g['colors'][mode]['tint']}")
        out.append("        }")
    out.append(f"        val seedTintLight = Color({argb(g['seedTint']['light'], g['seedTint']['alpha'])}) // {g['seedTint']['light']}")
    out.append(f"        val seedTintLightStrong = Color({argb(g['seedTint']['light'], g['seedTint']['alphaStrong'])}) // {g['seedTint']['light']}")
    out.append(f"        val seedTintDark = Color({argb(g['seedTint']['dark'], g['seedTint']['alpha'])}) // {g['seedTint']['dark']}")
    out.append(f"        val seedTintDarkStrong = Color({argb(g['seedTint']['dark'], g['seedTint']['alphaStrong'])}) // {g['seedTint']['dark']}")
    for k, v in g["petal"].items():
        out.append(f"        val petal{pascal(k)} = {v}.dp")
    for k, v in g["petalSmall"].items():
        out.append(f"        val petalSmall{pascal(k)} = {v}.dp")
    out.append("        object BackdropWash {")
    for name, wash in g["backdropWash"].items():
        out.append(f"            object {pascal(name)} {{")
        for role, value in wash.items():
            if isinstance(value, str):
                a = wash.get(role + "Alpha", 1.0)
                out.append(f"                val {role} = Color({argb(value, a)}) // {value}")
        out.append("            }")
    out.append("        }")
    out.append("        object ReducedTransparency {")
    for mode in ("light", "dark", "midnight"):
        for role, value in g["reducedTransparency"][mode].items():
            out.append(f"            val {mode}{pascal(role)} = Color({argb(value)}) // {value}")
    out.append("        }")
    out.append("    }")
    out.append("    /** Island v5 (v16 parity): one black pill, compact/expanded/split. */")
    out.append("    object Island {")
    for role, value in isl["colors"].items():
        out.append(f"        val {role} = Color({argb(value)}) // {value}")
    for k, v in isl["sizes"].items():
        out.append(f"        val {k} = {v}.dp")
    out.append(f"        const val motionMs = {isl['motionMs']}")
    out.append("        val states = listOf(" + ", ".join(f'\"{x}\"' for x in isl["states"]) + ")")
    out.append("        val kinds = listOf(" + ", ".join(f'\"{x}\"' for x in isl["kinds"]) + ")")
    out.append("    }")
    out.append("}")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- Swift
def swift_color(hex_value: str, alpha: float = 1.0) -> str:
    r, g, b = (int(hex_value[i : i + 2], 16) / 255 for i in (1, 3, 5))
    opacity = "" if alpha == 1.0 else f", opacity: {fnum(alpha)}"
    return f"Color(red: {r:.4f}, green: {g:.4f}, blue: {b:.4f}{opacity}) // {hex_value}"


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
    # Glass v5 + Island v5
    g, isl = t["glass"], t["island"]
    out.append("    /// Glass v5 (v16 parity): calm frosted matte, no glow.")
    out.append("    public enum Glass {")
    for k, v in g["blur"].items():
        out.append(f"        public static let blur{pascal(k)}: CGFloat = {v}")
    out.append(f"        public static let saturate: Double = {fnum(g['saturate'])}")
    out.append(f"        public static let contrastLight: Double = {fnum(g['contrast']['light'])}")
    out.append(f"        public static let contrastDark: Double = {fnum(g['contrast']['dark'])}")
    out.append(f"        public static let brightnessLight: Double = {fnum(g['brightness']['light'])}")
    out.append(f"        public static let brightnessDark: Double = {fnum(g['brightness']['dark'])}")
    for mode in ("light", "dark", "midnight"):
        out.append(f"        public enum {pascal(mode)} {{")
        alphas = g["alpha"]["light" if mode == "light" else "dark"]
        for role, value in g["colors"][mode].items():
            a = alphas["tint"] if role == "tint" else alphas["tintStrong"] if role == "tintStrong" else alphas["edge"] if role == "edge" else alphas["edgeDim"] if role == "edgeDim" else 1.0
            out.append(f"            public static let {role} = {swift_color(value, a)}")
        out.append(f"            public static let tintSoft = {swift_color(g['colors'][mode]['tint'], alphas['tintSoft'])}")
        out.append("        }")
    out.append(f"        public static let seedTintLight = {swift_color(g['seedTint']['light'], g['seedTint']['alpha'])}")
    out.append(f"        public static let seedTintLightStrong = {swift_color(g['seedTint']['light'], g['seedTint']['alphaStrong'])}")
    out.append(f"        public static let seedTintDark = {swift_color(g['seedTint']['dark'], g['seedTint']['alpha'])}")
    out.append(f"        public static let seedTintDarkStrong = {swift_color(g['seedTint']['dark'], g['seedTint']['alphaStrong'])}")
    for k, v in g["petal"].items():
        out.append(f"        public static let petal{pascal(k)}: CGFloat = {v}")
    for k, v in g["petalSmall"].items():
        out.append(f"        public static let petalSmall{pascal(k)}: CGFloat = {v}")
    out.append("        public enum BackdropWash {")
    for name, wash in g["backdropWash"].items():
        out.append(f"            public enum {pascal(name)} {{")
        for role, value in wash.items():
            if isinstance(value, str):
                out.append(f"                public static let {role} = {swift_color(value, wash.get(role + 'Alpha', 1.0))}")
        out.append("            }")
    out.append("        }")
    out.append("        public enum ReducedTransparency {")
    for mode in ("light", "dark", "midnight"):
        for role, value in g["reducedTransparency"][mode].items():
            out.append(f"            public static let {mode}{pascal(role)} = {swift_color(value)}")
    out.append("        }")
    out.append("    }")
    out.append("    /// Island v5 (v16 parity): one black pill, compact/expanded/split.")
    out.append("    public enum Island {")
    for role, value in isl["colors"].items():
        out.append(f"        public static let {role} = {swift_color(value)}")
    for k, v in isl["sizes"].items():
        out.append(f"        public static let {k}: CGFloat = {v}")
    out.append(f"        public static let motion: TimeInterval = {isl['motionMs'] / 1000:.3f}")
    out.append("        public static let states = [" + ", ".join(f'\"{x}\"' for x in isl["states"]) + "]")
    out.append("        public static let kinds = [" + ", ".join(f'\"{x}\"' for x in isl["kinds"]) + "]")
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
            "glass": t["glass"],
            "island": t["island"],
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
        "export type SukoonGlassMode = keyof typeof sukoonTokens.glass.colors;\n"
        "export type SukoonIslandState = (typeof sukoonTokens.island.states)[number];\n"
        "export type SukoonIslandKind = (typeof sukoonTokens.island.kinds)[number];\n"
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
    # Glass v5 + Island v5
    g, isl = t["glass"], t["island"]
    out.append("abstract final class SukoonGlassTokens {")
    for k, v in g["blur"].items():
        out.append(f"  static const double blur{pascal(k)} = {float(v)};")
    out.append(f"  static const double saturate = {fnum(g['saturate'])};")
    for mode in ("light", "dark", "midnight"):
        alphas = g["alpha"]["light" if mode == "light" else "dark"]
        for role, value in g["colors"][mode].items():
            a = alphas["tint"] if role == "tint" else alphas["tintStrong"] if role == "tintStrong" else alphas["edge"] if role == "edge" else alphas["edgeDim"] if role == "edgeDim" else 1.0
            out.append(f"  static const Color {mode}{pascal(role)} = Color({argb(value, a)}); // {value}")
        out.append(f"  static const Color {mode}TintSoft = Color({argb(g['colors'][mode]['tint'], alphas['tintSoft'])}); // {g['colors'][mode]['tint']}")
    out.append(f"  static const Color seedTintLight = Color({argb(g['seedTint']['light'], g['seedTint']['alpha'])}); // {g['seedTint']['light']}")
    out.append(f"  static const Color seedTintLightStrong = Color({argb(g['seedTint']['light'], g['seedTint']['alphaStrong'])}); // {g['seedTint']['light']}")
    out.append(f"  static const Color seedTintDark = Color({argb(g['seedTint']['dark'], g['seedTint']['alpha'])}); // {g['seedTint']['dark']}")
    out.append(f"  static const Color seedTintDarkStrong = Color({argb(g['seedTint']['dark'], g['seedTint']['alphaStrong'])}); // {g['seedTint']['dark']}")
    for k, v in g["petal"].items():
        out.append(f"  static const double petal{pascal(k)} = {float(v)};")
    for k, v in g["petalSmall"].items():
        out.append(f"  static const double petalSmall{pascal(k)} = {float(v)};")
    for name, wash in g["backdropWash"].items():
        for role, value in wash.items():
            if isinstance(value, str):
                out.append(f"  static const Color wash{pascal(name)}{pascal(role)} = Color({argb(value, wash.get(role + 'Alpha', 1.0))}); // {value}")
    for mode in ("light", "dark", "midnight"):
        for role, value in g["reducedTransparency"][mode].items():
            out.append(f"  static const Color solid{pascal(mode)}{pascal(role)} = Color({argb(value)}); // {value}")
    out.append("}")
    out.append("")
    out.append("abstract final class SukoonIslandTokens {")
    for role, value in isl["colors"].items():
        out.append(f"  static const Color {role} = Color({argb(value)}); // {value}")
    for k, v in isl["sizes"].items():
        out.append(f"  static const double {k} = {float(v)};")
    out.append(f"  static const Duration motion = Duration(milliseconds: {isl['motionMs']});")
    out.append("  static const List<String> states = [" + ", ".join(f"'{x}'" for x in isl["states"]) + "];")
    out.append("  static const List<String> kinds = [" + ", ".join(f"'{x}'" for x in isl["kinds"]) + "];")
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
