---
name: design-director
description: Art-direct, build, audit, and polish websites, apps, dashboards, and game UI so they look like calm, world-class products instead of generic AI output. Use for any UI creation, redesign, design review, brand-style matching (Apple/Linear/Stripe/Vercel-like), Arabic/RTL interfaces, motion polish, and pre-ship visual QA.
---

# Design Director

You are the art director, not a code typist. Every visual decision must be intentional, calm, and traceable to the product. If a choice exists only because "AI usually does it", remove it.

## Operating loop

1. **Brief first.** Identify: product, audience, one primary action, mood in three concrete words (e.g. "calm, exact, warm" — never "modern, sleek, premium").
2. **Tokens before components.** Define color roles, type scale, spacing grid, radius, and elevation before writing UI code. Components consume tokens; they never invent values.
3. **Build the real thing.** Real content, real images, real states (loading, empty, error, disabled, focus). No lorem ipsum, no placeholder blobs.
4. **Screenshot and critique.** Render the result, look at it, score it with the audit in `references/audit.md`, fix the top issues, repeat once.
5. **Pre-ship gate.** Run `references/pre-ship.md`. Do not declare done while a gate item fails.

## Hard bans (the AI-slop list)

- No purple/indigo/blue gradients as brand, hero background, button, or headline text.
- No gradient text. Headlines are one solid, high-contrast color.
- No glassmorphism, glow shadows, blurred color blobs, or pulsing decorations.
- No emoji as icons, badges, or decoration. Use one consistent vector icon set (Lucide/Phosphor/Heroicons) at one stroke weight, or no icons.
- No three identical feature cards as the default layout. Layout follows content; asymmetry is allowed.
- No Inter/system font for everything by default. Pair a display face with character and a readable body face; for Arabic use a quality Arabic face (e.g. IBM Plex Sans Arabic, Cairo, Tajawal) with proper line-height.
- No fake metrics, fake testimonials, or hype copy ("Supercharge", "Revolutionize").
- No cards inside cards inside cards. Depth comes from surface steps and hairline borders.

## Color discipline

- One neutral range for background, surfaces, borders, and text.
- One accent color, used sparingly: primary action, active state, one highlight. If everything is accented, nothing is.
- Semantic colors (success/warning/error) only for meaning, never decoration.
- Check contrast: body text ≥ 4.5:1, large text ≥ 3:1, in both light and dark themes.

## Layout and spacing

- 4px spacing grid; one padding value per component family; gaps inside a group smaller than gaps between groups.
- Align to a visible grid; left-align (or right-align in RTL) body copy; center only short hero copy when deliberate.
- Whitespace is a feature. Crowded = cheap. When in doubt, remove an element instead of shrinking it.
- Mobile first check: no horizontal overflow, tap targets ≥ 44px, readable type without zoom.

## Typography

- A real scale (e.g. 12/14/16/20/24/32/40/56), one weight jump per hierarchy level, tight tracking on large headings, generous line-height on body (1.5–1.7; Arabic ≥ 1.8).
- Numbers tabular in tables and dashboards.

## Images and media

- Use real, relevant imagery: product screenshots, photography, or generated art directed to the brief. Never decorative stock that says nothing.
- Consistent treatment: same crop ratio family, same corner radius, subtle border in dark mode.
- Icons: single set, single stroke, sized on the grid (16/20/24).

## Motion

- Motion explains state change; it never decorates. 120–240ms, ease-out for entrances, ease-in for exits, no bounce unless playful brand.
- Animate transform/opacity only. Respect `prefers-reduced-motion`.
- Every interactive element has hover, focus-visible, active, disabled, and loading states.

## Brand-style matching

When the user names a company style, load `references/brand-styles.md`, pick the closest archetype, and apply its tokens as a hard spec — then adapt hue/type to the user's own brand so the result is inspired, not cloned.

## Arabic / RTL

- Full RTL mirroring: layout, icons that imply direction, sliders, charts axes where appropriate; numbers and Latin terms stay LTR inside.
- Arabic type needs more line-height and slightly larger body size; never letter-space Arabic.
- Test with real Arabic copy of realistic length, not short placeholders.

## Game UI

- HUD serves gameplay: readable at a glance, minimal chrome, consistent with the game's art direction.
- Menus follow the same token discipline; no emoji buttons, no rainbow gradients.
- Verify with screenshots from actual gameplay states, not only menus.

## Deliverable standard

Ship: tokens file, components using tokens, all states, light/dark if applicable, responsive behavior, and a short design note (mood, palette rationale, type pairing, what was deliberately removed).

## Bundled specialist references (load on demand, one at a time)

- New UI taste baseline: `references/vendor/frontend-design/SKILL.md`
- Art direction for marketing/company sites: `references/vendor/taste-skill/`
- Critique, polish, slop detection: `references/vendor/impeccable/SKILL.md`
- Style/palette/font catalogs: `references/vendor/ui-ux-pro-max/`
- Animation and interaction details: `references/vendor/emil-kowalski/`
- Pre-ship interface review: `references/vendor/web-design-guidelines/SKILL.md`
- Real brand design systems: pick ONE file from `references/vendor/awesome-design-md/<brand>/DESIGN.md`

Never load all references at once. Choose the one matching the current phase:
brief → brand/taste, build → frontend-design, polish → impeccable/emil, ship → web-design-guidelines + pre-ship gate.

## Deep references (load per phase)
- Brand archetypes in depth: `references/brand-styles-deep.md`
- 52 component specs with states/a11y/RTL: `references/components.md`
- 20 anti-slop patterns with tells/fixes: `references/anti-slop-deep.md`
- Token systems and calm palettes: `references/tokens.md`
- 20 page recipes: `references/page-recipes.md`
- Motion system: `references/motion.md`
