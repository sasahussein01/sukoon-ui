## v73 — NEVER draw fake system bars / ممنوع أشرطة نظام وهمية

STOP: never draw a fake status/navigation bar (clock, battery,
wifi, back/home/recents) inside a running app — the phone draws
its own, so a copy duplicates them on screen (v72 bug, fixed
v73). `SukoonSimulatedSystemBars` is screenshot-only
(`--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true`), default off.
Use real transparent bars: `SukoonSystemBars`/`SukoonEdgeScaffold`.
v73 also adds Arabic utilities/validators, zakat/hijri/qibla,
async helpers, calm data widgets, six optional adapter packages
(auth/forms/db/observe/camera/pay) — see `docs/V73.md`, ref v73.0.1.

---
## ⛔ v72 System Bars + Motion — أشرطة شفافة وحركة هادية / EDGE-TO-EDGE + CALM MOTION

شريط الحالة وشريط التنقّل شفافين دائمًا والمحتوى ماشي وراهم
(`SukoonApp` افتراضيًا، `SukoonEdgeScaffold`/`SukoonEdgeDock`،
سطوع أيقونات تلقائي من السطح) — ممنوع أي شريط صلب. كل حركة
١٢٠–٣٢٠ms بمنحنى واحد (`SukoonCalmMotion`، `SukoonPageRoute`،
شيتات/حوارات هادية، رجوع تنبؤي) مع احترام تقليل الحركة. اقرأ
`skills/sukoon-patterns/references/system-bars-motion.md` وقوالب
`templates/android/EDGE_TO_EDGE.md` قبل أي شاشة.

Status/navigation bars are always transparent with content behind
them (SukoonApp default); never paint an opaque bar. All motion is
120–320ms, one easing, reduced-motion aware. Read
`skills/sukoon-patterns/references/system-bars-motion.md` first.

---

## ⛔ v71 Design Intelligence — اقرأ مكتبة الأنماط قبل أي تصميم / READ THE PATTERN LIBRARY BEFORE DESIGNING

قبل تصميم أي شاشة بسكون اقرأ `skills/sukoon-patterns/SKILL.md`
ومرجع نوع التطبيق في `skills/sukoon-patterns/references/`
(finance/music/agent/tracking/dialog/wallet): قانون اللون 90/9/1،
إيقاع مسافات مقفل 4..48، شجرة قرار نوع التطبيق ← النمط ← المكونات،
وحلقة نقد اللقطات الإلزامية (إعادة تصميم لو الدرجة > ٥/٣٠).
ابنِ من بدائيات الذكاء (`SukoonRhythmScaffold`، `SukoonAccentGuard`،
الرفوف، الدوك، شجرة الأدوات) — هي تمنع التكوين السيئ بالبناء —
ومرّر `python3 tool/slop_code_checker.py` على كودك قبل التسليم.

Before designing ANY Sukoon screen, read
`skills/sukoon-patterns/SKILL.md` + the app-type reference:
90/9/1 color law, locked spacing rhythm, decision trees
(app type -> pattern -> components), mandatory screenshot
critique loop (redesign if > 5/30). Build from the intelligence
primitives; run `tool/slop_code_checker.py` before shipping.

---

## ⛔ v69 Skills Pack — اقرأ قبل أي بناء / READ BEFORE BUILDING ANY APP

قبل بناء أي برنامج بسكون، اقرأ بالترتيب: `skills/SUKOON_AGENT_PLAYBOOK.md` ثم
`skills/README.md` (كتالوج أقوى مهارات الوكلاء المدمجة بتراخيصها: superpowers،
mattpocock، addyosmani، hallmark، design-director-pro، flutter/dart الرسمية،
google DESIGN.md) ثم `DESIGN.md`. سير العمل إلزامي: خطة ← تصميم ← بناء ←
تحقق ← بوابة ضد السلوب (درجة ≤ ٥/٣٠). لا تعدّل ملفات المهارات المدمجة؛
التكييف في الـ playbook فقط.

Before building any app with Sukoon, read in order:
`skills/SUKOON_AGENT_PLAYBOOK.md`, `skills/README.md`, `DESIGN.md`.
Workflow: plan -> design -> build -> verify -> anti-slop gate (<=5/30).

---
## ⛔ إلزامي لأي وكيل ذكاء اصطناعي — اقرأ قبل أي واجهة / MANDATORY FOR ANY AI AGENT

قبل ما تكتب أو تعدّل أي واجهة (شاشة، مكوّن، قالب، ويب، موبايل) باستخدام Sukoon UI، **لازم** تقرأ وتنفّذ مهارة مكافحة السلوب المدمجة كاملة داخل المكتبة:

1. `skills/design-director-pro/SKILL.md`
2. `skills/design-director-pro/references/anti-slop-deep.md`
3. `skills/design-director-pro/references/audit.md`
4. `skills/design-director-pro/references/pre-ship.md`

وباقي المراجع حسب المرحلة (tokens / components / motion / page-recipes / brand-styles).

**بوابة الشحن:** قيّم كل شاشة بنموذج التدقيق ١٥ بندًا، ولا تعتبر أي واجهة خلصت ودرجتها أكبر من **٥/٣٠**. صوّر، انقد، صلّح بالترتيب: مسافات ← لون ← خط ← أيقونات ← نص ← حالات، وكرّر مرة.

**تكييف سكون (يتقدّم على منع الزجاج العام في المهارة):** الزجاج وظيفي فقط — جزيرة/دوك/شيتات/وسائط فوق محتوى حقيقي — وباقي الأسطح صلبة هادية، لون مميز واحد sage والذهبي بذرة صغيرة فقط، بلا توهج ولا فقاعات ولا عناوين متدرجة ولا إيموجي كأيقونات ولا بطاقات داخل بطاقات ولا ثلاثيات متطابقة ولا أرقام وهمية. الهوية مميزة عن آيفون: بتلة + بذرة ذهبية + دفتر تحريري عربي، عربي RTL أولًا وبلا تباعد حروف على العربي.

Before writing or editing ANY UI with Sukoon UI, you MUST read and execute the bundled anti-slop skill at `skills/design-director-pro/` (SKILL.md + anti-slop-deep + audit + pre-ship), score every screen with the 15-item audit, and do not ship above **5/30**. Sukoon adaptation: functional glass only (island/dock/sheets/media), solid calm surfaces elsewhere, one sage accent, gold micro-seed only, no glow/blobs/gradient text/emoji icons.

---

# Sukoon UI v9 — AI Agent Guide

> **You are an AI coding agent. This file is written for you.** Read it
> before writing any code against this repository, then build the complete
> app the user asked for using Sukoon UI as the design system. Everything
> here is verified against the v11.0.0 source (Flutter flagship; platform packages in §1.5): class names, constructor
> parameters, and enum values are exact. If you need a class that is not
> mentioned here, check [docs/API_REFERENCE.md](docs/API_REFERENCE.md)
> (all 758 public Sukoon declarations) before inventing anything —
> **never invent a Sukoon class, parameter, or enum value.**
>
> Companion files: [llms.txt](llms.txt) (repo map) ·
> [docs/COOKBOOK.md](docs/COOKBOOK.md) (copy-paste snippets) ·
> [docs/API_REFERENCE.md](docs/API_REFERENCE.md) (full API) ·
> [templates/](templates/) (three runnable single-file starter apps) ·
> [example/](example/) (the full demo app — real usage of everything).

---

## 1. What Sukoon UI is

**Sukoon UI** (سكون, "calm/serenity") is a complete Flutter design system
for Android-first apps, version **8.0.0**, repo
<https://github.com/sasahussein01/sukoon-ui>.

It is **not** a small widget pack on top of Material. It is a professional
fork/upgrade of the Material 3 source itself (`material_ui 1.14.0`), with
integrated Liquid Glass elements (`liquid_glass_widgets 1.33.0`), original
Lottie animations (`lottie 3.8.2`), and 758 public Sukoon-specific
declarations on top. Consequences you must internalize:

1. **One import gives you everything**: every Material 3 widget you know
   (`Scaffold`, `FilledButton`, `Slider`, `Switch`, `TextField`,
   `NavigationBar`, `AlertDialog`, …) **plus** all `Sukoon*` components,
   all wearing the Sukoon identity (colors, petal corners, fonts, motion).
2. **Never import `package:flutter/material.dart`** next to it — you will
   get duplicate-name errors. The only import is
   `package:sukoon_ui/sukoon_ui.dart`. (It also re-exports
   `package:flutter/widgets.dart` and a curated set of `Glass*` widgets
   from liquid_glass_widgets: `GlassButton`, `GlassCard`, `GlassChip`,
   `GlassContainer`, `GlassDialog`, `GlassListTile`, `GlassModalSheet`,
   `GlassScaffold`, `GlassSearchBar`, `GlassSegmentedControl`,
   `GlassSlider`, `GlassSwitch`, `GlassTab`, `GlassTabBar`,
   `GlassTextField`, `GlassToast`, `AdaptiveGlass`, …)
3. **Arabic RTL is first-class**: default locale is Arabic, the Arabic
   font is IBM Plex Sans Arabic, Latin is Inter (bundled as
   `SukoonSans`/`SukoonArabic` — do not add your own font assets for
   these; Apple SF Pro is proprietary and intentionally not bundled).
4. **Identity**: calm matte "living stone" surfaces, deep sage-teal
   primary, a sparing golden "seed" accent, and the signature **petal
   corner** (three generous corners + one small seed corner, `28/28/28/10`
   at large radius) repeated everywhere. Signature motion is **Seed
   Bloom**: contract toward the seed point → bloom open → settle
   elastically in shape only, never bouncing position.
5. **Flagship surfaces** you should prefer over hand-rolling: the
   floating **Sukoon Island** (live activities/notifications), the
   **Wallet** kit, the **AI Chat** kit, home **widgets**, **control
   center**, **lock screen**, **pay** sheet, **camera** kit, and (new in
   6.2) **slide-to-confirm**, the **SukoonNotify** notification system,
   and the **v6.2 pack** (states, smart search, filter/sort, wizard, …).

Requirements: Dart SDK `^3.13.0`, Flutter `>=3.47.0` (per `pubspec.yaml`).

## 1.5 Platform selection (new in v8 — read before choosing a package)

Sukoon UI v11.0.0 is a multi-platform family with one identity (petal
corners `28/28/28/10`, golden seed dot, 10 light+dark presets, Seed
Bloom motion, Arabic RTL first). **Flutter is the flagship** and stays
at the repo root with the full catalog (758 public declarations, 14 v7
modules, island, wallet, AI chat). The other packages under
`packages/` are core-component sets sharing the identity and tokens —
they are **not** ports of the full Flutter catalog. Full matrix:
[docs/PLATFORMS.md](docs/PLATFORMS.md).

| User's stack | Use | Path | Install | Verification level |
|---|---|---|---|---|
| Flutter app | Flutter flagship (this guide) | repo root | git dependency `ref: v73.0.1` (§2) | analyze + tests + 65 goldens + demo APK |
| Native iOS/macOS (SwiftUI) | `SukoonUI` Swift package | `packages/sukoon-swiftui` | local SPM package (SPM cannot point at a monorepo subdir) | code review only here — build in Xcode before claiming it runs |
| React Native / Expo | `@sukoon/ui-react-native` | `packages/sukoon-react-native` | `npm install file:…/packages/sukoon-react-native` (not on npm yet; GitHub install of a subdir does not work) | `tsc` strict passes, `dist/` built; no device run here |
| Web (any framework / React) | `@sukoon/ui-web` | `packages/sukoon-web` | link `src/sukoon.css`, or React wrappers from the repo (not on npm yet) | `tsc --noEmit` passes + static demo |
| Any other stack / design tokens | `sukoon-tokens` | `packages/sukoon-tokens` | copy the `dist/` file (CSS/TS/Swift/Kotlin/Dart) | 2603 consistency checks pass |
| Native Android (Jetpack Compose) | `com.sukoon.ui` library module | `packages/sukoon-compose` | local module / includeBuild (not on Maven/JitPack yet); see its README | kotlinc 2.0.21 syntax-checked (3651 lines Kotlin, no syntax errors) + code review; NOT Gradle-built or device-run here — first assembleDebug on a normal machine is the gate |

Rules for agents:

- Match the package to the user's actual stack; do not rewrite a
  SwiftUI/RN/web app in Flutter (or vice versa) unless asked.
- Read the chosen package's own `README.md` under `packages/` for its
  exact component names/props — never invent API from the Flutter
  catalog (names differ per platform).
- Compose IS shipped in v8 (`packages/sukoon-compose`, 22 components,
  `SukoonTheme(preset, darkTheme)`, island queue) but is unpublished to
  Maven/JitPack and not Gradle/device-verified in the build env — say so
  honestly. Never write `npm install @sukoon/…` as if published; use the
  repo paths above.
- Shared identity values (preset hexes, petal radius, spacing, motion)
  come from `packages/sukoon-tokens/tokens.json`; do not hand-edit
  generated `dist/` files.

## 2. Install

Add to the app's `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v73.0.1
```

Then `flutter pub get`. No other setup is required for the UI itself:
fonts, Lottie assets, sounds, and shaders ship inside the package.
Optional Android host code for UI sounds and battery awareness is in §10 —
both degrade to a graceful no-op when absent, so an app without them
still runs.

> Not on pub.dev (yet). Do not write `sukoon_ui: ^8.0.0` — use the git
> dependency above. For local development against a checkout, a
> `path: ../sukoon-ui` dependency also works (that is how `example/` does
> it).

## 3. Minimal app, `SukoonApp`, presets, RTL

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: SukoonPreset.sukoon,   // one of the 10 presets below
      themeMode: ThemeMode.system,   // light / dark / system
      locale: const Locale('ar'),    // Arabic + RTL (this is the default)
      island: true,                  // floating Sukoon Island host
      home: const HomeScreen(),
    );
  }
}
```

`SukoonApp` wraps `MaterialApp` and wires light+dark themes from the
preset, localization delegates, and (with `island: true`) the
`SukoonIslandHost` overlay. Full constructor:
`SukoonApp({required home, title = '', preset = SukoonPreset.sukoon,
seedColor, themeMode = ThemeMode.system, locale = Locale('ar'),
supportedLocales = [ar, en], theme, darkTheme,
debugShowCheckedModeBanner = false, builder, routes, navigatorKey,
island = false})`.

Notes that matter:

- **`island: true` is required** for `SukoonIsland.*` and for
  `SukoonNotify.show` island delivery. Without a host, island calls have
  nowhere to render (SukoonNotify falls back to a banner automatically).
  Set it once at the root; do not add your own `SukoonIslandHost` too.
- **`seedColor`** overrides the preset with a theme generated from any
  color. **`theme`/`darkTheme`** override the generated `ThemeData`
  entirely (escape hatch; you lose Sukoon identity unless you build them
  from `SukoonTheme`).
- If you cannot use `SukoonApp` (existing app shell), use the theme
  directly — same identity, you wire localization/island yourself:

```dart
MaterialApp(
  theme: SukoonTheme.light(preset: SukoonPreset.ocean),
  darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean),
  // or from any seed: SukoonTheme.fromSeed(const Color(0xFF7C4DFF))
  home: const HomeScreen(),
)
```

### The 10 presets (`SukoonPreset`)

Every preset ships a complete hand-coordinated light **and** dark scheme.
Each value exposes `.label` (English), `.arabicLabel`, `.seed`, `.accent`,
and `.colorScheme(brightness)`.

| Value | Arabic | Character | Reach for it when… |
|---|---|---|---|
| `SukoonPreset.sukoon` | سكون | Flagship jewel sage-teal, luminous mint, golden seed, warm ivory | Default. Calm, premium, general apps |
| `SukoonPreset.ocean` | محيط | Deep blue-teal + warm sand | Travel, water, productivity |
| `SukoonPreset.sunset` | غروب | Warm coral + amber, golden hour | Food, social, lifestyle |
| `SukoonPreset.violet` | بنفسجي | Royal violet + soft gold | Creative, AI, entertainment |
| `SukoonPreset.rose` | وردي | Calm rose + sage | Health, beauty, care |
| `SukoonPreset.mono` | أحادي | Graphite near-neutral | Ultra-minimal, pro tools |
| `SukoonPreset.aurora` | أورورا | Iridescent teal → violet | Futuristic, media |
| `SukoonPreset.pearl` | لؤلؤي | Luminous warm neutral + champagne gold | Luxury, editorial |
| `SukoonPreset.midnight` | منتصف الليل | Deep navy night + molten gold | Night-first apps |
| `SukoonPreset.onyxOlive` | زيتوني ليلي | Near-black olive, luminous mint-teal, warm gold | **Fintech/wallet** (pair with `ThemeMode.dark`) |

Let users switch live with `SukoonPresetPicker({required selected,
required onChanged, arabic = true})` and hold the preset in state above
`SukoonApp` (see `templates/ai_chat_app.dart` settings tab).

### RTL / Arabic rules

- `locale: Locale('ar')` gives RTL automatically. Use
  `EdgeInsetsDirectional`, `AlignmentDirectional`,
  `BorderRadiusDirectional` (e.g. `SukoonRadius.petal`) and
  `PositionedDirectional` so layouts mirror correctly. Avoid hard
  `left/right` in your own code.
- Direction-aware components already mirror: slide-to-confirm starts on
  the right in RTL and is dragged left; swipe actions, calendars
  (week starts Saturday, Arabic month/weekday names by default), and
  back arrows follow reading direction. Do not "fix" them.
- Arabic-Indic digits (١٢٣) are opt-in where supported
  (`arabicDigits: true` in the wallet kit, `arabicNumerals` in calendar
  sheets). Default UI text in kits is Arabic; most labels are
  constructor parameters if you need English.
- For an English LTR app: `locale: const Locale('en')`. Everything still
  works; pass English labels to kit parameters.

## 4. Golden rules (read before coding)

1. **One import**: `package:sukoon_ui/sukoon_ui.dart`. Never
   `material.dart` beside it.
2. **Prefer Sukoon components over hand-rolled equivalents**, and
   Material 3 widgets (themed) over custom painting. The catalog in §6
   and the kits in §6 cover almost every screen an app needs.
3. **Use tokens, not magic numbers**: `SukoonSpacing`, `SukoonRadius`,
   `SukoonMotion`, `context.colors` (see §5). Hard-coded colors break
   presets and dark mode.
4. **State lives in your app** (§9). Sukoon widgets are controlled
   (`value` + `onChanged`) or self-contained kits with callbacks. There
   is no bundled state-management framework and none is needed.
5. **Simulated data is simulated**: wallet/AI-chat/camera/pay kits ship
   with demo data and fake flows. Wire real data through their
   parameters/callbacks; never present demo balances/replies as real.
6. **Sounds are off by default** and stay off until the user opts in
   (§10). Haptics are on but subtle; respect `SukoonHaptics.enabled`.
7. **Reduced motion is honored** by Sukoon animations
   (`MediaQuery.disableAnimationsOf`). Do not add your own looping
   animations that ignore it.
8. **Verify class names** against [docs/API_REFERENCE.md](docs/API_REFERENCE.md)
   or grep `lib/src/sukoon`. If it is not there, it does not exist.
9. **Run `flutter analyze`** and fix everything before declaring done.
   The templates in `templates/` analyze clean — use them as the bar.

## 5. Tokens, theme access, context helpers

```dart
// In any build():
final colors = context.colors;      // ColorScheme (SukoonContext extension)
final text = context.textTheme;     // TextTheme
final dark = context.isDark;        // bool
// Also: context.theme, context.sukoon (alias), context.screenSize,
// context.isPhone (<600), context.isTablet (600–1024),
// context.isDesktop (>=1024), context.reduceMotion, context.isRtl
```

| Token class | Members |
|---|---|
| `SukoonColors` | Raw flagship palette: `lightBackground/Surface/Ink/Muted/Primary/Seed/Outline/Error…`, `darkBackground/Surface/Ink/Muted/Primary/Seed/Outline/Error…`. Prefer `context.colors` roles; use these only for fixed brand art |
| `SukoonRadius` | `xs=10, sm=14, md=20, lg=28, xl=36, pill=999`; `petal`, `petalLarge`, `petalSmall` (directional), `petalFixed`, `petalSmallFixed` |
| `SukoonSpacing` | `xxs=4, xs=8, sm=12, md=16, lg=20, xl=24, xxl=32, page=20, touch=48` |
| `SukoonMotion` | Durations `anticipation=140ms, bloom=320ms, settle=460ms, travel=380ms, quick=180ms`; curves `bloomCurve`, `travelCurve`, `pressCurve` |
| `SukoonType` | `latinFamily='SukoonSans'`, `arabicFamily='SukoonArabic'`, `fallback` |
| `SukoonElevation` | `flat=0, card=0.6, raised=2, floating=4, overlay=8` (whisper-soft; prefer tonal layering) |
| `SukoonBreakpoints` | `compact=600, medium=1024, expanded=1440` |

Page scaffolding helpers (beginner-proof layout, v6.1):
`SukoonPage({required children, scrollable = true, gap, maxContentWidth,
…})` — a correctly padded, max-width, scrolling page column;
`SukoonSection({required title, required child, subtitle, actionLabel,
onAction})`; `SukoonStack({required children, gap})`;
`SukoonGuard({required child, enabled = kDebugMode})` — debug-only WCAG
contrast checker overlay. **Build screens with `SukoonPage` +
`SukoonSection` by default**; drop to raw `ListView` only when you need
custom slivers.

Adaptive shell: `SukoonAdaptiveScaffold({required destinations,
required selectedIndex, required onDestinationSelected, required body,
floatingActionButton, useGlassNav = true})` with
`SukoonDestination({required icon, required label, selectedIcon})` —
floating glass bottom bar on phones, navigation rail on tablet/desktop.
For a phone-only app, `SukoonGlassNavBar({required tabs (List<GlassTab>),
required selectedIndex, required onTabSelected, bottomAccessory})` inside
`Scaffold(extendBody: true, bottomNavigationBar: …)` is the flagship look
(see all three templates).

Navigation motion: `Navigator.push(context, SukoonBloomRoute(page: …))`
(seed-bloom transition), `SukoonPetalMorphRoute(page: …)`,
`SukoonSharedAxisRoute(page: …, axis: SukoonSharedAxis.horizontal)`.

---

## 6. Component catalog

Constructor parameters below are the key ones; full parameter lists are in
[docs/API_REFERENCE.md](docs/API_REFERENCE.md). Snippets assume
`import 'package:sukoon_ui/sukoon_ui.dart';` and a `SukoonApp` ancestor.
Copy-paste versions of everything: [docs/COOKBOOK.md](docs/COOKBOOK.md).

### 6.1 Buttons & pressables

Material 3 buttons are Sukoon-themed (petal shape, seed-bloom press):
`FilledButton`, `FilledButton.tonal`, `ElevatedButton`, `OutlinedButton`,
`TextButton`, `IconButton`, `FloatingActionButton`, `SegmentedButton`.
Use them freely — they are the primary button API.

Sukoon-specific:

```dart
// Glass pill button (over colorful/gradient backgrounds):
SukoonGlassButton(label: 'ابدأ الآن', icon: Icon(Icons.play_arrow_rounded),
    onTap: () {})
// SukoonGlassButton({required label, required onTap, icon, height = 54})

SukoonGlassIconButton(icon: Icons.favorite_rounded, label: 'مفضلة',
    onTap: () {})
// ({required icon, required onTap, size = 48, label = ''})

// Any child becomes a calm pressable (scale + haptic):
SukoonPressable(onTap: () {}, child: MyCard())
// ({required child, onTap, haptics = true, pressedScale = 0.965,
//   magnetic = false})

// Magnetic pull toward the finger (hero CTAs):
SukoonMagneticButton(onTap: () {}, child: Text('اسحبني'))
// ({required child, onTap, radius = 96, strength = 0.38, maxOffset = 16})

// Button that grows under precision-touch frustration (§6.14):
SukoonAdaptiveButton(label: 'تأكيد', icon: Icons.check_rounded,
    onPressed: () {})

// Speed-dial FAB:
SukoonSpeedDialFab(actions: [/* FloatingActionButton-ish widgets */])
```

### 6.2 Toggles, sliders, steppers, segmented, chips

```dart
Switch(value: on, onChanged: (v) => setState(() => on = v))       // themed M3
Checkbox(value: v, onChanged: …); Radio<int>(…); Slider(value: v, onChanged: …)
RangeSlider(values: range, onChanged: …)                            // themed M3

// Settings rows (the iOS-grouped look) — prefer these in settings:
SukoonGroupedList(header: 'عام', children: [
  SukoonToggleTile(icon: Icons.dark_mode_rounded, title: 'الوضع الليلي',
      value: dark, onChanged: (v) => setState(() => dark = v)),
  SukoonSliderTile(icon: Icons.brightness_6_rounded, title: 'السطوع',
      value: brightness, min: 0, max: 1, valueLabel: '٧٢٪',
      onChanged: (v) => setState(() => brightness = v)),
  SukoonSettingsTile(icon: Icons.language_rounded, title: 'اللغة',
      subtitle: 'العربية', onTap: () {}),
])

// Vertical glass slider (control-center style):
SukoonVerticalSlider(value: v, onChanged: …, icon: Icons.volume_up_rounded,
    label: 'الصوت')   // ({required value, onChanged, icon, label, height, width})

// Two-thumb range with seed labels:
SukoonRangeSlider(start: 20, end: 80, min: 0, max: 100,
    onChanged: (start, end) {})  // check API_REFERENCE for exact callback

SukoonStepper(value: qty, min: 1, max: 99,
    onChanged: (v) => setState(() => qty = v))
SukoonQuantityStepper(value: qty, onChanged: …)        // shop flavor

SukoonSegmentedControl<String>(
  segments: const [
    (value: 'day', label: 'يومي', icon: null),
    (value: 'week', label: 'أسبوعي', icon: null),
  ], // List<({T value, String label, IconData? icon})>
  selected: period, onChanged: (v) => setState(() => period = v))

SukoonChipGroup(labels: const ['الكل', 'قهوة', 'منزل'],
    selected: sel, // Set<int> of selected indexes
    multiSelect: false, onChanged: (Set<int> v) => setState(() => sel = v))
SukoonColorSwatches(colors: palette, selected: color, onChanged: …)
SukoonRatingStars(value: 4.0, onChanged: (double v) {})         // ({required value, onChanged, count = 5, size = 32})
SukoonEmojiRating(value: mood, onChanged: (v) {})      // v6.2, §7
```


### 6.3 Slide-to-confirm (new in 6.2) — use for irreversible actions

Payments, charges, sending money, deleting, confirming an order: anywhere
a tap is too easy to do by accident.

```dart
final controller = SukoonSlideToConfirmController();

SukoonSlideToConfirm(
  controller: controller,
  label: 'اسحب للشحن',            // default 'اسحب للتأكيد'
  confirmedLabel: 'تم الشحن',      // default 'تم التأكيد'
  style: SukoonSlideToConfirmStyle.matte, // .matte (default) | .glass
  // height = 64, threshold = 0.85, enabled = true, haptics = true,
  // icon, thumbSize, semanticLabel, onProgressChanged also available
  onConfirmed: () async {
    await charge();               // your async work
    controller.reset();           // re-arm (or on failure, to retry)
  },
)
// controller.isCompleted, controller.progress (0..1),
// controller.complete() confirms programmatically (fires onConfirmed once)
```

Behavior contract: thumb follows the finger 1:1, track fills, release
below `threshold` springs home without confirming, past it (or a fast
fling) it settles, swaps arrow→check, fires a haptic, and calls
`onConfirmed` **exactly once** until reset. RTL-aware (starts right,
drags left). Safe inside scroll views. Fully operable via accessibility
increase/decrease actions. `onConfirmed: null` or `enabled: false`
disables it. Use `.glass` only floating over colorful content; `.matte`
is the default stone track.

### 6.4 Island + notifications

Two layers: the low-level **Island** (floating pill, live activities)
and the v6.2 **SukoonNotify** system (one notification model → island /
banner / toast / silent + a persistent center). **Prefer SukoonNotify
for notifications; use SukoonIsland presets for live activities**
(music, timer, call, download…).

Prerequisite: `SukoonApp(island: true, …)`.

```dart
// --- SukoonNotify (v6.2) ---
final center = SukoonNotifyCenter(); // ChangeNotifier store, newest first
// center.notifications, center.unreadCount, center.add(n), center.addAll(…),
// center.markRead(id), center.markAllRead({category}), center.remove(id)
// (returns item for undo), center.clear({onlyRead}), center.groupedByDay(),
// center.groupedByCategory(), center.byId(id)

SukoonNotify.show(
  context,
  SukoonNotification(
    id: 'msg-42',                       // stable id; center de-dupes by it
    title: 'سارة',
    body: 'وصلت الرسالة الجديدة',
    icon: Icons.chat_bubble_rounded,
    category: 'الرسائل',
    priority: SukoonNotifyPriority.high, // low | normal | high | critical
    actions: [
      SukoonNotificationAction(label: 'رد', onPressed: () {}),
      SukoonNotificationAction(label: 'أرشفة', onPressed: () {}),
    ],
    // progress: 0.4,        // determinate progress (downloads/trips)
    // imageColor: …,        // seed-art medallion tint
    // appName: …, time: …, read: false, onTap: …
  ),
  channel: SukoonNotifyChannel.island, // island | banner | toast | silent
  center: center,                       // also store it in the center
  quietHours: SukoonQuietHours.night,   // 23:00→07:00, critical breaks through
  // duration: Duration(seconds: 5),
);
// Returns the channel actually used (silent if quiet hours held it,
// banner if no Island host). SukoonNotify.banner(context, n) and
// SukoonNotify.dismissBanner() are also public.

// Quiet hours: overnight windows wrap midnight; start == end = all day.
const quiet = SukoonQuietHours(
  start: TimeOfDay(hour: 23, minute: 0),
  end: TimeOfDay(hour: 7, minute: 0),
  allowPriority: SukoonNotifyPriority.critical, // minimum that may interrupt
  // enabled = true
);
// quiet.isQuietAt(DateTime.now()), quiet.shouldDeliver(priority: …)
// Pure helpers: sukoonNotifyShouldDeliver(…), sukoonRelativeTimeArabic(…)

// The center screen (grouped rows, swipe archive/delete with undo,
// mark-all-read, clear-all, calm empty state):
SukoonNotificationCenter(
  controller: center,
  grouping: SukoonNotifyGrouping.day, // day | category | none
  // title, showHeader, emptyTitle, emptyMessage, onTapNotification, padding
)

// Standalone banner widget (SukoonNotify.banner uses it internally):
SukoonNotifyBanner(notification: n, onTap: () {}, onDismissed: () {})
```

```dart
// --- SukoonIsland presets (live activities & moments) ---
SukoonIsland.success(context, 'تم الحفظ');
SukoonIsland.error(context, 'تعذّر الاتصال');
SukoonIsland.message(context, sender: 'سارة', preview: 'وصلت؟', onTap: () {});
SukoonIsland.incomingCall(context, caller: 'أمي',
    onAccept: () {}, onDecline: () {});
final music = SukoonIsland.music(context, title: 'ليالي السكون',
    artist: 'فرقة النور', playing: true, onPlayPause: () {});
final timer = SukoonIsland.timer(context,
    duration: const Duration(minutes: 5), label: 'المؤقّت', onDone: () {});
SukoonIsland.charging(context, percent: 82);
final dl = SukoonIsland.download(context, fileName: 'تقرير.pdf', progress: 0.4);
SukoonIsland.navigation(context, instruction: 'انعطف يمينًا', distance: '٢٠٠ م');
final rec = SukoonIsland.recording(context, label: 'جارٍ التسجيل');
SukoonIsland.unlock(context);                    // label: 'تم الفتح'
SukoonIsland.share(context, from: 'سارة', item: 'صورة', onAccept: () {});
SukoonIsland.silentMode(context, on: true);
SukoonIsland.dismiss(); SukoonIsland.expand();
SukoonIsland.collapse(); SukoonIsland.minimize();

// Custom content / persistent live activity (update via the handle):
final activity = SukoonIsland.liveActivity(context, SukoonIslandContent(
  compact: Row(mainAxisSize: MainAxisSize.min, children: [/* … */]),
  expanded: MyExpandedView(),       // shown on tap/expand
  // minimal, expandedWidth = 340, expandedHeight = 150,
  // duration, priority: SukoonIslandPriority.normal,
  // persistent: true, onTap, id
));
activity.dismiss(); // SukoonLiveActivity handle
SukoonIsland.show(context, content); // one-shot version

// Island v2 (SukoonIslandV2 / SukoonIslandPresetsV2):
SukoonIslandV2.showSplit(context,
  start: const SukoonSplitActivity(icon: Icons.call_rounded, label: 'مكالمة'),
  end: const SukoonSplitActivity(icon: Icons.timer_rounded, label: '٠٤:٥٩'));
SukoonIslandPresetsV2.showFaceUnlock(context);
SukoonIslandPresetsV2.showShareProgress(context, progress: 0.6, from: 'سارة');
SukoonIslandPresetsV2.showFocusMode(context, remaining: const Duration(minutes: 25));
SukoonIslandPresetsV2.showLowBattery(context, percent: 12);
SukoonIslandPresetsV2.showRecordingWaveform(context);

// Island v3 (SukoonIslandV3):
SukoonIslandV3.showCastPicker(context, onSelect: (device) {});
SukoonIslandV3.showHotspot(context, connectedDevices: 2);
SukoonIslandV3.showVpn(context, server: 'القاهرة', connected: true);
SukoonIslandV3.showShareReceive(context, from: 'سارة', item: 'صورة',
    onAccept: () {}, onDecline: () {});
SukoonIslandV3.showCarNowPlaying(context, title: 'ليالي السكون',
    artist: 'فرقة النور', playing: true, progress: 0.35);
SukoonIslandV3.showWorkoutRings(context, move: 0.78, exercise: 0.55,
    stand: 0.9);
SukoonIslandV3.showWidgetRow(context, items: [
  SukoonIslandWidgetItem(icon: Icons.wifi_rounded, label: 'واي فاي',
      active: true, onTap: () {}),
]);
// Widgets: SukoonIslandClock, SukoonIslandWidgetRow + SukoonIslandWidgetItem,
// SukoonLiveActivityCard, SukoonSplitIsland + SukoonSplitActivity.
```


### 6.5 Dialogs, sheets, menus, toasts

```dart
final ok = await SukoonDialogs.confirm(context,
    title: 'حذف العنصر؟', message: 'لا يمكن التراجع.',
    confirmLabel: 'حذف', destructive: true);       // -> bool
await SukoonDialogs.info(context, title: 'تم', message: 'حُفظت تغييراتك.');

final picked = await SukoonSheets.show<int>(context,
    builder: (context) => MySheetContent());       // modal bottom sheet
final action = await SukoonSheets.actions(context, title: 'خيارات',
    actions: [(icon: Icons.share_rounded, label: 'مشاركة'),
              (icon: Icons.delete_rounded, label: 'حذف')]); // -> int?

// v6.2 detent sheet (half → near-full snap points, petal drag handle):
await showSukoonDetentSheet<void>(context, title: 'التفاصيل',
  builder: (context, scroll) => ListView(controller: scroll, children: […]));
// SukoonSheetDetents.show(...) is the same; detents default [0.5, 0.92],
// initialDetent and title optional. ALWAYS pass `scroll` to your scrollable.

// iOS-flavored:
final i = await SukoonActionSheet.show(context, title: 'صورة',
    actions: [SukoonMenuAction(icon: Icons.camera_rounded,
        label: 'التقط صورة', onTap: () {})]);      // -> int?
final t = await SukoonShareSheet.show(context, title: 'مشاركة',
    targets: [(icon: Icons.chat_rounded, label: 'رسائل')]);
final a = await SukoonAlert.show(context, title: 'تنبيه',
    message: '…', actions: ['حسنًا', 'إلغاء'], destructiveIndex: 1);

SukoonContextMenu(                                  // long-press menu
  actions: [SukoonMenuAction(icon: Icons.copy_rounded, label: 'نسخ',
      onTap: () {})],
  child: MyCard(),
)

SukoonToast.show(context, 'تم الحفظ', icon: Icons.check_rounded,
    actionLabel: 'تراجع', onAction: () {});
SukoonToast.success(context, 'تم بنجاح');
SukoonToast.error(context, 'حدث خطأ');
```

Material `AlertDialog`, `showModalBottomSheet`, `SnackBar`, `MenuAnchor`
etc. also work and are themed; prefer the Sukoon helpers for the
signature entrance motion.

### 6.6 Forms & inputs

Plain fields: themed `TextField` / `TextFormField` (petal outline).
Sukoon inputs:

```dart
SukoonSearchField(hint: 'ابحث…', onChanged: (q) {}, onSubmitted: (q) {})
SukoonSearchWithCancel(hint: 'ابحث…', onChanged: …, onCancel: …)
SukoonOtpInput(length: 4, onChanged: …, onCompleted: (code) {})
SukoonWeekCalendarStrip(selected: day, onChanged: (d) {})
SukoonMonthCalendar(mode: SukoonCalendarMode.single, // or .range
    selectedDate: day, onDateSelected: (d) {},
    onRangeSelected: (start, end) {})
final date = await showSukoonDateSheet(context);
final range = await showSukoonDateRangeSheet(context);
final time = await showSukoonTimeSheet(context);
SukoonTimeDial(initialTime: const TimeOfDay(hour: 9, minute: 0),
    onChanged: (t) {})
await showSukoonGallery(context, children: [/* pages */], captions: […]);
SukoonGalleryViewer(children: […], initialIndex: 0)
SukoonBeforeAfter(before: imgA, after: imgB)       // comparison slider
SukoonPaletteFromSeeds(seeds: [Colors.teal, Colors.amber])
```

**Schema forms** — declare fields, get a stepped, validated form:

```dart
const schema = SukoonFormSchema(title: 'إنشاء حساب', fields: [
  SukoonFormField(id: 'name', label: 'الاسم', required: true),
  SukoonFormField(id: 'email', label: 'البريد', type: SukoonFieldType.email,
      required: true),
  SukoonFormField(id: 'pass', label: 'كلمة المرور',
      type: SukoonFieldType.password, required: true),
  SukoonFormField(id: 'plan', label: 'الخطة', type: SukoonFieldType.chips,
      options: ['أساسي', 'احترافي']),
  // SukoonFieldType: text, email, phone, password, otp, dropdown, chips,
  // slider, toggle, date. SukoonFormField also: hint, min, max, step,
  // initialValue, validator.
]);
SukoonSchemaForm(
  schema: schema,
  fieldsPerStep: 3,
  showIslandSuccess: true,
  onSubmit: (values) async { /* Map<String, Object?> */ },
  // onSuccess, initialValues, submitLabel/nextLabel/backLabel
)
// Validators: SukoonFormValidators.validate(field, value), .isEmpty(value)
```

### 6.7 Charts & data

```dart
SukoonLineChart(points: [SukoonChartPoint(value: 42, label: 'السبت'), …],
    height: 200, showArea: true, smooth: true, onPointSelected: (i) {})
SukoonBarChart(bars: [SukoonBarData(value: 30, label: 'طعام'), …],
    showValues: false, onBarSelected: (i) {})
SukoonDonutChart(segments: [SukoonDonutSegment(value: 45, label: 'أساسي'), …],
    centerLabel: 'الإجمالي', centerValue: '١٠٠')
SukoonActivityRings(rings: [SukoonRingData(value: 0.82, label: 'الحركة'), …])
SukoonGauge(value: 76, min: 0, max: 100, label: 'الأداء', unit: '%')
SukoonSparkline(data: [12, 18, 15, 22, 19], height: 44, pulse: false)
SukoonAnimatedCounter(value: 4250, suffix: ' ج.م', decimals: 0)
SukoonProgressRing(value: 0.68, size: 92, center: Text('٦٨٪'))
SukoonStatCard(label: 'الرصيد', value: 2847.16, suffix: ' $',
    delta: '+2.4%', icon: Icons.wallet_rounded,
    sparkline: [18, 19.2, 18.6, 20.1])   // value is a double (count-up)
// Helpers: sukoonFormatValue(v), sukoonChartPalette(context)
```

### 6.8 Layout, lists, cards, materials, glass, icons

```dart
SukoonSectionHeader(title: 'الأقسام', actionLabel: 'الكل', onAction: () {})
SukoonAvatar(name: 'سارة أحمد', size: 48, online: true, badgeCount: 2)
SukoonAvatarStack(names: ['سارة', 'عمر', 'ليلى'], maxVisible: 4)
SukoonAccordion(items: [/* see API_REFERENCE */])
SukoonTimeline(items: [/* see API_REFERENCE */])
SukoonCarousel(height: 190, children: [/* pages */], onPageChanged: (i) {})
SukoonPageDots(count: 4, index: page)
SukoonLargeTitleAppBar(title: 'المكتبة')  // sliver; inside CustomScrollView

// Materials: matte | frosted | pearl | glossy — one family, petal corner
SukoonMaterialCard(material: SukoonMaterial.matte, onTap: () {},
    child: …)  // ({required child, material, padding, onTap, radius, tint, elevation})
SukoonIconContainer(variant: SukoonIconContainerVariant.gradient,
    child: Icon(Icons.wallet_rounded))
// SukoonGradients.*, SukoonShadows.*, SukoonSpecularBorder (painter),
// SukoonTypeScale, SukoonTextStyleX extension on TextStyle

// Glass (liquid glass, use sparingly over color/imagery):
SukoonGlassSurface(child: …)                 // ({required child, radius, padding, blur = 14})
SukoonGlassCard(onTap: () {}, child: …)
SukoonGlassNavBar(tabs: [GlassTab(icon: …, label: 'الرئيسية')], …) // §5
// Plus re-exported Glass* widgets (GlassCard, GlassButton, GlassSwitch,
// GlassSlider, GlassSegmentedControl, GlassSearchBar, GlassTextField, …)

// Original seed icon set (42 glyphs, CustomPainter-drawn):
SukoonIcon(SukoonIconName.wallet, size: 24, filled: false)
// SukoonIconName: home, music, wallet, heart, focus, island, palette,
// charts, chat, bag, gear, camera, mic, compass, radar, clock, calendar,
// battery, sun, moon, star, shield, bell, search, plus, check, arrow,
// play, pause, phone, mail, note, folder, mapPin, flashlight, wifi,
// bluetooth, airplane, lock, face, qr, timer
// SukoonIcons helper class also exists (see API_REFERENCE).
// Material Icons.* remain available and themed — mixing is fine.
```

Shapes: `SukoonPetalBorder({radius = SukoonRadius.lg, seedRadius =
SukoonRadius.xs, side})` as any `ShapeBorder`; `SukoonSeedDot({size = 8,
color})` the golden seed; `SukoonSeedLoader({size = 44})` loading
indicator; `SukoonBloomIn({required child, index = 0, delay})` staggered
entrance — wrap list items with increasing `index`.

### 6.9 Feedback, effects, motion

```dart
SukoonSkeleton(width: 200, height: 16); SukoonSkeletonList(count: 4)
SukoonEmptyState(title: 'لا شيء هنا بعد', message: '…',
    icon: Icons.spa_outlined, actionLabel: 'ابدأ', onAction: () {})
SukoonStates.empty() / .error() / .offline() / .noResults()   // v6.2, §7
SukoonShimmer(child: MyPlaceholder())
SukoonGradientMesh(child: MyHero())          // breathing gradient backdrop
SukoonMarquee(text: 'نص طويل يتحرك بهدوء…')
SukoonSwipeAction(onSwipeStart: () {}, onSwipeEnd: () {}, child: MyRow())
SukoonPullRefresh(onRefresh: () async {}, child: MyList())
SukoonPullToRefresh(onRefresh: () async {}, child: MyList())  // v6.2, §7
SukoonConfetti.burst(context);               // golden seeds + petal shards
SukoonConfettiShapes.celebration(context);   // v6.2: burst + success haptic
SukoonScrollPhysics()                        // bouncing physics, Sukoon feel
SukoonTiltCard(onTap: () {}, child: MyCard()) // 3D tilt + shine
SukoonParallaxHeader(title: '…', background: MyArt(), expandedHeight: 280)
SukoonStaggeredListView(itemCount: n, itemBuilder: (c, i) => …)
SukoonStaggeredGridView(itemCount: n, itemBuilder: …, gridDelegate: …)
SukoonStaggeredEntrance(index: i, child: …)
SukoonSwipeDeck(itemCount: n, itemBuilder: (c, i) => MyCard(),
    onSwipe: (i, dir) {}, onEmpty: () {})    // card deck; SukoonSwipeDirection
```

### 6.10 Shaders

```dart
SukoonShaderBackground(
  kind: SukoonShaderKind.auroraSilk, // auroraSilk | liquidMetal |
                                     // grainGradient | seedConstellation
  intensity: 1.0, speed: 1.0,
  borderRadius: BorderRadius.circular(SukoonRadius.xl),
  child: MyHeroContent(),
)
```

Fragment shaders ship in the package (`shaders/*.frag`) and are declared
in its pubspec — no app-side setup. Use for hero/login/wallet headers,
not whole scrolling screens (GPU cost; see effect budget §6.14).

### 6.11 Sounds & haptics

```dart
// Sounds: OFF by default. Opt in only with a user-facing toggle.
SukoonSounds.instance.enabled = true;
SukoonSounds.instance.volume = 0.55;         // 0..1, keep subtle
SukoonSounds.instance.play(SukoonSound.success);
// SukoonSound: tap, toggleOn, toggleOff, success, error, bloom, tick
// Helpers: .tap(), .toggle(on), .success(), .error(), .bloom(), .tick()
// Pack v2 (same channel): SukoonSoundPackV2: islandPop, shutter, coin,
// levelUp, heartbeat — via SukoonSoundComposer.play(sound) /
// .chain([SukoonSoundCue(sound, delayBefore: …)]),
// presets SukoonSoundComposer.levelUpSequence / .islandSequence.
// Requires the Android host channel (§10); silent no-op without it.

// Haptics: on by default, calm rhythms.
SukoonHaptics.success(); SukoonHaptics.warning(); SukoonHaptics.error();
SukoonHaptics.heartbeat(); SukoonHaptics.seedBloom();
SukoonHaptics.islandPop(); SukoonHaptics.tick();
SukoonHaptics.play(SukoonHapticPattern.success);
SukoonHaptics.enabled = false;               // respect user setting
// SukoonHapticPattern: success, warning, error, heartbeat, seedBloom,
// islandPop, tick. Custom: SukoonHapticPattern([SukoonHapticBeat(
// SukoonHapticKind.light), SukoonHapticBeat(SukoonHapticKind.medium,
// Duration(milliseconds: 90))]); SukoonHapticKind: selection, light,
// medium, heavy, vibrate.
```

### 6.12 Seed Bloom animation & Lottie

Seed Bloom is built into buttons, dialogs, island morphs, route
transitions (`SukoonBloomRoute`), and entrances (`SukoonBloomIn`,
`SukoonStaggeredEntrance`). For your own animations use `SukoonMotion`
durations/curves (§5) so everything moves as one material.

Bundled original Lottie animations (no asset setup needed):

```dart
SukoonSuccessAnimation(size: 120, onCompleted: () {})
SukoonLoadingAnimation(size: 96)
SukoonEmptyAnimation(size: 150)
SukoonHeartBurst(size: 110, onCompleted: () {})
SukoonOnboardingAnimation(size: 200)
SukoonLottie.bundled('success_bloom', size: 160)  // bundled by name
SukoonLottie(asset: 'assets/my.json', size: 160, repeat: true,
    controller: SukoonLottieController(), onCompleted: () {})
```

### 6.13 Studio + exports (theme design & token export)

```dart
// In-app theme studio (preset/seed/radius/motion/font/glass knobs,
// live preview, contrast checker, export):
SukoonStudio(
  initialConfig: const SukoonStudioConfig(preset: SukoonPreset.sukoon),
  onChanged: (config) {},
  showExport: true, showContrast: true,
)
// SukoonStudioConfig({preset, seedColor, radiusScale = 1, motionSpeed = 1,
// fontScale = 1, glassIntensity = 0.5, darkMode = false})

final config = SukoonStudioConfig(preset: SukoonPreset.ocean);
config.toDartCode();         // Flutter theme code
config.toFigmaTokensJson();  // W3C design tokens
config.toCssVariables();     // web CSS variables
config.toComposeKotlin();    // Jetpack Compose
config.toSwiftUI();          // SwiftUI
config.toReactNativeTs();    // React Native TypeScript

// WCAG contrast:
SukoonContrast.ratio(foreground, background);       // -> double
SukoonContrast.ratingOf(foreground, background);    // SukoonContrastRating
SukoonContrast.describe(foreground, background);    // human text
// SukoonContrastRating: aaa, aa, aaLarge, fail
```

### 6.14 Adaptive intelligence

```dart
// Circadian theme: scheme breathes with time of day.
SukoonCircadianTheme(child: MyAppBody())  // or builder:, enabled, interval
final phase = SukoonCircadianPhase.of(DateTime.now());
// SukoonCircadianPhase: dawn, morning, noon, golden, evening, night
final shifted = context.colors.circadian();       // SukoonCircadianScheme ext
SukoonCircadian.at(DateTime.now(), strength: 1.0);

// Auto theme pick (time + battery + content):
final preset = SukoonAutoTheme.pick(now: DateTime.now(),
    batteryPercent: 82, content: SukoonAutoContent.wallet);
final mode = SukoonAutoTheme.modeFor(DateTime.now());
// SukoonAutoContent: general, wallet, media, focus

// Battery-aware effect budget (needs §10 channel; safe without it):
final battery = SukoonBatteryAwareness();
await battery.refresh();
battery.budget; // SukoonEffectBudget: full | reduced | minimal
// Thresholds: >=35% full, 15–34% reduced, <15% minimal.

// One controller for all adaptive switches:
final adaptive = SukoonAdaptiveController(
    circadianEnabled: true, oneHandMode: false, precisionTouchEnabled: true);
SukoonAdaptiveScope(controller: adaptive, child: MyAppBody())
// Read: SukoonAdaptiveScope.of(context) / .maybeOf(context)

SukoonOneHandMode(enabled: oneHand, onChanged: (v) {}, child: MyBody())
SukoonPrecisionTouch(child: MyBody())  // targets grow after frustrated taps
// Read scale: SukoonTouchScale.of(context); SukoonTouchPadding(child: …)

// Learned quick actions (frequency × recency ranking):
final learner = SukoonQuickActionsLearner();
SukoonLearnedQuickActions(
  actions: [SukoonQuickAction(id: 'pay', label: 'ادفع', icon: Icons.payments_rounded)],
  learner: learner, onSelected: (String actionId) {})
```

### 6.15 Home widgets, control center, lock screen, pay, camera

These are **in-app UI kits** (simulated OS surfaces), not Android
home-screen widgets — use them for dashboards, previews, onboarding
mockups, and flagship demo screens. All take demo defaults; pass your
data via parameters (full lists in API_REFERENCE).

```dart
// Home widgets (SukoonWidgetSize: small | medium | large):
SukoonHomeWidget(size: SukoonWidgetSize.medium, title: '…', child: …)
SukoonWeatherWidget(city: 'القاهرة', temp: 28, condition: 'مشمس غالبًا')
SukoonCalendarWidget(events: [SukoonCalendarEvent(time: '١٠:٠٠', title: 'اجتماع')])
SukoonBatteryWidget(percent: 82, charging: false,
    devices: [SukoonBatteryDevice(name: 'السماعات', percent: 64)])
SukoonActivityWidget(move: 0.78, exercise: 0.55, stand: 0.9)
SukoonMusicWidget(title: 'ليالي السكون', artist: 'فرقة النور',
    onPlayPause: () {}, onNext: () {}, onPrevious: () {})
SukoonPhotosWidget(caption: 'ذكريات الصيف')
SukoonRemindersWidget(items: [SukoonReminderItem(title: 'شراء القهوة', due: 'اليوم')])
SukoonClockWidget(city: 'القاهرة')
SukoonWidgetStack(children: [/* widgets, swipeable stack */])
SukoonWidgetGrid(children: [/* widgets, jiggle edit mode */])
SukoonStandBy(mode: SukoonStandByMode.clock, nightTint: true, height: 440)
// SukoonStandByMode: clock | calendar | photos

// Control center (glass tiles + vertical sliders, all callbacks optional):
SukoonControlCenter(
  initialWifi: true, initialBrightness: 0.72, initialVolume: 0.45,
  onWifiChanged: (v) {}, onBrightnessChanged: (v) {},
  onFlashlightChanged: (v) {}, onCameraTap: () {}, /* … */)

// Lock screen with stacked notifications + live activities:
SukoonLockScreen(height: 660,
  notifications: [SukoonNotificationItem(app: 'الرسائل', title: 'سارة',
      body: 'وصلت؟', icon: Icons.chat_bubble_rounded)],
  liveActivities: [SukoonIslandClock(compact: true)])
SukoonNotificationStack(items: [/* SukoonNotificationItem… */],
    initiallyExpanded: false, onItemTap: (i) {})

// Pay (face-confirm simulation) + passes:
SukoonPaySheet(amount: 84.50, currency: 'ج.م', merchant: 'مقهى السكون',
    onSuccess: () {}, onStateChanged: (SukoonPayState s) {})
// SukoonPayState: idle | verifying | success
SukoonWalletPass(kind: SukoonPassKind.boarding, title: 'رحلة القاهرة ← دبي',
    fields: [SukoonPassField(label: 'الرحلة', value: 'SK 204')])
// SukoonPassKind: boarding | ticket | loyalty
SukoonPassStack(passes: [/* List<SukoonWalletPass> */])

// Camera UI kit (viewfinder UI only — no real camera):
SukoonCameraKit(height: 580, initialMode: SukoonCameraMode.photo,
    onCapture: (SukoonCameraMode mode) {}, onModeChanged: (m) {}, onZoomChanged: (z) {})
// SukoonCameraMode: pano | portrait | photo | video

// Audio kits:
SukoonLyricsView(lines: […], activeIndex: 2, onLineTap: (i) {})
SukoonPodcastPlayer(title: 'حكايات السكون', onPlayPause: (playing) {})
SukoonVoiceMemoRecorder(onStop: (duration) {}, onRecordingChanged: (r) {})
SukoonWaveformPlayer(amplitudes: […], duration: Duration(minutes: 2))
```

### 6.16 More kits (life / social / flow / v5 / v6b)

Full parameter lists in API_REFERENCE; these are the entry points:

```dart
// Flow: onboarding, paywall, PIN, stories
SukoonOnboardingKit(pages: [SukoonOnboardingPage(title: '…', body: '…',
    icon: Icons.spa_rounded)], onFinished: () {}, onSkip: () {})
SukoonPaywallKit(plans: [SukoonPlan(id: 'pro', title: 'احترافي',
    priceLabel: '٩٩ ج.م', periodLabel: '/شهر', isRecommended: true)],
    features: ['…'], onSubscribe: (plan) {})
SukoonPinLockKit(length: 4, onCompleted: (pin) {}, onBiometric: () {})
SukoonStoryViewer(stories: [SukoonStory(authorName: 'سارة')], onClose: () {})

// Life: banking-ish, smart home, weather
SukoonBalanceCard(balanceLabel: '١٢٬٤٥٠ ج.م', holderName: 'مصطفى')
SukoonTransactionTile(title: 'راتب', amountLabel: '+١٬٨٥٠', isIncome: true)
await showSukoonTransferSheet(context,
    recipients: [SukoonTransferRecipient(id: '1', name: 'سارة')],
    onTransfer: (recipient, amount, note) {});
SukoonDeviceTile(name: 'الإضاءة', icon: Icons.lightbulb_rounded,
    isOn: true, onChanged: (v) {})
SukoonThermostatDial(value: 22, onChanged: (v) {})
SukoonWeatherHeader(temperatureLabel: '٢٨°', conditionLabel: 'مشمس')
SukoonHourlyStrip(hours: [SukoonHourForecast(timeLabel: 'الآن',
    temperatureLabel: '٢٨°')])
SukoonTempCurve(temperatures: [24, 26, 28, 27])

// Social / shop primitives
SukoonChatBubble(text: 'أهلًا!', isMe: true, timeLabel: '٩:٤١',
    status: SukoonMessageStatus.read)   // sent | delivered | read
SukoonChatComposer(onSend: (text) {}, onMicTap: () {}, onAttachTap: () {})
SukoonTypingIndicator(); SukoonReactionBar(onReactionSelected: (r) {})
SukoonVoiceNote(duration: Duration(seconds: 42), isPlaying: false,
    onPlayPause: () {})
SukoonProductCard(title: 'قهوة سكون', priceLabel: '٢٤٠ ج.م', rating: 4.8,
    onAdd: () {}, onTap: () {})
await showSukoonCartSheet(context,
    items: [SukoonCartItem(id: 'p1', title: 'قهوة', priceLabel: '٢٤٠ ج.م')],
    totalValue: '٢٨٠ ج.م', onCheckout: () {});
SukoonCheckoutSummary(subtotalValue: '٢٤٠', deliveryValue: '٤٠',
    totalValue: '٢٨٠')

// v5: gamification, focus, productivity
SukoonXpBar(level: 12, xp: 640, xpForNextLevel: 1000)
SukoonLevelRing(level: 12, fraction: 0.68)
SukoonStreakFlame(count: 21)
SukoonHabitTracker(habits: [SukoonHabit(id: 'read', title: 'قراءة')],
    onToggle: (habit, day) {})
SukoonAchievementsSheet(achievements: [SukoonAchievement(id: 'a1',
    title: 'أول خطوة', unlocked: true)])
SukoonFocusTimer(onPhaseComplete: (phase) {})  // SukoonPomodoroController
SukoonKanbanBoard(columns: [SukoonKanbanColumn(id: 'todo', title: 'للتنفيذ',
    cards: [SukoonKanbanCard(id: 'c1', title: 'مهمة')])],
    onMove: (card, fromColumnId, toColumnId, index) {})
SukoonSortableTable(columns: [SukoonTableColumn(label: 'الاسم')],
    rows: [['سارة'], ['عمر']])
SukoonSignaturePad(controller: SukoonSignatureController())
SukoonDrawingCanvas(onChanged: (strokes) {})
SukoonOfflineBanner(status: SukoonSyncStatus.offline, queuedCount: 3,
    onRetry: () {})   // synced | syncing | offline | failed

// v6b: system-app kits (all demo-data driven, callbacks optional)
SukoonRadarKit(); SukoonCompassKit(); SukoonLevelKit();
SukoonShortcutsBuilder(onChanged: (blocks) {}, onRunComplete: () {});
SukoonScreenTimeDashboard(); SukoonBatteryHealthDashboard();
SukoonFocusModesPicker(onModeChanged: (mode, enabled) {});
SukoonAppLibrary(onAppSelected: (app) {});
SukoonMemoriesCarousel(); SukoonNotesKit(); SukoonRemindersKit();
SukoonMailKit(onMailAction: (message, action) {}); // SukoonMailAction
SukoonFilesKit(); SukoonTranslateKit(onTranslate: (text, from, to) => text);
SukoonDialerKit(onCall: (number) {}); SukoonContactsKit();
SukoonMapsSheetKit(onPlaceSelected: (place) {});
```

> Callback signatures for kit widgets: confirm in API_REFERENCE/source.
> Most are optional — a kit with no callbacks renders its demo state,
> which is perfect for mockups and dangerous if shipped as "real".

### 6.17 Wallet kit (flagship)

```dart
// Whole screen (simulated data by default — pass yours):
SukoonWalletScreen(
  balanceUsd: 2847.16,
  assets: sukoonWalletDemoAssets,        // List<SukoonWalletAsset>
  transactions: sukoonWalletDemoTxs,     // List<SukoonWalletTx>
  accountLast4: '1155',
  initialCurrency: SukoonCurrency.usd,   // usd | egp | sar | eur
  arabicDigits: false,
  showPortfolioChart: true,
)
// One-liner app: SukoonWalletApp(dark: true)
// Pair with preset: SukoonPreset.onyxOlive + ThemeMode.dark.

// Pieces, if you compose your own wallet:
SukoonWalletHeader(accountLast4: '1155', hidden: false, onToggleHidden: () {})
SukoonBalanceHero(balanceUsd: 2847.16, change24h: 0.024,
    currency: SukoonCurrency.egp, onCurrencyChanged: (c) {})
SukoonWalletActions(onAdd: () {}, onSend: () {}, onRefer: () {},
    onConvert: () {}, onMore: () {})
SukoonEarnCard(earnedUsd: 120, apy: 0.085, onTap: () {})
SukoonRewardsCard(rewardsUsd: 22.59, onClaim: () {})
SukoonAssetTile(asset: asset, currency: SukoonCurrency.usd, onTap: () {})
SukoonAssetSheet(asset: asset)           // also SukoonAssetSheet.show(…)
SukoonSendSheet(recipient: 'سارة أحمد', currency: SukoonCurrency.usd)
SukoonConvertSheet(); SukoonAddSheet();
SukoonReferCard(code: 'SUKOON-2026', friendsJoined: 3, friendsGoal: 5)
SukoonAnimatedMoney(amountUsd: 2847.16, currency: SukoonCurrency.egp,
    hidden: false, arabicDigits: true)
SukoonPrivacyBlur(hidden: true, onToggle: () {}, child: balanceWidget)
SukoonAmountKeypad(logic: SukoonKeypadLogic(), onChanged: (text) {})
SukoonSeedCoin(symbol: 'SKN'); SukoonSeedEmblem(size: 34)
SukoonMoneyFormatter.format(2847.16, currency: SukoonCurrency.egp)
SukoonMoneyFormatter.group(1234567.89); SukoonMoneyFormatter.arabizeDigits('123')

// Island integration:
SukoonWalletIsland.priceAlert(context, 'SKN', 0.064);
SukoonWalletIsland.transfer(context, 50, 'سارة');
SukoonWalletIsland.rewardsClaimed(context, 22.59);
```

Data models: `SukoonWalletAsset({required symbol, name, priceUsd,
change24h, holdings, spark, color})`, `SukoonWalletTx({required title,
subtitle, amountUsd, dayLabel, incoming, icon})`. Currency rates in
`SukoonCurrency` are indicative demo rates — pass real rates/data in
production. Full guide: [docs/WALLET.md](docs/WALLET.md).
Starter: [templates/wallet_app.dart](templates/wallet_app.dart).

### 6.18 AI chat kit (flagship)

```dart
SukoonAIChatScreen(
  userName: 'مصطفى',
  style: SukoonAIStyle.calmLight,        // calmLight | warmDark
  credits: 15000,
  initialMessages: [SukoonAIMessage(text: 'أهلًا!', isUser: false)],
  onSend: (text) { /* TODO: your backend */ },
  simulatedReply: null,                  // override the fake reply text
)
// One-liner app: SukoonAIChatApp(userName: 'مصطفى', dark: false)
// Pieces: SukoonAIComposer(style, modelName, onSend, onModelTap, onAttach,
// initialMode: SukoonAIMode.chat|search|deepThink|voice),
// SukoonModelPickerSheet, SukoonAIHistoryDrawer, SukoonAISettingsScreen,
// SukoonMarkdownText(text: …), SukoonCodeBlock(code: …, language: 'dart'),
// SukoonThinkingIndicator(), SukoonTemplateGallery(onPick: (i) {}),
// models: sukoonAIModels (List<SukoonAIModel>),
// SukoonAIMessage({required text, required isUser, code, codeLanguage})
```

The screen keeps its own message list and streams a **simulated** reply;
`onSend` is your hook to a real API. For a fully custom chat, compose
`SukoonChatBubble` + `SukoonChatComposer` (§6.16) or the AI pieces above.
Starter: [templates/ai_chat_app.dart](templates/ai_chat_app.dart).

---

## 7. The v6.2 pack (`kits/sukoon_v62_pack.dart`)

New in 6.2, all exported from the main import. Use these instead of
hand-rolling states/search/filters/wizards.

```dart
// Illustrated states — empty / error / offline / no results:
SukoonStates.empty(title: 'لا عناصر بعد', message: '…',
    actionLabel: 'أضف أول عنصر', onAction: () {})
SukoonStates.error(onAction: retry)       // actionLabel defaults 'حاول مرة أخرى'
SukoonStates.offline(onAction: retry)
SukoonStates.noResults(actionLabel: 'مسح الفلاتر', onAction: clear)
// General: SukoonStates(kind: SukoonStateKind.empty, title, message,
// actionLabel, onAction, compact = false)
// SukoonStateKind: empty | error | offline | noResults

// Smart search with suggestions + recents:
SukoonSmartSearch(
  hint: 'ابحث…',
  suggestions: ['قهوة سكون', 'شمعة البذرة'],
  recent: ['قهوة'],
  onChanged: (q) {}, onSubmitted: (q) {}, onSelected: (q) {},
  // controller, autofocus, maxSuggestions = 6, recentLabel, suggestionsLabel
)
// SukoonSmartSearch.filterSuggestions(...) is a pure helper.

// Filter chips + sort menu in one bar:
SukoonFilterSortBar(
  filters: const ['قهوة', 'منزل', 'إكسسوارات'],
  selectedFilters: selected,              // Set<String>
  onFiltersChanged: (Set<String> f) => setState(() => selected = f),
  sortOptions: const [
    SukoonSortOption(id: 'new', label: 'الأحدث'),
    SukoonSortOption(id: 'cheap', label: 'الأرخص'),
  ],
  selectedSortId: sortId,
  onSortChanged: (String? id) => setState(() => sortId = id),
)

// Progress steps + full wizard:
SukoonProgressSteps(labels: const ['الحساب', 'العنوان', 'الدفع'],
    currentIndex: 1, onStepTap: (i) {})
SukoonWizard(
  steps: [
    SukoonWizardStep(title: 'بياناتك', icon: Icons.person_rounded,
        content: MyStepForm()),
    SukoonWizardStep(title: 'التأكيد', content: MyReview()),
  ],
  validateStep: (i) => formIsValid(i),    // false blocks + shows message
  onStepChanged: (i) {},
  onFinish: () {},
  // initialStep, nextLabel/backLabel/finishLabel, invalidMessage
)

SukoonEmojiRating(value: mood, onChanged: (int v) => setState(() => mood = v))
// ({required value, required onChanged, labels, size = 52})

SukoonPresenceAvatar(name: 'سارة أحمد', size: 52,
    presence: SukoonPresence.online)      // online | away | busy | offline
SukoonAnimatedCheck(size: 76) // draws itself; color, animate, duration
SukoonCopyButton(text: 'SUKOON-2026', label: 'نسخ', copiedLabel: 'تم النسخ',
    onCopied: () {})                      // clipboard + island/toast feedback

// Detent sheet + confetti shapes + pull-to-refresh: see §6.5 / §6.9.
showSukoonDetentSheet<void>(context, title: '…',
    builder: (context, scroll) => ListView(controller: scroll, children: […]));
SukoonConfettiShapes.burst(context);
SukoonConfettiShapes.celebration(context);  // + success haptic
SukoonPullToRefresh(onRefresh: () async { await reload(); },
    child: MyListView())                    // seed-bloom pull indicator
```


## 8. Full-screen recipes

Copy the closest template and adapt:
[templates/ai_chat_app.dart](templates/ai_chat_app.dart) ·
[templates/wallet_app.dart](templates/wallet_app.dart) ·
[templates/shop_app.dart](templates/shop_app.dart).
All three analyze clean and use only the public import.

**Login / onboarding**
`SukoonOnboardingKit` (pages with icon or Lottie) → login screen:
`SukoonShaderBackground(kind: auroraSilk)` hero or `SukoonGradientMesh`,
`SukoonOnboardingAnimation`, email/password `TextFormField`s (or a
`SukoonSchemaForm`), `FilledButton` CTA, `SukoonOtpInput` for code
verification, `SukoonPinLockKit` for app lock, `SukoonIsland.success`
on login, `SukoonDialogs.confirm` for destructive exits. Or one schema:
`SukoonFormSchema` + `SukoonSchemaForm(showIslandSuccess: true)`.

**Home / dashboard**
`SukoonApp(island: true)` + `SukoonGlassNavBar` (or
`SukoonAdaptiveScaffold`) + `SukoonPage` with `SukoonSection`s:
`SukoonStatCard` row, `SukoonLineChart`/`SukoonBarChart`,
`SukoonWidgetStack`/`SukoonWidgetGrid` of home widgets,
`SukoonLearnedQuickActions`, `SukoonBloomIn(index: i)` entrances,
`SukoonPullToRefresh`. Loading: `SukoonSkeletonList`; empty:
`SukoonStates.empty`; offline: `SukoonOfflineBanner` +
`SukoonStates.offline`.

**Wallet / fintech**
Preset `onyxOlive` + dark + `SukoonWalletScreen` (or compose
`SukoonBalanceHero` + `SukoonWalletActions` + `SukoonAssetTile` list).
Money movement: `SukoonSendSheet`/`showSukoonTransferSheet`, confirm
with `SukoonSlideToConfirm`, celebrate with
`SukoonConfettiShapes.celebration`, notify via `SukoonWalletIsland.*`
and `SukoonNotify.show`. Privacy: `SukoonPrivacyBlur`. Pay:
`SukoonPaySheet` + `SukoonPassStack`. Template:
[templates/wallet_app.dart](templates/wallet_app.dart).

**AI chat**
`SukoonAIChatScreen` + `onSend` → your API; `SukoonAIStyle.warmDark`
for dark. Custom: `SukoonAIComposer` + `SukoonMarkdownText` +
`SukoonCodeBlock` + `SukoonThinkingIndicator`. Template:
[templates/ai_chat_app.dart](templates/ai_chat_app.dart).

**Settings**
`SukoonGroupedList` + `SukoonToggleTile`/`SukoonSliderTile`/
`SukoonSettingsTile`, `SukoonPresetPicker` for theme,
`SukoonSegmentedControl` for mode, `SukoonNotificationCenter` as the
notifications screen, quiet-hours toggle wired to
`SukoonQuietHours.night`, sound toggle wired to
`SukoonSounds.instance.enabled` (default off), haptics toggle wired to
`SukoonHaptics.enabled`. Advanced: embed `SukoonStudio` as a
"customize" screen.

**Shop / catalog**
`SukoonSmartSearch` + `SukoonFilterSortBar` + grid of
`SukoonProductCard` + `showSukoonCartSheet` + `SukoonCheckoutSummary` +
`SukoonSlideToConfirm(style: glass)` in a `showSukoonDetentSheet` +
`SukoonNotify.show` order confirmation + `SukoonStates.noResults`.
Template: [templates/shop_app.dart](templates/shop_app.dart) — this
exact flow, working.

**Social / messaging**
`SukoonChatBubble` list + `SukoonChatComposer` + `SukoonTypingIndicator`
+ `SukoonReactionBar` (long-press via `SukoonContextMenu`) +
`SukoonVoiceNote` + `SukoonStoryViewer` + `SukoonPresenceAvatar` +
`SukoonIsland.message` for incoming messages while in-app,
`SukoonNotify` for the persistent center.

**Health / habits / focus**
`SukoonActivityRings`, `SukoonHabitTracker`, `SukoonStreakFlame`,
`SukoonXpBar`, `SukoonFocusTimer` (+ island focus activity),
`SukoonGauge`, `SukoonEmojiRating` for mood check-ins.

## 8.5 Sukoon v7 mega modules (14 modules, 258 new types)

Everything is exported from the single import. Modules live in
`lib/src/sukoon/modules/` with per-module barrels; exact signatures are in
`docs/API_REFERENCE.md` (v7 section) and snippets in `docs/COOKBOOK.md`.
Sample/demo data classes (`SukoonCommerceSamples`, `SukoonSocialSamples`,
`SukoonFoodSamples`, `SukoonTravelSamples`) exist for prototyping — wire
real data through callbacks before shipping.

| Module | Use for | Entry points |
|---|---|---|
| commerce | shop apps | `SukoonCommerceProductPage`, `SukoonCommerceCartView`, `SukoonCommerceCheckout`, `SukoonCommerceOrderTracking`, `SukoonCommerceReviews` |
| social | feeds | `SukoonSocialPostCard`, `SukoonSocialStoriesTray`, `SukoonSocialComments`, `SukoonSocialProfileHeader` |
| food | delivery | `SukoonFoodRestaurantCard`, `SukoonFoodMenu`, `SukoonFoodDishCustomizer`, `SukoonFoodDeliveryTracking` |
| travel | booking | `SukoonTravelFlightCard`, `SukoonTravelSeatPicker`, `SukoonTravelBoardingPass`, `SukoonTravelCurrencyConverter` |
| health | fitness | `SukoonHealthActivityDashboard`, `SukoonHealthSleepChart`, `SukoonHealthBmiCalculator`, `SukoonHealthWaterTracker` |
| education | learning | `SukoonEduCourseCard`, `SukoonEduQuiz`, `SukoonEduFlashcards`, `SukoonEduCertificate` |
| finance | money | `SukoonFinanceBudgetPlanner`, `SukoonFinanceLoanCalculator`, `SukoonFinanceWatchlist`, `SukoonFinanceInvoiceCard` |
| productivity | work | `SukoonProdTaskManager`, `SukoonProdCalendarAgenda`, `SukoonProdNotesEditor`, `SukoonProdFileBrowser` |
| media_pro | media | `SukoonVideoChrome`, `SukoonEqualizerVisualizer`, `SukoonPhotoEditorToolbar`, `SukoonMasonryGallery` |
| auth | sign-in | `SukoonAuthFlow`, `SukoonBiometricSheet`, `SukoonPinPadV2`, `SukoonTwoFactorSetup`, `SukoonPasswordStrengthMeter` |
| dataviz | charts | `SukoonHeatmapCalendar`, `SukoonFunnelChart`, `SukoonRadarChart`, `SukoonCandlestickChart`, `SukoonWaterfallChart`, `SukoonBulletChart`, `SukoonTreemapBars` |
| motion_lib | animation | `SukoonAnimate(effect: SukoonEffect.seedBloom, child: …)` (32 effects), `SukoonEffectPlayground`, `SukoonTransitions` |
| a11y_i18n | access | `SukoonFormatters`, `SukoonDigits`, `SukoonTextScale`, `SukoonColorBlindPalette`, `SukoonRtlAudit` |
| smart | inputs | `SukoonAutocompleteField`, `SukoonTagInput`, `SukoonColorWheelPicker`, `SukoonEmojiPicker`, `SukoonTreeView`, `SukoonPagination` |

## 9. State management notes

- Sukoon is **state-framework agnostic**. Widgets are controlled
  (`value`/`onChanged`, `selected`/`onChanged`) — hold state in
  `StatefulWidget`s, `ValueNotifier`s, or your framework of choice
  (Provider/Riverpod/Bloc all work; none is bundled or required).
- Stores/controllers provided: `SukoonNotifyCenter` (ChangeNotifier —
  create once near the root, pass down, `dispose()` it),
  `SukoonSlideToConfirmController`, `SukoonAdaptiveController`,
  `SukoonBatteryAwareness`, `SukoonQuickActionsLearner`,
  `SukoonPomodoroController`, `SukoonSignatureController`,
  `SukoonSwipeDeckController`, `SukoonLottieController`,
  `SukoonKeypadLogic`. Controllers are plain objects: create in
  `initState`/fields, dispose `ChangeNotifier`s.
- App-level settings (preset, themeMode, locale, sounds on/off) belong
  in state **above** `SukoonApp` so changing them rebuilds the shell —
  see `templates/ai_chat_app.dart`.
- Kits with internal demo state (wallet, AI chat, camera, control
  center…) manage themselves and report through callbacks. If you need
  full control, compose the pieces instead of the whole kit screen.
- Persist with whatever you already use (`shared_preferences`, Hive,
  your backend). Sukoon stores nothing on disk by itself.

## 10. Platform setup (Android)

The UI needs **zero** platform setup. Two optional host channels unlock
sounds and battery awareness; without them both are silent no-ops.
Reference implementation: `example/android/app/src/main/java/com/sukoon/sukoon_demo/MainActivity.java`
— copy that pattern into your `MainActivity`.

| Channel | Method | Args → Result | Used by |
|---|---|---|---|
| `sukoon_ui/sounds` | `play` | `{name: String, volume: double}` → `null` | `SukoonSounds`, `SukoonSoundComposer`. Host plays `flutter_assets/packages/sukoon_ui/assets/sounds/<name>.wav` via SoundPool |
| `sukoon_ui/battery` | `getLevel` | → `int` percent (or `null`) | `SukoonBatteryAwareness` (effect budget). Host reads `BatteryManager.BATTERY_PROPERTY_CAPACITY` |

Sound names: `tap`, `toggle_on`, `toggle_off`, `success`, `error`,
`bloom`, `tick` (+ pack v2: `island_pop`, `shutter`, `coin`, `level_up`,
`heartbeat`). All WAVs are original/synthesized and bundled in the
package; the host only needs SoundPool playback (full Java + Kotlin
snippets in [docs/EFFECTS_AND_SOUND.md](docs/EFFECTS_AND_SOUND.md)).

Other platform notes:

- **Fonts/shaders/Lottie**: bundled in the package, declared in its
  pubspec. Do not re-declare them in the app.
- **Min SDK / compile SDK**: standard current Flutter defaults work;
  the example uses AGP 9.3.1 / Kotlin 2.4.20. No manual
  coroutines/lifecycle declarations — Gradle brings them transitively
  through the Flutter embedding.
- **Release build**: `flutter build apk --release` (or appbundle) on a
  normal machine. Sign with your own keystore for distribution; the
  repo's demo APK is debug-signed and arm64-only (see §12).

## 11. Design do / don't

**Do**

- One preset per app identity; let dark mode be the preset's own dark
  scheme. Use `onyxOlive`+dark for money, `sukoon` for calm general.
- Petal corners everywhere (`SukoonRadius.petal`, themed M3 shapes do
  this for you). Page padding `SukoonSpacing.page`, section gaps
  `SukoonSpacing.xl`/`xxl` (or just `SukoonPage`).
- Matte stone surfaces for content; glass (glass components, frosted
  material) only floating over color/imagery (nav bar, island, hero
  overlays). One glass layer per screen region is plenty.
- Golden seed as a *sparing* accent: seed dot, progress tip, selected
  marker — not backgrounds or body text.
- Seed Bloom motion: `SukoonBloomIn` staggers, `SukoonBloomRoute`
  navigation, `SukoonMotion` curves for custom animation. Shape
  settles; position does not bounce.
- Island for live/ongoing things, `SukoonNotify` for notifications,
  toast for tiny confirmations, dialog only when a decision is required.
- Slide-to-confirm for irreversible/money actions; normal buttons else.
- Arabic-first copy with English labels passed where needed; test RTL
  mirroring and 1.3× text scale (`SukoonGuard` helps in debug).

**Don't**

- Don't import `material.dart`, add a second design system, or override
  the theme with raw `ThemeData` colors — presets/dark mode will break.
- Don't hard-code hex colors or pixel radii in screens; use
  `context.colors` + tokens.
- Don't stack glass on glass, shaders behind scrolling lists, or
  confetti on routine actions. Calm is the brand.
- Don't enable UI sounds by default, and don't ship demo data
  (wallet balances, AI replies, camera) as if real.
- Don't imitate another OS's proprietary assets (SF Pro, Apple logos,
  Dynamic Island branding) — Sukoon's island/glass are original
  interpretations; keep them that way.
- Don't invent Sukoon APIs. Check API_REFERENCE; if missing, compose
  from M3 + tokens.

## 12. Troubleshooting

| Symptom | Cause & fix |
|---|---|
| `The name 'FilledButton' is defined in the libraries …` / duplicate imports | You imported both `material.dart` and `sukoon_ui.dart`. Remove `material.dart` — Sukoon re-exports M3. |
| Island never appears | `SukoonApp(island: true)` not set (or you used plain `MaterialApp` without `SukoonIslandHost`). `SukoonNotify` falls back to banner; raw `SukoonIsland.*` needs the host. |
| Sounds never play | Expected until you (1) set `SukoonSounds.instance.enabled = true` **and** (2) implement the `sukoon_ui/sounds` host channel (§10). |
| Battery budget always `full` | `sukoon_ui/battery` host channel missing (§10) — safe fallback by design. |
| `NoClassDefFoundError: Lkotlinx/coroutines/flow/StateFlowKt;` at launch | Hand-packaged APK missing transitive AndroidX/coroutines classes (this bit the v4 demo). With Gradle (`flutter build apk`) it cannot happen — coroutines arrive via `androidx.lifecycle`. If you package manually, resolve the **full** dependency tree and verify class *definitions* in dex (`tool/check_apk_dex.py` in this repo). See [BUILD_NOTES.md](BUILD_NOTES.md). |
| Install fails: `Targeting R+ requires the resources.arsc … stored uncompressed and aligned on a 4-byte boundary` (`-124`) | Hand-zipped APK: `resources.arsc` (and native `.so`) must be `ZIP_STORED`, then `zipalign -f -p 4`, then sign, then verify (`apksigner verify`, `zipalign -c -v 4`). Gradle builds do this for you. Pipeline: [BUILD_NOTES.md](BUILD_NOTES.md). |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` / signature mismatch | Demo APKs are **debug-signed**. Uninstall the old build before installing a differently-signed one; use one consistent key across versions you distribute. |
| App installs but is huge / arm64-only | The repo demo APK is arm64-only by design. Your own `flutter build apk --release` / `appbundle` builds all ABIs unless you split. |
| Text looks wrong / font missing | Don't declare your own `SukoonSans`/`SukoonArabic` families — they ship in the package. If you overrode `theme:`, build from `SukoonTheme.light()/dark()` to keep typography. |
| Slide-to-confirm won't confirm | Release below `threshold` (0.85) springs back by design; `onConfirmed: null` or `enabled: false` disables. After confirming once it stays confirmed until `controller.reset()`. |
| Notification stored but nothing pops | Quiet hours held it (`SukoonNotify.show` returned `SukoonNotifyChannel.silent`), or channel was `silent`. Critical priority breaks through quiet hours. |
| Analyzer: `The argument type 'String' can't be assigned to 'double'` on `SukoonStatCard` | `value` is a `double` (animated count-up); put units in `suffix`. Similar traps: `SukoonPassStack.passes` is `List<SukoonWalletPass>`, `SukoonChipGroup.selected` is `Set<int>`, `SukoonSegmentedControl.segments` is a list of records. |

## 13. Verify your work (do this before declaring done)

```bash
flutter pub get
flutter analyze        # must be clean
flutter test           # if you added tests
```

Class-name existence check (every Sukoon class name you mention must exist in
the library) — run against this repo:

```bash
python3 - <<'PY'
import re, glob, sys
lib = set()
for f in glob.glob('lib/src/sukoon/**/*.dart', recursive=True):
    lib |= set(re.findall(r'\b(Sukoon[A-Z]\w*)', open(f).read()))
missing = set()
for f in ['AI_AGENT_GUIDE.md', 'docs/COOKBOOK.md', 'docs/API_REFERENCE.md']:
    for name in re.findall(r'\b(Sukoon[A-Z]\w*)', open(f).read()):
        if name not in lib:
            missing.add((f, name))
print('MISSING:', sorted(missing) if missing else 'none')
sys.exit(1 if missing else 0)
PY
```

Then run the app (or at minimum the closest template) and eyeball:
RTL mirroring, dark mode, island behavior, and one full user flow
end-to-end. Report honestly what you could not verify on a device.

## 14. Paste-ready prompt (give this to another AI agent)

```text
Build me a complete Flutter app using Sukoon UI v7, a design-system
library (Material 3 fork + liquid glass + floating island, Arabic RTL
first). Repository: https://github.com/sasahussein01/sukoon-ui

First read AI_AGENT_GUIDE.md in the repo root completely, then
docs/API_REFERENCE.md for exact class names/parameters and
docs/COOKBOOK.md for copy-paste snippets. Start from the closest file in
templates/ (ai_chat_app.dart, wallet_app.dart, shop_app.dart).

Rules:
- Add the git dependency (ref: v73.0.1) exactly as in AI_AGENT_GUIDE.md §2.
- Import ONLY package:sukoon_ui/sukoon_ui.dart — never material.dart.
- Wrap the app in SukoonApp(island: true, preset: …, locale: Locale('ar')).
- Use Sukoon components/kits and themed Material 3 widgets; use
  SukoonSpacing/SukoonRadius/context.colors tokens, no hard-coded colors.
- Notifications via SukoonNotify + SukoonNotificationCenter; live
  activities via SukoonIsland; irreversible actions via
  SukoonSlideToConfirm; states via SukoonStates.
- Never invent a Sukoon class or parameter — verify in API_REFERENCE.md.
- Wire real data/logic through callbacks; demo data must not ship as real.
- Sounds off by default. Run flutter analyze and fix everything.

My app: <DESCRIBE YOUR APP, SCREENS, AND FEATURES HERE>
```

## 15. ملخص بالعربية

**سكون UI** مكتبة تصميم Flutter كاملة (الإصدار 8.0.0، مع حزم SwiftUI/Compose/React Native/Web/رموز في `packages/` — §1.5): تطوير لسورس
Material 3 نفسه + زجاج سائل + جزيرة عائمة للإشعارات والأنشطة الحية +
١٠ ثيمات جاهزة + عربي وRTL أولًا. الاستيراد واحد فقط:
`import 'package:sukoon_ui/sukoon_ui.dart';` — ولا تستورد
`material.dart` بجانبه أبدًا.

- **التثبيت**: تبعية git على `ref: v73.0.1` (§2)، ثم
  `SukoonApp(island: true, preset: SukoonPreset.sukoon, locale: Locale('ar'), home: …)`.
- **الثيمات**: `sukoon` الافتراضي، `onyxOlive` الداكن للمحافظ والمال،
  و٨ غيرها (§3) — كلٌّ منها فاتح وداكن، ويُبدَّل حيًّا بـ
  `SukoonPresetPicker`.
- **أهم المكوّنات**: أزرار وسلايدرات Material 3 بهوية سكون،
  `SukoonSlideToConfirm` (اسحب للتأكيد، جديد 6.2) للأفعال التي لا
  رجعة فيها، نظام الإشعارات `SukoonNotify` + مركز الإشعارات
  `SukoonNotificationCenter` + ساعات الهدوء `SukoonQuietHours`،
  الجزيرة `SukoonIsland` للأنشطة الحية، حوارات وأوراق
  (`SukoonDialogs`/`SukoonSheets`/`showSukoonDetentSheet`)، نماذج
  (`SukoonSchemaForm`)، رسوم بيانية، محفظة كاملة
  `SukoonWalletScreen`، محادثة ذكاء اصطناعي `SukoonAIChatScreen`،
  ويدجت ومركز تحكم وشاشة قفل ودفع وكاميرا، وحزمة 6.2: حالات
  `SukoonStates`، بحث ذكي `SukoonSmartSearch`، فلترة وترتيب
  `SukoonFilterSortBar`، معالج `SukoonWizard`، وغيرها (§6–§7).
- **ابدأ من قالب جاهز**: `templates/ai_chat_app.dart` أو
  `templates/wallet_app.dart` أو `templates/shop_app.dart` — ملف واحد
  كامل يعمل فورًا.
- **قواعد ذهبية**: لا تخترع كلاسات — تحقق من
  `docs/API_REFERENCE.md`؛ استخدم التوكنز لا الألوان الصلبة؛ الأصوات
  معطّلة افتراضيًا وتحتاج قناة أندرويد (§10)؛ البيانات التجريبية في
  المحفظة والمحادثة محاكاة ويجب ربط بيانات حقيقية عبر الـ callbacks؛
  وشغّل `flutter analyze` قبل اعتبار العمل منتهيًا (§13).
- **لإرسالها لوكيل آخر**: انسخ البرومبت الجاهز في §14 وأرسله مع رابط
  المستودع.

## 16. Documentation map

| File | What it is |
|---|---|
| [AI_AGENT_GUIDE.md](AI_AGENT_GUIDE.md) | This guide — start here (AI agents) |
| [llms.txt](llms.txt) | Machine-readable repo map |
| [docs/API_REFERENCE.md](docs/API_REFERENCE.md) | All 758 public Sukoon declarations, generated from source |
| [docs/COOKBOOK.md](docs/COOKBOOK.md) | Copy-paste snippets for everything |
| [templates/](templates/) | 3 runnable single-file starter apps |
| [example/](example/) | Full demo app (see [example/README.md](example/README.md)) |
| [README.md](README.md) | Human-facing overview (Arabic + English) |
| [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md) · [docs/BEGINNER.md](docs/BEGINNER.md) | Getting started / beginner guide |
| [docs/COMPONENTS.md](docs/COMPONENTS.md) · [docs/THEMING.md](docs/THEMING.md) · [docs/MOTION.md](docs/MOTION.md) | Components, theming, motion |
| [docs/ISLAND.md](docs/ISLAND.md) · [docs/WALLET.md](docs/WALLET.md) · [docs/FORMS.md](docs/FORMS.md) | Island, wallet, forms deep-dives |
| [docs/EFFECTS_AND_SOUND.md](docs/EFFECTS_AND_SOUND.md) · [docs/SHADERS.md](docs/SHADERS.md) · [docs/ADAPTIVE.md](docs/ADAPTIVE.md) · [docs/EXPORTS.md](docs/EXPORTS.md) · [docs/ELEVATION.md](docs/ELEVATION.md) | Effects/sound, shaders, adaptive, exports, elevation |
| [docs/RECIPES.md](docs/RECIPES.md) · [docs/MIGRATION_FROM_MATERIAL.md](docs/MIGRATION_FROM_MATERIAL.md) | Screen recipes, migrating from Material |
| [docs/V6_2.md](docs/V6_2.md) · [docs/V6.md](docs/V6.md) · [docs/V5.md](docs/V5.md) · [docs/V4.md](docs/V4.md) | Release notes per version |
| [CHANGELOG.md](CHANGELOG.md) · [BUILD_NOTES.md](BUILD_NOTES.md) | Changelog, APK packaging notes |


## 9. v9 Agent-app luxury recipe (follow exactly)

To build an AI-agent app that looks like a global-company product,
do NOT hand-roll layout. Use the kit — measurements are baked in:

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const SukoonAgentApp(userName: 'أحمد'));
```

That one line gives: charcoal luxury theme, history drawer, model
picker, reasoning blocks, tool-call rows with `+added -removed`
diff pills, executed/file-written cards, syntax-highlighted code,
files-changed bar with Apply, queue/steer menu, fork divider,
error card, and the professional composer (attach, model pill,
mic, voice→send morph, stop while generating, token counter).
Feed real data via `initialMessages` (`SukoonAgentMessage.user/
assistant`, `SukoonToolCall`, `SukoonFileChange`) and callbacks
`onSend`/`onStop`. For custom screens compose `SukoonAgentThread`
+ `SukoonComposerPro` inside `SukoonLuxuryPage`.

Anti-ugly rules: 20px page margins, 16–24px section rhythm, hairline
borders, mono font only for paths/code, diff green/red only in
pills, one accent (gold seed dot), Arabic labels with LTR mono
paths, never pure black/white surfaces — use `SukoonLuxury.agentDark()`
or `.calmLight()`. Run `SukoonGuardV2.checkAll(theme)` in debug.

### Any icon/logo inside the island (2 lines)

```dart
SukoonLogoNotify.show(context,
  brand: SukoonBrand.gmail, title: 'بريد جديد', subtitle: 'من فريق سكون');
```

Custom widget/avatar: `SukoonLogoNotify.show(context, leading: MyLogo(), title: …)`.
Presets: `SukoonLogoIslandPresets.gmailNewMail() / githubPrMerged() /
whatsappMessage() / spotifyPlaying() / agentDone()`.

### Connect buttons & language chips (logo automatic)

```dart
SukoonConnectButton(brand: SukoonBrand.gmail, onPressed: connectGmail)
SukoonLanguageChip.forFile('lib/main.dart')
SukoonBrandIcon(SukoonBrand.python, size: 28, variant: SukoonBrandIconVariant.tile)
```


## 17. v10 API integrations (optional adapter packages)

Core stays light. Add only needed adapters from `packages/` (git path
deps, ref v73.0.1). Full matrix: `docs/INTEGRATIONS.md`; per-package
README has platform setup (manifest/plist) — always do that setup.

- Device: `sukoon_device` — `SukoonConnectivity.watchIsland(context)`,
  `SukoonBattery.bindAdaptive(controller)`,
  `await SukoonBiometric.authenticate(context)`,
  `SukoonPermissions.request(context, Permission.camera)`,
  `SukoonSystemNotifications.show(...)` (mirrors to island+center),
  `SukoonDeepLinks.watch(context, onLink: ...)`, `SukoonShare.text(...)`.
- Media: `sukoon_media` — `SukoonScannerScreen(onResult: ...)`,
  `SukoonQrCode(data: ...)`, `SukoonNetworkImage(url)`,
  `SukoonAudioPlayer` + view, `SukoonVideo`, `SukoonRive.asset(...)`,
  `SukoonCelebration.celebrate(context)`, animate presets
  `widget.bloomIn()`.
- Data: `sukoon_data` — `SukoonApiClient(baseUrl:, context:)` typed
  get/post with retry/cache/Arabic island errors;
  `SukoonLiveStream(url).agentTokens()`; `SukoonRouter.create(...)`
  with auth guard; `SukoonRiverpodApp`; `SukoonMarkdown(data)`.
- Backend: `sukoon_backend` — `SukoonSupabase.init(url:, anonKey:)` or
  `SukoonFirebase.init()`; no config = safe demo mode;
  `SukoonAuthGate(home: ...)`; FCM push lands on island with brand logo.
- Rules: never add plugins to core; guard every device call; Arabic
  error copy; verify with `flutter analyze` in the adapter package.


## 18. v11 — Build a luxury phone app / luxury website (playbooks)

Sukoon is a LIBRARY, not an app. Your job as an agent: compose library
APIs so the result looks like a global-company product automatically.
Never hand-roll buttons/cards/colors; never copy demo screens.

### 18.1 Luxury phone app in 6 steps
1. Depend on sukoon_ui `ref: v73.0.1` (§2). One import only.
2. Shell: `SukoonLuxuryApp(title: ..., home: ...)` — island, ⌘K
   palette (pass `commands:`), DevTools in debug come free.
3. Navigation: `SukoonAdaptiveShell`/`SukoonDashboardShell` with
   `SukoonShellDestination`s — phone pill, tablet rail, web sidebar,
   TV focus tiles, watch list, automatically.
4. Screens from kits, not raw widgets: wallet (§wallet), agent
   (`SukoonAgentAppV2`), social/health/commerce modules, forms,
   notifications (`SukoonNotify` + island logos), emoji
   (`SukoonEmojiButton`, `SukoonBigEmojiBubble`).
5. Luxury rules: page padding 16–24, 8pt rhythm, petal corners,
   one primary + gold accents, big calm headlines, tabular money
   numbers, Seed Bloom motion only, Arabic RTL first.
6. Verify: `flutter analyze`, widget tests, golden screenshots at
   390x844 inspected visually, APK dex/arsc checks (§troubleshooting).

### 18.2 Luxury website in 6 steps
1. Use `packages/sukoon-web`: link `src/sukoon.css`, set
   `<html dir="rtl" data-preset="sukoon" data-theme="light">`.
2. Start from a template in `templates/web/` (landing, dashboard,
   store, agent, portfolio, saas-pricing) — HTML or React twin.
3. Compose `sk-*` classes / React components (parity table in
   `packages/sukoon-web/README.md`): topnav, hero, pricing, agent
   cards, wallet cards, command palette (⌘K), island, emoji picker.
4. Presets/dark/RTL are attributes only — never fork the CSS.
5. Responsive: container max 1120, breakpoints 600/1024, bottom nav
   on mobile, sidebar on desktop (dashboard template shows how).
6. Verify: `tsc --noEmit` for React; open templates in a browser and
   eyeball RTL/dark/presets.

### 18.3 v11 API map
Studio Pro `SukoonStudioPro` · DevTools `SukoonDevToolsOverlay` ·
Palette `showSukoonCommandPalette` · Collaboration
`SukoonPresenceStack`/`SukoonLiveCursors`/`showSukoonCollabShareSheet` ·
Adaptive `SukoonAdaptiveShell`/`SukoonTwoPane`/`SukoonDeviceFrame` ·
Growth `SukoonCoachTour`/`SukoonAnalyticsDashboard` ·
Content `SukoonInvoiceDoc`/`SukoonLandingPage`/`SukoonStorefront` ·
Spatial `SukoonTiltCardV2`/`SukoonParticleField`/`SukoonMagneticDock` ·
Voice `SukoonVoiceOrb`/`SukoonVoiceCommandSheet` ·
Sync `SukoonSyncQueueManager`/`SukoonConflictSheet` ·
Emoji `SukoonEmojiPicker`/`SukoonEmojiText`/`SukoonStickerPack`
(docs/EMOJI.md — Fluent Emoji MIT; user Telegram packs are imported
by their owners via `SukoonStickerPack.fromAssets/fromUrls`).

## 19. v12 — Fonts, more libraries, professional

### 19.1 Fonts (use these, never bundle SF Pro)
- Registry: `SukoonFonts.all` (20 OFL families), picker:
  `SukoonFontPicker(selectedId:, onChanged:)`, apply:
  `SukoonFontTheme.applyPairing(theme, SukoonFonts.luxury)` or
  `.apply(theme, fontId)`. Pairings: luxury/editorial/tech/soft/
  royal/iphoneLike. Arabic letter-spacing must stay 0.
- iPhone look: `SukoonFonts.iphoneLike` names the Apple *system*
  font first (real SF on iOS/macOS, legally from the OS) and falls
  back to Inter + IBM Plex Sans Arabic elsewhere. NEVER download,
  bundle, or redistribute SF Pro/SF Arabic (Apple proprietary).
  Web stack: `-apple-system,'SF Pro Text','SF Arabic',Inter,sans-serif`.
  SwiftUI: `.system` design. See docs/FONTS.md.
- Web fonts: `packages/sukoon-web/src/fonts.css` (`--sk-font-*`)
  + React `SukoonFontPicker`.

### 19.2 New adapter packages (add only what you need)
- Maps: `packages/sukoon_maps` — `SukoonMap`, seed pins, routes,
  `SukoonClusterer`, `SukoonPlaceCard`. Tiles need network.
- Documents: `packages/sukoon_docs` — real Arabic PDF invoice/report
  (embedded font), Excel/CSV/Zip export, guarded print/share.
- Storage: `packages/sukoon_store` — `SukoonStore`, `SukoonSecureVault`,
  `SukoonDI.setupStorage()`, TTL cache, settings.
- Data+: Bloc calm states, easy_localization ar/en, Arabic relative
  time/money/timezones in `sukoon_data`.
- Media+: photo gallery, Arabic calendar, fl_chart, OTP, country
  picker, skeletons, guarded cropper in `sukoon_media`.
- Read each package README for platform setup before wiring.

### 19.3 Professional
- CI: `.github/workflows/ci.yml`; monorepo: `melos.yaml`;
  budgets/checklists: `docs/PROFESSIONAL.md`;
  size: `python3 tool/bundle_report.py`.
- Mega adapters: `packages/sukoon_plus` — streaming AI providers
  (OpenAI/Anthropic/Gemini, mock mode, keys via secure callback),
  IAP/Stripe/AdMob/Sentry/analytics, Arabic TTS/STT, in-app browser,
  device info, NFC, Chewie video, home widget/quick actions.
  Guarded + mock by default; read its README for account setup.

## §20 v13 — الهوية أولًا (إلزامي)

قبل أي شاشة اقرأ `docs/IDENTITY_V2.md` وطبّق قائمة ضد-العام:
لا مستطيلات بيضاء مسطّحة، لا بطاقات Material عامة، لا تنقّل سفلي
قياسي. استخدم عناصر التوقيع `SukoonSig*` (زر بقلب بذرة، مفتاح
قطرة، سلايدر ساق، قاعدة بذرة، بطاقة بشقّ بذرة وحافة شفقية) حتى
تُعرف الشاشة كسكون من صورتها المصغّرة. Lottie: `SukoonLottie`
و`SukoonLottieGallery` (docs/LOTTIE.md). السلاسة: `SukoonSmooth.apply()`
وفيزياء التمرير وانتقالات البتلة (docs/PERFORMANCE.md). الحزم
الاختيارية الجديدة: sukoon_motion_plus / sukoon_ml /
sukoon_backend_plus / sukoon_maps_plus — أضف ما تحتاجه فقط.


## §21 v14 — Glass Island identity (mandatory for new screens)

Read `docs/IDENTITY_V3.md` + `docs/V14.md` before any new screen.
Identity V3 replaces the v13 glow/aurora material (user rejected glow:
"too much glow looks ugly, drop glow entirely").

**Anti-glow rules:** no coloured halos/glow shadows, no aurora gradient
borders/pools, no neon, no orbs, no gradient text on identity surfaces.
Depth = frosted matte glass (blur ≈18, saturate ≈1.12, white tint,
1px hairline edge) + one soft neutral-olive shadow over a quiet
sage/ivory wash backdrop. One deep-olive fill per zone (primary action
or selected dock item); black fill only for the island (and selected
chip); gold seed is a small functional half-dot, never decoration.
Petal radius 30/30/30/12 (small 20/20/20/9), seed corner bottom-start,
RTL-flipped; pills for island/dock/input/toggle. Motion settles
(~380ms ease-out), never bounces or shimmers. Blur budget: backdrop +
dock + island + visible cards + one sheet/dialog; never per-item blur
in lists; skip blur over flat colour (use strong tint). Accessibility:
contrast over the worst-case backdrop, solid-surface fallback under
reduce-transparency, ≥48dp targets, gold focus outline.

**Flutter API:** `SukoonGlassTokens`, `SukoonGlassSurface`,
`SukoonGlassButton`, `SukoonGlassToggle`, `SukoonGlassSlider`,
`SukoonGlassInput`, `SukoonGlassChip`, `SukoonGlassDock`,
`SukoonIslandV4` (states compact/expanded/split), `SukoonGlassStudio`,
`SukoonIslandStudio`, `SukoonBackdropGallery`. Presets: ivory glass,
sage glass, onyx-olive glass, midnight glass.

**Web API:** CSS `sk-glass-backdrop/surface/card/seed/island/dock/btn/
toggle/slider/input/chip/sheet/dialog/toast`, tokens `--sk-glass-*`,
presets `data-preset="ivoryGlass|sageGlass|onyxOliveGlass|midnightGlass"`;
React `SukoonGlassSurface/Backdrop/Seed/Button/Toggle/Slider/Input/
Chip/Dock/Sheet/Toast` + `SukoonIsland` (+`SukoonIslandBars`).

**Recipes:**
- Home: glass backdrop → black island (compact, or expanded for
  now-playing) → hero `SukoonGlassSurface` (balance + seed + olive
  primary button) → glass action tiles → glass dock (olive selection).
- Controls/settings: glass surface rows, `SukoonGlassToggle` (seed in
  thumb), `SukoonGlassSlider`, frosted pill `SukoonGlassInput`, chips
  with black selected state.
- Two live activities: island **split** (two mini-pills), never two
  stacked islands. Confirmation: compact island or glass toast.
- Dark: onyx-olive/midnight glass preset; island stays black; glass
  tint turns dark, edge stays a faint hairline.
- Legacy `SukoonSig*` glow surfaces / web `.sukoon-sig` aurora classes:
  compile-compat only — never in new screens.


## v15 — Glass Island, deeper (ref: v18.0.0)

- Prefer `SukoonGlassRefraction` for hero glass surfaces; depth via
  `depthLevel` 1–3, `petal: true`, `seedDot: true`. Never add glow.
- Island: `SukoonIslandV5(data: SukoonIslandRecipes.call(name: 'سارة'), expanded: true)`
  or drive with `SukoonIslandV5Controller`. Recipes: call, timer,
  charging, faceUnlock, share, recording, navigation, sports, crypto,
  agentWorking, music, compact.
- Completed glass set: SukoonGlassSearchField, SukoonGlassSegmented,
  SukoonGlassProgress(.ring), SukoonGlassAvatar, SukoonGlassListTile,
  SukoonGlassBadge, SukoonGlassFab, SukoonGlassBottomSheetContent,
  SukoonGlassAlertDialogContent, SukoonGlassDateChip, SukoonGlassStepper.
- Flagship kits (full calm screens, simulated data + callbacks):
  SukoonGlassMusicKit, SukoonGlassHealthKit, SukoonGlassHomeKit,
  SukoonGlassBankingKit, SukoonGlassSocialKit, SukoonGlassLearningKit.
- Motion: SukoonGlassShared, SukoonGlassPageRoute, SukoonGlassStagger,
  SukoonGlassMagnifyDock, SukoonGlassPressable; reduced motion = fades.
- A11y/perf: SukoonGlassA11yContrast.minAlphaForAA before placing text
  on busy backdrops; SukoonGlassPerfRegistry for blur budget.
- Web: `.sk-island5[data-kind=...]`, `<SukoonIslandV5>`, glass search/
  segmented/ring/avatar/tile/badge/fab in @sukoon/ui-web 15.0.0.

## v16 — Build a glass app in an hour (ref: v18.0.0)

1. Depend on `ref: v73.0.1`; one import `package:sukoon_ui/sukoon_ui.dart`.
2. Pick a one-liner shell: `SukoonGlassTravelApp`, `SukoonGlassFoodApp`,
   `SukoonGlassCameraApp`, `SukoonGlassMapsApp`, wallet/agent templates in
   `templates/` (travel/food/camera/maps/wallet/agent/shop/social/health).
3. Wrap screens in `SukoonCalmBackdropV16` (meadow/dawn/oliveNight/ivory)
   + `SukoonLightGlassAuto` for perf; glass surfaces via
   `SukoonSeedGlassSurface` / `SukoonGlassRefraction`.
4. Island: `SukoonIslandScrollReactor` for scroll, `SukoonIslandStudioV5`
   to design states and export recipe code; food/travel/maps kits already
   drive island live states — wire callbacks to your provider.
5. Tune glass in `SukoonRefractionPreview`, paste exported tokens.
6. Rules: calm frosted glass, black island, petal + gold seed, NO glow/
   aurora/neon, Arabic RTL first, simulated data stays labeled.


## v17 — Bigger calm (ref: v18.0.0)

Photo-wash backdrop (`SukoonPhotoBackdrop` + `SukoonCalmWashExtractor`),
audio-reactive island (`SukoonIslandAudio` fed by a level stream),
glass shared transitions (`SukoonGlassSharedV17` + `SukoonGlassNavV17`),
flagship kits v2 (`SukoonBankingKitV17`, `SukoonWalletKitV17`,
`SukoonHealthKitV17`, `SukoonSleepKitV17`, `SukoonLearningKitV17`,
`SukoonSocialKitV17`), theme studio export to all platforms
(`SukoonThemeStudioV17` / `SukoonThemeExporter`), shareable recipes
(`SukoonRecipeGallery` / `SukoonShareableRecipe`), optional refraction
shader with fallback (`SukoonRefractionGlass`). Calm glass, black
island, petal + gold seed, no glow. Details: docs/V17.md.


## v18 — Island multi, smart backdrop, photo theme, recipe studio

Use `ref: v73.0.1`. Calm frosted glass, black island, petal + gold
seed, NO glow. Key APIs: `SukoonIslandQueueController` +
`SukoonIslandMulti` (priority queue live activities, split mode),
`SukoonPhotoAnalyzer` + `SukoonSmartBackdrop` (calm crop +
time-of-day wash), `SukoonPhotoThemeEngine.fromPixels/fromPalette`
(full preset, WCAG guard, export Dart/CSS/Kotlin/Swift/RN/JSON),
kits v3 `SukoonTravelKitV18/SukoonFoodKitV18/SukoonCameraKitV18/
SukoonMapsKitV18`, `SukoonRecipeStudio` + `SukoonCommunityRecipe`
JSON files, widgets `SukoonHomeWidget/SukoonLockLiveActivityCard/
SukoonStandByWidget/SukoonWidgetGallery`. Web twins in
`@sukoon/ui-web` 18.0.0. Honest limits: procedural photos/map,
camera chrome only, simulated audio levels, clipboard recipe IO.
See docs/V18.md.

## v19 — Island learns, photo theme+, recipe codegen, kits v4

Use `ref: v73.0.1`. Calm frosted glass, black island, petal + gold
seed, no glow. `SukoonIslandScheduler.withQuietHours(profile:)`
scores live activities from learned usage + context + schedule with
Arabic explanations (`applyToQueue`); `SukoonTravelingGlassElement` /
`SukoonIslandWidgetLockMorph` morph one element island->widget->lock;
photo preset extensions `preset.iconTheme()/widgetThemes()/
harmonyVariants()` + `SukoonAnimatedCalmBackdrop`; kits
`SukoonBankKitV19/SukoonHealthKitV19/SukoonLearningKitV19`;
`SukoonRecipeCodeGenerator.generate(recipe)` returns real Flutter
Dart + web TSX/CSS, `SukoonRecipePlatformPreview` previews
phone/tablet/web. See docs/V19.md.

## v21 — Media + system notifications completion

Use `ref: v73.0.1`. Calm frosted glass, black island, petal + gold
seed, no glow. Headline: notification designer studio (live preview
across shade/lock/island, saved recipes), notification center v21
(grouping by channel/app, search, quick actions), full channel
management + unread-synced badges, playback completion (queue with
reorder/shuffle/repeat, synced lyrics, output picker, sleep timer
with gentle fade), and podcast/radio/audiobook kits (simulated data —
wire real data through parameters/callbacks, never ship demo data).
Native templates: Android RemoteViews (compact/expanded), channel
creation, RemoteInput direct reply, CallStyle calls; iOS Live
Activity Widget Extension template (lock screen + Dynamic Island
compact/expanded/minimal). Verify exact class names/parameters in
docs/API_REFERENCE.md before coding — never invent API. Honest
limits: the Android notification shade is system-owned and cannot be
fully restyled (maximize MediaStyle/RemoteViews/channels instead);
native Kotlin/Swift templates are review-only and were not compiled
in the build environment, so first on-device build is the real
verification; the Dart side no-ops gracefully when the native side is
absent. See docs/V21.md and docs/MEDIA_NOTIFICATIONS.md.


## v24 — delivery prediction, evening, duet, live bundle

Use `ref: v73.0.1`. Calm frosted glass, black island, petal + gold
seed, no glow. `SukoonDeliveryPredictor` learns open-hours per
channel and decides deliver-now/hold/digest (urgent never held);
`SukoonEveningSummaryCard` closes the day; `SukoonUnlockReadSession`
reads the morning summary only after unlock through an app-supplied
biometrics+TTS adapter; `SukoonIslandQuickReplyBar` learns reply
ranking. Music: `SukoonBilingualLyricsView`, `SukoonDuetLyricsView`
+ `SukoonDuetScorer`, `SukoonSkipLearner` re-ranks smart playlists.
Live: delivery/workout/cooking activities + `SukoonLiveShareLink`.
Bundle studio: `SukoonPngIconGenerator` real PNG bytes all sizes,
`SukoonManifestMergeChecker` Arabic merge report. Verify exact
names in docs/API_REFERENCE.md; learning is local/deterministic,
platform services are app adapters. See docs/V24.md.

## v25 — explainable delivery, connected night, deeper music/live

Use `ref: v73.0.1`. Calm frosted glass, black island, petal + gold
seed, no glow. `SukoonDeliveryExplanation` + `SukoonDeliveryExplainCard`
show why a notification delivered/held (factor weights sum to 1);
`SukoonDeliveryCorrectionLearner` learns user overrides per
channel/hour-bucket and exposes its bias in the explanation (urgent
never deferred). `SukoonNightContinuity` carries the evening summary
through `SukoonSleepLive` into a morning unlock-read queue.
`SukoonConversationReplyEngine` + `SukoonReplyTemplateStore` suggest
replies from local context with private editable templates (no
network code). Music: `SukoonLyricsAlignmentEditor` (LRC/JSON),
`SukoonRemoteDuetSession` (clock-sync, latency-adjusted scoring,
transport is an interface), `SukoonWeeklyTasteProfile`. Live:
`SukoonMapEtaLive` confidence interval, `SukoonHeartRateLive`,
`SukoonCookingVoiceLive` Arabic voice intents. Bundle:
`SukoonProjectPackageBuilder` real ZIP + `SukoonManifestPatcher`
idempotent patches. All learning local/deterministic; platform
services are app adapters. See docs/V25.md.


## v26 anti-slop gate (read before building any screen)

Use `ref: v73.0.1`. Before shipping a screen, score it with
`SukoonSlopAudit` (15 items, 0/1/2; total >= 6 = redesign,
ship gate <= 5) and follow docs/ANTI_SLOP.md. Glass is
functional only (island/dock/sheets/media over real content);
solid calm surfaces elsewhere, one sage accent, gold only as
the seed micro-mark. No blobs, glow, gradient headlines,
emoji icons, identical card trios, hype copy, or fake metrics.
Arabic body line-height >= 1.8, never letter-space Arabic,
4px spacing grid, motion 120-240ms. Fix in order: spacing,
color, type, icons, copy, states. Specific Arabic copy with
numbers/names beats vague praise copy every time.

## v27 anti-slop everywhere (read before building any screen)

Use `ref: v73.0.1`. Every legacy hub v11-v26 is rebuilt as an
editorial ledger (`sukoonArchiveHubsV27`, scores 127 -> 33/480 in
docs/ANTI_SLOP.md v27 section). Before shipping a screen: score it
with the 15-item audit (ship gate <=5/30), then run
`python3 tool/slop_checker.py <screenshot.png> --code <dart paths>`
and fix every finding. Glass is functional only (island/dock/
sheets/media); solid surfaces elsewhere; one sage accent, gold
seed micro-mark only; no glow/blobs/gradient text/emoji icons/
cards-in-cards/identical trios/hype/fake metrics; Arabic body
line-height >=1.8 and never letter-space Arabic; 4px grid; real
loading/empty/error/focus states. New APIs: SukoonRejectionPredictor
+ SukoonVoiceExplanation/SukoonVoiceAdapter, SukoonMorningSleepLink,
SukoonDuetScheduler + SukoonDuetLiveAdapter, SukoonPlaylistDeepLink,
SukoonProjectPackagerV27 (real ZIP + PNG icons) +
SukoonProjectBuildCheck. See docs/V27.md.

## v31 kits, personal morning, duet segments, audience tickets

Use `ref: v73.0.1`. Education/finance/productivity interactive
ledger kits (`SukoonEducationKitV31`, `SukoonFinanceKitV31`,
`SukoonProductivityKitV31`, exact permille/piastre math,
`auditInput` slop-clean); health/travel/food templates
(`SukoonTemplatesV31.generateAll()`, 22 files each, pre-publish
check); personal summary time per channel
(`SukoonPersonalSummaryTimeLearner`) + rule week simulation
before applying (`SukoonChannelRuleWeekSimulator`, urgent always
delivers, simulation never applies); duet verse/chorus segment
alignment (`SukoonDuetSegmentAligner`) + WAV PCM16 export from
host samples (`SukoonWavWriter`, library never records); audience
QR-H tickets (`SukoonAudienceTicket`, checksum is not a
signature) + live clap island (`SukoonLiveClapIsland`). Slop diff
runs in CI (`.github/workflows/slop-diff.yml`) with shaded diff
images and an updating PR comment. See docs/V31.md.

## v33 — news/sports/real-estate kits, morning cap, karaoke, seat map, slop history

Use `ref: v73.0.1`. Calm solid surfaces, glass functional only
(island/dock/sheets/media), one sage accent + gold seed micro, no
glow/blobs/gradient headlines/emoji icons/cards-in-cards. News,
sports and real-estate kits (`SukoonNewsKitV33`,
`SukoonSportsKitV33`, `SukoonRealEstateKitV33`) complete the
12-kit map (`SukoonKitMapV33`); matching full project templates
pin `v37.0.0`. Morning delay learning suggests a personal cap
from the user's reaction to delay itself; urgent always delivers.
Karaoke word timing is a labelled estimate; DAW export uses host
samples only. Seat map prices are exact piastres; camera scanning
is a host adapter. Slop scores are recorded per version in
`tool/slop_history.json`; baseline estimates never enter trend
math. Details: docs/V33.md.


## v34 — finance/productivity templates 12/12, morning simulation, measured karaoke, seat zones, slop run

Use `ref: v73.0.1`. Finance and productivity full project
templates (`SukoonTemplatesV34.generateAll()`, 22 files each,
exact basis-point/weighted-permille domain math) complete the
kit map 12/12 (`SukoonKitMapV34`, cross-checked against the real
v30–v34 catalogs). Morning cap links to the actual summary time
(`SukoonMorningCapLinkerV34`, never past 11:00, urgent always
delivers) with a labelled week forecast simulation that applies
nothing. Karaoke word timing can be host-measured and validated
per line (failure stays a labelled estimate); DAW export links
host audio file paths, never invents audio. Seat price zones are
exact piastres with a fair waitlist (offers hold real seats and
expire) and batch entry scanning with Arabic rejection reasons.
Slop history records real measurement runs
(`tool/slop_history.py --record-run`); estimates never enter
trend math. Details: docs/V34.md.

## v37 — social-travel/language/kitchen kits 21/21, morning voice island plan, group karaoke roles, collective consent

Use `ref: v73.0.1`. Kits `SukoonSocialTravelKitV37` (exact
piastre settlement summing to zero; computes only, moves no
money, shares no location), `SukoonLanguageLearningKitV37`
(Leitner boxes, permille retention; not a certified level),
`SukoonKitchenKitV37` (whole grams, declared shortfalls; does
not judge food safety), each state+controller+ledger widget
with `auditInput`. Templates `SukoonTemplatesV37.generateAll()`
(22 files each) complete kit map 21/21 (`SukoonKitMapV37`).
Morning: `SukoonMorningVoiceIslandPlannerV37` builds ONE plan
for live island + voice summary from the same items; unapplied
plans are refused whole by the dispatcher, quiet hours are
rechecked at read time and never spoken inside, urgent always
passes. Group karaoke `SukoonGroupKaraokeRoleDistributorV37`
assigns lead/harmony/unison by least load with per-singer
synced LRC (estimated timing labelled). Pricing
`SukoonCollectiveConsentPricingV37`: declared permille
threshold, everyone at base until it completes, clamp last,
anonymous fairness report. Legacy emoji picker recomposed
`SukoonLegacyEmojiPickerV37` (18 glyphs/page, glyphs are
content not icons). Details: docs/V37.md.

## v38 — games/podcast/social-maps kits 24/24, morning channel learning, live karaoke, adaptive pricing

Use `ref: v73.0.1`. Kits `SukoonGamesKitV38`,
`SukoonPodcastKitV38`, `SukoonSocialMapsKitV38` (sharing off
by default, approximate radius, no coordinate fields), templates
via `SukoonTemplatesV38.generateAll()`, kit map
`SukoonKitMapV38` 24/24. Smart: `SukoonMorningChannelLearnerV38`
(island vs voice, quiet hours island-only, urgent both),
`SukoonLiveKaraokeSessionV38` (role switching at line bounds,
DAW role-track export), `SukoonAdaptiveCollectivePricingV38`
(audience-banded threshold, clamp last, cap never exceeded) +
`SukoonFairnessComparisonV38`. Legacy sunset recompose
`SukoonLegacySunsetDarkV38`. Anti-slop gate still applies:
solid surfaces, functional glass only, one sage accent, gold
seed micro, no glow.

## v40 — tactile controls + island text fix

Use `ref: v73.0.1`. v40 focuses on controls, not new kits:
the anti-slop audit found the remaining screens mostly textual
(ledger lines that pass the gate) while the touch controls
were the weakest identity link. Prefer the v40 controls for
new interactive UI: `SukoonTactileButtonV40`,
`SukoonSeedToggleV40`, `SukoonSeedSliderV40`,
`SukoonSegmentedV40`, `SukoonStepperV40`, `SukoonDialV40`,
`SukoonPressCardV40` — controlled state (`value`+`onChanged`,
or `onPressed`/`onTap`), Arabic-first labels, solid surfaces,
one sage accent, gold seed micro, petal corner, no glow or
gradient selected states, reduced-motion respected, semantics
carry state/value (never colour alone). Verify exact
signatures in the v40 source / docs/API_REFERENCE.md; never
invent parameters. Island fix: `SukoonIslandPillV28` widened
0.72 -> 0.92 with `maxLines: 2` + `softWrap` (same fix in the
v17/v18/v23 private pills, `SukoonSyncIslandPill`,
`SukoonLiveClapIslandPill`); no public API changed, short
island text renders as before. Details: docs/V40.md. Honest
limits: golden renders, debug arm64 APK, v40 not on GitHub
yet at writing time.

## v41 — controls generation 2 + unified seed motion

Use `ref: v73.0.1`. Prefer gen2 controls where they fit:
`SukoonRangeSliderV41` (value `SukoonRangeV41(start,end)`,
`format: String Function(SukoonRangeV41)`), `SukoonTripleSwitchV41`
(exactly 3 options), `SukoonTemperatureDialV41`,
`SukoonLongPressButtonV41` (sensitive actions only; early release
cancels), `SukoonSeedIslandV41` + `SukoonSeedMotionV41` physics
shared with controls. Wallet/music/settings demo hubs show the
recomposition pattern: controls visible, ledger only where it fits.
Details: docs/V41.md. Honest limits: golden renders, debug arm64
APK, v41 not on GitHub yet at writing time.

## v42 — controls generation 3 + seed flight to island

Use `ref: v73.0.1`. Prefer gen3 controls where they fit:
`SukoonRangeSliderV42(values: SukoonRangeV42(...))` (unified
value bubble over both thumbs), `SukoonDualDialV42(temperature:,
humidity:)` (one dial, two physical quantities),
`SukoonQuadSwitchV42(index:, labels:)` (four scene stops),
`SukoonTwoStageLongPressV42(label:, onStage1:, onStage2:)`
(two hold stages; early release cancels, stage 1 is not a
commit), `SukoonSeedConfirmV42(label:, islandMessage:,
onConfirmed:)` (gold seed flies control -> island as a
shared element, then the island shows `islandMessage`).
Health/travel/food demo hubs show the recomposition pattern:
controls visible, ledger only where it fits. Solid calm
surfaces, functional glass only (island/dock/sheets/media),
one sage accent, gold only as a micro seed, no glow.
Details: docs/V42.md. Honest limits: golden renders, debug
arm64 APK, on-device unverified, v42 not on GitHub yet at
writing time.

## v44 — controls generation 5 + multi-undo island

Use `ref: v73.0.1`. Prefer gen5 controls where they fit:
`SukoonScheduledDialV44(temperature:, humidity:, airQuality:,
schedule:, onDialChanged:, onScheduleChanged:)` (triple dial +
scene schedule toggles), `SukoonRangeDistributionV44(min:, max:,
low:, high:, distribution:, onChanged:)` (dual seeds over a
solid distribution curve, exact-edit sheet draft),
`SukoonQuadSceneRoomV44(scenes:, selected:, onChanged:)` (quad
scenes with room-map preview), `SukoonSeedUndoStackV44(actions:,
onUndo:, onRedo:, canRedo:)` (multi-undo stack; island shows
last action). News/sports/real-estate demo hubs show the
recomposition pattern. Solid calm surfaces, functional glass
only, one sage accent, gold micro seed, no glow. Details:
docs/V44.md. Honest limits: golden renders, debug arm64 APK,
on-device unverified.

## v45 — controls generation 6 + selective undo history

Use `ref: v73.0.1`. Prefer gen6 controls where they fit:
`SukoonDayCurveDialV45` (climate dial over a 24h day curve),
`SukoonRangeCompareV45` (range comparing current vs previous
period; `RangeValues` is Sukoon's own export — hide Material's
if both are imported), `SukoonMultiRoomMapV45` (pick a room by
its light), `SukoonUndoHistorySheetV45` (undo any single past
action without unwinding later ones). Solid calm surfaces,
functional glass only, one sage accent, gold micro seed, no glow.

## v46 — controls generation 7 + undo island sync

Use `ref: v73.0.1`. Prefer gen7 controls where they fit:
`SukoonDayCurveEditorV46` (draggable 24h schedule curve;
`points`/`onChanged` full list, snap 0.5, clamp 16–30),
`SukoonRangeCompare3V46` (range comparing three periods;
`RangeValues` is Sukoon's own export — hide Material's if both
are imported), `SukoonRoomLightMapV46` (direct light/warmth
control from the map; `onRoomChanged(id, light, warmth)`),
`SukoonUndoIslandV46` (undo island synced with redo; parent
owns `entries`). Solid calm surfaces, functional glass only,
one sage accent, gold micro seed, no glow. Details:
docs/V46.md. Honest limits: golden renders, debug arm64 APK,
on-device unverified.

## v47 — controls generation 8 + undo island mini history

Use `ref: v73.0.1`. Prefer gen8 controls where they fit:
`SukoonDaySceneCurveV47` (scene points dragged in hour and
temperature; `points`/`onChanged` full list, snap 0.5, clamp
16-30, hours never cross neighbours),
`SukoonRangeCompare4V47` (range comparing four periods;
`RangeValues` is Sukoon's own export — hide Material's if both
are imported), `SukoonRoomClimateMapV47` (light/warmth drag +
sound/temperature steppers; `onRoomChanged(id, room)`),
`SukoonUndoIslandHistoryV47` (undo island with mini history and
swipe-sequential undo; parent owns `entries`). Solid calm
surfaces, functional glass only, one sage accent, gold micro
seed, no glow. Details: docs/V47.md. Honest limits: golden
renders, debug arm64 APK, on-device unverified.

## v48 — controls generation 9 + undo swipe preview

Use `ref: v73.0.1`. Prefer gen9 controls where they fit:
`SukoonSceneTransitionCurveV48` (scene points + transition
duration 0/15/30/60 min; `interpolatedTempAt` exact linear
readout), `SukoonRangeCompareSheetV48` (four-period range +
compare sheet; shares sum exactly 10000bp, draft confirm/cancel;
sheet needs fork MaterialApp localizations),
`SukoonRoomClimateScheduleV48` (per-room schedule chips toggled
independently; `onRoomChanged(id, room)`),
`SukoonUndoSwipePreviewV48` (swipe previews next undo/redo
while dragging, commit threshold 64, parent owns `entries`).
Solid calm surfaces, functional glass only, one sage accent,
gold micro seed, no glow. Details: docs/V48.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified.

## v49 — controls generation 10 + two-step undo preview

Use `ref: v73.0.1`. Prefer gen10 controls where they fit:
`SukoonNextSceneCurveV49` (transition curve; black island strip
previews next scene name/clock/temp/minutes-until, live on drag;
`sukoonNextSceneV49` pure helper with wrap + interpolated temp),
`SukoonRangeCompareExportV49` (four-period compare sheet exporting
CSV/Markdown/text via `sukoonCompareExportV49`; shares sum exactly
10000bp; draft confirm/cancel), `SukoonRoomScheduleCopyV49`
(per-room schedules + copy selected room's schedule to a target room
via `onCopySchedule(sourceId, targetId)`),
`SukoonUndoSwipePreview2V49` (swipe >64px previews one undo step,
>128px previews two naming both; release commits previewed steps,
below threshold cancels; parent owns `entries`). Solid calm
surfaces, functional glass only, one sage accent, gold micro seed,
no glow. Details: docs/V49.md. Honest limits: golden renders,
debug arm64 APK, on-device unverified.

## v50 — controls generation 11 + three-stage undo preview

Use `ref: v73.0.1`. Prefer gen11 controls where they fit:
`SukoonLiveSceneIslandCurveV50` (scene curve; live island rides
the current scene and counts down to the next, live on drag;
`points, currentHour, onChanged, transitionMinutes=30, dark`),
`SukoonRangeCompareFileV50` (four-period compare exporting a real
file object via `onExportFile: ValueChanged<SukoonExportFileV50>`;
host saves/shares, library writes nothing itself;
`periods, min, max, unit, dark`),
`SukoonRoomScheduleCopyDiffV50` (copy a room schedule to another
room with a diff preview before it lands; parent owns `rooms`,
`onChanged` returns the updated list),
`SukoonUndoSwipePreview3V50` (swipe previews one, two, then three
undo/redo steps in stages as the drag deepens, naming each;
release commits the previewed stage, below threshold cancels;
parent owns `entries`, `onUndoSteps`/`onRedoSteps`).
Solid calm surfaces, functional glass only, one sage accent,
gold micro seed, no glow. Details: docs/V50.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified.

## v51 — controls generation 12 + embedded design-director-pro

Use ref: v73.0.1. Prefer gen12: SukoonDualRoomLiveIslandV51,
SukoonRangeCompareBundleV51 (onExportBundle host adapter; library writes
no files), SukoonRoomScheduleMergeV51 (merge never deletes/disables),
SukoonUndoSwipePreview4V51 (64/128/192/256px stages). MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit + pre-ship
before any UI; ship gate score <=5/30; functional glass only.

## v52 — controls generation 13

Use ref: v73.0.1. Prefer gen13: SukoonTripleRoomLiveIslandV52,
SukoonRangeCompareBundleJsonV52 (onExport host adapter; CSV+Markdown+
deterministic JSON manifest, shares sum 10000bp; library writes no
files), SukoonRoomScheduleMergeConflictsV52 (explicit per-conflict
keep-target/use-source), SukoonUndoSwipePreview5V52
(64/128/192/256/320px stages). MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit + pre-ship
before any UI; ship gate score <=5/30; functional glass only.

## v53 — controls generation 14

Use ref: v73.0.1. Prefer gen14: SukoonQuadRoomLiveIslandV53,
SukoonRangeCompareBundleJsonV53 (manifest byte sizes + FNV-1a
checksums, sukoonVerifyBundleManifestV53), sukoonScheduleMergeAutoV53
(explained auto conflict rules; manual resolutions win),
SukoonUndoSwipePreview6V53 (six stages). Read
skills/design-director-pro/SKILL.md before any UI; ship gate ≤5/30.

## v54 — controls generation 15

Use ref: v73.0.1. Prefer gen15: SukoonFiveRoomLiveIslandV54,
SukoonRangeCompareBundleReadmeV54 (bundle with Arabic README +
manifest checksums, sukoonVerifyBundleManifestV54; onExport host
adapter, library writes no files), SukoonRoomScheduleMergeLearnV54
+ SukoonMergeLearnerV54 (learns from manual choices, explains;
manual always wins, cancel teaches nothing),
SukoonUndoSwipePreview7V54 (compact seven stages). Read
skills/design-director-pro/SKILL.md before any UI; ship gate ≤5/30.

## v55 — controls generation 16

Use ref: v73.0.1. Prefer gen16: SukoonSixRoomLiveIslandV55
(six-room live scene island), SukoonRangeCompareBundleReadmeChangelogV55
(export bundle README+CHANGELOG+manifest with checksums + verify;
onExport host adapter, library writes no files),
SukoonRoomScheduleMergeLearnPerRoomV55 (merge learning per room,
explains its decisions; manual always wins),
SukoonUndoSwipePreview8V55 (abbreviated eight-stage undo swipe
preview). Hubs recomposed with controls; screenshots 429-435
planned. MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details: docs/V55.md.
Honest limits: golden renders, debug arm64 APK, on-device
unverified, slop measure pending screenshots.

## v56 — controls generation 17

Use ref: v73.0.1. Prefer gen17: SukoonSevenRoomLiveIslandV56
(seven-room live scene island, two rows 4+3),
SukoonRangeCompareBundleContributingV56 (export bundle
README+CHANGELOG+CONTRIBUTING+manifest with checksums + verify;
onExport host adapter, library writes no files),
SukoonRoomScheduleMergeLearnPerRoomSlotV56 (merge learning per
room and slot, explains its decisions; manual always wins),
SukoonUndoSwipePreview9V56 (abbreviated nine-stage undo swipe
preview with counter). Notes/study/adhkar hubs recomposed with
controls; screenshots 436-442 planned. MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit +
pre-ship before any UI; ship gate score <=5/30; functional
glass only, no glow. Details: docs/V56.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified, slop
measure pending screenshots.

## v57 — controls generation 18

Use ref: v73.0.1. Prefer gen18: SukoonEightRoomLiveIslandV57
(eight-room live scene island, balanced rows 4+4),
SukoonRangeCompareBundleSecurityV57 (seven-file export bundle
README+CHANGELOG+CONTRIBUTING+SECURITY+data.csv+report.md+
manifest with checksums covering SECURITY +
sukoonVerifyBundleManifestV57; onExport host adapter, library
writes no files; FNV-1a is integrity, not a signature),
SukoonRoomScheduleMergeLearnPerRoomSlotDayV57 +
SukoonMergeLearnerV57 (merge learning per room+slot+weekday,
explains its decisions; manual always wins),
SukoonUndoSwipePreview10V57 (ten-stage undo swipe preview,
always-visible counter naming the current stage). Digital
wallet/transport/recipes (dark) hubs recomposed with controls;
screenshots 443-449. MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit +
pre-ship before any UI; ship gate score <=5/30; functional
glass only, no glow. Details: docs/V57.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified.

## v58 — controls generation 19

Use ref: v73.0.1. Prefer gen19: SukoonNineRoomLiveIslandV58
(nine rooms rows 5+4), SukoonRangeCompareBundleCodeOfConductV58
(eight-file bundle incl. CODE_OF_CONDUCT, manifest checksums),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58 (learns per
room+slot+weekday+season, SukoonSeasonV58),
SukoonUndoSwipePreview11V58 (eleven-stage counter + mini dots).
Read skills/design-director-pro/ before any UI; gate ≤5/30.

## v59 — controls generation 20

Use ref: v73.0.1. Prefer gen20: SukoonTenRoomLiveIslandV59
(ten rooms rows 5+5), SukoonRangeCompareBundleSupportV59
(nine-file bundle incl. SUPPORT, manifest checksums +
sukoonVerifyBundleManifestV59), SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59
(learns per room+slot+weekday+season+weather, SukoonWeatherV59
{clear, cloudy, rain, heat, cold}), SukoonUndoSwipePreview12V59
(twelve-stage counter + mini dots). Pharmacy/bookstore/
night-travel (dark) hubs recomposed with controls; screenshots
457-463. MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V59.md. Honest limits: golden renders, debug arm64 APK,
on-device unverified; slop numbers pending measurement.

## v60 — controls generation 21

Use ref: v73.0.1. Prefer gen21: SukoonElevenRoomLiveIslandV60
(eleven rooms rows 6+5), SukoonRangeCompareBundleGovernanceV60
(ten-file bundle incl. GOVERNANCE, manifest checksums +
sukoonVerifyBundleManifestV60), SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60
(learns per room+slot+weekday+season+weather+time bucket,
SukoonWeatherV60 {clear, cloudy, rain, heat, cold},
SukoonTimeBucketV60 {dawn, morning, noon, afternoon, evening,
night}), SukoonUndoSwipePreview13V60 (thirteen-stage counter +
mini dots). Clinic/bakery/cinema-night (dark) hubs recomposed
with controls; screenshots 464-470. MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit +
pre-ship before any UI; ship gate score <=5/30; functional
glass only, no glow. Details: docs/V60.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified; slop
checker new 471-477 6/7 (476 mixed sat 0.26), full history
477 screenshots 470 stable 7 new zero degradation mean 4.30
PASS.

## v61 — controls generation 22

Use ref: v73.0.1. Prefer gen22: SukoonTwelveRoomLiveIslandV61
(twelve rooms rows 6+6), SukoonRangeCompareBundleFundingV61
(eleven-file bundle incl. FUNDING.yml commented template with
no invented accounts, manifest checksums +
sukoonVerifyBundleManifestV61),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61
(learns per room+slot+weekday+season+weather+time bucket+presence,
SukoonPresenceV61 {home, away, guests, sleeping}),
SukoonUndoSwipePreview14V61 (fourteen-stage counter + mini
dots). Optics/laundry/observatory (dark) hubs recomposed with
controls; screenshots 471-477. MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit +
pre-ship before any UI; ship gate score <=5/30; functional
glass only, no glow. Details: docs/V61.md. Honest limits:
golden renders, debug arm64 APK, on-device unverified; slop
numbers pending measurement.

## v62 — controls generation 23

Use ref: v73.0.1. Prefer gen23: SukoonThirteenRoomLiveIslandV62
(thirteen rooms rows 7+6), SukoonRangeCompareBundleCitationV62
(twelve-file bundle incl. CITATION.cff template with no
invented DOI, manifest checksums +
sukoonVerifyBundleManifestV62),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting, SukoonLightingV62 {daylight, warm,
dim, dark, bright}), SukoonUndoSwipePreview15V62
(fifteen-stage counter + mini dots). Barber salon/carpentry
workshop/rooftop night (dark) hubs recomposed with controls;
screenshots 478-484 planned. Demo screens live in
example/lib/v62_gen23_screens.dart (example/lib/v62_screens.dart
is the legacy v6.2 pack). MANDATORY: read
skills/design-director-pro/SKILL.md + anti-slop-deep + audit +
pre-ship before any UI; ship gate score <=5/30; functional
glass only, no glow. Details: docs/V62.md. Honest limits:
golden renders not device captures, debug arm64 APK,
on-device unverified, FNV checksum is content integrity not
a cryptographic signature, CITATION.cff is a template with
no invented DOI, anti-slop skill embedded complete (802
files), not yet on GitHub at writing time; slop checker 6/7 on 478-484 (483 mixed sat 0.261), full history did not complete in 280s.

## v63 — controls generation 24

Use ref: v73.0.1. Prefer gen24: SukoonFourteenRoomLiveIslandV63
(fourteen rooms rows 7+7), SukoonRangeCompareBundleAuthorsV63
(thirteen-file bundle incl. CITATION.cff template with no
invented DOI and an AUTHORS.md template with no invented names,
manifest checksums + sukoonVerifyBundleManifestV63),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity, SukoonActivityV63 {rest, work, exercise, cooking, reading, gaming}),
SukoonUndoSwipePreview16V63 (sixteen-stage counter + mini
dots). Perfumery/stationery/night cafe (dark) hubs recomposed
with controls; screenshots 485-491 generated and visually inspected. Demo
screens live in example/lib/v63_screens.dart; the v63 hub
leads the demo and the v62 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V63.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff and AUTHORS.md are templates with no
invented DOI or names, anti-slop skill embedded complete
(802 files), not yet on GitHub at writing time; slop checker
7/7 pass on 485-491, completed with a longer timeout (--jobs 16, ~374s): 491 screenshots, 477 continuing stable, 14 new, zero degradation, mean score 4.24 — PASS.

## v64 — controls generation 25

Use ref: v73.0.1. Prefer gen25: SukoonFifteenRoomLiveIslandV64
(fifteen rooms rows 8+7), SukoonRangeCompareBundleNoticeV64
(fourteen-file bundle incl. CITATION.cff template with no
invented DOI, an AUTHORS.md template with no invented names
and a NOTICE file, manifest checksums +
sukoonVerifyBundleManifestV64),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodV64
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity+mood, SukoonMoodV64),
SukoonUndoSwipePreview17V64 (seventeen-stage counter + mini
dots). Photography studio/nursery/pottery workshop (dark)
hubs recomposed with controls; screenshots 492-498 generated
and visually inspected. Demo screens live in
example/lib/v64_screens.dart; the v64 hub leads the demo and
the v63 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V64.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff and AUTHORS.md are templates with no
invented DOI or names, anti-slop skill embedded complete
(802 files), not yet on GitHub at writing time; slop checker
7/7 pass on 492-498.

## v65 — controls generation 26

Use ref: v73.0.1. Prefer gen26: SukoonSixteenRoomLiveIslandV65
(sixteen rooms rows 8+8), SukoonRangeCompareBundleThirdPartyV65
(fifteen-file bundle incl. CITATION.cff template with no
invented DOI, an AUTHORS.md template with no invented names,
a NOTICE.md template and a THIRD_PARTY.md third-party
components template with no invented components or licenses,
manifest checksums +
sukoonVerifyBundleManifestV65),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity+mood+energy, SukoonEnergyV65),
SukoonUndoSwipePreview18V65 (eighteen-stage counter + mini
dots). Dental clinic/toy store/zoo at night (dark) hubs
recomposed with controls; screenshots 499-505 generated and
visually inspected. Demo screens live in
example/lib/v65_screens.dart; the v65 hub leads the demo and
the v64 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V65.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff/AUTHORS.md/NOTICE.md/THIRD_PARTY.md are templates
with no invented DOI, names, components or licenses,
anti-slop skill embedded complete (802 files), not yet on
GitHub at writing time; slop checker 6/7 pass on 499-505
(504 mixed classification documented).

## v66 — controls generation 27

Use ref: v73.0.1. Prefer gen27: SukoonSeventeenRoomLiveIslandV66
(seventeen rooms rows 9+8; nine-across cells ≈43px wide on a
390px phone, 82px tall, ≥48px wide from 436px — documented
honestly), SukoonRangeCompareBundleRoadmapV66
(sixteen-file bundle incl. CITATION.cff template with no
invented DOI, an AUTHORS.md template with no invented names,
a NOTICE.md template, a THIRD_PARTY.md third-party
components template with no invented components or licenses,
and a ROADMAP.md roadmap template with commented planned /
in-progress / done placeholders and no invented dates,
milestones or promises, manifest checksums +
sukoonVerifyBundleManifestV66),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusV66
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity+mood+energy+focus, SukoonFocusV66),
SukoonUndoSwipePreview19V66 (nineteen-stage counter + mini
dots). Vet clinic/perfume store/library at night (dark) hubs
recomposed with controls; screenshots 506-512 generated and
visually inspected. Demo screens live in
example/lib/v66_screens.dart; the v66 hub leads the demo and
the v65 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V66.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff/AUTHORS.md/NOTICE.md/THIRD_PARTY.md/ROADMAP.md are templates
with no invented DOI, names, components, licenses or dates,
anti-slop skill embedded complete (802 files), not yet on
GitHub at writing time; slop checker 6/7 pass on 506-512
(511 mixed classification documented).

## v67 — controls generation 28

Use ref: v73.0.1. Prefer gen28: SukoonEighteenRoomLiveIslandV67
(eighteen rooms rows 9+9; nine-across cells ≈43px wide on a
390px phone, 82px tall, ≥48px wide from 436px — documented
honestly), SukoonRangeCompareBundleArchitectureV67
(seventeen-file bundle incl. CITATION.cff template with no
invented DOI, an AUTHORS.md template with no invented names,
a NOTICE.md template, a THIRD_PARTY.md third-party
components template with no invented components or licenses,
a ROADMAP.md roadmap template with no invented dates,
milestones or promises, and an ARCHITECTURE.md architecture
template with no invented structure, manifest checksums +
sukoonVerifyBundleManifestV67),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseV67
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity+mood+energy+focus+noise,
SukoonNoiseV67 {quiet, soft, moderate, loud}),
SukoonUndoSwipePreview20V67 (twenty-stage counter + mini
dots). Sweets shop/furniture store/night garden (dark) hubs
recomposed with controls; screenshots 513-519 generated and
visually inspected. Demo screens live in
example/lib/v67_screens.dart; the v67 hub leads the demo and
the v66 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V67.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff/AUTHORS.md/NOTICE.md/THIRD_PARTY.md/ROADMAP.md/ARCHITECTURE.md
are templates with no invented DOI, names, components,
licenses, dates or structure, anti-slop skill embedded
complete (802 files), not yet on GitHub at writing time.
Slop checker 6/7 pass on 513-519
(518 mixed classification documented).

## v68 — controls generation 29

Use ref: v73.0.1. Prefer gen29: SukoonNineteenRoomLiveIslandV68
(nineteen rooms rows 10+9; ten-across cells ≈39px wide on a
390px phone, 82px tall — documented honestly),
SukoonRangeCompareBundleMigrationV68
(eighteen-file bundle incl. CITATION.cff template with no
invented DOI, an AUTHORS.md template with no invented names,
a NOTICE.md template, a THIRD_PARTY.md third-party
components template with no invented components or licenses,
a ROADMAP.md roadmap template with no invented dates,
milestones or promises, an ARCHITECTURE.md architecture
template with no invented structure, and a MIGRATION.md
migration template with no invented versions, dates or
steps, manifest checksums + sukoonVerifyBundleManifestV68),
SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68
(learns per room+slot+weekday+season+weather+time
bucket+presence+lighting+activity+mood+energy+focus+noise+humidity,
SukoonHumidityV68 {dry, balanced, humid, saturated}),
SukoonUndoSwipePreview21V68 (twenty-one-stage counter + mini
dots). Auto workshop/fish shop/pool night (dark) hubs
recomposed with controls; screenshots 520-526 in the goldens
test. Demo screens live in example/lib/v68_screens.dart; the
v68 hub leads the demo and the v67 hub is reachable from it.
MANDATORY: read skills/design-director-pro/SKILL.md +
anti-slop-deep + audit + pre-ship before any UI; ship gate
score <=5/30; functional glass only, no glow. Details:
docs/V68.md. Honest limits: golden renders not device
captures, debug arm64 APK, on-device unverified, FNV checksum
is content integrity not a cryptographic signature,
CITATION.cff/AUTHORS.md/NOTICE.md/THIRD_PARTY.md/ROADMAP.md/ARCHITECTURE.md/MIGRATION.md
are templates with no invented DOI, names, components,
licenses, dates, structure, versions or steps, anti-slop
skill embedded complete (802 files), not yet on GitHub at
writing time.

## v70 Hero Composer

Build flagship/home screens with `SukoonHeroApp(...)` (world, hero scene, question, hint, buttonLabel, trustBrands) or `templates/hero_composer_app.dart`. Read `skills/sukoon-composition/SKILL.md` first. ref: v73.0.1

## v71 Hero Flow

Animated `SukoonHeroSceneV2` (arc draw-on, traveling seed, parallax,
status island) + `SukoonHeroFlow` (home -> ledger detail -> confirm
sheet -> success island; loading/empty/error/offline states;
parcel/finance/health/travel one-liner flow apps) +
`SukoonLogoSheetDialogV2` (search, detents, grid/list morph,
multi-select, long-press menu) + `SukoonCompositionAuditV2` (measured,
CI-ready). Start from `templates/hero_flow_app.dart`; read
`skills/sukoon-composition/SKILL.md` incl. screenshot critique loop.
Details docs/V71.md + docs/COMPOSITION.md. ref: v73.0.1
