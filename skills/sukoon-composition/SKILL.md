---
name: sukoon-composition
description: Compose Sukoon home/landing/flagship screens that look designed, not generated. One hue world, hero scene, one human question, one input, ONE primary action, quiet trust row. Read before any home, landing, onboarding or flagship screen.
---

# Sukoon Composition — تنسيق بلا سلوب

Original Sukoon skill. Reference inspiration: Peek parcel tracker
(github.com/plhery/peek-delivery-tracker) — studied for composition
principles only; no assets, code, branding or layout copied. The
system below is Sukoon's own: sage/ivory, gold seed micro, petal
corner, Arabic RTL first.

## The recipe (in order, top to bottom)

1. **One hue world.** Pick ONE `SukoonHueWorld` (sand / sage / clay /
   nightSage). Hero tint, saturated primary and accents all come from
   that family. Ink text on the tint. A second hue family is slop.
2. **Hero scene, ~40% of the screen.** `SukoonHeroScene`: app row
   (mark + name + one quiet action), status pill with a real recent
   event, a painted spatial scene (map/arc/route/object — never a
   decorative blob), two labeled endpoints, hero title + one-line
   sub, stamp-like corner mark. The scene shows the product's world,
   not an abstract gradient.
3. **One big human question.** 32px, the sentence a person would say:
   «فين شحنتي؟» «تبعت لمين؟» — not a feature name, not hype.
4. **One-line sub.** What the user can paste/type, in plain words.
5. **Single input.** One field, generous padding, radius 18, white on
   the quiet background. Paste-first when the domain allows it.
6. **ONE saturated primary button.** Full width, 58px, icon + verb.
   Exactly one. Secondary paths become quiet chips, never rival
   buttons.
7. **Quiet trust row.** One honest caption + REAL brand logos
   (`SukoonBrandIcon`). No invented metrics, no fake testimonials,
   no numbers you cannot source.

Whitespace does the hierarchy: 30px after hero, 22px before input,
34px before trust. Radius 24–28 on the hero, petal corner (28/28/28/10).
No equal card stack, no cards in cards, no gradient, no glow, no
emoji icons, no letter-spacing on Arabic, Arabic line-height ≥1.5
(body ≥1.8 in long text).

## Start from the component, not from zero

```dart
SukoonHeroApp(
  world: SukoonHueWorld.sand,
  appName: 'واصل', appTagline: 'تتبّع أي شحنة',
  statusPill: 'تم التسليم · في صندوق بريدك',
  heroTitle: 'حذاء جديد', heroSub: 'تم التسليم اليوم',
  fromLabel: 'القاهرة', toLabel: 'شنتشن',
  question: 'فين شحنتي؟',
  questionSub: 'الصق رقمًا أو رابطًا أو رسالة كاملة.',
  hint: 'الصق رقمًا أو رابطًا أو رسالة',
  buttonLabel: 'الصق وتتبّع',
  trustCaption: 'نعرف شركة الشحن من الرقم وحده',
  trustBrands: [SukoonBrand.amazon, SukoonBrand.visa],
)
```

Template: `templates/hero_composer_app.dart`.

## Before / after

**Slop:** header + greeting + search bar + 3 equal stat cards +
2x2 feature grid + gradient banner + 3 buttons competing.
Score: composition audit fails (3 primaries, equal stack, gradient,
no question, fake metrics).

**Composed:** tinted hero scene with route arc and status pill →
«فين شحنتي؟» → one paste field → one yellow button → quiet chips →
real logos. Score ≤5, one hue, one action.

## Checklist before shipping a flagship screen

- [ ] One hue world; primary is the saturated sibling of the hero tint
- [ ] Hero is a scene from the product's world, 30–55% of screen
- [ ] Status pill states a real event, not a slogan
- [ ] Headline is a human question; sub is one plain line
- [ ] Exactly one input and ONE primary action
- [ ] Secondary paths are quiet chips
- [ ] Trust row: honest caption + real logos, zero invented numbers
- [ ] `SukoonCompositionAudit` passes and anti-slop audit ≤5/30
- [ ] Screenshot inspected: no clipping, Arabic shaping intact

## Dialog recipe (floating logo sheet)

Dialogs float: real backdrop blur + dim over the actual screen
(functional glass), soft deep shadow, petal corners, title +
subtitle, segmented grid/list pill, one add button, count badge,
rows with REAL brand logos in rounded white tiles + name + domain,
page dots with a gold seed active dot. Use
`showSukoonLogoSheetDialog(...)` / `SukoonLogoSheetDialog`; never a
flat alert box, never emoji logos, never a second primary action.
