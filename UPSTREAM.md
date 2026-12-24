# Upstream & Attribution

Sukoon UI is a modified fork — it was **not** built from zero.

## Base source (downloaded 2026-12-23, latest stable at that date)

| Component | Version | Source | License |
|---|---|---|---|
| Flutter SDK | 3.50.4 (Dart 3.14.4), released 2026-12-21 | https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz | BSD-3-Clause |
| material_ui (Material 3 for Flutter) | 1.14.0, published 2026-12-14 | https://pub.dev/api/archives/material_ui-1.14.0.tar.gz | BSD-3-Clause (`LICENSE-MATERIAL_UI`) |
| liquid_glass_widgets | 1.33.0, published 2026-12-24 (upgraded in v4; v2/v3 used 1.32.1) | https://pub.dev/api/archives/liquid_glass_widgets-1.33.0.tar.gz | MIT (`LICENSE-LIQUID_GLASS_WIDGETS`) |
| Inter font | variable | github.com/google/fonts (ofl/inter) | OFL 1.1 (`assets/fonts/Inter-OFL.txt`) |
| IBM Plex Sans Arabic | 1.101 | github.com/google/fonts (ofl/ibmplexsansarabic) | OFL 1.1 (`assets/fonts/IBMPlexSansArabic-OFL.txt`) |

Flutter archive SHA-256 (from the official release manifest):
`42e2c5ae1fb14b1653570b17d5f7b30d11cc3fb412d03e695ef8150bb8abf468`

## What was changed vs upstream material_ui

- Package renamed `material_ui` → `sukoon_ui`; all internal imports updated.
- New identity layer in `lib/src/sukoon/`:
  - `sukoon_tokens.dart` — coordinated color/shape/spacing/motion tokens.
  - `sukoon_shapes.dart` — petal-corner shape, seed motif, Seed Bloom
    press/entrance motion, sprouting-seed loader.
  - `sukoon_theme.dart` — complete light/dark themes for every component.
  - `sukoon_glass.dart` — Liquid Glass integration tuned to Sukoon
    (glass nav bar, glass surfaces, glass icon buttons) on top of
    liquid_glass_widgets, which is also re-exported.
- Upstream component defaults patched in source (see MODIFICATIONS.md):
  taller pill-petal buttons, larger card/chip/dialog/sheet radii, calmer
  navigation bar, sculpted slider, Seed Bloom motion curves/durations.
- Bundled fonts: Inter (Latin, SF-like metrics — Apple SF Pro itself is
  proprietary and is **not** redistributed) + IBM Plex Sans Arabic.

All upstream copyright notices are retained. Sukoon UI is not affiliated
with or endorsed by Google, the Flutter team, or Apple.

## v4 upstream check (2026-12-24)

- material_ui: 1.14.0 still latest stable (2026-12-14) — fork base unchanged.
- liquid_glass_widgets: 1.33.0 published 2026-12-24 — dependency upgraded from 1.32.1.
- lottie: 3.8.2 still latest (2026-11-02).
