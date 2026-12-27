# Pattern: dark finance

**Anatomy.** Deep matte solid world (olive/ink), ivory ink, ONE
lime-sage accent spent on: primary key, chart line, gauge arc,
currency word. Gold micro-seed only. One hero number («آمن للصرف»,
58px, plain on background, one delta pill). Balance second.

**Hierarchy recipe.** Greeting row -> hero number -> ONE primary ->
ledgers (owed, subscriptions with real logos, activity with
segmented filter + day groups + hairlines) -> painted solid chart
(low-alpha tint fill, never gradient) -> arc gauge.

**Numbers.** Spacing: section 32, ledger row 14-16 vertical.
Color 90/9/1 with semantic green/red ONLY for money direction.
Type: hero 58 is the single display exception; rest of scale fixed.

**Do:** totals computed from entries shown; status pills
(تم الاستلام/مدفوع/مستحق); quiet text actions; keypad-first entry
(«كام صرفت؟», one tall accent key).
**Don't:** indigo/purple gradient, glowing lime, five stat cards,
fake percentages, category rainbow colors, glass cards on flat bg.

**Components:** `SukoonFinanceApp`, `SukoonSafeSpendHero`,
`SukoonOwedLedger`, `SukoonActivityLedger`, `SukoonInsightsChart`,
`SukoonArcGauge`, `SukoonKeypadComposer`. Guard: checker + audit.
