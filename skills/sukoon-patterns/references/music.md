# Pattern: music shelves (dark + light)

**Anatomy.** Greeting header (avatar seed + greeting/name + one
quiet action) -> search pill -> shelves: section title + quiet
see-all, horizontal artwork tiles (solid calm hue + painted
petal/seed motif, title + artist under, circular play overlay,
gold seed when playing) -> one tinted focus card -> floating dock
(functional glass blur, icon+label, selected tint pill + seed dot).

**Hierarchy recipe.** Artwork carries the color; chrome stays
quiet. One shelf = one idea. Tile sizes coordinate: hero shelf
148, secondary 128 — never random sizes per tile.

**Numbers.** Page padding 20, shelf gap 32, title-to-tiles 12,
tile gap 16, tile radius petal 20, dock height 68 radius 28,
search pill 52. Dark world: nightSage; light: sage. Same layout,
world swap only.

**Do:** generated calm artwork or real covers; play overlay
bottom-end; playing state = seed dot + pause.
**Don't:** gradient artwork placeholders, neon equalizer bars,
emoji genre icons, card-wrapped shelves, second accent for badges.

**Components:** `SukoonRhythmScaffold`, `SukoonGreetingHeader`,
`SukoonMixShelf`, `SukoonArtworkTile`, `SukoonFloatingDock`.
