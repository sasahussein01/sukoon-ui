# Sukoon UI v23 for React Native — `@sukoon/ui-react-native` (23.0.0)

**سكون** — a calm, professional design system for React Native & Expo, Arabic
RTL first. The same identity as the Flutter package: **petal corners**
(28/28/28/10 with the small seed corner at bottom-start, mirrored in RTL),
the **golden seed dot**, sage-teal + gold, **10 color presets**, and
**Seed Bloom motion** (anticipation → bloom → settle).

- Zero native dependencies — only `react` / `react-native` peers
- No Reanimated: everything runs on the built-in `Animated` API
- TypeScript, strict mode, full `.d.ts` types
- Works in Expo (managed workflow) and bare React Native ≥ 0.73

## Install

```bash
# From npm (once published)
npm install @sukoon/ui-react-native
# or: yarn add / pnpm add / bun add @sukoon/ui-react-native
```

From this monorepo checkout (the package lives in `packages/sukoon-react-native`):

```bash
npm install file:../path/to/sukoon-ui/packages/sukoon-react-native
```

> Installing straight from GitHub (`github:sasahussein01/sukoon-ui`) does
> **not** work for a monorepo subdirectory — npm installs the repo root.
> Use the `file:` path above, a workspace, or publish the package to npm
> (`npm publish` from this folder; `prepublishOnly` typechecks and builds).

## Quick start

```tsx
import { I18nManager } from 'react-native';
import {
  SukoonProvider, Button, Card, SectionHeader, useIsland,
} from '@sukoon/ui-react-native';

// Arabic RTL: enable before the app mounts (needs an app restart to apply).
I18nManager.allowRTL(true);
I18nManager.forceRTL(true);

export default function App() {
  return (
    <SukoonProvider preset="sukoon" colorScheme="system">
      <Home />
    </SukoonProvider>
  );
}

function Home() {
  const island = useIsland();
  return (
    <Card seedCorner>
      <SectionHeader title="أهلًا بك" subtitle="يومك هادئ ومنظّم" />
      <Button
        label="ابدأ الآن"
        onPress={() => island.show({ title: 'تم الحفظ', message: 'كل شيء على ما يرام' })}
      />
    </Card>
  );
}
```

`SukoonProvider` props: `preset` (one of the 10 below, default `'sukoon'`),
`colorScheme` (`'light' | 'dark' | 'system'`, default `'system'`),
`fontFamily` (optional custom font for all Sukoon text), `overlayHosts`
(set `false` to render your own Island/Toast hosts).

Read the theme anywhere:

```tsx
const { colors, typography, spacing, isDark, preset } = useSukoonTheme();
```

## Presets — الهويات

| Preset | العربية | Seed | Accent |
|---|---|---|---|
| `sukoon` (flagship) | سكون | `#0B6552` | `#C98A2E` |
| `ocean` | محيط | `#0A6484` | `#E3A653` |
| `sunset` | غروب | `#C8562B` | `#ECB84E` |
| `violet` | بنفسجي | `#6842B4` | `#DFA845` |
| `rose` | وردي | `#B8365F` | `#7FA98C` |
| `mono` | أحادي | `#363E47` | `#C98A2E` |
| `aurora` | أورورا | `#0E7C86` | `#7C5CD6` |
| `pearl` | لؤلؤي | `#8A7B5C` | `#C9A86A` |
| `midnight` | منتصف الليل | `#1B3A6B` | `#D9A441` |
| `onyxOlive` | زيتوني ليلي | `#7FE3C0` | `#D9B36A` |

Every preset ships complete light + dark palettes (`sukoonPresets`,
`sukoonPresetList`). The flagship and onyxOlive schemes are hand-tuned and
identical to the Flutter package; the other eight are derived from their
seed/accent with the same warm-surface formulas (HSL tonal approximation of
Material's HCT generation, since this package has zero dependencies).
Build your own with `sukoonSchemeFromSeed(seed, 'light' | 'dark', accent)`.

Flagship light: surface `#F6F3EC` (warm ivory), onSurface `#15211C`,
primary `#0B6552`, primaryContainer `#C9EAD9`, tertiary `#B57E24`.

## Components — المكوّنات

| Component | Notes |
|---|---|
| `Button` | filled / tonal / outlined / text / gold, seed dot, press-scale |
| `Toggle` | animated thumb carrying the seed when on |
| `Slider` | custom PanResponder, sculpted thumb, value bubble, RTL-aware |
| `Card` | elevated / filled / outlined / tonal, petal corners, seed corner |
| `TextField` | label, helper/error text, focus ring, icons |
| `Chip` | selection blooms into primary container + seed dot |
| `BottomNav` | floating pill, travelling indicator, badges |
| `Island` + `useIsland()` | overlay pill, tap to expand, imperative API + ref API |
| `Toast` + `useToast()` | neutral / success / error / seed, optional action |
| `Dialog` | petal dialog, Seed Bloom entrance |
| `Sheet` | bottom sheet, drag-down to dismiss |
| `Rating` | golden stars, tap again to clear |
| `ProgressBar` / `ProgressRing` | ring is SVG-free (transform segments) |
| `Avatar` / `Badge` | petal avatar, initials, presence dot, count badge |
| `Segmented` | travelling raised pill |
| `SearchBar` | floating pill, clear action |
| `OtpInput` | petal cells, accepts Arabic-Indic digits (٠١٢٣) |
| `Stepper` | quantity stepper pill |
| `SeedLoader` | breathing seed with orbiting petals |
| `SectionHeader` | seed marker + optional action |
| `SettingsRow` | tonal icon tile, chevron mirrors in RTL |
| `SeedDot` | the signature golden dot, optional pulse |
| `SukoonGlassSurface` | glass v5 surface: tones default/strong/soft/light (light-glass)/seed/seed-strong, petal 30/12, reduced-transparency solid |
| `SukoonGlassBackdrop` | backdrop wash ivory/sage/onyxOlive/midnight |
| `SukoonGlassDock` | floating glass dock, olive active pill + gold seed dot |
| `SukoonIslandV5` | island v5 black pill: 10 kinds, compact/expanded/split, meter/delta/call actions |

Theme helpers: `petalRadius(size?, isRTL?)`, `petalRadiusCustom(large, small)`,
`sukoonSpacing`, `sukoonRadius`, `sukoonTypography`, `sukoonMotion`
(durations + Seed Bloom easings), `sukoonShadow(level, color)`.

### Island & Toast (imperative)

The provider hosts both overlays — call them from any component:

```tsx
const island = useIsland();
island.show({ title: 'تم الاستلام', message: '١٢٥٠ جنيهًا', expanded: true, duration: 4000 });
island.hide();

const toast = useToast();
toast.show({ message: 'تم الحفظ', variant: 'success', actionLabel: 'تراجع', onAction: undo });
```

A standalone `<Island ref={...} />` with `show/hide/expand/collapse` is also
available if you prefer a local, ref-driven pill.

## v16 — Platform parity (glass v5 + island v5)

`sukoonGlass` / `sukoonIsland` tokens (also on the theme as
`theme.glass` / `theme.island`) mirror sukoon-tokens exactly — same values as
web CSS, Compose and SwiftUI. Calm frosted glass + black island,
petal/gold-seed, **no glow**.

```tsx
import { SukoonGlassBackdrop, SukoonGlassSurface, SukoonGlassDock, SukoonIslandV5 } from '@sukoon/ui-react-native';

<SukoonGlassBackdrop wash="ivory">
  <SukoonIslandV5 kind="call" title="نورة" subtitle="مكالمة واردة" onAccept={…} onDecline={…} />
  <SukoonGlassSurface tone="seed">{/* hero card */}</SukoonGlassSurface>
  <SukoonGlassSurface tone="light">{/* light-glass toolbar */}</SukoonGlassSurface>
  <SukoonGlassDock items={…} value={tab} onChange={setTab} seedTint />
</SukoonGlassBackdrop>
```

Honest limit: React Native core has no backdrop blur, so glass renders the
translucent token tint + hairline edge. For real frost pass
`renderBlur={(intensity) => <BlurView intensity={intensity} style={StyleSheet.absoluteFill} />}`
(e.g. expo-blur) to `SukoonGlassSurface` — it receives the token blur tier
(light 10 / standard 18 / strong 26). `reducedTransparency` switches any
glass piece to the solid token fallback. Zero native dependencies.

| v16 parity piece | React Native | Tokens |
|---|---|---|
| Glass tones incl. light/seed | `SukoonGlassSurface tone` | `glass.blur/alpha/seedTint` |
| Backdrop wash | `SukoonGlassBackdrop wash` | `glass.backdropWash` |
| Seed dock | `SukoonGlassDock seedTint` | `glass.colors.*.seed/olive` |
| Island states + 10 kinds | `SukoonIslandV5 state kind` | `island.states/kinds/sizes` |
| Reduced transparency | `reducedTransparency` prop | `glass.reducedTransparency` |

Verification: strict `tsc --noEmit` (see Development); not run on a device in
the build environment.

## RTL notes — العربية

- Enable RTL once at startup, **before** rendering, and restart the app
  (React Native applies layout direction at launch):
  ```ts
  I18nManager.allowRTL(true);
  I18nManager.forceRTL(true);
  ```
- Petal corners mirror automatically: the small seed corner sits at
  bottom-start (bottom-left in LTR, bottom-right in RTL) via
  `I18nManager.isRTL`. Pass `isRTL` explicitly to `petalRadius` for
  opposite-direction subtrees.
- Slider fill, progress fill, segmented/bottom-nav indicators, chevrons and
  text alignment all follow the writing direction.
- Fonts: the platform font is used by default (native Arabic shaping). To
  match the Flutter package, load **IBM Plex Sans Arabic** (e.g. with
  `expo-font`) and pass `fontFamily="IBMPlexSansArabic"` to the provider.

## Expo compatibility

Fully compatible with Expo managed workflow — no config plugin, no native
code, no `expo prebuild` needed. Just install and wrap your root layout:

```tsx
// app/_layout.tsx (expo-router)
import { SukoonProvider } from '@sukoon/ui-react-native';
export default function Layout() {
  return (
    <SukoonProvider preset="sukoon">
      <Slot />
    </SukoonProvider>
  );
}
```

Metro resolves the TypeScript source directly (`react-native` field in
package.json); the published package also ships compiled `dist/` + types.

## Example

`example/App.tsx` is a full gallery of every component with a live preset /
dark-mode switcher. Copy it into an Expo app as `App.tsx` (change the import
to `@sukoon/ui-react-native`) and run.

## Development

```bash
npm install        # devDeps: typescript, @types/react, react, react-native
npm run typecheck  # tsc --noEmit (strict, includes example/)
npm run build      # emits dist/ (JS + .d.ts)
```

## License

BSD-3-Clause — see [LICENSE](./LICENSE). Part of Sukoon UI.

## v22 — Notification studio + smart center + multi live island

Same model, Arabic labels, code generation, grouping and
learned-priority math as web v22 (`src/components/NotificationStudio.tsx`):
`SukoonNotificationStudio` (editor + preview + Flutter/Kotlin/Swift/Web
code tabs, selectable code text), `SukoonSmartNotificationCenter`
(auto grouping, morning summary, quiet/digest `Toggle` rules), and
`SukoonMultiLiveIsland` (media/call/delivery/workout, learned priority).
Pure helpers: `sukoonNotificationCode`, `groupSukoonNotifications`,
`sukoonMorningSummary`, `sukoonMultiLivePriority`, `sortSukoonMultiLive`.

Honest note: React Native core has **no native backdrop blur** — the
glass is the translucent tint + hairline edge from the tokens. Pass
`renderBlur={(intensity) => <BlurView intensity={intensity} />}`
(e.g. expo-blur) to the studio/center for real frost. Code generation
is text only; it does not request permission or schedule notifications.


## v23 — Smart rules + morning digest + synced lyrics + live priority

Pure TypeScript decision layer in `src/v23.ts` (zero imports, same
math as web `src/react/v23.ts` and Flutter v23): ordered first-match
smart rules (`evaluateSukoonSmartRules` —
deliver/quiet/digest/suppress by channel, app, keyword, importance
floor/ceiling, midnight-wrapping time window and weekday, urgent
VIP bypass), `buildSukoonMorningDigest` (counts by decision and
channel, calm score, Arabic/English headlines, highlights), synced
lyrics (`parseSukoonLrc`, `sukoonActiveLyricIndex`,
`sukoonLyricProgress`, `sukoonLyricWindow`), and live-activity
priority (`sukoonLivePriorityV23`, `sortSukoonLiveActivitiesV23`,
`sukoonPrimaryLiveActivityV23` — base kind + learned + pinned +
expiring-soon − staleness). It decides and sorts only; wire it into
your own notifications/player setup. Note: `dist/` is rebuilt at
publish time (`prepublishOnly`); the `react-native`/`source` entry
points at `src/index.ts`, which already exports v23.
