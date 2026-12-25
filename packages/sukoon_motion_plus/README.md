# Sukoon Motion Plus — حركة سكون بلس

Optional motion adapters for [Sukoon UI](https://github.com/sasahussein01/sukoon-ui).
The core `sukoon_ui` package stays dependency-light; add this package only when
your app wants these motion plugins. Every adapter wears Sukoon identity —
Seed Bloom timing (`SukoonMotion`), petal shapes, golden seed, Arabic RTL
first — and fails gracefully instead of crashing.

| Adapter | Plugin | What you get |
|---|---|---|
| `SukoonPageRoute` / `SukoonTransitionSwitcher` / `SukoonContainerTransform` / `context.pushSukoon` | animations 3.0 | Material motion: shared axis (H/V/scaled), fade through, fade scale, container transform (petal card → page), Sukoon-timed, surface-filled (no white flash) |
| `SukoonStaggeredList` / `SukoonStaggeredGrid` / `SukoonBloomEntrance` | auto_animated 3.2 | staggered entrances as items scroll into view, Seed Bloom fade+rise+scale, RTL-mirrored drift |
| `SukoonTimeline` / `SukoonLoop` / `SukoonMirror` / `SukoonSeedBloom` | simple_animations 5.3 | MovieTween timeline scenes; signature Seed Bloom movie (anticipation → bloom → settle + golden glow) |
| `SukoonMeshGradient` (+ `SukoonMeshData`) | mesh 0.5 | calm 3×3 mesh gradient from the active scheme or any `SukoonPreset`, optional slow breathing |
| `SukoonShaderBox` / `SukoonShaderSampler` | flutter_shaders 0.1 | fragment-shader backgrounds and content-sampler effects, always with a calm fallback |
| `SukoonVectorGraphic` | vector_graphics 1.3 | compiled SVG (.vec) from asset/network with petal placeholder + Arabic error seed |

> **Dropped:** `flutter_staggered_animations` 1.1.1 requires Dart SDK `<3.0.0`
> (verified on pub.dev) and cannot resolve on Dart 3.13 — `auto_animated`
> provides the staggered helpers instead.

## Install

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v13.0.0
  sukoon_motion_plus:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v13.0.0
      path: packages/sukoon_motion_plus
```

Inside the monorepo: `sukoon_motion_plus: { path: packages/sukoon_motion_plus }`
(this package depends on `sukoon_ui` by `path: ../../`).

## Quick start

```dart
import 'package:sukoon_motion_plus/sukoon_motion_plus.dart';

// انتقال صفحة — shared-axis page transition
context.pushSukoon(const DetailsPage(),
    kind: SukoonTransitionKind.sharedAxisScaled);

// قائمة متدرجة — staggered list
SukoonStaggeredList(
  itemCount: items.length,
  itemBuilder: (context, i) => Card(child: ListTile(title: Text(items[i]))),
)

// تحوّل حاوية — card expands into a page
SukoonContainerTransform<void>(
  closedBuilder: (context, open) =>
      ListTile(title: const Text('محفظتي'), onTap: open),
  openBuilder: (context, close) => const WalletPage(),
)

// تدرّج شبكي متنفّس — breathing mesh hero
SukoonMeshGradient(animated: true, child: Center(child: Text('صباح هادئ')))

// تفتّح البذرة — signature entrance for any widget
SukoonSeedBloom(child: MyCard())
```

See `example/main.dart` for a runnable Arabic demo of every adapter.

## Setup notes

- **Shaders:** declare fragment shaders in the *host app* pubspec under
  `flutter: shaders:`, then reference the asset key in `SukoonShaderBox`.
  Missing/invalid shaders show the `fallback` (or child) — never a crash.
  Uniforms are set via the re-exported `shader.setFloatUniforms(...)`.
- **Vector graphics:** compile SVGs ahead of time to `.vec` and declare them
  as assets, e.g.
  `dart run vector_graphics_compiler --input-dir assets/svg --out-dir assets/vec`.
  For raw `.svg` strings, core `sukoon_ui` (flutter_svg) stays the light path.
- **Reduced motion:** leave `SukoonMeshGradient.animated` off and
  `SukoonShaderSampler.enabled: false` for reduced-motion users; transitions
  and staggers are short and calm by default.
- No Android/iOS manifest or Info.plist changes are needed for this package.

## Honest limits

- Mesh/shader rendering is GPU work — verified by analyze + widget tests here,
  not profiled on a device.
- `SukoonShaderSampler` captures its child every frame; use it on small
  surfaces, not full screens, on low-end devices.
