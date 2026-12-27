# Composition — تنسيق بلا سلوب (v71)

Reference inspiration: Peek parcel tracker
(https://github.com/plhery/peek-delivery-tracker), studied for
composition principles only. No assets, code, branding or layout
were copied; the system below is original Sukoon work. Peek is AGPL-3.0 with separate trademark terms; nothing of Peek
(code, assets, branding) is redistributed here — principles only.

## What we learned

- **One warm hue world**: tinted hero surface and saturated primary
  button are siblings in one hue family; text is ink on the tint.
- **Hero scene, not hero card**: a spatial illustration (map, route
  arc, endpoints, object) fills the tinted area and shows the
  product's world at a glance.
- **Status pill** with a real recent event anchors trust.
- **One big human question** («Where's my parcel?») + one-line sub.
- **Single paste/input field, ONE saturated primary button.**
- **Quiet trust row**: honest caption + real carrier logos.
- Hierarchy by size and whitespace; rounded 24–28; no equal card
  stack, no gradients, no glow, no emoji icons.

## Sukoon implementation

- `SukoonHueWorld` — sand / sage / clay / nightSage tint+primary
  token pairs, AA contrast verified in tests.
- `SukoonHeroScene` — tinted hero, painted calm map + dashed route
  arc + endpoint rings + seed parcel, status pill, stamp mark.
- `SukoonQuestionComposer` — question + sub + input + one primary
  + quiet chips.
- `SukoonTrustRow` — caption + real `SukoonBrandIcon` logos.
- `SukoonHeroApp(...)` — one-liner flagship home.
- `SukoonCompositionAudit` — measurable guard (one primary, hero
  ratio 30–55%, one hue, no equal stack/gradient/glow/emoji).
- Template `templates/hero_composer_app.dart`.
- Agent skill `skills/sukoon-composition/SKILL.md` — mandatory
  reading before home/landing/flagship screens.

Demo: parcel (sand), finance (sage), health (clay), travel
(nightSage dark) — same system, four domains, Arabic RTL.
Demo data is simulated and labeled as such in code.

## Floating logo dialog

`SukoonLogoSheetDialog` + `showSukoonLogoSheetDialog`: backdrop blur
and dim over real content, deep soft shadow, segmented grid/list,
add button, count badge, real brand logo tiles, page dots, selected
seed dot, dismiss on outside tap/back. Light and dark demo screens.

## v71 — animated hero, full flow, dialog v2, audit v2

- `SukoonHeroSceneV2` — arc draw-on, traveling gold seed, parallax
  layers, black status island; reduced-motion respected.
- `SukoonHeroFlow` — home → ledger detail → confirm sheet →
  success island, with loading/empty/error/offline states;
  parcel/finance/health/travel one-liner flow apps.
  Template `templates/hero_flow_app.dart`.
- `SukoonLogoSheetDialogV2` — search, drag detents, grid/list
  morph, multi-select, long-press menu.
- `SukoonCompositionAuditV2` — stricter measured guard, CI-ready:
  hero ratio 0.30–0.55, exactly one primary, one hue family,
  whitespace budget, type-scale steps, states required.
- Screenshot critique loop (light/dark/RTL/mid-animation/mid-drag,
  fix spacing→color→type→icons→copy→states, re-render, gate ≤5/30)
  in `skills/sukoon-composition/SKILL.md`. Details: `docs/V71.md`.

## v71 — dark finance + wallet

Deep matte olive/ink finance world (`SukoonFinanceTheme.deep`):
one hero number («آمن للصرف»), one lime-sage accent, gold seed,
semantic money colors only, ledger rows instead of card stacks,
painted solid-tint charts, keypad-first entry. Wallet shell locks
the composition (data-only params) with a vivid sage shield band
between rounded sheets; `SukoonCompositionGuard` audits the live
tree in debug. Recipe + dumb-agent-proof rules:
`skills/sukoon-composition/SKILL.md`. Details: `docs/V71.md`.
