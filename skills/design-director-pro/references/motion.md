# Motion system

Motion explains state. 120–240ms, ease-out enter, ease-in exit, transform/opacity only, reduced-motion respected.

- Hover lift: translateY(-1px), 120ms. No glow, no rainbow, no infinite decorative loops.
- Button press: scale(.98), 80ms. No glow, no rainbow, no infinite decorative loops.
- Modal enter: opacity+translateY(8px), 200ms. No glow, no rainbow, no infinite decorative loops.
- Drawer: translateX, 240ms. No glow, no rainbow, no infinite decorative loops.
- Toast: translateY(8px)+opacity, 200ms, auto-dismiss 4s. No glow, no rainbow, no infinite decorative loops.
- Accordion: height+opacity, 200ms. No glow, no rainbow, no infinite decorative loops.
- Page reveal: opacity+translateY(12px), staggered 40ms, once. No glow, no rainbow, no infinite decorative loops.
- Skeleton: opacity pulse 1.2s, neutral gray. No glow, no rainbow, no infinite decorative loops.
- Chart draw: stroke-dashoffset 600ms ease-out. No glow, no rainbow, no infinite decorative loops.
- Game UI: instant feedback, <100ms, no decorative bounce. No glow, no rainbow, no infinite decorative loops.
