# Sukoon UI v16 for Jetpack Compose — سكون (16.0.0)

Native Android (Kotlin + Jetpack Compose + Material 3) package of Sukoon UI:
the same ten identities, petal corners (28/28/28/10, RTL-mirrored), Seed Bloom
motion, and calm spectacular components as the Flutter library — generated
from the shared `packages/sukoon-tokens/tokens.json` source of truth.

## Install

Not yet published to Maven Central / JitPack. Use it as a composite build or
project module today:

**Option A — includeBuild (recommended for the monorepo)**

```kotlin
// settings.gradle.kts of your app
includeBuild("path/to/sukoon-ui/packages/sukoon-compose")
```

```kotlin
// app/build.gradle.kts
dependencies {
    implementation("com.sukoon:sukoon-ui:16.0.0")
}
```

> Note: composite builds substitute by module name; if substitution does not
> resolve in your setup, use Option B.

**Option B — copy the module**

Copy `sukoon-ui/` into your project, add `include(":sukoon-ui")` to
`settings.gradle.kts`, then `implementation(project(":sukoon-ui"))`.

Requirements: minSdk 24, compileSdk 35, Kotlin 2.0+, Compose BOM 2024.12+.

## Quick start

```kotlin
import com.sukoon.ui.theme.SukoonPreset
import com.sukoon.ui.theme.SukoonTheme
import com.sukoon.ui.components.SukoonButton
import com.sukoon.ui.components.SukoonIslandHost
import com.sukoon.ui.components.rememberSukoonIslandState

setContent {
    SukoonTheme(preset = SukoonPreset.OnyxOlive, darkTheme = true) {
        val island = rememberSukoonIslandState()
        Box(Modifier.fillMaxSize()) {
            SukoonButton(
                text = "ابدأ",
                onClick = { island.show("أهلًا بك", "جزيرة سكون تعمل") },
            )
            SukoonIslandHost(island)
        }
    }
}
```

Full runnable gallery source: [`example/MainActivity.kt`](example/MainActivity.kt)
+ [`example/GalleryScreen.kt`](example/GalleryScreen.kt) — copy both into an app
module that depends on `:sukoon-ui`.

## Theme

- `SukoonTheme(preset, darkTheme, fontFamily)` — 10 presets × light/dark:
  Sukoon سكون، Ocean محيط، Sunset غروب، Violet بنفسجي، Rose وردي، Mono أحادي،
  Aurora أورورا، Pearl لؤلؤي، Midnight منتصف الليل، OnyxOlive زيتوني ليلي.
- `sukoonColorScheme(preset, dark)` if you only need colors.
- `sukoonPetalShape()` — petal corners that mirror in RTL.
- `SukoonSpacing`, `SukoonRadius`, `SukoonMotion` (Seed Bloom specs:
  `bloom()`, `travel()`, `settle()`, `press()`).
- Raw tokens: `com.sukoon.ui.tokens.SukoonTokens` (generated, do not edit).

## Components

| Component | Notes |
|---|---|
| `SukoonButton` | Filled/Tonal/Outlined/Text, press scale, icon, loading |
| `SukoonToggle` | Droplet thumb, RTL-aware |
| `SukoonSlider` | Sculpted seed thumb, drag + tap, RTL, a11y progress |
| `SukoonCard` | Petal corners |
| `SukoonTextField` | Label, error, password eye, focus ring |
| `SukoonSearchBar` | Pill, clear, cancel |
| `SukoonChip` | Selectable, seed dot |
| `SukoonSegmented` | Sliding selection |
| `SukoonOtp` | Petal code boxes |
| `SukoonStepper` | Quantity +/− |
| `SukoonBottomNav` | Floating pill, traveling seed indicator, badges |
| `SukoonIslandHost` + `rememberSukoonIslandState` | Floating island notifications with priority queue |
| `SukoonToast` / `SukoonSnackbar` | Bottom pill, auto-dismiss |
| `SukoonDialog` | Petal dialog |
| `SukoonBottomSheet` | Modal sheet wrapper |
| `SukoonRating` | Stars, tappable |
| `SukoonProgress` | Linear + ring |
| `SukoonAvatar` | Initials, presence, badge |
| `SukoonSectionHeader` | Seed-dot title + action |
| `SukoonSettingsTile` | Icon, title, trailing control |
| `SukoonSeedLoader` | Sprouting-seed loader |
| `SukoonSeedDot` | Signature gold dot |
| `SukoonGlass` | Glass v5 surface: Default/Strong/Soft/Light (light-glass)/Seed/SeedStrong, petal 30/12, reduced-transparency solid |
| `SukoonGlassBackdrop` | Backdrop wash Ivory/Sage/OnyxOlive/Midnight |
| `SukoonGlassDock` | Floating glass dock, olive active pill + gold seed dot |
| `SukoonIsland` | Island v5 black pill: 10 kinds, Compact/Expanded/Split, meter/delta/call actions |
| `SukoonWeeklyPattern` | v20 learned island: weekly kind×weekday×phase pattern, decay, quiet hours, proactive suggestion |
| `SukoonWeeklyHeatmap` / `SukoonProactiveIslandCard` | v20 heatmap + calm proactive black-island card/pill |

All components carry Arabic semantics/content descriptions by default.

## RTL notes

- Set `android:supportsRtl="true"` (already in the library manifest) and let
  Compose follow the locale, or force it:
  `CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl)`.
- Petal corners, toggle travel, slider fill, bottom-nav seed, and island all
  mirror correctly in RTL.
- Numbers/prices: format with your locale; Sukoon typography uses tabular-
  friendly sizes for money.

## v16 — Platform parity (glass v5 + island v5)

`SukoonTokens.Glass` / `SukoonTokens.Island` are generated from
sukoon-tokens `tokens.json` — same values as web CSS, React Native and
SwiftUI. Calm frosted glass + black island, petal/gold-seed, **no glow**.

```kotlin
SukoonGlassBackdrop(wash = SukoonGlassWash.Ivory) {
    Column {
        SukoonIsland(
            kind = SukoonIslandKind.Call, title = "نورة",
            onAccept = { }, onDecline = { },
        )
        SukoonGlass(tone = SukoonGlassTone.Seed) { /* hero card */ }
        SukoonGlass(tone = SukoonGlassTone.Light) { /* light-glass toolbar */ }
        SukoonGlassDock(items, selectedIndex, onSelect = { })
    }
}
```

Honest limit: Compose has no portable backdrop-blur modifier
(`Modifier.blur` blurs the content itself), so glass renders the translucent
token tint + hairline edge; on API 31+ layer a RenderEffect backdrop behind
it using the token blur tiers (light 10 / standard 18 / strong 26 dp).
`reducedTransparency = true` switches to the solid token fallback.

| v16 parity piece | Compose | Tokens |
|---|---|---|
| Glass tones incl. Light/Seed | `SukoonGlass(tone)` | `SukoonTokens.Glass` |
| Backdrop wash | `SukoonGlassBackdrop(wash)` | `Glass.BackdropWash` |
| Seed dock | `SukoonGlassDock(seedTint)` | `Glass.Light/Dark.seed/olive` |
| Island states + 10 kinds | `SukoonIsland(state, kind)` | `SukoonTokens.Island` |
| Reduced transparency | `reducedTransparency` param | `Glass.ReducedTransparency` |

## v20 — Learned island (weekly pattern + proactive scheduling)

The island learns *when in the week* each activity matters:
`SukoonWeeklyPattern` (pure Kotlin, `com.sukoon.ui.learned`, no Android
dependency) records interactions into `kind × weekday × day-phase` cells
(phases: dawn 04–07, morning 07–12, midday 12–16, afternoon 16–19,
evening 19–23, night 23–04) with signal weights opened +1.0 / completed
+1.6 / dismissed −0.7 / ignored −0.35 and a 14-day half-life decay.
`proactiveSuggestion(...)` scans today + tomorrow's phase slots, skips
quiet hours (`SukoonQuietHours`, default 23:00 → 07:00), and returns at
most one calm, Arabic-explained suggestion. Same semantics and same
`{"version":20,"cells":[…]}` JSON as Flutter, SwiftUI and Web — learning
is local and deterministic, nothing leaves the device.

```kotlin
val pattern = SukoonWeeklyPattern()
pattern.record("timer", SukoonIslandSignal.Completed)
val next = pattern.proactiveSuggestion(listOf("timer", "call"))
// next?.reasonAr — «عادةً بتتعامل معاها الصبح الاثنين»

SukoonWeeklyHeatmap(pattern, kind = "timer")
next?.let { SukoonProactiveIslandCard(it, title = "المؤقّت", onAccept = { /* open */ }) }
```

| v20 parity piece | Compose | Notes |
|---|---|---|
| Weekly pattern model | `SukoonWeeklyPattern`, `SukoonDayPhase`, `SukoonIslandSignal` | pure Kotlin, JSON round-trip |
| Quiet hours | `SukoonQuietHours` (23:00 → 07:00 default) | wraps midnight |
| Proactive suggestion | `proactiveSuggestion(...)`, `SukoonProactiveSuggestion` | Arabic reason, one at a time |
| Weekly heatmap | `SukoonWeeklyHeatmap(pattern, kind)` | 7×6, gold seed on peak |
| Proactive card / pill | `SukoonProactiveIslandCard`, `SukoonLearnedIslandPill` | black island, petal, no glow |

## Verification status

Honest status (unchanged level through v20): the v20 learned-island model
(`SukoonWeeklyPattern.kt`) was compiled with kotlinc 2.0.21 and exercised
on the JVM (learning, decay, quiet hours, proactive suggestion, JSON
round-trip); the v20 composables were syntax-checked with kotlinc
(unresolved AndroidX references expected outside Gradle, no syntax
errors). The package as a whole was authored and syntax/review-checked
in the Sukoon build environment, where Gradle dependency downloads are
blocked, so it has **not** been compiled with the Android Gradle Plugin or run
on a device/emulator yet. The first `assembleDebug` on a normal Android
Studio machine is the compile gate; please file any issue you hit. The
Flutter package and demo APK are fully built and device-verified separately.
