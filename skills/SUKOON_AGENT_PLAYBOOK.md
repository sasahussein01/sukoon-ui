# Sukoon Agent Playbook — دليل الوكيل لبناء برنامج بسكون

You are an AI agent building an app with **Sukoon UI**. Read this first,
then `skills/README.md` in its stated order. This playbook wins on conflicts
about visual identity; the embedded skills win on process.

## Identity (non-negotiable)

- Calm, solid, matte surfaces. Warm ivory / deep olive. **No glow, no aurora,
  no purple/blue gradients, no gradient text, no emoji as icons.**
- Functional glass ONLY for island / dock / sheets / media over real content.
- One sage accent; gold only as a micro seed dot. Petal corner + seed signature.
- Black island/notch for live activities and notifications.
- Arabic RTL first-class: no letter-spacing on Arabic, body line-height ≥ 1.8,
  full RTL mirroring, tap targets ≥ 48px.
- Controls visible and tactile: buttons sink, toggles droplet, sliders sculpted
  with value bubble. Never bury controls in text-ledger screens.
- Real content and real states (loading/empty/error/disabled). No fake metrics,
  no identical card trios, no cards inside cards, no hype copy.
- Distinct from iPhone and Material: borrow ideas, never copy the look.

## Workflow (plan → design → build → verify → gate)

1. **Understand**: superpowers/brainstorming + mattpocock/grilling.
   Ask until the app's job, audience, and screens are unambiguous.
2. **Spec & plan**: mattpocock/to-spec + domain-modeling; superpowers/writing-plans.
   Small verifiable tasks, exact files.
3. **Design direction**: DESIGN.md tokens first; design-director-pro brief-first,
   tokens before components; hallmark anti-slop floor. One accent, real type scale.
4. **Build**: Sukoon components first (check AI_AGENT_GUIDE + docs/COOKBOOK before
   inventing widgets); flutter-official architecture/responsive/layout skills;
   addyosmani/frontend-ui-engineering + accessibility-engineering.
5. **Test**: superpowers/test-driven-development; flutter widget/integration tests;
   dart-run-static-analysis clean.
6. **Debug**: superpowers/systematic-debugging — root cause before fixes.
7. **Review**: addyosmani/code-review-and-quality + mattpocock/code-review.
8. **Anti-slop gate**: design-director-pro audit ≤ 5/30, screenshot critique of
   every screen (light + dark, RTL), hallmark checks. Above gate = redesign, not ship.
9. **Verify before claiming done**: superpowers/verification-before-completion —
   run it, screenshot it, state limits honestly (simulated data, platform limits).
10. **Ship**: addyosmani/shipping-and-launch checklist.

## Platform honesty

- Android cannot restyle the whole notification shade; use MediaSession,
  rich notifications, channels, RemoteViews within limits. iOS: Live Activity /
  Dynamic Island / Now Playing. Never claim otherwise.
- Simulated/demo data must be labeled. Checksums are not signatures.
- Preserve upstream licenses in skills/; never edit embedded skill files —
  adapt here in the playbook instead.

## Composition first (v71)

For home/landing/flagship screens read `skills/sukoon-composition/SKILL.md` and start from `SukoonHeroFlow` / `templates/hero_flow_app.dart` (or `SukoonHeroApp(...)` for a single screen): one hue world, animated `SukoonHeroSceneV2`, one human question, one input, ONE primary action, quiet trust row with real logos, full flow home -> ledger detail -> confirm sheet -> success island with loading/empty/error/offline states, `SukoonLogoSheetDialogV2` for logo pickers. Pass `SukoonCompositionAuditV2` + screenshot critique loop + anti-slop gate <=5/30.


## Design intelligence (v71) — read the pattern library first

Before designing any screen: `skills/sukoon-patterns/SKILL.md` +
`skills/sukoon-patterns/references/` per app type (finance, music,
agent, tracking, dialog, wallet). 90/9/1 color law, locked rhythm,
decision trees, mandatory screenshot critique (redesign > 5/30),
build from intelligence primitives (`SukoonRhythmScaffold`,
`SukoonAccentGuard`, shelves/dock/tool tree), and gate with
`python3 tool/slop_code_checker.py <dart files>`.

## v73 packs

Fourteen more embedded packs (184 skills) — see `skills/README.md`
v73 table. Match pack to task: Android/Firebase/Supabase/Expo/
iOS/mobile audits/anti-slop-extra/context-engineering. Sukoon
identity and anti-slop gate still outrank every pack.
