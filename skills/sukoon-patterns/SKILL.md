---
name: sukoon-patterns
description: Sukoon reference-pattern library. Read BEFORE designing any screen with Sukoon UI. Decision trees from app type to pattern to components to layout, spacing/color/hierarchy recipes, and the mandatory screenshot self-critique loop. Principles only, original Sukoon writing.
---

# Sukoon Patterns — مكتبة الأنماط المرجعية

You do not need taste. You need to follow this file. The library's
intelligence primitives (`SukoonRhythmScaffold`, `SukoonAccentGuard`,
`SukoonSectionShelf`, shelves, dock, tool tree) make bad composition
hard to express; this skill tells you WHICH pattern to pick and how
to judge the result. Templates are secondary — patterns + primitives
are the system.

## The 90/9/1 color law

Every screen, every app type:

- **90%** quiet surface: one hue world's background/surface, solid,
  matte. (`SukoonSurfaces`: background < surface < raised < tint.)
- **9%** ink and muted text, hairlines, tint washes.
- **1%** accent: ONE saturated thing — the primary button, the
  selected state, the chart line. Gold is a micro-seed inside that
  1% (a dot, a tip, a selected marker), never a surface.

If you can name two accent colors on your screen, one of them is
slop. Semantic color (money in/out, error) is information, not
accent, and stays muted.

## Spacing law (locked rhythm)

Only 4 / 8 / 12 / 16 / 24 / 32 / 48. Page padding 20. Section gap
32. Title-to-content 12. Row padding 14-16. Hero-to-question >= 24,
question-to-input >= 20, input-to-trust >= 32. `SukoonRhythmGrid.snap`
enforces it; do not fight it with arbitrary values.

## Type law

Sizes: 32 display / 20 title / 17 section / 15 body / 12.5 caption.
At most 4-5 sizes per screen. Arabic: line-height >= 1.5 (body
>= 1.65), letter-spacing ZERO always. Hierarchy comes from size +
weight + whitespace, never from color variety.

## Shape law

Petal corners, radius clamped 10..28 (`SukoonAccentGuard.petal`).
Hairline borders, surface levels instead of shadows. Glass ONLY
over real content (dock, sheets, island, media). No gradient, no
glow, no aurora, no emoji icons, no cards-in-cards, no equal card
stacks, no invented numbers.

## Decision tree: app type -> pattern -> components

| You are building | Pattern | Read | Start from |
|---|---|---|---|
| Tracking / delivery / one-question utility | Hero composer | references/tracking.md | `SukoonHeroFlow` |
| Bank / wallet / money | Dark finance + wallet shell | references/finance.md, wallet.md | `SukoonFinanceApp`, `SukoonWalletShell` |
| Music / media / catalog browsing | Shelves | references/music.md | `SukoonRhythmScaffold` + `SukoonMixShelf` + `SukoonFloatingDock` |
| AI agent / chat with tools | Transparency | references/agent.md | `SukoonThoughtSummary` + `SukoonToolTree` + `SukoonAgentComposer` |
| Picker / chooser / settings list | Floating logo sheet | references/dialog.md | `SukoonLogoSheetDialogV2` |
| Anything else | Ask: one question? -> hero. Browsing? -> shelves. Ledger of things? -> section shelves + hairline rows. | this file | `SukoonRhythmScaffold` + `SukoonSectionShelf` |

## Decision tree inside a screen

1. What is the ONE thing this screen is for? That gets the hero
   position and the only saturated accent.
2. What does the user tap first? Exactly one primary
   (`SukoonSmartButton`). Everything else is a quiet chip, row, or
   text action.
3. Is the content browsable collections? Shelves (title + see-all +
   horizontal tiles). Is it a list of records? Ledger rows with
   hairlines and tabular numbers. Never both card-stacked.
4. Are numbers shown? They must compute from data on screen or be
   labeled demo. No fake %, no fake users, no fake ratings.
5. States: loading (tint skeleton), empty (one human sentence + one
   action), error (what happened + retry), offline (honest notice).
   A screen without states is unfinished.

## Screenshot self-critique loop (mandatory, no exceptions)

1. Render: light, dark, RTL, plus mid-animation/mid-drag if the
   screen moves.
2. Inspect like a stranger and score with the rubric below.
3. Fix in order: spacing -> color -> type -> icons -> copy ->
   states. One pass per category.
4. Re-render the same frames; compare before/after.
5. Run `python3 tool/slop_code_checker.py <your dart files>`.
6. **Gate: audit <= 5/30 AND checker passes. Above gate = redesign
   the screen, not ship with notes.**

### Scoring rubric (2 points each, 30 total)

1. Second accent color present
2. Gradient or glow anywhere
3. Equal card stack / cards in cards
4. More than one saturated primary
5. Emoji as icon, or fake/hand-drawn logo
6. Invented metric or unlabeled demo number
7. Spacing off the 4..48 rhythm / crowded sections
8. More than 5 type sizes, or letter-spacing on Arabic
9. Glass over flat color (not over real content)
10. Weak hierarchy: can't tell what to tap first in 2 seconds
11. Clipped text, broken Arabic shaping, overflow
12. Missing loading/empty/error state
13. Radius outside 10..28 petal family
14. Contrast below AA on any text pair
15. Copy hype ("revolutionary", "seamless") instead of plain words

## Reference anatomy (what "good" looks like, principles only)

Studied from calm reference screens across tracking, finance,
wallet, music and agent products; re-expressed in Sukoon identity.
No assets, layouts or branding copied — see references/ per type.
The shared DNA: one hue world, one hero, one primary, generous
whitespace doing the hierarchy, real logos/content, honest numbers,
functional glass only over content, matte solid surfaces.
