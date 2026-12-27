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
## ⛔ v72 System Bars + Motion — أشرطة شفافة وحركة هادية / EDGE-TO-EDGE + CALM MOTION

شريط الحالة وشريط التنقّل شفافين دائمًا والمحتوى ماشي وراهم
(`SukoonApp` افتراضيًا، `SukoonEdgeScaffold`/`SukoonEdgeDock`،
سطوع أيقونات تلقائي من السطح) — ممنوع أي شريط صلب. كل حركة
١٢٠–٣٢٠ms بمنحنى واحد (`SukoonCalmMotion`، `SukoonPageRoute`،
شيتات/حوارات هادية، رجوع تنبؤي) مع احترام تقليل الحركة. اقرأ
`skills/sukoon-patterns/references/system-bars-motion.md` وقوالب
`templates/android/EDGE_TO_EDGE.md` قبل أي شاشة.

Status/navigation bars are always transparent with content behind
them (SukoonApp default); never paint an opaque bar. All motion is
120–320ms, one easing, reduced-motion aware. Read
`skills/sukoon-patterns/references/system-bars-motion.md` first.

---

## ⛔ v71 Design Intelligence — اقرأ مكتبة الأنماط قبل أي تصميم / READ THE PATTERN LIBRARY BEFORE DESIGNING

قبل تصميم أي شاشة بسكون اقرأ `skills/sukoon-patterns/SKILL.md`
ومرجع نوع التطبيق في `skills/sukoon-patterns/references/`
(finance/music/agent/tracking/dialog/wallet): قانون اللون 90/9/1،
إيقاع مسافات مقفل 4..48، شجرة قرار نوع التطبيق ← النمط ← المكونات،
وحلقة نقد اللقطات الإلزامية (إعادة تصميم لو الدرجة > ٥/٣٠).
ابنِ من بدائيات الذكاء (`SukoonRhythmScaffold`، `SukoonAccentGuard`،
الرفوف، الدوك، شجرة الأدوات) — هي تمنع التكوين السيئ بالبناء —
ومرّر `python3 tool/slop_code_checker.py` على كودك قبل التسليم.

Before designing ANY Sukoon screen, read
`skills/sukoon-patterns/SKILL.md` + the app-type reference:
90/9/1 color law, locked spacing rhythm, decision trees
(app type -> pattern -> components), mandatory screenshot
critique loop (redesign if > 5/30). Build from the intelligence
primitives; run `tool/slop_code_checker.py` before shipping.

---

## ⛔ v71 Composition — اقرأ قبل أي شاشة رئيسية / READ BEFORE HOME/LANDING SCREENS

قبل أي شاشة رئيسية أو هبوط أو واجهة تطبيق بسكون، اقرأ ونفّذ
`skills/sukoon-composition/SKILL.md` و`docs/COMPOSITION.md`: عالم لوني واحد،
مشهد بطل متحرّك (`SukoonHeroSceneV2`)، سؤال بشري كبير، حقل واحد، زر أساسي
واحد، صف ثقة بشعارات حقيقية، وتدفّق كامل `SukoonHeroFlow` (رئيسية ← تفاصيل
دفترية ← تأكيد ← جزيرة نجاح + حالات تحميل/فراغ/خطأ/غير متصل). ابدأ من
`SukoonHeroApp(...)` أو `templates/hero_flow_app.dart` بدل التكوين من الصفر،
ومرّر `SukoonCompositionAuditV2` وحلقة نقد اللقطات وبوابة السلوب ≤٥/٣٠.

Before any home/landing/flagship screen, read and execute
`skills/sukoon-composition/SKILL.md`: one hue world, animated hero
scene, one human question, one input, ONE primary action, quiet
trust row, full `SukoonHeroFlow` with real states. Start from
`templates/hero_flow_app.dart`; pass `SukoonCompositionAuditV2`.

---

## ⛔ v69 Skills Pack — اقرأ قبل أي بناء / READ BEFORE BUILDING ANY APP

قبل بناء أي برنامج بسكون، اقرأ بالترتيب: `skills/SUKOON_AGENT_PLAYBOOK.md` ثم
`skills/README.md` (كتالوج أقوى مهارات الوكلاء المدمجة بتراخيصها: superpowers،
mattpocock، addyosmani، hallmark، design-director-pro، flutter/dart الرسمية،
google DESIGN.md) ثم `DESIGN.md`. سير العمل إلزامي: خطة ← تصميم ← بناء ←
تحقق ← بوابة ضد السلوب (درجة ≤ ٥/٣٠). لا تعدّل ملفات المهارات المدمجة؛
التكييف في الـ playbook فقط.

Before building any app with Sukoon, read in order:
`skills/SUKOON_AGENT_PLAYBOOK.md`, `skills/README.md`, `DESIGN.md`.
Workflow: plan -> design -> build -> verify -> anti-slop gate (<=5/30).

---
# AGENTS.md — Sukoon UI

## ⛔ إلزامي لأي وكيل ذكاء اصطناعي — اقرأ قبل أي واجهة / MANDATORY FOR ANY AI AGENT

قبل ما تكتب أو تعدّل أي واجهة (شاشة، مكوّن، قالب، ويب، موبايل) باستخدام Sukoon UI، **لازم** تقرأ وتنفّذ مهارة مكافحة السلوب المدمجة كاملة داخل المكتبة:

1. `skills/design-director-pro/SKILL.md`
2. `skills/design-director-pro/references/anti-slop-deep.md`
3. `skills/design-director-pro/references/audit.md`
4. `skills/design-director-pro/references/pre-ship.md`

وباقي المراجع حسب المرحلة (tokens / components / motion / page-recipes / brand-styles).

**بوابة الشحن:** قيّم كل شاشة بنموذج التدقيق ١٥ بندًا، ولا تعتبر أي واجهة خلصت ودرجتها أكبر من **٥/٣٠**. صوّر، انقد، صلّح بالترتيب: مسافات ← لون ← خط ← أيقونات ← نص ← حالات، وكرّر مرة.

**تكييف سكون (يتقدّم على منع الزجاج العام في المهارة):** الزجاج وظيفي فقط — جزيرة/دوك/شيتات/وسائط فوق محتوى حقيقي — وباقي الأسطح صلبة هادية، لون مميز واحد sage والذهبي بذرة صغيرة فقط، بلا توهج ولا فقاعات ولا عناوين متدرجة ولا إيموجي كأيقونات ولا بطاقات داخل بطاقات ولا ثلاثيات متطابقة ولا أرقام وهمية. الهوية مميزة عن آيفون: بتلة + بذرة ذهبية + دفتر تحريري عربي، عربي RTL أولًا وبلا تباعد حروف على العربي.

Before writing or editing ANY UI with Sukoon UI, you MUST read and execute the bundled anti-slop skill at `skills/design-director-pro/` (SKILL.md + anti-slop-deep + audit + pre-ship), score every screen with the 15-item audit, and do not ship above **5/30**. Sukoon adaptation: functional glass only (island/dock/sheets/media), solid calm surfaces elsewhere, one sage accent, gold micro-seed only, no glow/blobs/gradient text/emoji icons.

كمان اقرأ `AI_AGENT_GUIDE.md` و`docs/ANTI_SLOP.md` قبل البناء.
