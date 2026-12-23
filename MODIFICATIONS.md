# Modifications to upstream material_ui 1.14.0

Generated-default files below were hand-patched for Sukoon (the upstream
"Do not edit by hand" generator is not part of this fork):

- `generated/motion_defaults_m3.g.dart` — Seed Bloom easing/durations:
  emphasizedDecelerate → Cubic(0.16, 1.0, 0.3, 1.0), standard →
  Cubic(0.65, 0.0, 0.2, 1.0), medium2 300→320ms (bloom),
  medium4 400→460ms (settle).
- Button defaults (filled/elevated/outlined/text/filled-tonal):
  minimum size 64×40 → 72×54.
- Card defaults (card/filled/outlined): corner radius 12 → 28.
- Chip defaults (chip/action/filter/input): corner radius 8 → 18.
- Checkbox defaults: corner radius 2 → 8.
- Dialog defaults: corner radius 28 → 32.
- Bottom sheet defaults: top radius 28 → 34.
- SnackBar defaults: corner radius 4 → 22.
- FAB defaults: corner radius 16 → 22.
- Navigation bar defaults: height 80 → 72, elevation 3 → 0,
  indicator StadiumBorder → rounded 20.
- Slider defaults: track height 16 → 12; `slider_parts.dart` thumb
  radius 10 → 13; `slider_theme.dart` fallback track height 2 → 12.

Plus the new Sukoon layer in `lib/src/sukoon/` and the Liquid Glass
integration described in UPSTREAM.md. The full component set, state
handling, accessibility semantics and localization of Material 3 are
inherited from upstream and remain intact.

## v3.0.0 additions (Sukoon authors)
- Six theme presets + fromSeed dynamic color, refined flagship palette.
- Sukoon Island floating notifications/live activities (original design).
- Lottie integration with 5 original generated animations; UI sound design
  with 7 original synthesized WAVs via platform channel.
- 40+ new Sukoon components (inputs, feedback, layout, effects, iOS-grade
  polish pack) under lib/src/sukoon/, organized by category.
