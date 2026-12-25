# Sukoon Fonts — خطوط سكون

A bundled, offline, open-licensed type library: **20 families** (Arabic,
Latin, display, mono) shipped inside the package in `assets/fonts/` and
registered in the root `pubspec.yaml` under `flutter.fonts`. No network
fetch and no `google_fonts` dependency — the fonts work inside an APK
exactly as they do in tests.

Total size of `assets/fonts/` (fonts + licenses): **7.5 MB**
(budget: < 12 MB; variable fonts keep it small).

## The fonts

| Family | الاسم | Flutter family | Category | Weights | File(s) | Size | License |
|---|---|---|---|---|---|---|---|
| IBM Plex Sans Arabic | آي بي إم بلكس عربي | `SukoonArabic` | arabic | 300–700 | `IBMPlexSansArabic-*.ttf (5)` | 1180 KB | SIL OFL 1.1 (`licenses/IBMPlexSansArabic.txt`) |
| Cairo | القاهرة | `SukoonCairo` | arabic | 300–800 variable | `Cairo-Variable.ttf` | 585 KB | SIL OFL 1.1 (`licenses/Cairo.txt`) |
| Tajawal | تجوال | `SukoonTajawal` | arabic | 400/500/700 | `Tajawal-*.ttf (3)` | 178 KB | SIL OFL 1.1 (`licenses/Tajawal.txt`) |
| Almarai | المراعي | `SukoonAlmarai` | arabic | 400/700 | `Almarai-*.ttf (2)` | 302 KB | SIL OFL 1.1 (`licenses/Almarai.txt`) |
| Rubik | روبيك | `SukoonRubik` | arabic | 400–700 variable | `Rubik-Variable.ttf` | 351 KB | SIL OFL 1.1 (`licenses/Rubik.txt`) |
| Readex Pro | ريدكس برو | `SukoonReadexPro` | arabic | 300–700 variable | `ReadexPro-Variable.ttf` | 272 KB | SIL OFL 1.1 (`licenses/ReadexPro.txt`) |
| El Messiri | المسيري | `SukoonElMessiri` | display | 400–700 variable | `ElMessiri-Variable.ttf` | 135 KB | SIL OFL 1.1 (`licenses/ElMessiri.txt`) |
| Changa | تشانغا | `SukoonChanga` | display | 300–700 variable | `Changa-Variable.ttf` | 129 KB | SIL OFL 1.1 (`licenses/Changa.txt`) |
| Lemonada | ليمونادة | `SukoonLemonada` | display | 300–700 variable | `Lemonada-Variable.ttf` | 185 KB | SIL OFL 1.1 (`licenses/Lemonada.txt`) |
| Amiri | أميري | `SukoonAmiri` | display | 400/700 | `Amiri-*.ttf (2)` | 825 KB | SIL OFL 1.1 (`licenses/Amiri.txt`) |
| Aref Ruqaa | عارف رقعة | `SukoonArefRuqaa` | display | 400/700 | `ArefRuqaa-*.ttf (2)` | 229 KB | SIL OFL 1.1 (`licenses/ArefRuqaa.txt`) |
| Inter | إنتر | `SukoonSans` | latin | 400–800 variable | `Inter-Variable.ttf` | 856 KB | SIL OFL 1.1 (`licenses/Inter.txt`) |
| Manrope | مانروب | `SukoonManrope` | latin | 400–800 variable | `Manrope-Variable.ttf` | 161 KB | SIL OFL 1.1 (`licenses/Manrope.txt`) |
| Plus Jakarta Sans | بلس جاكرتا | `SukoonPlusJakartaSans` | latin | 400–800 variable | `PlusJakartaSans-Variable.ttf` | 172 KB | SIL OFL 1.1 (`licenses/PlusJakartaSans.txt`) |
| Space Grotesk | سبيس غروتسك | `SukoonSpaceGrotesk` | latin | 300–700 variable | `SpaceGrotesk-Variable.ttf` | 133 KB | SIL OFL 1.1 (`licenses/SpaceGrotesk.txt`) |
| Poppins | بوبينز | `SukoonPoppins` | latin | 400/500/700 | `Poppins-*.ttf (3)` | 464 KB | SIL OFL 1.1 (`licenses/Poppins.txt`) |
| Montserrat | مونتسرات | `SukoonMontserrat` | latin | 400–800 variable | `Montserrat-Variable.ttf` | 727 KB | SIL OFL 1.1 (`licenses/Montserrat.txt`) |
| Playfair Display | بلايفير | `SukoonPlayfairDisplay` | display | 400–800 variable | `PlayfairDisplay-Variable.ttf` | 294 KB | SIL OFL 1.1 (`licenses/PlayfairDisplay.txt`) |
| JetBrains Mono | جيت برينز مونو | `SukoonJetBrainsMono` | mono | 400–700 variable | `JetBrainsMono-Variable.ttf` | 183 KB | SIL OFL 1.1 (`licenses/JetBrainsMono.txt`) |
| Fira Code | فيرا كود | `SukoonFiraCode` | mono | 300–700 variable | `FiraCode-Variable.ttf` | 254 KB | SIL OFL 1.1 (`licenses/FiraCode.txt`) |

Source: [google/fonts](https://github.com/google/fonts) (`ofl/<family>/`),
downloaded as variable TTF where the family offers one, otherwise
Regular/Medium/Bold statics. Every family is **SIL Open Font License 1.1**;
the full license text of each family is in
`assets/fonts/licenses/<Family>.txt` and must ship with any redistribution,
per the OFL. (Two license files — El Messiri and Fira Code — were fetched
from the Fontsource CDN mirror of the same OFL text after GitHub rate-limited
the download; the license body is identical.)

## «آيفون (نظامي/مشابه)» — the iPhone entry, and why SF is never bundled

Apple's **SF Pro / SF Arabic are proprietary**. Sukoon never bundles,
downloads or redistributes them — that would be a license violation.

What Sukoon does instead is legal on every platform:

- **On Apple devices (iOS/macOS):** the `iphoneLike` pairing *names* the
  system font (`fontFamily: '.SF UI Text'`, fallback
  `['SF Pro Text', 'SF Arabic', …]`). The operating system itself provides
  SF, so your app renders the real iPhone typeface without shipping a
  single Apple byte. SwiftUI does the same natively via
  `.system(..., design:)` in `SukoonTypography`; the web stack starts with
  `-apple-system, 'SF Pro Text', 'SF Arabic'`.
- **Everywhere else (Android, web, Windows…):** those names simply miss and
  Flutter/the browser falls through to the closest **open** metrics:
  **Inter** for Latin (SF-adjacent proportions, tight display tracking
  −0.4) + **IBM Plex Sans Arabic** for Arabic, with **Readex Pro** next in
  the chain. Body text keeps 0 letter-spacing and a 1.5 line height, so
  Arabic letter joining is never broken.

That is the honest maximum: real SF where Apple provides it, a tuned open
look-alike where it doesn't.

## Flutter usage

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

// One family everywhere:
MaterialApp(
  theme: SukoonFontTheme.apply(
    SukoonTheme.light(), font: SukoonFonts.byId('cairo')!),
  darkTheme: SukoonFontTheme.apply(
    SukoonTheme.dark(), font: SukoonFonts.byId('cairo')!),
)

// A curated pairing (luxury / editorial / tech / soft / royal / iphoneLike):
MaterialApp(
  theme: SukoonFontTheme.applyPairing(SukoonTheme.light(), SukoonFonts.royal),
)

// Let the user pick (search + عربي/لاتيني/عرض/أحادي chips + live preview
// «سكون هادئ ١٢٣» / "Sukoon 123", incl. the آيفون entry):
SukoonFontPicker(
  selectedId: _fontId, // a SukoonFontInfo.id or SukoonFonts.iphoneId
  onChanged: (String id) => setState(() => _fontId = id),
)

// Copy-paste export code for a choice:
final String code = SukoonFontExport.dartCode(_fontId);
```

Registry API: `SukoonFonts.all`, `.byId(id)`, `.byFamily('SukoonCairo')`,
`.byCategory(SukoonFontCategory.arabic)`, `.search('القاهرة')`,
`.pairings`, `.iphoneFallback`. Each `SukoonFontInfo` carries id, Flutter
family, Arabic + Latin names, category, `supportsArabic`, weights, asset
paths, license and samples. Mono code/tabular style:
`SukoonFontTheme.monoStyle()`.

Pairings: **luxury** El Messiri + Tajawal · **editorial** Playfair Display
(Amiri for Arabic) + IBM Plex Sans Arabic · **tech** Space Grotesk + Readex
Pro + JetBrains Mono · **soft** Lemonada + Rubik · **royal** Aref Ruqaa +
Amiri · **iphoneLike** system/Inter + IBM Plex Sans Arabic.

## Web (`packages/sukoon-web`)

```ts
import '@sukoon/ui-web/css';
import '@sukoon/ui-web/fonts.css'; // @font-face for all 20 families
import { SukoonFontPicker, SUKOON_FONTS } from '@sukoon/ui-web';
```

`src/fonts.css` declares every `@font-face` (font files are not duplicated
into the web package: each `src` tries `./fonts/<file>` first — copy or
symlink the TTFs from the repo-root `assets/fonts/` — then the monorepo
path `../../../assets/fonts/<file>`) plus variables `--sk-font-<family>`,
`--sk-font-display`, `--sk-font-body`, `--sk-font-mono`,
`--sk-font-pairing-*` and `--sk-font-iphone`
(`-apple-system, 'SF Pro Text', 'SF Arabic', 'IBM Plex Sans Arabic', Inter, …`).
Apply a choice with
`document.documentElement.style.setProperty('--sk-font-family', 'var(--sk-font-cairo)')`.

## SwiftUI (`packages/sukoon-swiftui`)

`SukoonTypography` uses `.system(textStyle, design:weight:)` — the real
Apple system font, Dynamic Type included. Designs mirror the pairings:
`.default` iPhone-like, `.rounded` soft, `.serif` editorial/royal,
`.monospaced` code. `.sukoonFont(.headline, design: .serif)`. A bundled OFL
family can be registered by the app and passed to
`SukoonTypography.font(_:family:)`.

## Adding a font

1. Drop the TTF(s) in `assets/fonts/` and the OFL text in
   `assets/fonts/licenses/` (open licenses only — OFL/Apache).
2. Register the family in `pubspec.yaml` as `Sukoon<Name>`.
3. Add a `SukoonFontInfo` to `SukoonFonts.all`
   (`lib/src/sukoon/fonts/sukoon_fonts.dart`) and the web registry
   (`packages/sukoon-web/src/react/fonts.tsx` + `src/fonts.css`).
4. `test/sukoon_fonts_test.dart` verifies pubspec ↔ registry ↔ files.
