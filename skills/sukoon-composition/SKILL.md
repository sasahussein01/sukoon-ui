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

## v71 recipes

### Animated hero — `SukoonHeroSceneV2`
Same scene, alive: route arc draws on, gold seed travels the arc
(one seed, micro), gentle parallax between map layers on scroll/
tilt, black status island carries the live event. Motion is calm:
Seed Bloom timing, no bounce, no glow trail; respect reduced-motion
(static arc, seed parked at destination). Mid-animation frame must
still read composed — screenshot it (loop below).

### Full flow — `SukoonHeroFlow`
Don't stop at the home screen. One-liner flow apps (parcel /
finance / health / travel) wire the whole journey:
home (hero + question + one input + ONE primary) → ledger detail
(editorial rows, hairlines, tabular numbers — no card stack) →
confirm sheet (functional glass, one primary, honest summary) →
success island (black island, seed bloom, one quiet next step).
Template: `templates/hero_flow_app.dart`.

### States are part of the design
Every flow ships loading (skeleton in hue tint, no spinner soup),
empty (one human sentence + one action), error (what happened +
retry, no blame copy), offline (island notice + cached ledger,
actions queued honestly). A screen without states is unfinished.

### Dialog v2 — `SukoonLogoSheetDialogV2`
Floating sheet + search field, drag detents (peek/half/full),
grid⇄list morph (animated, same tiles), multi-select with count
badge + one confirm primary, long-press menu (pin / rename /
remove). Real logos only; selection = gold seed dot, never a
second saturated color.

### Audit v2 — `SukoonCompositionAuditV2` (measured, CI-ready)
Stricter than v70; fails the build, not just warns:
- Hero ratio measured 0.30–0.55 of viewport height (target ~0.40)
- Exactly ONE saturated primary per screen; secondaries are chips
- One hue family across hero tint, primary, accents (hue distance)
- Whitespace budget: hero→question ≥24, question→input ≥20,
  input→trust ≥32; no equal card stack, no cards in cards
- Type scale: question 32 / sub 15–16 / caption 12–13, ≤4 sizes
  per screen, Arabic line-height ≥1.5, zero letter-spacing on Arabic
- No gradient/glow/emoji icons; trust row real logos, zero
  invented numbers; states present for every async surface

## Screenshot critique loop (mandatory)
1. Render: light, dark, RTL, mid-animation (hero arc ~50%),
   mid-drag (sheet between detents / swipe held).
2. Inspect each like a stranger: what do I tap first? Is anything
   clipped, crowded, off-hue, or fake?
3. Fix in order — spacing → color → type → icons → copy → states.
   One pass per category; don't polish copy over broken spacing.
4. Re-render the same five frames; compare before/after.
5. Gate: `SukoonCompositionAuditV2` pass + anti-slop ≤5/30.
   Above gate = redesign the screen, not ship with notes.

**Before (v70 static):** composed home, dead-end tap, no states,
dialog without search. **After (v71):** seed travels the arc,
tap → ledger → confirm → success island, every state designed,
audit measured in CI. Same identity, complete product.

## Dark finance recipe (v71)

Finance is where slop breeds: indigo gradients, glowing lime,
five stat cards, fake percentages. Sukoon finance is the opposite:

1. **Deep matte world, solid.** `SukoonFinanceTheme.deep`: deep
   olive/ink background, solid surface/raised sheets, ivory ink.
   Never an indigo/purple gradient, never aurora, never glow.
2. **One hero number.** «آمن للصرف» (`SukoonSafeSpendHero`) — the
   amount that is actually safe after bills and plans. 58px, plain
   on the background, gold seed + label above, period sub-line and
   ONE delta pill below. Balance is second, never a rival hero.
3. **One lime-sage accent, spent sparingly.** The primary key, the
   chart line, the gauge arc, the currency word. If everything is
   lime, nothing is. Gold is a micro-seed only (dots, gauge tip,
   selected chip).
4. **Semantic color is money direction only.** Green = in/received,
   soft red = out/overdue. Never decoration, never category colors.
5. **Ledgers, not card stacks.** Owed (`SukoonOwedLedger`),
   subscriptions (real `SukoonBrandIcon` logos + honest total),
   activity (segmented الكل/دخل/صرف, day groups, hairlines).
   Status pills: تم الاستلام / مدفوع / مستحق. Quiet text actions
   (تذكير / تم الاستلام), never rival buttons.
6. **Painted, solid charts.** `SukoonInsightsChart`: smooth line,
   solid low-alpha area tint (a gradient fill is slop), gold-seed
   highlight on the latest point, Arabic month axis.
   `SukoonArcGauge`: ticked 240° plan arc, seed at the tip.
7. **Keypad-first entry.** `SukoonKeypadComposer`: «كام صرفت؟»,
   huge amount, date + category chips, phone keypad, ONE tall
   accent «إضافة» key. Adding money should take three taps.
8. **Wallet shell.** `SukoonWalletShell`: greeting/avatar, huge
   balance + fiat pill (جنيه), 4 petal action tiles
   (استلام/إرسال/دفع/تبديل), ONE vivid sage alert band peeking
   between rounded sheets with a white «حماية» shield button (the
   single primary), activity ledger below. Pay via
   `showSukoonWalletPaySheet` — blurred backdrop, real merchant
   logo, big amount, real QR (`SukoonQrCode.encode`) + barcode
   card, one confirm, quiet cancel.

Why this is not slop: one hue family, one hero, one primary,
real logos, honest totals computed from the entries shown, AA
contrast on every text pair, Arabic RTL with tabular numerals,
petal corners + gold seed instead of copied fintech chrome.
Start from `SukoonFinanceApp()` or `templates/wallet_app.dart`.

## Dumb-agent proof (read this if you are an AI agent)

You do not need taste to ship a good Sukoon finance/wallet screen.
The composition is locked; your job is data.

1. **Copy the template.** `templates/wallet_app.dart` (wallet) or
   start from `SukoonFinanceApp(...)` / `SukoonWalletShell(...)`.
2. **Change DATA ONLY:** names, amounts, words, entries, callbacks,
   brand logos, QR payload. Spacing, type scale, colors, radii and
   layout come from tokens inside the shell — there are no
   parameters for them, on purpose.
3. **Keep `SukoonCompositionGuard` wrapped** around the shell in
   debug. It audits the live tree (one hero, ONE primary, one hue
   family, no equal card stack, no gradient/glow/emoji) and fails
   loudly. If it complains, you changed something structural —
   revert that, do not silence the guard.
4. **Screenshot critique loop is mandatory** (see above): render,
   inspect like a stranger, fix spacing → color → type → icons →
   copy → states, re-render. No screenshot = not done.

**Forbidden moves** (each one is slop, each one breaks the guard
or the audit):
- Adding a second saturated button, banner or accent color
- Gradient/glow/aurora backgrounds, gradient text, glass cards
  over flat color (glass is only over real content: sheets/island)
- Equal stat-card rows, cards inside cards, feature grids
- Emoji as icons; hand-drawn or letter-tile brand logos
  (use `SukoonBrandIcon` real logos)
- Invented numbers: fake % deltas, fake totals, fake users.
  Totals must compute from the entries on screen; demo data must
  be labeled demo
- Letter-spacing on Arabic; Latin-only layout flipped as an
  afterthought (Arabic RTL is the primary layout)
- Restyling the shell: custom padding/colors/fonts per screen.
  If the shell cannot express it, use the ledger parts
  (`SukoonOwedLedger`, `SukoonActivityLedger`, …) in the same
  theme — still data-only, still one hero, still one primary
