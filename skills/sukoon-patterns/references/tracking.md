# Pattern: tracking / one-question utility

**Anatomy.** One hue world -> hero scene ~40% (painted spatial
scene of the product's world, route arc, two labeled endpoints,
status pill with a real event) -> one big human question (32px)
-> one-line sub -> ONE input -> ONE saturated primary -> quiet
trust row (honest caption + real logos). Full flow: home -> ledger
detail -> confirm sheet over blur -> island success, with
loading/empty/error/offline states.

**Numbers.** Hero radius petal 28; gaps hero->question >=24,
question->input >=20, input->trust >=32; button 58; input radius 18.

**Do:** scene shows the product's world; status states a real
event; paste-first input when the domain allows.
**Don't:** greeting + search + 3 stat cards + 2x2 grid + gradient
banner (the canonical slop home), fake delivery percentages.

**Components:** `SukoonHeroSceneV2`, `SukoonHeroFlow`,
`SukoonCompositionAuditV2`. Skill: skills/sukoon-composition/.
