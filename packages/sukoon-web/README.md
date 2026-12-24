# @sukoon/ui-web — Sukoon UI v11 للويب

مكتبة تصميم فاخرة للويب **بمستوى نواة Flutter نفسه**: نفس الهوية
(أخضر مريمي/ذهبي، زوايا بتلة `28/28/28/10`، نقطة البذرة الذهبية،
حركة Seed Bloom)، نفس الـ10 presets فاتح/داكن، وعربي RTL أولًا —
حتى يخرج تطبيق هاتفك وموقعك بتصميم فخم واحد متطابق.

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
<html lang="ar" dir="rtl" data-preset="sukoon" data-theme="light">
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

## Presets, dark mode, RTL

- **Preset:** `data-preset` on `<html>` or any wrapper (alias:
  `data-sukoon-preset`): `sukoon` · `ocean` · `sunset` · `violet` ·
  `rose` · `mono` · `aurora` · `pearl` · `midnight` · `onyxOlive`.
  All 10 ship light **and** dark palettes.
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
  v11 wallet/agent/chart section, links to all templates). Serve the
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
