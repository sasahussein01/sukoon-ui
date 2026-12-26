# @sukoon/ui-web — Sukoon UI v23 للويب

مكتبة تصميم فاخرة للويب **بمستوى نواة Flutter نفسه**. هوية v14
«Glass Island»: زجاج مطفي هادئ (`backdrop-filter` + صبغة + حافة شعرية)
فوق غسلة مريمية/عاجية، جزيرة سوداء بحالات compact/expanded/split،
قاعدة زجاجية عائمة، وبتلة وبذرة ذهبية بهدوء — **بلا توهّج ولا أورورا
ولا نيون**. نفس الـ10 presets فاتح/داكن + 4 presets زجاجية، وعربي
RTL أولًا — حتى يخرج تطبيق هاتفك وموقعك بتصميم واحد متطابق.
القواعد الكاملة: [`../../docs/IDENTITY_V3.md`](../../docs/IDENTITY_V3.md).

Two layers, use either or both:

1. **`src/sukoon.css`** — framework-agnostic design system (tokens +
   components + layout + materials). Works in plain HTML, Vue, Svelte,
   Angular, WordPress… anything that loads CSS.
2. **React components** (`src/react/`) — typed wrappers over the same
   classes, twins of the Flutter widgets.

Tokens come from [`../sukoon-tokens`](../sukoon-tokens) (single source of
truth); `src/sukoon.css` embeds them so the package is self-contained.

## Install

```sh
npm install @sukoon/ui-web
# React wrappers also need: npm install react
```

From the monorepo without publishing: copy `packages/sukoon-web/` into
your project, or link the CSS file directly (the website templates in
`../../templates/web/` do exactly that).

## Quick start — CSS only

```html
<!DOCTYPE html>
<html lang="ar" dir="rtl" data-preset="ivoryGlass" data-theme="light">
<head>
  <link rel="stylesheet" href="sukoon.css">
</head>
<body class="sk-root">
  <header class="sk-topnav sk-topnav--floating">
    <a class="sk-logo" href="#"><span class="sk-logo__mark">س</span>سكون</a>
    <nav class="sk-topnav__links">
      <a class="sk-topnav__link" href="#" aria-current="page">الرئيسية</a>
      <a class="sk-topnav__link" href="#">الأسعار</a>
    </nav>
    <span class="sk-spacer"></span>
    <button class="sk-btn sk-btn--gold">ابدأ الآن ✦</button>
  </header>

  <section class="sk-hero">
    <div class="sk-container sk-hero__inner" style="text-align:center">
      <span class="sk-eyebrow">محفظة رقمية فاخرة</span>
      <h1 class="sk-display sk-display--xl">مالك… <span class="sk-gradient-text">بهدوء يليق بك</span></h1>
      <div class="sk-row" style="justify-content:center;margin-top:30px">
        <button class="sk-btn sk-btn--primary sk-btn--lg">افتح حسابك</button>
      </div>
    </div>
  </section>
</body>
</html>
```

## Quick start — React

```tsx
import '@sukoon/ui-web/css';
import {
  SukoonProvider, TopNav, Logo, Hero, Button, BalanceHero, ActionTiles,
} from '@sukoon/ui-web';

export function App() {
  return (
    <SukoonProvider preset="onyxOlive" mode="system" dir="rtl" lang="ar">
      <TopNav floating logo={<Logo href="#" />}
        links={[{ label: 'الرئيسية', href: '#', current: true }]}
        actions={<Button size="sm">ابدأ مجانًا</Button>} />
      <Hero eyebrow="محفظة رقمية فاخرة"
        title={<>مالك… <span className="sk-gradient-text">بهدوء يليق بك</span></>}
        lead="تجربة عربية واحدة متطابقة على هاتفك ومتصفحك."
        actions={<Button size="lg">افتح حسابك</Button>} />
      <div className="sk-container">
        <BalanceHero amount="٤٨٬٢٥٠" currency="ر.س" sub="▲ ١٢٫٤٪ هذا الشهر" />
        <ActionTiles tiles={[
          { label: 'تحويل', icon: '⇄' },
          { label: 'مكافآت', icon: '✦', gold: true },
          { label: 'بطاقتي', icon: '▣' },
          { label: 'ادفع', icon: '◉' },
        ]} />
      </div>
    </SukoonProvider>
  );
}
```

`useSukoon()` gives `{ preset, setPreset, mode, setMode, dir, toast }` —
queued toasts render automatically inside the provider.

## v14 Glass Island (CSS + React)

```html
<body class="sk-root sk-glass-backdrop">
  <div class="sk-glass-island sk-glass-island--compact" role="status">
    <span class="sk-glass-seed"></span>
    <span class="sk-glass-island__title">تم الاستلام ١٬٢٠٠ ج.م</span>
  </div>
  <article class="sk-glass-surface sk-glass-card sk-glass-card--hero">
    <p class="sk-label"><span class="sk-glass-seed"></span> رصيد المحفظة</p>
    <p class="sk-display">٤٨٬٢٥٠ ج.م</p>
    <button class="sk-glass-btn sk-glass-btn--primary">ابدأ الآن</button>
    <button class="sk-glass-btn">استكشف</button>
  </article>
  <nav class="sk-glass-dock sk-glass-dock--fixed" aria-label="التنقل الرئيسي">…</nav>
</body>
```

Classes: `.sk-glass-backdrop` · `.sk-glass-surface` (`--strong/--soft/--pill`)
· `.sk-glass-card` (`--hero`) · `.sk-glass-seed` · `.sk-glass-island`
(`--compact/--expanded`, `.sk-glass-island-split`, `__row/__title/__sub/
__icon/__bars`) · `.sk-glass-dock` (`--fixed`, `__item`, `__icon`) ·
`.sk-glass-btn` (`--primary/--black/--sm/--block`) · `.sk-glass-toggle` ·
`.sk-glass-slider` (set `--sk-glass-slider-value`) · `.sk-glass-input` ·
`.sk-glass-chip` (`--selected`) · `.sk-glass-sheet` + `.sk-glass-scrim` ·
`.sk-glass-dialog` · `.sk-glass-toast` (+`-stack`).
Tokens: `--sk-glass-blur/-strong`, `--sk-glass-saturate` (1.12, matte),
`--sk-glass-tint/-strong/-soft`, `--sk-glass-edge`, `--sk-glass-olive`,
`--sk-glass-seed`, `--sk-glass-island`, `--sk-glass-petal`, `--sk-glass-shadow`.

React twins: `SukoonGlassSurface`, `SukoonGlassBackdrop`, `SukoonGlassSeed`,
`SukoonGlassButton`, `SukoonGlassToggle`, `SukoonGlassSlider`,
`SukoonGlassInput`, `SukoonGlassChip`, `SukoonIsland` (+`SukoonIslandBars`,
states `compact|expanded|split`), `SukoonGlassDock`, `SukoonGlassSheet`,
`SukoonGlassToast` — same names/shapes as Flutter `SukoonGlass*`/`SukoonIslandV4`.

Glass presets: `data-preset="ivoryGlass|sageGlass|onyxOliveGlass|midnightGlass"`
(kebab aliases and `data-glass-preset="ivory|sage|onyx-olive|midnight"` work too;
in React pass them to `<SukoonProvider preset="ivoryGlass">`).
`prefers-reduced-transparency`, missing `backdrop-filter`, and
`forced-colors` all degrade glass to a solid legible surface automatically.

## v15 — Glass parity + Island v5

Clearer frosted glass, same calm identity (no glow): refraction filter
`blur + saturate(1.3) + contrast(1.06) + brightness`, two-sided hairline
edge (bright top / dim bottom via `--sk-glass-edge-inset`), depth layers
`.sk-glass-depth-1/2/3` + `.sk-glass-layer(--2)`, stronger light-glass ink
(`#15231a`) and deeper layered dark shadows. Tokens:
`--sk-glass-contrast`, `--sk-glass-brightness`, `--sk-glass-filter(-strong)`,
`--sk-glass-shadow-deep`.

**Island v5** — `.sk-island5` (+ `--expanded`, or `data-kind`) with kinds
`call · timer · charging · face-unlock · share · recording · navigation ·
score · crypto · agent`; parts `__row/__avatar/__title/__sub/__value/
__meter(__fill, set --sk-island-meter)/__action(--accept/--decline)/
__rec-dot/__wave/__arrow(--turn, mirrors in RTL)/__delta(--up/--down)/
__dots/__check`. React: `<SukoonIslandV5 kind="call" title="نورة"
onAccept={…} onDecline={…} />` (props: `expanded avatar subtitle value
meter delta deltaDirection children`).

**Glass completeness** — `.sk-glass-search` (`__icon/__clear`),
`.sk-glass-segmented` (`__item--selected`), `.sk-glass-ring` (set
`--sk-ring-value` 0–100, label in `.sk-glass-ring-wrap > __label`),
`.sk-glass-avatar` (`--sm/--lg`, `__status--away/--off`), `.sk-glass-list` +
`.sk-glass-tile` (`__icon/__body/__title/__sub/__trailing/__chevron`),
`.sk-glass-badge` (`--seed/--olive/--count`), `.sk-glass-fab`
(`--glass/--extended/--fixed`), sheet/dialog `__title/__body/__actions`.
React twins: `SukoonGlassSearch`, `SukoonGlassSegmented`,
`SukoonGlassProgressRing`, `SukoonGlassAvatar`, `SukoonGlassListTile`,
`SukoonGlassBadge`, `SukoonGlassFab`, `SukoonGlassDialog`.

Fallbacks: `prefers-reduced-transparency` (solid tint, no backdrop blur),
`prefers-reduced-motion` (no island/wave/rec animation), `prefers-contrast:
more` (stronger edge/ink), missing `backdrop-filter`, `forced-colors`, print.

## v16 — Platform parity (glass v5 + island v5)

Version `16.0.0`. Glass/island values are now canonical in
[`../sukoon-tokens`](../sukoon-tokens) (`glass` / `island` token groups) and
mirrored identically on web, React Native, Compose and SwiftUI. Added on web:
light-glass tier `.sk-glass-surface--light` / `.sk-glass-light`
(`--sk-glass-blur-light: 10px`, stronger ink under
`@media (prefers-color-scheme: light)`), seed-tinted glass
`.sk-glass-surface--seed` / `--seed-strong` (`--sk-glass-seed-tint` α .14/.22),
explicit island states `.sk-island5--compact`, `[data-state="expanded"]`,
`.sk-island5-split` / `[data-state="split"]`, seed dock `.sk-glass-dock--seed`
(gold seed dot under the active item), backdrop wash modifiers
`.sk-glass-backdrop--ivory|--sage|--onyx-olive|--midnight`. React:
`SukoonGlassSurface tone="light|seed|seed-strong"`,
`SukoonGlassBackdrop wash=…`, `SukoonGlassDock seedTint`,
`SukoonIslandV5 state="compact|expanded|split" splitTitle=…` (existing
`expanded` prop still works). `prefers-reduced-transparency`, missing
`backdrop-filter`, `forced-colors` and print fallbacks cover the new classes.
Calm frosted glass + black island, petal/gold-seed, **no glow**.

| v16 parity piece | Web CSS | Web React | Tokens |
|---|---|---|---|
| Glass blur tiers 10/18/26 | `--sk-glass-blur-light/-/-strong`, `--light` surface | `tone="light"` | `glass.blur` |
| Seed-tinted glass α .14/.22 | `.sk-glass-surface--seed(-strong)` | `tone="seed(-strong)"` | `glass.seedTint` |
| Island states compact/expanded/split | `.sk-island5` + `data-state`, `.sk-island5-split` | `SukoonIslandV5 state splitTitle` | `island.states/sizes` |
| Island 10 kinds | `.sk-island5--<kind>` / `data-kind` | `SukoonIslandV5 kind` | `island.kinds` |
| Seed dock | `.sk-glass-dock--seed` | `SukoonGlassDock seedTint` | `glass.colors.*.seed/olive` |
| Backdrop wash | `.sk-glass-backdrop--<wash>` | `SukoonGlassBackdrop wash` | `glass.backdropWash` |
| Reduced transparency | solid-token media fallback | (automatic) | `glass.reducedTransparency` |

## v20 — Learned island + photo-theme extension

Version `20.0.0`. **Learned island:** `SukoonWeeklyPattern` (pure TS in
`src/react/v20.tsx`) records island interactions into
`kind × weekday × day-phase` cells (dawn 04–07, morning 07–12, midday
12–16, afternoon 16–19, evening 19–23, night 23–04; weights opened +1 /
completed +1.6 / dismissed −0.7 / ignored −0.35; 14-day half-life
decay) and `proactiveSuggestion(kinds)` returns at most one calm,
Arabic-explained suggestion outside quiet hours (23:00 → 07:00
default). Same semantics and `{"version":20,"cells":[…]}` JSON as
Flutter, Compose and SwiftUI. React: `SukoonWeeklyHeatmap` (7×6 olive
grid, gold seed on the peak) and `SukoonProactiveIslandCard` (black
island offer). CSS: `.sk-weekly-heatmap`, `.sk-proactive-card`.

**Photo-theme extension:** `sukoonIconPack(palette, apps)` derives a
full duotone icon-pack spec from a `SukoonPhotoPalette`;
`SukoonIconPackGrid` renders petal tiles with the gold seed, and
`SukoonLockWallpaperPreview` shows the synced lock wallpaper (same
palette wash, black island pill, frosted lock cards) so home and lock
read as one calm set. CSS: `.sk-icon-pack`, `.sk-lock-preview`.
`prefers-reduced-motion` / `prefers-reduced-transparency` fallbacks
cover the new classes. Calm frosted glass + black island, petal/gold
seed, **no glow**.

```tsx
const pattern = new SukoonWeeklyPattern();
pattern.record('timer', 'completed');
const next = pattern.proactiveSuggestion(['timer', 'call']);
// next?.reasonAr — «عادةً بتتعامل معاها الصبح الاثنين»
<SukoonWeeklyHeatmap pattern={pattern} kind="timer" />
{next && <SukoonProactiveIslandCard suggestion={next} title="المؤقّت" />}
<SukoonIconPackGrid palette={SUKOON_PHOTO_PALETTES.oliveCoast} apps={apps} />
<SukoonLockWallpaperPreview palette={SUKOON_PHOTO_PALETTES.oliveCoast} islandLabel={next?.reasonAr} />
```

| v20 parity piece | Web CSS | Web React | Notes |
|---|---|---|---|
| Weekly pattern model | — | `SukoonWeeklyPattern` | JSON shared with Flutter/Compose/SwiftUI |
| Quiet hours | — | `sukoonInQuietHours`, `SUKOON_QUIET_HOURS_DEFAULT` | 23:00 → 07:00 |
| Weekly heatmap | `.sk-weekly-heatmap` | `SukoonWeeklyHeatmap` | 7×6, gold seed on peak |
| Proactive card | `.sk-proactive-card` | `SukoonProactiveIslandCard` | black island, Arabic reason |
| Icon pack | `.sk-icon-pack` | `SukoonIconPackGrid`, `sukoonIconPack` | duotone petal tiles from photo palette |
| Lock wallpaper | `.sk-lock-preview` | `SukoonLockWallpaperPreview` | synced palette + island + lock cards |

Verification: strict `tsc --noEmit` over `src/react/` passes; the
pattern model was also exercised at runtime (learning, decay, quiet
hours, proactive suggestion, JSON round-trip incl. Compose-written
JSON). No browser/device render check was run for the new surfaces.

## Presets, dark mode, RTL

- **Preset:** `data-preset` on `<html>` or any wrapper (alias:
  `data-sukoon-preset`): `sukoon` · `ocean` · `sunset` · `violet` ·
  `rose` · `mono` · `aurora` · `pearl` · `midnight` · `onyxOlive` (all 10 ship light **and** dark) + v14 glass:
  `ivoryGlass` · `sageGlass` · `onyxOliveGlass` · `midnightGlass`.
- **Dark:** `data-theme="dark"` (alias `data-sukoon-mode="dark"`, or
  `class="dark"`). Omit it to follow `prefers-color-scheme`;
  `data-theme="light"` forces light.
- **RTL:** set `dir="rtl"` — petal corners mirror so the seed corner
  stays at bottom-start, logical properties handle spacing/direction,
  and slider/progress/rating stay correct. No extra classes.
- **Reduced motion:** `prefers-reduced-motion` collapses Seed Bloom
  animations automatically; focus rings use `:focus-visible` gold rings.
- **Materials:** `.sk-glass` (frosted), `.sk-pearl` (iridescent),
  `.sk-matte`, `.sk-gold-edge` (gradient gold border).
- **Breakpoints:** compact < 600px, medium < 1024px, expanded ≥ 1440px
  (same as Flutter `SukoonBreakpoints`); `.sk-grid`, `.sk-shell`
  (sidebar layout), `.sk-hide-mobile` / `.sk-hide-desktop` included.

## Phone ↔ web parity

Build the same screen twice — once in Flutter, once on the web — with
the same names, shapes and motion:

| Flutter (phone) | Web CSS class | Web React |
|---|---|---|
| `SukoonTheme` presets | `[data-preset][data-theme]` | `<SukoonProvider preset mode>` |
| `SukoonButton` | `.sk-btn--primary/secondary/ghost/gold/danger/tonal` | `<Button variant size loading>` |
| `SukoonIconButton` / FAB | `.sk-icon-btn` / `.sk-fab` | `<IconButton>` |
| `Switch` / `SukoonToggle` | `.sk-toggle` | `<Toggle>` / `<SwitchRow>` |
| `Slider` | `.sk-slider` | `<Slider>` |
| `SukoonCard` | `.sk-card` (+`--tonal/--gold/--interactive`) | `<Card>` |
| `Chip` / `ChoiceChip` | `.sk-chip` | `<Chip>` |
| `TextField` / search / OTP | `.sk-input` / `.sk-search` / `.sk-otp` | `<TextField>` `<SearchBar>` `<OtpInput>` |
| `DropdownButton` / checkbox / radio | `.sk-select` / `.sk-check` / `.sk-radio` | `<Select>` `<Checkbox>` `<Radio>` |
| `SegmentedButton` | `.sk-segmented` | `<Segmented>` |
| `NavigationBar` (bottom nav) | `.sk-bottom-nav--floating` | `<BottomNav floating>` |
| App bar / `NavigationDrawer` | `.sk-topnav` / `.sk-sidebar` + `.sk-shell` | `<TopNav>` `<Sidebar>` |
| `TabBar` | `.sk-tabs` / `.sk-tabs--pill` | `<Tabs>` |
| Dynamic island | `.sk-island` (+`.sk-island__logo`) | `<Island logo compact>` |
| Glass v5 surface/dock/backdrop | `.sk-glass-surface--light/--seed`, `.sk-glass-dock--seed`, `.sk-glass-backdrop--*` | `<SukoonGlassSurface tone>` `<SukoonGlassDock seedTint>` `<SukoonGlassBackdrop wash>` |
| Island v5 (10 kinds, 3 states) | `.sk-island5[data-kind][data-state]` | `<SukoonIslandV5 kind state>` |
| `SnackBar` / toast | `.sk-toast-stack` + `.sk-toast` | `useSukoon().toast()` / `<Toast>` |
| `AlertDialog` | `.sk-dialog` (native `<dialog>`) | `<Dialog>` |
| `showModalBottomSheet` | `.sk-sheet` + `.sk-scrim` | `<BottomSheet>` |
| `SukoonRating` | `.sk-rating` | `<Rating>` |
| `LinearProgressIndicator` | `.sk-progress` | `<Progress>` |
| Activity / progress ring | `.sk-ring-progress` | `<ProgressRing>` |
| `CircleAvatar` / badge | `.sk-avatar` / `.sk-badge` | `<Avatar>` `<AvatarStack>` `<Badge>` |
| `DataTable` | `.sk-table` | `<DataTable>` |
| `ExpansionTile` / accordion | `.sk-accordion` | `<Accordion>` |
| Skeleton / shimmer | `.sk-skeleton` | `<Skeleton>` |
| Empty state | `.sk-empty` | `<EmptyState>` |
| `SukoonSparkline/BarChart/Donut` | `.sk-sparkline` `.sk-bars` | `<Sparkline>` `<BarChart>` `<DonutChart>` |
| `SukoonAgent*` tool rows | `.sk-tool-call` + `.sk-diff-pill` | `<ToolCall added removed>` |
| Reasoning / code / composer | `.sk-reasoning` `.sk-code` `.sk-composer` | `<ReasoningBlock>` `<CodeBlock>` `<Composer>` |
| `SukoonBalanceHero` | `.sk-balance-hero` (olive) | `<BalanceHero>` |
| Action tiles / earn card | `.sk-action-tiles` / `.sk-earn-card` | `<ActionTiles>` `<EarnCard>` |
| Bank card | `.sk-bank-card` | `<BankCard>` |
| Brand icons / connect | `.sk-brand-icon` / `.sk-connect-btn` | `<BrandIcon>` `<ConnectButton>` `<BrandGallery>` |
| Command palette (⌘K) | `.sk-palette` | `<CommandPalette>` + `useCommandPaletteShortcut()` |
| Pricing / hero / feature | `.sk-pricing-card` `.sk-hero` `.sk-feature` | `<PricingCard>` `<Hero>` `<Feature>` |
| Stat card / list tile | `.sk-stat` / `.sk-list-tile` | `<StatCard>` `<ListTile>` |
| Stepper / pagination / breadcrumb | `.sk-stepper` `.sk-pagination` `.sk-breadcrumb` | `<Stepper>` `<Pagination>` `<Breadcrumb>` |
| Menu / tooltip / alert | `.sk-menu` `.sk-tooltip` `.sk-alert` | `<Menu>` `<Alert>` |
| Learned island weekly pattern | `.sk-weekly-heatmap` | `<SukoonWeeklyHeatmap>` + `SukoonWeeklyPattern` |
| Proactive island suggestion | `.sk-proactive-card` | `<SukoonProactiveIslandCard>` |
| Photo icon pack / lock wallpaper | `.sk-icon-pack` `.sk-lock-preview` | `<SukoonIconPackGrid>` `<SukoonLockWallpaperPreview>` |

## Website templates (copy-ready)

In [`../../templates/web/`](../../templates/web/) — standalone Arabic
RTL luxury pages using only `sukoon.css` (link path is repo-relative;
swap it for your own copy or `@sukoon/ui-web/css`), each with a working
dark-mode toggle and real interactions, plus typed React versions in
`templates/web/react/`:

| Template | What it shows |
|---|---|
| `landing.html` / `react/Landing.tsx` | Floating nav, hero + phone mock, features, bank card, pricing, FAQ |
| `dashboard.html` / `react/Dashboard.tsx` | Sidebar shell, island, stats, sparkline/bars/donut, data table, ⌘K palette |
| `store.html` / `react/Store.tsx` | Product grid, search/filter chips, ratings, cart bottom sheet, toasts |
| `agent.html` / `react/Agent.tsx` | Agent thread, reasoning, tool-call diff pills, code block, composer |
| `portfolio.html` / `react/Portfolio.tsx` | Dark olive portfolio, work filter tabs, skills, contact form |
| `saas-pricing.html` / `react/SaasPricing.tsx` | Monthly/yearly toggle, featured pricing, comparison table, signup dialog + brand connect buttons |

## Demo & verification

- `demo/index.html` — standalone showcase (preset/dark/RTL switchers,
  v14 Glass Island section (island states, glass card/controls/dock) + wallet/agent/chart sections, links to all templates). Serve the
  repo root, e.g. `python3 -m http.server`, then open
  `/packages/sukoon-web/demo/`.
- `npm run typecheck` — strict TypeScript over `src/react/`.
- React templates: `npx tsc -p ../../templates/web/react/tsconfig.json`
  (from this package; paths map `@sukoon/ui-web` to the local source).

## Notes

- Font stack: `'IBM Plex Sans Arabic', Inter, system-ui…` — load the
  webfonts in your page (templates show the Google Fonts link) or the
  system fallback is used.
- Brand logos are real SVG data shared with the Flutter package
  (`assets/brands/`); see `src/react/brand-svg-data.ts` for sources.
- License: BSD-3-Clause (see `LICENSE`).

## v22 — Notification studio + smart center + multi live island

Calm frosted glass, black island, petal/gold seed, no glow, Arabic RTL.
React: `src/react/v22.tsx`; CSS-only classes: `.sk-notif-studio`,
`.sk-notif-center`, `.sk-multi-island` (+ `__` parts) in `src/sukoon.css`.
Live demo section in `demo/index.html`.

```tsx
import {
  SukoonNotificationStudio, SukoonSmartNotificationCenter,
  SukoonMultiLiveIsland, sukoonNotificationCode,
} from '@sukoon/ui-web';

// Editor (title/body/channel/importance/kind) + live glass preview +
// generated code tabs: Flutter / Android Kotlin / iOS Swift / Web.
<SukoonNotificationStudio onChange={(draft) => save(draft)} />

// Auto-grouping by channel, morning summary, quiet/digest rules.
<SukoonSmartNotificationCenter items={items} onRuleChange={saveRules} />

// Media + call + delivery + workout at once; learned priority
// (base kind weight + learnedScore, taps teach locally).
<SukoonMultiLiveIsland activities={activities} />
```

Pure helpers exported for your own UI/persistence:
`sukoonNotificationCode(draft, platform)`, `groupSukoonNotifications`,
`sukoonMorningSummary`, `sukoonMultiLivePriority`, `sortSukoonMultiLive`.
Code generation is text only — it never requests permission or sends
anything; paste it into your app's notification setup.


## v23 — Smart rules + morning digest + synced lyrics + live priority

Pure TypeScript decision layer in `src/react/v23.ts` (zero imports,
same math as Flutter v23 and the React Native twin): ordered
first-match smart rules (`evaluateSukoonSmartRules` —
deliver/quiet/digest/suppress by channel, app, keyword, importance
floor/ceiling, midnight-wrapping time window and weekday, urgent
VIP bypass), `buildSukoonMorningDigest` (counts by decision and
channel, calm score, Arabic/English headlines, highlights), synced
lyrics (`parseSukoonLrc`, `sukoonActiveLyricIndex`,
`sukoonLyricProgress`, `sukoonLyricWindow`), and live-activity
priority (`sukoonLivePriorityV23`, `sortSukoonLiveActivitiesV23`,
`sukoonPrimaryLiveActivityV23` — base kind + learned + pinned +
expiring-soon − staleness). It decides and sorts only; it never
requests permission, schedules, or plays audio.
