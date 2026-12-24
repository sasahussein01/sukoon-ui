# Sukoon UI for Jetpack Compose — سكون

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
    implementation("com.sukoon:sukoon-ui:8.0.0")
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

All components carry Arabic semantics/content descriptions by default.

## RTL notes

- Set `android:supportsRtl="true"` (already in the library manifest) and let
  Compose follow the locale, or force it:
  `CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl)`.
- Petal corners, toggle travel, slider fill, bottom-nav seed, and island all
  mirror correctly in RTL.
- Numbers/prices: format with your locale; Sukoon typography uses tabular-
  friendly sizes for money.

## Verification status

Honest status for v8.0.0: this package was authored and syntax/review-checked
in the Sukoon build environment, where Gradle dependency downloads are
blocked, so it has **not** been compiled with the Android Gradle Plugin or run
on a device/emulator yet. The first `assembleDebug` on a normal Android
Studio machine is the compile gate; please file any issue you hit. The
Flutter package and demo APK are fully built and device-verified separately.
