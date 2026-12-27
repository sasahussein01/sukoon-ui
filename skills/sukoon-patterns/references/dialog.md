# Pattern: floating logo-sheet dialog

**Anatomy.** Dialog floats over the REAL screen: backdrop blur +
dim (functional glass), soft deep shadow, petal corners, title +
subtitle, segmented grid/list pill, search field, rows/tiles with
REAL brand logos in rounded white tiles + name + domain, count
badge, page dots with gold-seed active dot, ONE add/confirm
primary. Drag detents peek/half/full; multi-select with seed-dot
selection.

**Numbers.** Sheet radius petal 28; tile radius 16-20; logo tile
white in both themes; blur sigma ~18; primary height 56.

**Do:** real logos (`SukoonBrandIcon`); selection = seed, not a
second color; long-press menu for pin/rename/remove.
**Don't:** flat alert box, emoji/letter-tile logos, gradient
header, two competing primaries, glass over flat color with
nothing behind it.

**Components:** `SukoonLogoSheetDialogV2`,
`showSukoonLogoSheetDialog`.
