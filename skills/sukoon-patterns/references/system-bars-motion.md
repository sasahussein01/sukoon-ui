# System bars + calm motion (v72) — read before building any screen

The two things that make an otherwise good design look cheap:
opaque phone bars cutting the design, and loud/default motion.
Sukoon removes both by default. Your job is to not reintroduce
them.

## System bars rules

1. **Never an opaque bar.** Status and navigation bars are fully
   transparent; content flows behind them. `SukoonApp` does this
   by default (`edgeToEdge: true`). Do not set `statusBarColor`
   or `systemNavigationBarColor` to a solid color anywhere.
2. **Icon brightness is automatic.** `SukoonSystemBars.styleFor`
   picks dark/light icons from surface luminance. If a screen's
   top surface differs from the app background (tinted hero, dark
   finance), wrap it in `SukoonEdgeToEdge(surface: ...)` or use
   `SukoonEdgeScaffold(world: ...)` so icons stay readable.
3. **Hero surfaces reach the top edge.** The tinted hero block
   starts at y=0 behind the clock; first text sits below
   `SukoonInsets.of(context).contentTop`. A white strip above the
   hero is the old ugly bar coming back.
4. **Dock floats above the nav inset**, never glued to the bottom
   edge and never overlapping the gesture pill / three buttons:
   `SukoonEdgeDock` inside `SukoonEdgeScaffold` handles it.
5. **Scroll content clears the bars**: bottom padding
   `SukoonInsets.scrollBottomPadding`; a fade scrim
   (`topScrim`/`bottomScrim`) only where scrolling text would hit
   system icons. Scrim = functional fade, not decoration.
6. **Island merges with the status area** (`SukoonStatusIsland`),
   centered between clock and battery — one shape, not two.
7. Android setup (manifest predictive-back flag, transparent
   styles, MainActivity) is in `templates/android/EDGE_TO_EDGE.md`;
   iOS notes in `templates/ios/EDGE_TO_EDGE.md`. Copy them; do not
   improvise.

## Calm motion rules

1. **One language**: 120–320ms (`SukoonCalmMotion` tokens), one
   easing family (`calmOut`), transform + opacity only. No bounce,
   no elastic, no spin, no glow pulse.
2. **Navigation**: `SukoonPageRoute` (seedBloom default;
   sharedAxis for sibling flows, fadeThrough for tab-like swaps).
   Theme transitions already apply to plain MaterialPageRoutes.
3. **Exit mirrors enter.** Sheets/dialogs: `showSukoonCalmSheet`
   / `showSukoonCalmDialog`. Predictive back must preview the
   exit (manifest flag + theme builder); never block back.
4. **Lists stagger** with `SukoonStagger` (36ms apart, capped).
   Buttons sink (`SukoonCalmPress`), toggles travel
   (`SukoonCalmToggle`), dock/island morph in place.
5. **Reduced motion is mandatory**: every Sukoon motion widget
   checks `MediaQuery.disableAnimations`. Yours must too —
   `SukoonCalmMotion.resolve(context, duration)`.
6. Screenshot critique includes mid-transition frames: if a
   mid-frame looks broken (clipping, double bars, jumping dock),
   the motion is wrong even if endpoints look fine.

## v73 — NEVER draw fake system bars

The phone draws its own status/navigation bars. Drawing a copy
(clock/battery/wifi/back-home) inside the app duplicates them on
a real device (user-reported v72 bug). Simulated bars are for
golden screenshots ONLY, gated behind
`--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true`, default off.
In the app: transparent real bars + content behind them, always.
