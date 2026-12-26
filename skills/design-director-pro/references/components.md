# Component specifications

Every component consumes tokens, ships all states, and passes the audit. Specs below are defaults; adapt to the chosen archetype.

## Button primary
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Button secondary
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Button ghost
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Icon button
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Text input
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Textarea
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Select
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Checkbox
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Radio
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Switch
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Slider
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Tabs
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Accordion
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Modal
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Drawer
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Toast
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Tooltip
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Dropdown menu
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Table
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Pagination
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Breadcrumb
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Sidebar nav
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Top nav
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Card
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Stat block
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Chart container
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Form field group
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Search input
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Avatar
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Badge
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Tag/chip
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Progress bar
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Skeleton loader
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Empty state
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Error state
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Pricing card
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Testimonial block
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## FAQ item
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Footer
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Hero section
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Feature section
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Logo cloud
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## CTA band
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Settings row
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## List row
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Kanban column
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Calendar cell
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Chat bubble
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Message composer
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## File upload
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Code block
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Terminal panel
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Game HUD element
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Game menu button
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Health bar
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.

## Minimap frame
- Anatomy: container, label/content, optional icon (single vector set), optional helper/error text.
- Tokens: --surface, --border, --text, --text-muted, --accent; radius from the family; padding on the 4px grid.
- States: default, hover (surface step, no glow), focus-visible (2px accent ring, offset 2px), active (pressed step), disabled (40% opacity, no pointer), loading (spinner replaces label, width locked), error (danger border + message), empty where applicable.
- Type: label 14/20 medium; body 16/24; helper 12/16 muted; Arabic line-height +0.2.
- Motion: 120–200ms ease-out on transform/opacity only; reduced-motion disables.
- Accessibility: semantic element, visible focus, aria-label for icon-only, contrast ≥4.5:1 text, target ≥44px touch.
- RTL: mirror layout and directional icons; keep numbers/code LTR.
- Anti-slop: no gradient fill, no emoji, no glow shadow, no glass blur.
