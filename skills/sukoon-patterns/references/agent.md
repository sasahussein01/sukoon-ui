# Pattern: agent transparency

**Anatomy.** Greeting/status header -> thought summary (sage tint
wash, collapsible, duration chip) -> tool tree (one row per tool:
tinted icon tile, name + detail, status icon; muted diff bars
+added sage / -removed soft red with counts; file chips with
extension dot) -> one calm composer pill with a single sage send.

**Hierarchy recipe.** Transparency without noise: summary collapsed
in spirit, tools as ledger rows with hairlines, diff color is
information (muted), never terminal neon green.

**Numbers.** Row padding 14/16, icon tile 36 petal 12, diff bar
height 7 width 12..64 proportional to max diff, chip radius 12,
composer radius 28, send 44 circle.

**Do:** honest durations and counts from the actual run; queued /
running / failed states distinct; file names real.
**Don't:** fake "thinking" theater, green-on-black cosplay, spinner
soup, invented token counts, toolbar of 9 icons.

**Components:** `SukoonThoughtSummary`, `SukoonToolTree`,
`SukoonToolStep`, `SukoonAgentComposer`, `SukoonGuardOverlay`
(debug score chip).
