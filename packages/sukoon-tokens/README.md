# sukoon-tokens

Single source of truth for Sukoon UI design tokens across platforms:
Flutter, web (CSS/TypeScript), Android (Kotlin/Compose) and iOS (SwiftUI).

Identity: petal corners `28/28/28/10` (small "seed" corner at bottom-start,
mirroring in RTL), golden seed dot, sage-teal/gold, calm + professional,
Arabic RTL first-class.

## Contents

| File | What |
| --- | --- |
| `tokens.json` | The source of truth. Edit only this. |
| `generate.py` | Pure Python 3 (stdlib) generator. |
| `check_consistency.py` | Asserts identical hex values across all outputs. |
| `dist/sukoon-tokens.css` | CSS custom properties. |
| `dist/SukoonTokens.kt` | Kotlin / Jetpack Compose `Color` + `dp` constants. |
| `dist/SukoonTokens.swift` | SwiftUI `Color` + `CGFloat` constants. |
| `dist/tokens.ts` | TypeScript `sukoonTokens` const object + types. |
| `dist/tokens.dart` | Dart `Color` / `double` / `Duration` constants. |

## Presets

10 presets, each with `seed`, `accent`, and full `light` + `dark` role sets
(`primary`, `onPrimary`, `primaryContainer`, `secondary`, `tertiary`,
`surface`, `onSurface`, `surfaceContainer`, `outline`, `error`, plus
container/variant/inverse roles):

`sukoon` (flagship) · `ocean` · `sunset` · `violet` · `rose` · `mono` ·
`aurora` · `pearl` · `midnight` · `onyxOlive`

`sukoon` and `onyxOlive` are the exact hand-tuned schemes from
`lib/src/sukoon/foundation/sukoon_presets.dart`. The other eight mirror
`SukoonPresetScheme.fromSeed`: fidelity primary from the seed, tertiary from
the accent (darkened 8% in light), calm warm-tinted surfaces at the same
alphas over the same base colors. Flutter's `ColorScheme.fromSeed` may still
differ slightly in its generated roles — treat `tokens.json` as canonical
for non-Flutter platforms.

Also included: spacing scale, radius (incl. petal variants), typography
scale (IBM Plex Sans Arabic + Inter), Seed Bloom motion
(anticipation 180ms → bloom 280ms `cubic-bezier(0.22, 1.36, 0.36, 1)` →
settle 420ms; travel `cubic-bezier(0.65, 0, 0.2, 1)`), elevation,
breakpoints.

## Usage

CSS — link the generated file, pick a preset, toggle dark:

```html
<link rel="stylesheet" href="dist/sukoon-tokens.css">
<html data-sukoon-preset="ocean" dir="rtl" lang="ar">
<!-- dark: add class="dark" (or data-sukoon-mode="dark");
     without it, prefers-color-scheme is respected -->
```

```css
.card {
  background: var(--sk-surface-container-low);
  color: var(--sk-on-surface);
  border-radius: var(--sk-radius-petal);
}
[dir="rtl"] .card { border-radius: var(--sk-radius-petal-rtl); }
```

TypeScript:

```ts
import { sukoonTokens, type SukoonPresetName } from './dist/tokens';
const primary = sukoonTokens.presets.ocean.light.primary; // '#0A6484'
```

Kotlin / Swift / Dart: copy the file from `dist/` into your project;
constants are namespaced per preset + mode, e.g.
`SukoonTokens.OceanDark.primary`, `SukoonTokens.oceanDark.primary`.

## Regenerate

```sh
python3 generate.py            # rewrites everything in dist/
python3 check_consistency.py   # must print OK
```

Commit `tokens.json` and the regenerated `dist/` together. Never edit
`dist/` by hand.

## Add a preset

1. Add an entry under `color.presets` in `tokens.json` with `label`,
   `arabicLabel`, `seed`, `accent`, and complete `light`/`dark` role maps
   (copy an existing preset's role keys exactly).
2. Run `python3 generate.py && python3 check_consistency.py`.
3. The CSS output gains `[data-sukoon-preset="<name>"]` selectors
   automatically; Kotlin/Swift/Dart gain `<Name>Light`/`<Name>Dark` objects.

## License

BSD-style; see [LICENSE](LICENSE).
