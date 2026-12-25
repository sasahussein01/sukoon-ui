# Sukoon Identity V2 — the anti-generic layer

> User feedback that forced this work: *"the design feels ordinary — like
> something anyone could make, not distinctive as a new library."*
> V1 was calm and professional, but a screenshot could be mistaken for
> Material 3 or iOS. V2 exists so that can never happen again.

## Audit: generic patterns killed

| Generic pattern (V1 / Material / iOS) | Identity V2 replacement |
| --- | --- |
| Symmetric rounded rectangle (`BorderRadius.circular(16/28)` everywhere) | **Petal asymmetry**: three 34dp corners + one 8dp seed corner at bottom-start, flipping in RTL (`SukoonPetal`) |
| Flat white/grey card fill | **Living Stone**: onyx-olive / ivory gradient + deterministic procedural grain + inner top glow (`SukoonSigStone`, `SukoonSigGrainPainter`) |
| Grey hairline border | **Aurora edge-light**: teal → gold → mint gradient stroke on hero surfaces and focus states |
| Black/grey drop shadow | **Tinted layered shadows**: teal depth + gold whisper, never black |
| Stock Material/iOS glyphs | **Seed-stroke icons** (`SukoonSigIcon`): round-cap custom paths, one petal/seed motif, gold seed accent in every glyph |
| Ripple from touch point | **Bloom from seed**: press ripple + specular sweep always originate at the button's seed core; clay dent scales toward the seed corner |
| Pill switch, plain circle thumb | **Droplet toggle**: petal track, seed inside the thumb, thumb stretches mid-travel |
| Straight slider line + circle thumb | **Sculpted stem slider**: wavy track, aurora bloom trail, seed-in-ring thumb with a leaf |
| Full-width bottom bar, equal tabs | **Seed dock**: floating petal island, travelling seed indicator, labels bloom on selection, optional raised seed-core centre action |
| Floating-label outlined text field | **Seed-notch input**: label rides in the concave notch bite on the top edge; focus lights the aurora edge |
| Grey pill chips / segmented control | Petal chip with seed dot; segmented indicator is a teal petal that morphs between segments |
| Straight progress bar | **Growing stem**: wavy aurora stem, sprout leaves, seed head riding the tip |
| Circular spinner | **Seed Bloom loader**: five petals opening around the golden seed core |
| Circle/squircle FAB | **Seed-core FAB**: petal blob, glyph above a golden seed |
| Stacked generic list rows | **Seed-rail tiles**: one aurora stem down the list with a seed node per row |
| Centred column of equal cards | **Asymmetric layout rhythm**: cards lean start/end alternately; hero cards carry the seed-notch |
| Slide/push page transition | **Petal morph route** (`SukoonSigPetalRoute`): page blooms out of the seed point |
| Flat scaffold background | **Stone backdrop**: onyx/ivory gradient, grain, teal + gold aurora pools |

## Identity rules (non-negotiable)

1. **34 vs 8.** The petal asymmetry must be visible at a glance. Subtle
   radius differences (28 vs 20) read as "rounded rectangle" and fail.
2. **The seed corner follows reading direction.** Bottom-start always;
   RTL flips it to bottom-right. Never hard-code a physical corner.
3. **The seed is functional, never decoration.** Selection, progress head,
   FAB core, nav indicator, bloom origin, notch occupant. If a seed dot
   does nothing, remove it.
4. **No flat fills on surfaces.** Stone gradient + grain + top glow, or it
   is not a Sukoon surface. No plain white cards, ever.
5. **No grey.** Borders are aurora or tinted stone; shadows are teal/gold;
   backgrounds are onyx-olive or ivory. Pure black, pure white and neutral
   grey are banned from identity surfaces.
6. **Hero = notch.** The most important card on a screen gets the concave
   seed-notch bite with a seed sitting in it. One hero per screen.
7. **Press blooms from the seed**, not from the finger.
8. **Layout leans.** Alternate card offsets (start/end) so the page
   rhythm is asymmetric; a centred column of equal cards is generic.
9. **Icons carry the seed.** Every glyph includes the gold seed accent and
   one petal curve; no stock icon fonts in signature screens.
10. **Motion morphs, never slides.** Dock indicator travels, toggle thumb
    stretches, pages bloom, islands grow from a seed dot.

## Anti-generic checklist (for AI agents and beginners)

Before shipping a screen, answer honestly:

- [ ] Squint test: could this screenshot pass for Material 3 or iOS? If
      yes, it fails — find the symmetric rectangle / flat fill / grey
      shadow that gives it away.
- [ ] Is every surface petal-shaped (34/34/34/8, RTL-flipped)?
- [ ] Does the hero card have the seed-notch with a seed in it?
- [ ] Is there visible grain and an aurora edge on hero surfaces?
- [ ] Are shadows teal/gold-tinted (no black/grey)?
- [ ] Does the seed dot *do* something on this screen (selection,
      progress, nav, FAB, bloom)?
- [ ] Are controls the `SukoonSig*` set (button/toggle/slider/chip/
      input/segmented/checkbox/radio/progress/loader/dock/FAB)?
- [ ] Do list rows sit on the seed rail instead of stacking as rows?
- [ ] Does the layout lean (alternating offsets) instead of centring
      equal cards?
- [ ] Is the background the stone backdrop (onyx/ivory + grain + aurora
      pools), not a flat colour?
- [ ] Are icons `SukoonSigIcon`, not `Icons.*`?
- [ ] Does navigation bloom (petal route / seed dock) instead of slide?

A beginner who uses only `SukoonSigBackdrop` + `SukoonSigCard(hero: true)`
+ `SukoonSigTile` + `SukoonSigButton` + `SukoonSigDock` automatically
passes this checklist — that is the point of the layer.

## Before / after

**Before (V1):** ivory background, white-ish symmetric cards with hairline
borders and soft grey shadows, glass bottom bar with Material icons,
standard controls with Sukoon colours. Calm, but interchangeable with a
well-themed Material app.

**After (V2):** onyx-olive or ivory stone with visible grain and aurora
pools; hero card is a teal petal with a concave notch and a ringed golden
seed sitting in the bite; cards lean alternately; list rows grow from one
aurora stem with seed nodes; the dock is a floating petal island whose
seed indicator travels between tabs; buttons bloom from their seed core;
the slider is a wavy stem with a leaf-sprouting seed thumb. Recognisable
as Sukoon from a thumbnail, in either brightness, in RTL or LTR.

## API map

| Piece | Widget / type |
| --- | --- |
| Shape system | `SukoonPetal`, `SukoonSigPetalBorder` |
| Material | `SukoonSigStone`, `SukoonSigBackdrop`, `SukoonSigGrainPainter`, `SukoonIdentityColors` |
| Seed | `SukoonSigSeed` |
| Icons | `SukoonSigIcon` + `SukoonSigIconKind` (home/wallet/agent/settings/search/bell/heart/star/plus/check) |
| Controls | `SukoonSigButton`, `SukoonSigToggle`, `SukoonSigSlider`, `SukoonSigChip`, `SukoonSigInput`, `SukoonSigCheckbox`, `SukoonSigRadio`, `SukoonSigSegmented`, `SukoonSigProgress`, `SukoonSigLoader` |
| Surfaces | `SukoonSigCard`, `SukoonSigTile`, `SukoonSigDock` (+ `SukoonSigDockItem`), `SukoonSigFab`, `SukoonSigSectionHeader` |
| Motion | `SukoonSigPetalRoute`, `SukoonSigIslandMorph`, bloom-from-seed press (built into `SukoonSigButton`) |

Demo screens: `example/lib/v13_screens.dart`
(`SignatureControlsScreen`, `SignatureHomeScreen(dark:)`,
`SignatureWalletScreen`, `SignatureAgentScreen`,
`SignatureSettingsScreen`, `LottieGalleryScreenV13`, `V13HubScreen`).
Golden screenshots 98–104 in `example/test/goldens/`.
Tests: `test/v13_identity_test.dart`.
