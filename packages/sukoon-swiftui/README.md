# Sukoon UI v16 for SwiftUI — سكون (16.0.0)

Calm, professional design language for iOS 17+ and macOS 14+, part of the
multi-platform **Sukoon UI v16** family (Flutter · SwiftUI · Jetpack Compose).
One identity everywhere: **petal corners** (28/28/28/10, the small "seed"
corner at the bottom-leading edge, mirrored automatically in RTL), the
**golden seed dot**, sage-teal and gold, and the **Seed Bloom** motion —
elements unfold from their seed point and settle elastically in shape only.

Arabic-first: every component is RTL-aware, text uses the system font with
automatic Arabic fallback, and the sample gallery runs in Arabic RTL.

## Install (Swift Package Manager)

This package lives inside the Sukoon UI monorepo at
`packages/sukoon-swiftui/`. SPM cannot point at a subdirectory of a git repo
directly, so pick one:

**Option A — local package (recommended while v16 is in the monorepo):**
clone the repo, then in Xcode: *File → Add Package Dependencies → Add Local…*
and select `packages/sukoon-swiftui`.

```bash
git clone https://github.com/sasahussein01/sukoon-ui.git
```

**Option B — `Package.swift` dependency on a checkout:**

```swift
dependencies: [
    .package(path: "../sukoon-ui/packages/sukoon-swiftui"),
],
targets: [
    .target(name: "MyApp", dependencies: ["SukoonUI"]),
]
```

**Option C — remote URL:** if/when this package is mirrored to its own repo
(or the monorepo root gains a `Package.swift` re-exporting it), use
`.package(url: "https://github.com/sasahussein01/sukoon-ui.git", from: "16.0.0")`.

## Quick start

```swift
import SwiftUI
import SukoonUI

@main
struct MyApp: App {
    @StateObject private var island = SukoonIslandState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .sukoonTheme(.sukoon)      // any of the 10 presets
                .sukoonIsland(island)      // Dynamic-Island-style pill overlay
                .environment(\.layoutDirection, .rightToLeft) // Arabic
        }
    }
}

struct ContentView: View {
    @Environment(\.sukoonTheme) private var theme
    @State private var notifications = true

    var body: some View {
        VStack(spacing: SukoonSpacing.lg) {
            SukoonSectionHeader("الإعدادات", subtitle: "كل شيء هادئ هنا")
            SukoonCard {
                SukoonToggle("الإشعارات", isOn: $notifications)
            }
            SukoonButton("ابدأ الآن", seedDot: true) { }
        }
        .padding(SukoonSpacing.page)
        .sukoonBackground()
    }
}
```

Read colors anywhere with `@Environment(\.sukoonTheme)` →
`theme.palette.primary`, `.surface`, `.seed` (the golden dot), `.muted`, …
The palette follows the system light/dark appearance automatically.

## Presets

Ten complete light + dark identities. Flagship `sukoon` and `onyxOlive` are
hand-tuned and hex-identical to the Flutter package; the other eight are
derived from their seed/accent pair with the same recipe Flutter's
`fromSeed` uses (calm warm-tinted surfaces, accent in the tertiary role).

| Preset | Arabic | Seed | Accent |
|---|---|---|---|
| `.sukoon` | سكون | `#0B6552` | `#C98A2E` |
| `.ocean` | محيط | `#0A6484` | `#E3A653` |
| `.sunset` | غروب | `#C8562B` | `#ECB84E` |
| `.violet` | بنفسجي | `#6842B4` | `#DFA845` |
| `.rose` | وردي | `#B8365F` | `#7FA98C` |
| `.mono` | أحادي | `#363E47` | `#C98A2E` |
| `.aurora` | أورورا | `#0E7C86` | `#7C5CD6` |
| `.pearl` | لؤلؤي | `#8A7B5C` | `#C9A86A` |
| `.midnight` | منتصف الليل | `#1B3A6B` | `#D9A441` |
| `.onyxOlive` | زيتوني ليلي | `#7FE3C0` | `#D9B36A` |

Flagship light anchors: surface `#F6F3EC`, onSurface `#15211C`,
primary `#0B6552`, primaryContainer `#C9EAD9`, tertiary `#B57E24`.

## Catalog

**Theme** — `SukoonPreset`, `SukoonPalette` (full Material-style roles),
`SukoonTheme`, `.sukoonTheme(_:)`, `.sukoonBackground()`, `SukoonSpacing`,
`SukoonRadius`, `SukoonElevation`, `SukoonTypography` / `.sukoonFont(_:)`,
`Color(hex:)`.

**Shapes** — `PetalShape` (`.small`, `.large`, RTL mirroring via
`layoutDirection`), `SukoonPetalBackground`, `.sukoonPetalClip()`, `SeedDot`.

**Components** — `SukoonGlassSurface` / `.sukoonGlass(tone:)` (glass v5),
`SukoonGlassBackdrop`, `SukoonGlassDock`, `SukoonIslandV5`, `SukoonButton` + `.buttonStyle(.sukoonPrimary/.sukoonSecondary/.sukoonGhost)`
(clay press scale), `SukoonToggle` (seed-dot thumb), `SukoonSlider` (custom,
petal thumb), `SukoonCard`, `SukoonChip`, `SukoonTextField` (secure + error),
`SukoonSearchBar`, `SukoonOTPField`, `SukoonTabBar` (floating pill, sliding
indicator, badges), `SukoonIslandState` + `.sukoonIsland(_:)`,
`.sukoonSheet(...)`, `.sukoonAlert(...)`, `SukoonRating`, `SukoonProgressRing`,
`SukoonProgressBar`, `SukoonAvatar`, `SukoonBadge`, `SukoonSegmented`,
`SukoonSeedLoader`, `SukoonSectionHeader`, `SukoonSettingsRow`.
**Learned island (v20)** — `SukoonWeeklyPattern`, `SukoonWeeklyHeatmap`,
`SukoonProactiveIslandCard`, `SukoonLearnedIslandPill` (see v20 section).

**Motion** — Seed Bloom: `.sukoonBloom`, `.sukoonTravel`, `.sukoonPress`,
`.sukoonQuick` animations, `.sukoonBloomIn(delay:)` entrance,
`AnyTransition.sukoonBloom`. Reduce Motion is honored.

## v16 — Platform parity (glass v5 + island v5)

`SukoonGlass` / `SukoonIslandTokens` mirror sukoon-tokens `glass` / `island`
exactly — same values as web CSS, React Native and Compose. Calm frosted
glass + black island, petal/gold-seed, **no glow**. Blur tiers map to system
materials: light-glass (10) → `.ultraThinMaterial`, standard (18) →
`.thinMaterial`, strong (26) → `.regularMaterial`, each washed with the token
tint + hairline edge. Reduce Transparency is honored automatically (solid
token fallback).

```swift
ZStack {
    SukoonGlassBackdrop(wash: .ivory)
    VStack {
        SukoonIslandV5(kind: .call, title: "نورة", onAccept: {}, onDecline: {})
        SukoonGlassSurface(tone: .seed) { /* hero card */ }
        Text("شريط أدوات").padding().sukoonGlass(tone: .light)
        SukoonGlassDock(items: items, selection: $tab, seedTint: true)
    }
}
```

| v16 parity piece | SwiftUI | Tokens |
|---|---|---|
| Glass tones incl. light/seed | `.sukoonGlass(tone:)`, `SukoonGlassSurface` | `SukoonGlass` |
| Backdrop wash | `SukoonGlassBackdrop(wash:)` | wash colors in `SukoonGlassWash` |
| Seed dock | `SukoonGlassDock(seedTint:)` | `SukoonGlass.Light/Dark` |
| Island states + 10 kinds | `SukoonIslandV5(state:kind:)` | `SukoonIslandTokens` |
| Reduced transparency | automatic (`accessibilityReduceTransparency`) | solid tokens |

Verification: **review-only** — no Swift toolchain in the Sukoon build
environment, so this package was not compiled there. Compile gate:
`swift build` / Xcode on a Mac.

## v20 — Learned island (weekly pattern + proactive scheduling)

The island learns *when in the week* each activity matters:
`SukoonWeeklyPattern` records interactions into
`kind × weekday × day-phase` cells (phases: dawn 04–07, morning 07–12,
midday 12–16, afternoon 16–19, evening 19–23, night 23–04) with signal
weights opened +1.0 / completed +1.6 / dismissed −0.7 / ignored −0.35
and a 14-day half-life decay. `proactiveSuggestion(kinds:)` scans today
+ tomorrow's phase slots, skips quiet hours (`SukoonQuietHours`,
default 23:00 → 07:00), and returns at most one calm, Arabic-explained
suggestion. Same semantics and same `{"version":20,"cells":[…]}` JSON
(`encodedJSON()` / `init(json:)`) as Flutter, Compose and Web —
learning is local and deterministic, nothing leaves the device.

```swift
var pattern = SukoonWeeklyPattern()
pattern.record(kind: "timer", signal: .completed)
let next = pattern.proactiveSuggestion(kinds: ["timer", "call"])
// next?.reasonAr — «عادةً بتتعامل معاها الصبح الاثنين»

SukoonWeeklyHeatmap(pattern: pattern, kind: "timer")
if let next { SukoonProactiveIslandCard(suggestion: next, title: "المؤقّت") }
```

| v20 parity piece | SwiftUI | Notes |
|---|---|---|
| Weekly pattern model | `SukoonWeeklyPattern`, `SukoonDayPhase`, `SukoonIslandSignal` | value type, JSON round-trip |
| Quiet hours | `SukoonQuietHours` (23:00 → 07:00 default) | wraps midnight |
| Proactive suggestion | `proactiveSuggestion(kinds:)`, `SukoonProactiveSuggestion` | Arabic reason, one at a time |
| Weekly heatmap | `SukoonWeeklyHeatmap(pattern:kind:)` | 7×6, gold seed on peak |
| Proactive card / pill | `SukoonProactiveIslandCard`, `SukoonLearnedIslandPill` | black island, petal, no glow |

Verification: **review-only** — no Swift toolchain in the Sukoon build
environment, so the v20 files (like the rest of this package) were not
compiled there. Compile gate: `swift build` / Xcode on a Mac.

## RTL & Arabic

- Apply `.environment(\.layoutDirection, .rightToLeft)` (or ship an Arabic
  localization and let the system do it). Petal seed corners, tab bar,
  slider, segmented control, chevrons and the island all mirror.
- OTP digits intentionally stay left-to-right.
- Typography uses SF Pro with automatic Arabic fallback and Dynamic Type.
  To use the Flutter package's Inter / IBM Plex Sans Arabic, bundle the
  fonts in your app and call
  `SukoonTypography.font(.body, family: "IBMPlexSansArabic")`.
- Never apply letter tracking to Arabic; only the Latin `overline` style
  carries tracking.

## Live Activity / Dynamic Island

`Examples/SukoonLiveActivity.swift` contains `SukoonLiveActivityAttributes`
and a ready widget (Lock Screen banner + expanded/compact/minimal Dynamic
Island) in the Sukoon identity, guarded with `#if canImport(ActivityKit)`.
Setup: add a Widget Extension with Live Activity, share the attributes type
between app and extension, set `NSSupportsLiveActivities = YES`, then
`Activity.request(...)` — full steps are in the file header. The in-app
`SukoonIsland` gives the same feel on devices without a Dynamic Island.

## Example

`Examples/SukoonSampleApp.swift` is a full Arabic RTL gallery (all presets,
dark toggle, every component). Copy it into an app target — it is
deliberately outside the library product.

## License

BSD-style, same terms as the rest of Sukoon UI. See `LICENSE`.
