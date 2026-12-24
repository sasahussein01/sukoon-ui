# @sukoon/ui-web

Sukoon UI for the web: a framework-agnostic CSS component library plus
React wrappers. Petal corners `28/28/28/10`, golden seed dot, sage-teal/gold,
calm + professional, Arabic RTL first-class, Seed Bloom motion.

Tokens come from [`../sukoon-tokens`](../sukoon-tokens) (single source of
truth); `src/sukoon.css` embeds them so the package is self-contained.

## Install

```sh
npm install @sukoon/ui-web
# React wrappers also need: npm install react
```

## CSS only (any framework, or none)

```html
<link rel="stylesheet" href="node_modules/@sukoon/ui-web/src/sukoon.css">
<html lang="ar" dir="rtl" data-sukoon-preset="sukoon">
<body class="sk-root">
  <button class="sk-btn sk-btn--primary">ابدأ الآن</button>
  <div class="sk-card">بطاقة بزوايا بتلة</div>
</body>
```

- **Preset:** `data-sukoon-preset` on `<html>` (or any wrapper):
  `sukoon` · `ocean` · `sunset` · `violet` · `rose` · `mono` · `aurora` ·
  `pearl` · `midnight` · `onyxOlive`.
- **Dark:** add `class="dark"` (or `data-sukoon-mode="dark"`). Without it,
  `prefers-color-scheme` is respected; `class="light"` forces light.
- **RTL:** set `dir="rtl"` — petal corners mirror (seed corner stays at
  bottom-start), logical properties handle spacing, slider/progress/rating
  keep correct direction. No extra classes needed.
- **Reduced motion:** `prefers-reduced-motion` collapses Seed Bloom
  animations automatically.

Open [`demo/index.html`](demo/index.html) for a standalone showcase with
preset / dark / RTL switchers (serve the folder, e.g.
`python3 -m http.server`, then visit `/demo/`).

## React

```tsx
import '@sukoon/ui-web/css';
import {
  SukoonProvider, Button, Card, Toggle, useSukoon,
} from '@sukoon/ui-web';

export function App() {
  return (
    <SukoonProvider preset="ocean" mode="system" dir="rtl">
      <Card>
        <h2 className="sk-title">أهلًا بك</h2>
        <Toggle aria-label="الإشعارات" defaultChecked />
        <SaveButton />
      </Card>
    </SukoonProvider>
  );
}

function SaveButton() {
  const { toast } = useSukoon();
  return <Button onClick={() => toast('تم الحفظ', 'success')}>حفظ</Button>;
}
```

`SukoonProvider` accepts controlled or uncontrolled `preset` / `mode`
(`'light' | 'dark' | 'system'`), `dir` (default `'rtl'`), and renders the
toast stack for `useSukoon().toast(message, tone?)`.

## Components

| CSS class | React | Notes |
| --- | --- | --- |
| `.sk-btn` | `Button` | `--primary` (seed dot) / `--secondary` / `--ghost`, `--sm`, `--block` |
| `.sk-toggle` | `Toggle` | `role="switch"` button or checkbox input |
| `.sk-slider` | `Slider` | petal thumb; set `--sk-slider-fill` % (React does it) |
| `.sk-card` | `Card` | petal radius; `--tonal` / `--gold` / `--flat` / `--interactive` |
| `.sk-chip` | `Chip` | `--selected` shows the seed dot |
| `.sk-input`, `.sk-field` | `TextField` | label / hint / error wiring |
| `.sk-bottom-nav` | `BottomNav` | glass bar, `--floating` pill variant |
| `.sk-island` | `Island` | floating pill, `--expanded` blooms open |
| `.sk-toast` | `Toast` + provider queue | `--success` / `--error` |
| `.sk-dialog` | `Dialog` | native `<dialog>`, backdrop blur |
| `.sk-rating` | `Rating` | golden stars, hover bloom |
| `.sk-progress` | `Progress` | `--sk-progress-value` %, `--indeterminate` |
| `.sk-avatar` | `Avatar` | petal avatar, initials fallback, status dot |
| `.sk-segmented` | `Segmented` | pill tab group |
| `.sk-search` | `SearchBar` | pill search field |
| `.sk-otp` | `OtpInput` | auto-advance, paste-to-fill, always LTR cells |

Most React components are controlled-or-uncontrolled (`value`/`defaultValue`
+ `onChange`).

## RTL notes

- Direction is inherited from `dir`; components use logical properties
  (`inset-inline-start`, `margin-inline`, …) throughout.
- The petal radius is exposed as `--sk-petal`, which swaps to the mirrored
  value under `[dir="rtl"]`; use it for your own surfaces too.
- OTP cells and rating stars stay LTR internally (numbers/stars read
  left-to-right) while surrounding layout mirrors.
- Typography stack is `'IBM Plex Sans Arabic', Inter, system-ui, …` —
  self-host the fonts (OFL) or let system fonts take over.

## Development

```sh
npm install
npm run typecheck   # tsc --noEmit over src/react
```

Token changes belong in `../sukoon-tokens/tokens.json`; regenerate there
(`python3 generate.py`) and re-sync the token section at the top of
`src/sukoon.css`.

## License

BSD-style; see [LICENSE](LICENSE).
