# Brand Icons — الشعارات الحقيقية

Since **v9.1.0**, `SukoonBrandIcon`, `SukoonConnectButton`,
`SukoonLanguageChip`, island logo notifications, and the web
`BrandIcon`/`ConnectButton`/`LanguageChip` render the **real brand
logos** (full color, correct shapes) instead of the hand-drawn
simplified glyphs shipped in v9.0.0.

## Sources & licenses

- **Iconify "SVG Logos" collection** by Gil Barbara — **CC0-1.0**
  (https://iconify.design, https://github.com/gilbarbara/logos).
  43 of the 44 logos come from here, downloaded as SVG from the
  Iconify API (`https://api.iconify.design/logos/<name>.svg`).
- **Simple Icons** — **CC0-1.0** (https://simpleicons.org).
  Amazon only (not in the Logos collection), from
  `https://cdn.jsdelivr.net/npm/simple-icons/icons/amazon.svg`,
  tinted with the official brand color `#FF9900`.

CC0 means the artwork files may be copied and redistributed without
attribution; this file credits the sources anyway.

## Trademark disclaimer

Brand names and logos are trademarks of their respective owners.
They are included for **nominative use** only — so an app can
identify the service or language it connects to (e.g. a
"Continue with Gmail" button). Inclusion does not imply endorsement
by, or affiliation with, the owners. Follow each owner's brand
guidelines in production.

## Where the files live

- Flutter: `assets/brands/<brand>.svg` (44 files, ~75 KB total),
  rendered with `flutter_svg`. `SukoonBrand.assetPath` exposes the
  path; `SukoonBrand.assetPackage` is `sukoon_ui`.
- Web: `packages/sukoon-web/src/react/brand-svg-data.ts`
  (`BRAND_SVG`), inlined by `BrandIcon`.
- React Native: `packages/sukoon-react-native/src/brand-svg-data.ts`
  (`BRAND_SVG`); render with `react-native-svg`'s `SvgXml`.

Variants: `color` = real full-color logo; `mono` = flat silhouette
in one color; `tile` = full-color logo on a white app-icon petal
tile with brand-tinted border and golden seed dot.

## Per-brand source

| Brand | Icon | Source |
|---|---|---|
| gmail | `logos/google-gmail-2020` | Iconify Logos (Gil Barbara) CC0-1.0 |
| google | `logos/google-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| github | `logos/github-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| gitlab | `logos/gitlab-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| apple | `logos/apple` | Iconify Logos (Gil Barbara) CC0-1.0 |
| microsoft | `logos/microsoft-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| facebook | `logos/facebook` | Iconify Logos (Gil Barbara) CC0-1.0 |
| instagram | `logos/instagram-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| x | `logos/x` | Iconify Logos (Gil Barbara) CC0-1.0 |
| whatsapp | `logos/whatsapp-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| telegram | `logos/telegram` | Iconify Logos (Gil Barbara) CC0-1.0 |
| youtube | `logos/youtube-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| spotify | `logos/spotify-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| netflix | `logos/netflix-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| amazon | `simple-icons/amazon` | Simple Icons CC0-1.0 |
| paypal | `logos/paypal` | Iconify Logos (Gil Barbara) CC0-1.0 |
| visa | `logos/visa` | Iconify Logos (Gil Barbara) CC0-1.0 |
| mastercard | `logos/mastercard` | Iconify Logos (Gil Barbara) CC0-1.0 |
| python | `logos/python` | Iconify Logos (Gil Barbara) CC0-1.0 |
| html5 | `logos/html-5` | Iconify Logos (Gil Barbara) CC0-1.0 |
| css3 | `logos/css-3` | Iconify Logos (Gil Barbara) CC0-1.0 |
| javascript | `logos/javascript` | Iconify Logos (Gil Barbara) CC0-1.0 |
| typescript | `logos/typescript-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| java | `logos/java` | Iconify Logos (Gil Barbara) CC0-1.0 |
| kotlin | `logos/kotlin-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| swift | `logos/swift` | Iconify Logos (Gil Barbara) CC0-1.0 |
| dart | `logos/dart` | Iconify Logos (Gil Barbara) CC0-1.0 |
| flutter | `logos/flutter-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| react | `logos/react` | Iconify Logos (Gil Barbara) CC0-1.0 |
| vue | `logos/vue` | Iconify Logos (Gil Barbara) CC0-1.0 |
| angular | `logos/angular-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| node | `logos/nodejs-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| php | `logos/php` | Iconify Logos (Gil Barbara) CC0-1.0 |
| ruby | `logos/ruby` | Iconify Logos (Gil Barbara) CC0-1.0 |
| go | `logos/go` | Iconify Logos (Gil Barbara) CC0-1.0 |
| rust | `logos/rust` | Iconify Logos (Gil Barbara) CC0-1.0 |
| cpp | `logos/c-plusplus` | Iconify Logos (Gil Barbara) CC0-1.0 |
| csharp | `logos/c-sharp` | Iconify Logos (Gil Barbara) CC0-1.0 |
| docker | `logos/docker-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| firebase | `logos/firebase-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| figma | `logos/figma` | Iconify Logos (Gil Barbara) CC0-1.0 |
| vscode | `logos/visual-studio-code` | Iconify Logos (Gil Barbara) CC0-1.0 |
| android | `logos/android-icon` | Iconify Logos (Gil Barbara) CC0-1.0 |
| ios | `logos/ios` | Iconify Logos (Gil Barbara) CC0-1.0 |
