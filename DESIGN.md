---
name: Sukoon UI — سكون
version: 71.0.0
colors:
  ivory: "#F6F1E7"
  ink: "#1C2420"
  sage: "#0E6B5C"
  sage-soft: "#DCE8DF"
  olive-deep: "#232B1E"
  gold-seed: "#C9A24B"
  island: "#0A0A0A"
typography:
  latin: Inter
  arabic: IBM Plex Sans Arabic
  arabic-body-line-height: 1.8
  arabic-letter-spacing: 0
spacing:
  grid: 4
  tap-target-min: 48
shape:
  petal-radius: "28/28/28/10 (RTL-aware)"
motion:
  name: Seed Bloom
  duration-ms: "120-240"
  reduced-motion: respected
hero:
  scene: SukoonHeroSceneV2 # animated arc, traveling seed, parallax, status island
  ratio: "0.30-0.55 of screen height, ~0.40 target"
  radius: "24-28 petal"
  question-size: 32
  primary-height: 58
flow:
  component: SukoonHeroFlow # home -> ledger detail -> confirm sheet -> success island
  states: [loading, empty, error, offline]
dialog:
  component: SukoonLogoSheetDialogV2 # search, detents, grid/list morph, multi-select
audit:
  component: SukoonCompositionAuditV2 # measured, CI-ready; gate <=5/30
---

# Sukoon DESIGN.md

Format follows google-labs-code/design.md (embedded at
`skills/google-design-md/`): machine-readable tokens above, rationale below.

## Rationale

Sukoon is calm, matte, quiet-luxury. Solid surfaces carry the design;
glass is functional only (island, dock, sheets, media over real content).
One sage accent; gold exists only as a micro seed dot — the signature.
Petal corners and the seed motif make it recognizable without glow,
gradients, or imitation of iPhone/Material. Arabic RTL is first-class.

## Bans (anti-slop)

No glow/aurora, no purple-blue gradients, no gradient text, no emoji icons,
no identical card trios, no fake metrics/testimonials, no cards in cards,
no letter-spaced Arabic. Audit gate: design-director-pro score ≤ 5/30.

## Agent entry

Read `skills/SUKOON_AGENT_PLAYBOOK.md`, then `skills/README.md` in order,
before designing or coding any screen with this library.

## Composition (v71)

Flagship screens use the Hero Composer + Hero Flow system (`docs/COMPOSITION.md`, `docs/V71.md`): one hue world (sand/sage/clay/nightSage tint+primary pairs), animated `SukoonHeroSceneV2` ~40%, question headline 32, single input, one primary button 58px, trust row with real logos, radius 24-28 petal, whitespace hierarchy, no equal card stacks. Full apps start from `SukoonHeroFlow` (home -> ledger detail -> confirm sheet -> success island, real loading/empty/error/offline states); logo pickers use `SukoonLogoSheetDialogV2`; `SukoonCompositionAuditV2` is the measured CI gate.
