## v73 — NEVER draw fake system bars / ممنوع أشرطة نظام وهمية

STOP: never draw a fake status/navigation bar (clock, battery,
wifi, back/home/recents) inside a running app — the phone draws
its own, so a copy duplicates them on screen (v72 bug, fixed
v73). `SukoonSimulatedSystemBars` is screenshot-only
(`--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true`), default off.
Use real transparent bars: `SukoonSystemBars`/`SukoonEdgeScaffold`.
v73 also adds Arabic utilities/validators, zakat/hijri/qibla,
async helpers, calm data widgets, six optional adapter packages
(auth/forms/db/observe/camera/pay) — see `docs/V73.md`, ref v73.0.0.

---
# قوالب Sukoon UI

قبل استخدام أي قالب، اقرأ ونفّذ `../skills/design-director-pro/SKILL.md` ومراجع anti-slop-deep/audit/pre-ship، بوابة درجة ≤٥/٣٠، زجاج وظيفي فقط. انسخ مجلد `skills/design-director-pro/` كاملًا داخل مشروعك المولّد عشان أي وكيل يقرأه من المشروع نفسه.

## v71 — ابدأ من هنا / start here

`hero_flow_app.dart` — تطبيق تدفّق كامل بسطر واحد (`SukoonHeroFlow`:
رئيسية ← تفاصيل ← تأكيد ← نجاح + حالات). `hero_composer_app.dart` —
شاشة رئيسية واحدة (`SukoonHeroApp`). اقرأ
`../skills/sukoon-composition/SKILL.md` قبل تعديل التخطيط. ref: v71.0.0
