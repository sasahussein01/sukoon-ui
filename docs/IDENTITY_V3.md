# Sukoon Identity V3 — Glass Island (v14)

> User feedback that forced this work: v13's glow/aurora identity was
> rejected — *"too much glow looks ugly, drop glow entirely."* V3 keeps the
> recognisable Sukoon marks (petal, gold seed, black island, sage/olive/
> ivory/gold, Arabic RTL, iPhone spacing) and rebuilds the material as
> **calm frosted matte glass**. Reference concept: `d-glass-*.png`
> (home light, controls, wallet, agent, lock dark).

## The material in one sentence

Frosted matte glass floating over a quiet sage/ivory wash, one black
island pill at the top, one glass dock at the bottom, deep olive for the
single filled action, and a small gold seed that only appears where it
means something.

## Anti-glow rules (non-negotiable)

1. **No glow.** No coloured halos, no `box-shadow` in teal/gold/mint, no
   inner glow, no glowing edges. Depth comes from blur + tint + a 1px
   hairline edge + one soft neutral-olive shadow. If a shadow has a hue
   you can name, it is wrong.
2. **No aurora.** No teal→gold→mint gradient borders, no aurora pools, no
   gradient text on identity surfaces, no orbs. The backdrop is a quiet
   two-wash sage/ivory (or onyx/midnight) gradient — it should read as
   *light in a room*, not as an effect.
3. **No neon, no saturation tricks.** Glass saturate stays ≈1.12. Colours
   are sage, olive, ivory, gold, black — muted, matte, quiet-luxury.
4. **One filled thing per zone.** Deep olive fill = primary action or the
   selected dock item. Black fill = the island (and selected chip). Everything
   else is frosted glass. Two competing fills on one card = redesign.
5. **The seed is small and functional.** A 8–9dp gold half-dot for primary
   action, selection, status. Never a halo, never decoration, never bigger
   than the text it sits beside.
6. **Petal, but subtle.** Radius `30/30/30/12` (small controls `20/20/20/9`),
   seed corner at bottom-start, flipping in RTL. Visible if you look,
   quiet if you don't. Pills stay pills (island, dock, input, toggle).
7. **iPhone spacing.** Generous page padding (20–24), 16–22 gaps, large
   calm type, touch targets ≥48. Density is the enemy of calm.
8. **Motion settles, never bounces.** ~380ms ease-out size/position settle
   for island and dock; press = slight scale (0.975). No spring overshoot
   on identity surfaces, no shimmer.

## Glass tokens

| Token | Value (ivory glass) | Meaning |
| --- | --- | --- |
| blur | 18 (strong 26 for sheet/dialog/dock) | frost amount |
| saturate | 1.12 | matte lift, never neon |
| tint | white 55% (strong 78–80%, soft 38%) | glass body |
| edge | white 85%, 1px | hairline light edge |
| shadow | neutral-olive, soft, one layer + hairline | depth without glow |
| olive | `#39513F` (deep `#2C4032`) | primary fill / selected dock |
| seed gold | `#C49A52` | seed half-dot only |
| island | `#0A0D0A`, ink `#F4F2E9` | black island pill |
| ink / ink-soft | `#1D2A21` / `#5C6D60` | text on glass |
| petal | 30/30/30/12 · small 20/20/20/9 | shape system, RTL-flipped |
| backdrop | sage wash top-end + warm ivory wash bottom-start over ivory | the room light |

Flutter: `SukoonGlassTokens`. Web: `--sk-glass-*` custom properties in
`packages/sukoon-web/src/sukoon.css`. Presets (variables only, same
components): **ivory glass** (light), **sage glass** (light, greener),
**onyx-olive glass** (dark), **midnight glass** (dark, cooler).

## Island states (`SukoonIslandV4` / web `SukoonIsland`)

| State | Shape | Use |
| --- | --- | --- |
| compact | black pill, icon disc or seed + title + trailing (bars/timer) | live activity at rest, toast-like confirmations |
| expanded | black petal card, row + body | tap-to-open detail, now-playing, payment received |
| split | two black mini-pills, quiet 10dp gap | two live activities at once (music + timer) |

Rules: the island is always black (both brightnesses), always one
activity per pill, text is ivory with 62%-opacity subtitle, icon sits in
a deep-olive petal disc, equaliser bars are muted sage. It morphs by
settling size — never slides in from an edge, never glows.

## Blur budget (performance + taste)

- Backdrop wash: free (a gradient, no blur).
- Per screen: dock + island + the visible glass cards. Cards over a
  *static* wash may use the strong tint with blur off if profiling says so.
- Overlays: one sheet **or** one dialog at a time, plus its scrim.
- Never stack glass on glass on glass; never blur a scrolling list item
  individually — put the list on one glass surface.
- If a surface sits on a flat colour (not the wash/photo), skip blur:
  use the strong tint. Blur over nothing is wasted GPU.

## Accessibility over blur

- Text on glass must pass contrast against the **worst-case** backdrop
  behind it, not the average. Body text uses the strong tint or sits on
  the calm part of the wash; never small grey text over a photo.
- `prefers-reduced-transparency` (web) / reduce-transparency (platform):
  glass becomes a solid ivory (light) or solid onyx/midnight (dark)
  surface with a visible edge. The web CSS does this automatically;
  Flutter surfaces must honour the same fallback.
- No `backdrop-filter` support → near-opaque tint (web handles this).
- Focus is a 2px gold outline with offset — visible on glass and black.
- Touch targets ≥48dp even when the visual pill is 40–44dp tall.
- Reduced motion: island/dock change state instantly; bars stop.
- The seed dot is never the only signal: pair it with text/state.

## Do / Don't

| Do | Don't |
| --- | --- |
| Frosted white card, white hairline, soft shadow over sage wash | Aurora gradient border, teal/gold glow shadow |
| Black island pill, ivory text, sage bars | Coloured/glowing island, neon equaliser |
| Deep-olive primary button with tiny gold seed | Gradient button, glowing button, gold-everything |
| Glass dock, olive selected pill, muted labels | Full-width opaque bottom bar, equal generic tabs |
| Selected chip = black pill | Selected chip = gradient/glow |
| Quiet wash backdrop | Orbs, aurora pools, mesh gradients, sparkle |
| One hero glass card per screen | Every card hero, stacked glass layers |
| Petal 30/30/30/12, RTL-flipped | Symmetric 16px radius everywhere (generic) or extreme asymmetry |
| Settle motion 380ms | Bounce, overshoot, shimmer, pulsing glow |

## Anti-generic checklist (still applies, V3 edition)

- [ ] Squint test: calm frosted glass + black island + olive — could this
      be mistaken for stock Material/iOS? If yes, the island/dock/seed
      rhythm is missing.
- [ ] Zero glow/aurora/neon anywhere on the screen?
- [ ] Backdrop is the quiet wash, cards are frosted with hairline edge?
- [ ] Island present in the right state (compact/expanded/split)?
- [ ] Dock is a floating glass pill with olive selection?
- [ ] Exactly one olive fill per zone; seed dots only where functional?
- [ ] Petal radius with RTL seed corner; pills for island/dock/input?
- [ ] Contrast checked over the real backdrop; reduce-transparency safe?
- [ ] Blur budget respected (no per-item blur in lists)?

A beginner who uses only the glass backdrop + `SukoonGlassSurface` +
`SukoonGlassButton` + island + glass dock passes this list by default —
that is the point of the layer. See [V14.md](V14.md) for the API list.
