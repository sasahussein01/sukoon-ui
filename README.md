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

---

<div align="center">

# 🌿 Sukoon UI — سكون

### Glass Island v15 — زجاج مطفي هادئ وجزيرة سوداء، Flutter رائدة وWeb بنفس الهوية

**زجاج مطفي هادئ فوق غسلة مريمية/عاجية + جزيرة سوداء + بتلة وبذرة ذهبية — بلا توهّج ولا أورورا — وعربي أولًا، بسطر واحد.**

[![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Version](https://img.shields.io/badge/version-73.0.1-0E6B5C)](CHANGELOG.md)
[![License](https://img.shields.io/badge/license-BSD--style%20%2B%20MIT-6B7C6B)](LICENSE)
[![RTL](https://img.shields.io/badge/RTL-Arabic--first-C9A24B)](#العربية-واتجاه-rtl)
[![pub.dev](https://img.shields.io/badge/pub.dev-قريبًا-lightgrey)](#التثبيت)

[البدء السريع](#البدء-السريع--٣-خطوات) ·
[المكوّنات](docs/COMPONENTS.md) ·
[الثيمات](docs/THEMING.md) ·
[الحركة](docs/MOTION.md) ·
[التأثيرات والصوت](docs/EFFECTS_AND_SOUND.md) ·
[وصفات جاهزة](docs/RECIPES.md) ·
[English](#english)

</div>


## 🌿 الجديد في v68 — عناصر تحكم جيل تاسع وعشرين

جزيرة حية لتسع عشرة غرفة معًا في صفين ١٠+٩
(`SukoonNineteenRoomLiveIslandV68`)، مقارنة أربع فترات بحزمة
ثمانية عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وNOTICE.md وTHIRD_PARTY.md
(قالب سجل مكونات خارجية بلا مكونات ولا تراخيص مخترعة) وROADMAP.md
(قالب خارطة طريق بلا تواريخ ولا مراحل ولا وعود مخترعة) وARCHITECTURE.md
(قالب بنية بلا بنية مخترعة) وMIGRATION.md
(قالب دليل ترحيل بلا إصدارات ولا تواريخ مخترعة) وبيان
بصمات يشمل MIGRATION.md (`SukoonRangeCompareBundleMigrationV68`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68`،
`SukoonHumidityV68`)، وتراجع مصغّر يعاين واحدًا وعشرين مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview21V68`).
ومراكز ورشة سيارات ومحل أسماك ومسبح ليلي (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٥٢٠–٥٢٦ في اختبار goldens.
التفاصيل: docs/V68.md — ref: v73.0.0

## 🌿 الجديد في v67 — عناصر تحكم جيل ثامن وعشرين

جزيرة حية لثماني عشرة غرفة معًا في صفين ٩+٩
(`SukoonEighteenRoomLiveIslandV67`)، مقارنة أربع فترات بحزمة
سبعة عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وNOTICE.md وTHIRD_PARTY.md
(قالب سجل مكونات خارجية بلا مكونات ولا تراخيص مخترعة) وROADMAP.md
(قالب خارطة طريق بلا تواريخ ولا مراحل ولا وعود مخترعة) وARCHITECTURE.md
(قالب بنية بلا بنية مخترعة) وبيان
بصمات يشمل ARCHITECTURE.md (`SukoonRangeCompareBundleArchitectureV67`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseV67`،
`SukoonNoiseV67`)، وتراجع مصغّر يعاين عشرين مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview20V67`).
ومراكز محل حلويات ومعرض أثاث وحديقة ليلية (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٥١٣–٥١٩ مولّدة ومفحوصة بصريًا. فاحص السلوب 6/7 ناجحة
(518 تصنيف مختلط موثّق).
التفاصيل: docs/V67.md — ref: v67.0.0

## 🌿 الجديد في v66 — عناصر تحكم جيل سابع وعشرين

جزيرة حية لسبع عشرة غرفة معًا في صفين ٩+٨
(`SukoonSeventeenRoomLiveIslandV66`)، مقارنة أربع فترات بحزمة
ستة عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وNOTICE.md وTHIRD_PARTY.md
(قالب سجل مكونات خارجية بلا مكونات ولا تراخيص مخترعة) وROADMAP.md
(قالب خارطة طريق بلا تواريخ ولا مراحل ولا وعود مخترعة) وبيان
بصمات يشمل ROADMAP.md (`SukoonRangeCompareBundleRoadmapV66`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط ومزاج وطاقة وتركيز
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusV66`،
`SukoonFocusV66`)، وتراجع مصغّر يعاين تسع عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview19V66`).
ومراكز عيادة بيطرية ومتجر عطور ومكتبة ليلية (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٥٠٦–٥١٢ مولّدة ومفحوصة بصريًا. فاحص السلوب 6/7 ناجحة
(511 تصنيف مختلط موثّق).
التفاصيل: docs/V66.md — ref: v73.0.0

## 🌿 الجديد في v65 — عناصر تحكم جيل سادس وعشرين

جزيرة حية لست عشرة غرفة معًا في صفين ٨+٨
(`SukoonSixteenRoomLiveIslandV65`)، مقارنة أربع فترات بحزمة
خمسة عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وNOTICE.md وTHIRD_PARTY.md
(قالب سجل مكونات خارجية بلا مكونات ولا تراخيص مخترعة) وبيان
بصمات يشمل THIRD_PARTY.md (`SukoonRangeCompareBundleThirdPartyV65`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط ومزاج وطاقة
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65`،
`SukoonEnergyV65`)، وتراجع مصغّر يعاين ثماني عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview18V65`).
ومراكز عيادة أسنان ومتجر ألعاب وحديقة حيوان ليلية (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٩٩–٥٠٥ مولّدة ومفحوصة بصريًا. فاحص السلوب 6/7 ناجحة
(504 تصنيف مختلط موثّق).
التفاصيل: docs/V65.md — ref: v73.0.0

## 🌿 الجديد في v64 — عناصر تحكم جيل خامس وعشرين

جزيرة حية لخمس عشرة غرفة معًا في صفين ٨+٧
(`SukoonFifteenRoomLiveIslandV64`)، مقارنة أربع فترات بحزمة
أربعة عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وNOTICE وبيان
بصمات يشمل NOTICE (`SukoonRangeCompareBundleNoticeV64`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط ومزاج
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodV64`،
`SukoonMoodV64`)، وتراجع مصغّر يعاين سبع عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview17V64`).
ومراكز استوديو تصوير ومشتل وورشة خزف (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٩٢–٤٩٨ مولّدة ومفحوصة بصريًا. فاحص السلوب 7/7 ناجحة.
التفاصيل: docs/V64.md — ref: v73.0.0

## 🌿 الجديد في v63 — عناصر تحكم جيل رابع وعشرين

جزيرة حية لأربع عشرة غرفة معًا في صفين ٧+٧
(`SukoonFourteenRoomLiveIslandV63`)، مقارنة أربع فترات بحزمة
ثلاثة عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وAUTHORS.md (قالب بلا أسماء مخترعة) وبيان بصمات يشمل
AUTHORS.md (`SukoonRangeCompareBundleAuthorsV63`)، دمج
جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
وإضاءة ونشاط
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63`،
`SukoonActivityV63`)، وتراجع مصغّر يعاين ست عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview16V63`).
ومراكز عطارة وقرطاسية ومقهى ليلي (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٨٥–٤٩١ مولّدة ومفحوصة بصريًا. فاحص السلوب 7/7 ناجحة؛ قياس التاريخ اكتمل بمهلة أطول (--jobs 16، نحو 374 ثانية): 491 لقطة، 477 مستمرة ثابتة، 14 جديدة، صفر تدهور، متوسط الدرجة 4.24 — PASS.
التفاصيل: docs/V63.md — ref: v73.0.0

## 🌿 الجديد في v62 — عناصر تحكم جيل ثالث وعشرين

جزيرة حية لثلاث عشرة غرفة معًا في صفين ٧+٦
(`SukoonThirteenRoomLiveIslandV62`)، مقارنة أربع فترات بحزمة
اثني عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وCITATION.cff (قالب بلا DOI
مخترع) وبيان بصمات يشمل CITATION.cff
(`SukoonRangeCompareBundleCitationV62`)، دمج جداول يتعلّم لكل
غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور وإضاءة
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62`،
`SukoonLightingV62`)، وتراجع مصغّر يعاين خمس عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview15V62`).
ومراكز صالون حلاقة وورشة نجارة وسطح ليلي (داكنة) معاد
تركيبها بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٧٨–٤٨٤ مولّدة ومفحوصة. فاحص السلوب 6/7 (483 مختلط موثّق)؛ قياس التاريخ لم يكتمل في 280 ثانية.
التفاصيل: docs/V62.md — ref: v73.0.0

## 🌿 الجديد في v61 — عناصر تحكم جيل ثاني وعشرين

جزيرة حية لاثنتي عشرة غرفة معًا في صفين ٦+٦
(`SukoonTwelveRoomLiveIslandV61`)، مقارنة أربع فترات بحزمة
أحد عشر ملفًا تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml
(قالب معلّق بلا حسابات مخترعة) وبيان بصمات يشمل FUNDING.yml
(`SukoonRangeCompareBundleFundingV61`)، دمج جداول يتعلّم لكل
غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61`،
`SukoonPresenceV61`)، وتراجع مصغّر يعاين أربع عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview14V61`).
ومراكز بصريات ومغسلة ومرصد ليلي (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٧١–٤٧٧. فاحص السلوب على الجديدة 6/7؛ 476 تصنيف مختلط موثّق (تشبع 0.26). قياس التاريخ الكامل: 477 لقطة، 470 مستمرة ثابتة، 7 جديدة، صفر تدهور، متوسط الدرجة 4.30 — PASS.
التفاصيل: docs/V61.md — ref: v73.0.0

## 🌿 الجديد في v60 — عناصر تحكم جيل حادي وعشرين

جزيرة حية لإحدى عشرة غرفة معًا في صفين ٦+٥
(`SukoonElevenRoomLiveIslandV60`)، مقارنة أربع فترات بحزمة
عشرة ملفات تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وبيان بصمات
يشمل GOVERNANCE (`SukoonRangeCompareBundleGovernanceV60`)،
دمج جداول يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60`،
`SukoonWeatherV60`، `SukoonTimeBucketV60`)، وتراجع مصغّر
يعاين ثلاث عشرة مرحلة بعدّاد دائم ونقاط بذور
(`SukoonUndoSwipePreview13V60`). ومراكز عيادة ومخبز وسينما
ليل (داكنة) معاد تركيبها بالكنترولز، ومهارة
**design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٦٤–٤٧٠ (pending measurement للسلوب).
التفاصيل: docs/V60.md — ref: v73.0.0

## 🌿 الجديد في v59 — عناصر تحكم جيل عشرين

جزيرة حية لعشر غرف معًا في صفين ٥+٥
(`SukoonTenRoomLiveIslandV59`)، مقارنة أربع فترات بحزمة
تسعة ملفات تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وSUPPORT وبيان بصمات يشمل SUPPORT
(`SukoonRangeCompareBundleSupportV59`)، دمج جداول
يتعلّم لكل غرفة وخانة ويوم وموسم وطقس
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59`،
`SukoonWeatherV59`)، وتراجع مصغّر يعاين اثنتي عشرة مرحلة
بعدّاد دائم ونقاط بذور (`SukoonUndoSwipePreview12V59`).
ومراكز صيدلية ومكتبة كتب وسفر ليلي (داكنة) معاد تركيبها
بالكنترولز، ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٥٧–٤٦٣ (pending measurement للسلوب).
التفاصيل: docs/V59.md — ref: v73.0.0

## 🌿 الجديد في v58 — عناصر تحكم جيل تاسع عشر

جزيرة حية لتسع غرف معًا في صفين ٥+٤
(`SukoonNineRoomLiveIslandV58`)، مقارنة أربع فترات بحزمة
ثمانية ملفات تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وCODE_OF_CONDUCT وبيان بصمات يشمل CODE_OF_CONDUCT
(`SukoonRangeCompareBundleCodeOfConductV58`)، دمج جداول
يتعلّم لكل غرفة وخانة ويوم وموسم
(`SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58`)،
وتراجع مصغّر يعاين إحدى عشرة مرحلة بعدّاد دائم ونقاط بذور
(`SukoonUndoSwipePreview11V58`). ومراكز بريد وحديقة ومسرح
(داكنة) معاد تركيبها بالكنترولز، ومهارة
**design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٥٠–٤٥٦.
التفاصيل: docs/V58.md — ref: v73.0.0

## 🌿 الجديد في v57 — عناصر تحكم جيل ثامن عشر

جزيرة حية لثماني غرف معًا في صفين متوازنين ٤+٤
(`SukoonEightRoomLiveIslandV57`)، مقارنة أربع فترات بحزمة
سبع ملفات تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING
وSECURITY وبيان بصمات يشمل SECURITY
(`SukoonRangeCompareBundleSecurityV57`)، دمج جداول
يتعلّم لكل غرفة وخانة ويوم
(`SukoonRoomScheduleMergeLearnPerRoomSlotDayV57`)،
وتراجع مختصر يعاين عشر مراحل بعدّاد دائم يسمّي المرحلة
(`SukoonUndoSwipePreview10V57`). ومراكز محفظة رقمية
ومواصلات ووصفات (داكنة) معاد تركيبها بالكنترولز،
ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٤٣–٤٤٩.
التفاصيل: docs/V57.md — ref: v73.0.0

## 🌿 الجديد في v56 — عناصر تحكم جيل سابع عشر

جزيرة حية لسبع غرف معًا في صفين ٤+٣
(`SukoonSevenRoomLiveIslandV56`)، مقارنة أربع فترات بحزمة
تشرح نفسها بـREADME وCHANGELOG وCONTRIBUTING وبيان بصمات
(`SukoonRangeCompareBundleContributingV56`)، دمج جداول
يتعلّم لكل غرفة وخانة (`SukoonRoomScheduleMergeLearnPerRoomSlotV56`)،
وتراجع مختصر يعاين تسع مراحل بعدّاد (`SukoonUndoSwipePreview9V56`).
ومراكز ملاحظات ودراسة وأذكار (داكنة) معاد تركيبها بالكنترولز،
ومهارة **design-director-pro** كاملة مدمجة في
`skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
لقطات ٤٣٦–٤٤٢ مخططة.
التفاصيل: docs/V56.md — ref: v73.0.0

## 🌿 الجديد في v55 — عناصر تحكم جيل سادس عشر

جزيرة حية لست غرف معًا (`SukoonSixRoomLiveIslandV55`)، مقارنة
أربع فترات بحزمة تشرح نفسها بـREADME وCHANGELOG وبيان بصمات
(`SukoonRangeCompareBundleReadmeChangelogV55`)، دمج جداول يتعلّم
لكل غرفة على حدة (`SukoonRoomScheduleMergeLearnPerRoomV55`)،
وتراجع مختصر يعاين ثماني مراحل (`SukoonUndoSwipePreview8V55`).
ومراكز معاد تركيبها بالكنترولز، ومهارة **design-director-pro**
كاملة مدمجة في `skills/design-director-pro/` بنقاط دخول إلزامية
لأي وكيل. لقطات ٤٢٩–٤٣٥ مخططة.
التفاصيل: docs/V55.md — ref: v73.0.0

## 🌿 الجديد في v54 — عناصر تحكم جيل خامس عشر

جزيرة حية لخمس غرف معًا (`SukoonFiveRoomLiveIslandV54`)، مقارنة
أربع فترات بحزمة تشرح نفسها بـREADME عربي وبيان بصمات
(`SukoonRangeCompareBundleReadmeV54`)، دمج جداول يتعلّم من
اختياراتك اليدوية (`SukoonMergeLearnerV54`)، وتراجع مدمج يعاين
سبع مراحل (`SukoonUndoSwipePreview7V54`). ومهارة
**design-director-pro** كاملة مدمجة في `skills/design-director-pro/`
بنقاط دخول إلزامية لأي وكيل.
التفاصيل: docs/V54.md — ref: v73.0.0

## 🌿 الجديد في v53 — عناصر تحكم جيل رابع عشر

جزيرة حية لأربع غرف معًا (`SukoonQuadRoomLiveIslandV53`)، مقارنة
أربع فترات بحزمة بيانها فيه حجم وبصمة كل ملف
(`SukoonRangeCompareBundleJsonV53`)، دمج جداول بقواعد تلقائية
معلنة (`sukoonScheduleMergeAutoV53`)، وتراجع يعاين ست مراحل
(`SukoonUndoSwipePreview6V53`). ومهارة **design-director-pro** كاملة
مدمجة في `skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
التفاصيل: docs/V53.md — ref: v73.0.0

## 🌿 الجديد في v52 — عناصر تحكم جيل ثالث عشر

جزيرة حية لثلاث غرف معًا (`SukoonTripleRoomLiveIslandV52`)، مقارنة
أربع فترات بحزمة ثلاث ملفات ببيان JSON
(`SukoonRangeCompareBundleJsonV52`)، دمج جداول بتعارضات صريحة
(`SukoonRoomScheduleMergeConflictsV52`)، وتراجع يعاين خمس مراحل
(`SukoonUndoSwipePreview5V52`). ومهارة **design-director-pro** كاملة
مدمجة في `skills/design-director-pro/` بنقاط دخول إلزامية لأي وكيل.
التفاصيل: docs/V52.md — ref: v73.0.0

## 🌿 الجديد في v51 — عناصر تحكم جيل ثاني عشر + مهارة مدمجة

جزيرة حية لغرفتين معًا (`SukoonDualRoomLiveIslandV51`)، مقارنة أربع
فترات بحزمة ملفين (`SukoonRangeCompareBundleV51`)، دمج جداول بلا حذف
(`SukoonRoomScheduleMergeV51`)، وتراجع يعاين أربع مراحل
(`SukoonUndoSwipePreview4V51`). ومهارة **design-director-pro** كاملة
مدمجة في `skills/design-director-pro/` (٨٠٢ ملفًا) بنقاط دخول إلزامية
لأي وكيل ذكاء اصطناعي. التفاصيل: docs/V51.md — ref: v73.0.0

## 🌿 الجديد في v50 — عناصر تحكم جيل حادي عشر

جيل حادي عشر من اللمس: منحنى مشاهد بجزيرة حية عايشة مع
المشهد وبتعدّ للي جاي (`SukoonLiveSceneIslandCurveV50`)،
مقارنة أربع فترات بتصدير ملف حقيقي
(`SukoonRangeCompareFileV50`)، نسخ جدول غرفة بمعاينة
الفرق قبل التنفيذ (`SukoonRoomScheduleCopyDiffV50`)،
وجزيرة رجوع سحبها يعاين ثلاث مراحل
(`SukoonUndoSwipePreview3V50`). ومراكز السفر الجماعي
واللغة والمطبخ اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V50.md](docs/V50.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v49 — عناصر تحكم جيل عاشر

جيل عاشر من اللمس: منحنى انتقالات بمعاينة المشهد الجاي في
جزيرة سوداء (`SukoonNextSceneCurveV49`)، شيت مقارنة أربع
فترات بتصدير جدول CSV وMarkdown ونص
(`SukoonRangeCompareExportV49`)، نسخ جدول غرفة لغرفة تانية
(`SukoonRoomScheduleCopyV49`)، وجزيرة رجوع سحبها يعاين
خطوتين لقدام (`SukoonUndoSwipePreview2V49`). ومراكز الذكاء
المحلي والخصوصية والأوفلاين اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V49.md](docs/V49.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v48 — عناصر تحكم جيل تاسع

جيل تاسع من اللمس: منحنى مشاهد بانتقالات وقراءة حرارة
مستوفاة بالضبط (`SukoonSceneTransitionCurveV48`)، مدى أربع
فترات بشيت مقارنة حصصه ١٠٠٠٠ بالضبط
(`SukoonRangeCompareSheetV48`)، خريطة مناخ بجدول لكل غرفة
(`SukoonRoomClimateScheduleV48`)، وجزيرة رجوع سحبها يعاين
الإجراء الجاي قبل التأكيد (`SukoonUndoSwipePreviewV48`).
ومراكز الصحة النفسية والعادات واليوميات اتعاد تركيبها
بالكنترولز.
التفاصيل: [docs/V48.md](docs/V48.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v47 — عناصر تحكم جيل ثامن

جيل ثامن من اللمس: منحنى يوم نقاطه مشاهد بتتسحب في الوقت
والحرارة (`SukoonDaySceneCurveV47`)، مدى بيقارن أربع فترات
بعدّاد حي (`SukoonRangeCompare4V47`)، خريطة مناخ غرف بتتحكم
بالنور والدفء والصوت والحرارة (`SukoonRoomClimateMapV47`)،
وجزيرة رجوع بسجل مصغر وسحب متسلسل
(`SukoonUndoIslandHistoryV47`). ومراكز الحدائق والحيوانات
الأليفة والتطوع اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V47.md](docs/V47.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v46 — عناصر تحكم جيل سابع

جيل سابع من اللمس: محرّر منحنى اليوم بالسحب
(`SukoonDayCurveEditorV46`)، مدى بيقارن ثلاث فترات بعدّاد حي
(`SukoonRangeCompare3V46`)، خريطة غرف تتحكم بالنور والدفء من
داخلها (`SukoonRoomLightMapV46`)، وجزيرة رجوع متزامنة مع
الإعادة (`SukoonUndoIslandV46`). ومراكز الألعاب والبودكاست
والخرائط الاجتماعية اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V46.md](docs/V46.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v45 — عناصر تحكم جيل سادس

جيل سادس من اللمس: قرص ثلاثي فوق منحنى حرارة اليوم كله
(`SukoonDayCurveDialV45`)، مدى بيقارن فترتين بعدّاد حي
(`SukoonRangeCompareV45`)، خريطة غرف متعددة تختار منها
بالنور (`SukoonMultiRoomMapV45`)، وسجل تراجع انتقائي في
شيت (`SukoonUndoHistorySheetV45`). ومراكز السينما والكتب
والمتاحف اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V45.md](docs/V45.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v44 — عناصر تحكم جيل خامس

جيل خامس من اللمس: قرص ثلاثي بجدولة مشاهد
(`SukoonScheduledDialV44`)، مدى فوق منحنى توزيع حقيقي بشيت
تعديل دقيق (`SukoonRangeDistributionV44`)، مشاهد رباعية
بمعاينة خريطة غرفة (`SukoonQuadSceneRoomV44`)، وسلسلة تراجع
متعددة جزيرتها تعرض آخر إجراء (`SukoonSeedUndoStackV44`).
ومراكز الأخبار والرياضة والعقارات اتعاد تركيبها بالكنترولز.
التفاصيل: [docs/V44.md](docs/V44.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v43 — عناصر تحكم جيل رابع وبذرة ترجع

جيل رابع من اللمس: قرص ثلاثي حرارة ورطوبة وجودة هواء
(`SukoonTripleDialV43`)، مدى يتعدل بدقة من شيت
(`SukoonRangeSheetV43`)، مشاهد رباعية بمعاينة حية
(`SukoonQuadScenePreviewV43` مع `SukoonSceneV43`)، وتأكيد
بذرة بتراجع يطيّرها عكسيًا من الجزيرة للكنترول
(`SukoonSeedUndoV43` — reverse seed flight undo). ومراكز
التعليم والمالية والاجتماعي اتعاد تركيبها بالكنترولز،
ولقطات v42 المؤجلة 336–343 اتولدت أخيرًا.
التفاصيل: [docs/V43.md](docs/V43.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v42 — عناصر تحكم جيل تالت وطيران البذرة للجزيرة

جيل تالت من اللمس: سلايدر مدى بفقاعة قيمة موحّدة
(`SukoonRangeSliderV42` مع `SukoonRangeV42`)، قرص مزدوج
حرارة ورطوبة (`SukoonDualDialV42`)، مفتاح مشاهد رباعي
(`SukoonQuadSwitchV42`)، ضغط مطوّل على مرحلتين
(`SukoonTwoStageLongPressV42`)، وتأكيد بذرة تطير من
الكنترول للجزيرة (`SukoonSeedConfirmV42` — shared-element
flight). ومراكز الصحة والسفر والأكل اتعاد تركيبها
بالكنترولز بدل سطور الدفتر بس.
التفاصيل: [docs/V42.md](docs/V42.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v41 — عناصر تحكم جيل تاني وحركة بذرة موحدة

جيل تاني من اللمس: سلايدر مدى مزدوج ببذرتين ما بيعدّوش
بعض (`SukoonRangeSliderV41`)، مفتاح ثلاثي (`SukoonTripleSwitchV41`)،
قرص حرارة (`SukoonTemperatureDialV41`)، زرار ضغط مطوّل بتقدم
(`SukoonLongPressButtonV41`)، وحركة بذرة موحدة بين الكنترولز
والجزيرة (`SukoonSeedMotionV41` و`SukoonSeedIslandV41`).
ومراكز المحفظة والموسيقى والإعدادات اتعاد تركيبها بالكنترولز
اللمسية بدل سطور الدفتر بس.
التفاصيل: [docs/V41.md](docs/V41.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v40 — عناصر تحكم لمسية وإصلاح قصّ الجزيرة

التركيز المرة دي على التحكم مش كيتس جديدة: التدقيق لقى
الشاشات الباقية نصية في أغلبها وعناصر اللمس أضعف حلقة،
فجت سبعة عناصر تحكم بهوية سكون (`SukoonTactileButtonV40`،
`SukoonSeedToggleV40`، `SukoonSeedSliderV40`،
`SukoonSegmentedV40`، `SukoonStepperV40`، `SukoonDialV40`،
`SukoonPressCardV40`) — بذرة وبتلة وسطح صلب، من غير توهج.
وكمان إصلاح قصّ نص حبة الجزيرة: عرض ٠٫٩٢ وسطرين بدل
٠٫٧٢ وسطر واحد، في كل حبوب الجزيرة.
التفاصيل: [docs/V40.md](docs/V40.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v39 — سينما وكتب ومتاحف وخريطة ٢٧/٢٧

كيتس جيل سادس (سينما بتقييم مصدره معلن، كتب بإعارة بموعد،
متاحف بتذاكر دخول بموعد) وقوالبها وخريطة ٢٧/٢٧، توقيت صبح
لكل قناة، تصويت جمهور كاراوكي حي، عتبة تسعير تتعلم من
عدالة الماضي، وإعادة تكوين بيت التوقيع الداكن القديم.
التفاصيل: [docs/V39.md](docs/V39.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v38 — ألعاب وبودكاست وخرائط اجتماعية وخريطة ٢٤/٢٤

كيتس جيل خامس (ألعاب بنقاط وسلاسل، بودكاست بميزانية تخزين
بالبايت، خرائط اجتماعية مشاركتها مقفولة ومن غير إحداثيات)
وقوالبها وخريطة ٢٤/٢٤، قناة صبح تتعلم جزيرة ضد صوت،
كاراوكي حي بتبديل أدوار، عتبة تسعير تتكيف مع الجمهور
ومقارنة عدالة، وإعادة تكوين الغروب الداكن القديم.
التفاصيل: [docs/V38.md](docs/V38.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v37 — سفر جماعي ولغة ومطبخ وخريطة ٢١/٢١

كيتس جيل رابع (سفر جماعي بتسوية مجموعها صفر، تعلم لغة بصناديق
لايتنر، مطبخ بالجرام) وقوالبها وخريطة ٢١/٢١، خطة صبح واحدة
للجزيرة والصوت، أدوار كاراوكي جماعي عادلة، تسعير بموافقة
جماعية وتقرير عدالة، وإعادة تكوين منتقي الإيموجي القديم.
التفاصيل: [docs/V37.md](docs/V37.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v36 — صحة نفسية وعادات ويوميات وخريطة ١٨/١٨

كيتس جيل تالت (صحة نفسية بإخلاء صريح مش رعاية طبية، عادات
بسلاسل، يوميات بكلمات محسوبة) وقوالبها وخريطة ١٨/١٨، تعلّم
تأجيل صوت الصبح، كاراوكي متعدد المغنيين، تسعير بموافقة
جمهور وسجل تدقيق، وإعادة تكوين أسوأ قفل ومحفظة قديمين.
التفاصيل: [docs/V36.md](docs/V36.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v35 — ذكاء محلي وخصوصية وأوفلاين وخريطة ١٥/١٥

كيتس جيل جديد (ذكاء محلي بسرعة موسومة بمصدرها، خصوصية بجرد
بالبيت وحصص ١٠٠٠٠ بالضبط، أوفلاين بطابور مزامنة وميزانية
تخزين) وقوالبها الكاملة وخريطة كيتس ١٥/١٥، خطة صبح صوت وجزيرة،
محاذاة كاراوكي تلقائية وDAW بعلامات كلمات، تسعير ديناميكي
بحدود معلنة وانتظار متجاور، ودرجات سلوب لكل كيت.
التفاصيل: [docs/V35.md](docs/V35.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v34 — قوالب مالية وإنتاجية وخريطة ١٢/١٢

قالبا مالية وإنتاجية كاملان بيقفلوا خريطة الكيتس ١٢/١٢، حد صبح
مربوط بوقت ملخصك الفعلي مع محاكاة أسبوع (توقع معلن)، كاراوكي
بتوقيت كلمات مقاس وDAW بملفات مربوطة، مناطق أسعار مقاعد وقائمة
انتظار عادلة ومسح دخول جماعي، وقياس سلوب v34 باتجاهات حقيقية.
التفاصيل: [docs/V34.md](docs/V34.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v33 — كيتس أخبار ورياضة وعقارات وصبح يتعلم من التأخير

كيتس أخبار/رياضة/عقارات تفاعلية بدفتر تحريري وخريطة كيتس كاملة
(١٢ كيتًا)، قوالب أخبار/رياضة/عقارات كاملة، صبح يتعلم من رد
فعلك على التأخير ويقترح سقفًا شخصيًا مع جدولة جزيرة وصوت،
كاراوكي من محاذاة الدويتو وتصدير DAW، خريطة مقاعد ومسح كاميرا
بمحوّل، وسجل درجات سلوب تاريخي بتنبيه تدهور. التفاصيل:
[docs/V33.md](docs/V33.md). الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v32 — كيتس اجتماعي وتجارة وإعلام وصبح مرتبط بالنوم

كيتس اجتماعي/تجارة/إعلام تفاعلية بدفتر تحريري وحسابات دقيقة،
قوالب اجتماعي/تجارة/إعلام كاملة، صبح مرتبط بدين النوم وملخص
صوتي ومحاكاة شهر للقاعدة، محاذاة دويتو تلقائية من الكلمات
ومسارات متعددة، تذاكر مقاعد ودفتر دخول أوفلاين، وتعليق PR
للسلوب بصور مضمّنة عبر فرع صور. التفاصيل: [docs/V32.md](docs/V32.md).
الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v31 — كيتس تعليم ومالية وإنتاجية وصبح شخصي

كيتس تعليم/مالية/إنتاجية تفاعلية بدفتر تحريري وحسابات دقيقة،
قوالب صحة/سفر/طعام كاملة، وقت ملخص صبح شخصي ومحاكاة أسبوع
للقاعدة قبل تطبيقها، محاذاة دويتو بالأجزاء وتصدير WAV، تذاكر
جمهور QR-H وجزيرة تصفيق حية، وفرق سلوب في CI بصور مظللة
وتعليق PR. التفاصيل: [docs/V31.md](docs/V31.md).
الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v30 — كيتس دفتر تفاعلية وبذرة تسمع الصبح

كيتس صحة/سفر/طعام تفاعلية بفلوس دقيقة بالقرش، فرق سلوب بصري
لطلبات السحب، تعلّم من ملخص الصبح يقترح قواعد قنوات، محاذاة
تسجيل دويتو وغرفة جمهور صامت، وقوالب متجر/تعليم/وكيل كاملة مع
فحص نشر ودخان APK صريح. التفاصيل: [docs/V30.md](docs/V30.md).
الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v29 — صفر تكوين قديم وبذرة في قلب الكود

آخر ١٤ شاشة قديمة (إعدادات/ملف/بحث/متجر) اتعاد تكوينها دفترًا
(١٢٠ ← ٢٦ من ٤٢٠)، بوابة سلوب على كل اللقطات بتقرير لطلبات
السحب وbaseline موثق، صوت يجدول الإشعارات ويلخص الصبح، أوضة
بروفة دويتو بمزامنة مرئية وحزمة WebSocket اختيارية، QR بتصحيح
H وبذرة ذهبية في النص وفحص استضافة روابط التطبيق، وقالبا تطبيق
موسيقى ومحفظة كاملان مع فحص ما قبل نشر آلي. التفاصيل:
[docs/V29.md](docs/V29.md). الاستخدام: `ref: v73.0.0`.

**v28:** ١٢ شاشة فرعية (محفظة/وكيل/كيتس) دفترًا (٩٦ ← ٢٢ من
٣٦٠)، أرشيف داكن بتباين مقاس، بوابة CI ضد السلوب بكشف أكوام
متساوية، تعلم من كلام المستخدم، مزامنة ساعة دويتو، QR وروابط
تطبيق، وZIP مضغوط. التفاصيل: [docs/V28.md](docs/V28.md).
الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v27 — ضد السلوب في كل شاشة

كل المراكز القديمة v11–v26 اتعاد بناؤها كدفتر تحريري (درجات
سلوب 127 ← 33 من 480)، فاحص سلوب آلي للصور والكود، توقع رفض
إشعارات بشرح صوتي عبر محول، دين نوم مربوط بملخص الصباح
والجزيرة، جدولة دويتو عبر مدن بمحولات حية، قائمة أسبوعية
برابط عميق موقّع، ومولّد مشروع بيطلع ZIP فعلي وأيقونات PNG
حقيقية وفحص بناء (والمشروع المولّد اتحلل فعليًا بـ
`dart analyze`). زجاج وظيفي فقط وأسطح صلبة، بلا توهج.
التفاصيل: [docs/V27.md](docs/V27.md) و[docs/ANTI_SLOP.md](docs/ANTI_SLOP.md).
الاستخدام: `ref: v73.0.0`.

## 🌿 الجديد في v25 — قرارات مفسّرة وليل متصل

شرح بصري لقرار توصيل كل إشعار بعوامله وأوزانه، وتعلّم من
تصحيحاتك بشفافية، استمرارية من ملخص المساء لنشاط نوم حي
لطابور صباح، ردود من سياق المحادثة بقوالب خاصة محلية، محرر
محاذاة ترجمة كلمات ودويتو عن بُعد وملف ذوق أسبوعي، أنشطة
حية وصول بثقة ونبض وطبخ بالصوت، واستوديو يولّد حزمة مشروع
ZIP كاملة بأيقونات وباتشات مانيفست. التفاصيل:
[docs/V25.md](docs/V25.md). الاستخدام: `ref: v73.0.0`.

**v26:** تدقيق ضد السلوب بمنهج design-director (١٥ بندًا، زجاج وظيفي فقط)، تعلم من الرفض وخط «ماذا لو»، دين نوم، غرف دويتو، وصول متعدد الوسائط، ومشروع Flutter كامل من وصفة مع فحص ما قبل النشر. التفاصيل: [docs/V26.md](docs/V26.md) و[docs/ANTI_SLOP.md](docs/ANTI_SLOP.md). الاستخدام: `ref: v73.0.0`.

## 🌙 الجديد في v24 — الإشعار في وقته ومساء هادئ

توقع وقت توصيل الإشعارات من عادات فتحك (العاجل لا يُؤجَّل
أبدًا)، ملخص مسائي، ملخص صباح يُقرأ بعد فتح القفل فقط، ردود
سريعة جزيرة تتعلّم، كلمات بترجمة ودويتو وقوائم تتعلّم التخطي،
أنشطة حية توصيل/تمرين/طبخ برابط مشاركة، واستوديو يولّد
أيقونات PNG حقيقية ويفحص دمج المانيفست. التفاصيل:
[docs/V24.md](docs/V24.md). الاستخدام: `ref: v73.0.0`.

## 🎧 الجديد في v21 — وسائط وإشعارات نظام مكتملة

إكمال الوسائط وإشعارات النظام: **استوديو مصمّم إشعارات** بمعاينة
حية (درج/قفل/جزيرة)، **مركز إشعارات v21** بتجميع وبحث وإجراءات
سريعة، **قنوات وشارات عدد** متزامنة، وتشغيل مكتمل: **قائمة
وكلمات متزامنة ومنتقي مخرج ومؤقّت نوم**، وأطقم **بودكاست وراديو
وكتب صوتية**. أندرويد: قوالب **RemoteViews** وقنوات ورد مباشر
وCallStyle؛ وiOS: قالب **Widget Extension** للـ Live Activity
وDynamic Island. بصراحة: درج أندرويد مش قابل لإعادة تصميم كاملة
(النظام مالكه)، والقوالب الأصلية مراجعة فقط غير مترجمة هنا،
وبيانات الأطقم محاكاة. التفاصيل: [docs/V21.md](docs/V21.md) ·
[docs/MEDIA_NOTIFICATIONS.md](docs/MEDIA_NOTIFICATIONS.md).
الاستخدام: `ref: v73.0.0`.

## 🫧 الجديد في v14 — Glass Island (هوية v3)

بعد رفض توهّج/أورورا v13: المادة الآن **زجاج مطفي هادئ** — بطاقات
ضبابية بحافة شعرية وظل ناعم واحد فوق غسلة مريمية/عاجية، **جزيرة
سوداء** بحالات compact/expanded/split، قاعدة زجاجية عائمة، زيتوني
غامق للإجراء الواحد، وبذرة ذهبية صغيرة وظيفية. **بلا توهّج، بلا
أورورا، بلا نيون.** Flutter: `SukoonGlassTokens/Surface/Button/
Toggle/Slider/Input/Chip/Dock` + `SukoonIslandV4` +
`SukoonGlassStudio/IslandStudio/BackdropGallery`، وpresets زجاجية:
ivory/sage/onyx-olive/midnight glass. الويب بتماثل كامل: أصناف
`sk-glass-*` ومكونات React (`SukoonGlassSurface/Button/Island/Dock…`)
مع بديل صلب عند تقليل الشفافية. القواعد: [docs/IDENTITY_V3.md](docs/IDENTITY_V3.md)
· التفاصيل: [docs/V14.md](docs/V14.md). الاستخدام: `ref: v73.0.0`.

## 🔤 الجديد في v12 — خطوط كثيرة ومكتبات أكثر واحترافية

**20 عائلة خط حقيقية** مرخّصة OFL مضمّنة (عربي: Cairo، Tajawal،
Almarai، Rubik، Readex Pro، El Messiri، Changa، Lemonada، Amiri،
Aref Ruqaa، IBM Plex Sans Arabic — لاتيني/عرض/أحادي: Inter، Manrope،
Plus Jakarta Sans، Space Grotesk، Poppins، Montserrat، Playfair
Display، JetBrains Mono، Fira Code) مع `SukoonFonts` و
`SukoonFontPicker` وتنسيقات جاهزة (فاخر/تحريري/تقني/ناعم/ملكي) و
**«آيفون (نظامي/مشابه)»**: خط SF ملكية آبل فلا يُضمّن أبدًا؛ على
أجهزة آبل يظهر خط النظام الحقيقي قانونيًا، وغيرها أقرب بديل مفتوح.
حزم جديدة: **`sukoon_maps`** (خرائط)، **`sukoon_docs`** (PDF/Excel/
CSV/Zip)، **`sukoon_store`** (تخزين/خزنة/DI)، وتوسيع
`sukoon_data` (Bloc/ترجمة/وقت عربي) و`sukoon_media` (معرض/تقويم/
fl_chart/OTP/دول). احترافية: CI وDependabot وقوالب وMelos وميزانيات
أداء وقوائم أمان ووصول. التفاصيل: [docs/V12.md](docs/V12.md) ·
[docs/FONTS.md](docs/FONTS.md) · [docs/PROFESSIONAL.md](docs/PROFESSIONAL.md).

## 🌿 الجديد في v11 — مكتبة فاخرة للهاتف والموقع

ليست تطبيقًا؛ **مكتبة أقوى** يبني بها أي شخص أو وكيل ذكاء اصطناعي
تطبيق هاتف أو موقعًا فاخرًا تلقائيًا: أصداف بسطر واحد
(`SukoonLuxuryApp`، `SukoonLandingPage`، `SukoonStorefront`،
`SukoonDashboardShell`، `SukoonAgentAppV2`)، Studio Pro وDevTools،
لوحة أوامر ⌘K عربية، تعاون حي، تكيّف ساعة→تلفاز، نمو وتحليلات،
مستندات وبريد وهبوط ومتجر وقرّاء، مكانية وجسيمات، صوت ووصول،
مزامنة وعدم اتصال، و**إيموجي Fluent 3D حقيقي ومتحرك** بمنتقي
بروح تيليجرام. الويب وصل لتماثل فاخر: CSS بـ266 صنفًا ومكونات
React و6 قوالب مواقع جاهزة في `templates/web/`. التفاصيل:
[docs/V11.md](docs/V11.md) · [docs/EMOJI.md](docs/EMOJI.md).

## 🔌 الجديد في v10 — تكاملات API كلها

القلب خفيف، والقوة حزم اختيارية في `packages/` بواجهات أنيقة مربوطة
بالجزيرة والدفع والتكيّف: **`sukoon_device`** (بطارية وشبكة وحساسات
واهتزاز وبصمة وأذونات وموقع ومشاركة وروابط عميقة وتقييم ومهام خلفية
وإشعارات نظام) · **`sukoon_media`** (Rive وflutter_animate وconfetti
وصور شبكية وصوت وفيديو ومرفقات وماسح QR وتوليد QR) ·
**`sukoon_data`** (dio وWebSocket وgo_router وRiverpod وMarkdown) ·
**`sukoon_backend`** (Supabase وFirebase كاملة: حسابات ومزامنة ودفع
للجزيرة بشعار، ووضع تجريبي آمن بدون إعداد). التفاصيل والمصفوفة في
[docs/INTEGRATIONS.md](docs/INTEGRATIONS.md).

## ✨ الجديد في v9 — وكيل فاخر + شعارات + جزيرة بشعارات

- **Sukoon Agent Kit Pro**: تطبيق وكيل ذكاء اصطناعي كامل بسطر واحد
  `SukoonAgentApp()` — تفكير قابل للطي، صفوف أدوات بحبوب فروق
  `+97 -0`، بطاقات تنفيذ وكتابة ملفات، كود ملوّن، فروق أسطر،
  ملخص مهمة، شريط ملفات معدّلة مع Apply، قائمة طابور/توجيه،
  تفرّع محادثة، بطاقة خطأ، وComposer احترافي بحبة نموذج وصوت.
- **أيقونات علامات ولغات (v9.1)**: ٤٤ شعارًا **حقيقيًا** جاهزًا
  كامل الألوان (Gmail، Google، GitHub، Python، HTML، CSS، JS،
  Java…) من مصادر CC0 مفتوحة (`docs/BRAND_ICONS.md`)،
  و`SukoonConnectButton(brand: SukoonBrand.gmail, …)` يضع الشعار
  والألوان تلقائيًا، و`SukoonLanguageChip.forFile('main.py')`.
- **جزيرة بشعارات**: أي أيقونة أو شعار داخل إشعار الجزيرة —
  `SukoonLogoNotify.show(context, brand: SukoonBrand.gmail, title: 'بريد جديد')`
  مع أزرار إجراءات وتقدم وتوسيع، وحالات جاهزة Gmail/GitHub/
  WhatsApp/Spotify/وكيل.
- **اكتشاف Masonry** بشريط تنقّل زجاجي عائم، و**فخامة مضمونة**:
  ثيما Agent Dark وCalm Light و`SukoonGuardV2` يمنع التصميم القبيح.

## 🤖 For AI agents / لوكيل ذكاء اصطناعي

**Send this repo link to any AI coding agent and it can build a complete
app with Sukoon UI.** Start here:
[AI_AGENT_GUIDE.md](AI_AGENT_GUIDE.md) (complete agent guide) ·
[llms.txt](llms.txt) (repo map) ·
[docs/API_REFERENCE.md](docs/API_REFERENCE.md) (all 758 public classes) ·
[docs/COOKBOOK.md](docs/COOKBOOK.md) (copy-paste snippets) ·
[templates/](templates/) (3 runnable starter apps: AI chat, wallet, shop).

**أرسل رابط هذا المستودع لأي وكيل ذكاء اصطناعي وسيبني تطبيقًا كاملًا
بمكتبة سكون** — الدليل الكامل في [AI_AGENT_GUIDE.md](AI_AGENT_GUIDE.md)
(وفيه ملخص عربي وبرومبت جاهز للنسخ).

```text
Build me a complete Flutter app using Sukoon UI v21, a design-system
library (Material 3 fork + liquid glass + floating island, Arabic RTL
first). Repository: https://github.com/sasahussein01/sukoon-ui

First read AI_AGENT_GUIDE.md in the repo root completely, then
docs/API_REFERENCE.md for exact class names/parameters and
docs/COOKBOOK.md for copy-paste snippets. Start from the closest file in
templates/ (ai_chat_app.dart, wallet_app.dart, shop_app.dart).

Rules:
- Add the git dependency (ref: v36.0.0) exactly as in AI_AGENT_GUIDE.md §2.
- Import ONLY package:sukoon_ui/sukoon_ui.dart — never material.dart.
- Wrap the app in SukoonApp(island: true, preset: …, locale: Locale('ar')).
- Use Sukoon components/kits and themed Material 3 widgets; use
  SukoonSpacing/SukoonRadius/context.colors tokens, no hard-coded colors.
- Notifications via SukoonNotify + SukoonNotificationCenter; live
  activities via SukoonIsland; irreversible actions via
  SukoonSlideToConfirm; states via SukoonStates.
- Never invent a Sukoon class or parameter — verify in API_REFERENCE.md.
- Wire real data/logic through callbacks; demo data must not ship as real.
- Sounds off by default. Run flutter analyze and fix everything.

My app: <DESCRIBE YOUR APP, SCREENS, AND FEATURES HERE>
```

---

## جديد في v8 — تعدد المنصات 🌿

هوية سكون الواحدة أصبحت عائلة متعددة المنصات: **Flutter هي
الرائدة** في جذر المستودع (758 نوعًا + 14 موديولًا، نفس تبعية git
بـ `ref: v36.0.0`)، وحزم أساس بنفس الهوية في `packages/` —
SwiftUI وJetpack Compose وReact Native وWeb ورموز تصميم
موحّدة — أندرويد الأصلي مشمول بحزمة Compose كاملة
(`packages/sukoon-compose`، 22 مكوّنًا + ثيمات عشر + جزيرة). المصفوفة الكاملة ومستوى تحقق كل منصة في
[docs/PLATFORMS.md](docs/PLATFORMS.md) وملخص الإصدار في
[docs/V8.md](docs/V8.md).

| المنصة | المسار | التثبيت |
|---|---|---|
| **Flutter** (رائدة) | جذر المستودع | تبعية git `ref: v36.0.0` |
| SwiftUI | `packages/sukoon-swiftui` | حزمة SPM محلية |
| React Native | `packages/sukoon-react-native` | `npm install file:…/packages/sukoon-react-native` |
| Web (CSS + React) | `packages/sukoon-web` | ربط `src/sukoon.css` أو React |
| Tokens | `packages/sukoon-tokens` | نسخ ملف `dist/` المناسب |
| Jetpack Compose | `packages/sukoon-compose` | موديول Gradle محلي / includeBuild |

```yaml
# Flutter
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v36.0.0
```

```swift
// SwiftUI — Package.swift (local package)
.package(path: "../sukoon-ui/packages/sukoon-swiftui")
```

```bash
# React Native / Expo
npm install file:../path/to/sukoon-ui/packages/sukoon-react-native
```

```html
<!-- Web — CSS only, any framework -->
<link rel="stylesheet" href="packages/sukoon-web/src/sukoon.css">
<html lang="ar" dir="rtl" data-sukoon-preset="sukoon">
<button class="sk-btn sk-btn--primary">ابدأ الآن</button>
```

```sh
# Tokens — regenerate + verify (2603 consistency checks)
cd packages/sukoon-tokens && python3 generate.py && python3 check_consistency.py
```

> حزم npm (`@sukoon/ui-web`، `@sukoon/ui-react-native`) غير منشورة
> بعد؛ التثبيت الحالي من هذا المستودع. SwiftUI مراجعة كود فقط في
> بيئة البناء الحالية، وRN/Web مُتحقق منهما بفحص الأنواع `tsc`.

## جديد في v7 — 14 موديولًا ضخمًا 🌿

أكثر من **33 ألف سطر جديد** و**258 نوعًا عامًا** (المجموع 629 نوع سكون)
في موديولات جاهزة لأي تطبيق: **تجارة** (منتج/سلة/دفع/تتبع/تقييمات)،
**اجتماعي** (منشورات/قصص/تعليقات/بروفايل)، **طعام** (مطاعم/قائمة/توصيل)،
**سفر** (رحلات/مقاعد/بطاقة صعود/عملات)، **صحة** (نشاط/نوم/نبض/BMI)،
**تعليم** (كورسات/كويز/فلاش كاردز/شهادة)، **مالية** (ميزانية/ادخار/قروض/أسهم)،
**إنتاجية** (مهام/تقويم/ملاحظات/ملفات)، **وسائط برو** (فيديو/معادل/محرر صور)،
**مصادقة وأمان** (بصمة/PIN/2FA)، **تصور بيانات** (7 رسوم جديدة)،
**مكتبة حركة** (32 تأثيرًا + انتقالات)، **إمكانية وصول وتدويل**،
و**مكونات ذكية** (إكمال عربي/وسوم/عجلة ألوان/شجرة/ترقيم).
التفاصيل في [docs/V7.md](docs/V7.md) وخريطة الملفات في
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## ما هي «سكون»؟

**Sukoon UI** نظام تصميم (Design System) كامل لتطبيقات Flutter، وُلد من فكرة بسيطة:
واجهات الهاتف اليوم إما صاخبة ومزدحمة، أو نسخة مكررة من كل تطبيق آخر. «سكون»
تقترح طريقًا ثالثًا: **هدوء الحجر الحي** — أسطح دافئة مطفية، أخضر مريمية عميق
كجوهرة، لمسة ذهبية مقتصدة كبذرة، وزاوية «بتلة» مميزة (`28 / 28 / 28 / 10`)
تتكرر في كل عنصر فتصنع هوية تُعرَف من أول نظرة.

تقنيًا، «سكون» ليست مكتبة ويدجت صغيرة فوق Material — بل **تطوير احترافي لسورس
Material 3 نفسه** (`material_ui 1.14.0`)، مدمجًا فيه عناصر **الزجاج السائل**
(`liquid_glass_widgets 1.33.0`) ورسوم **Lottie** أصلية (`lottie 3.8.2`). النتيجة:
كل ويدجت Material 3 التي تعرفها موجودة وتعمل كما هي، لكنها ترتدي هوية «سكون» —
ألوانها، خطوطها، زواياها، وحركتها — إضافة إلى أكثر من **٤٠ مكوّنًا جديدًا**
خاصًا بالمكتبة.

> **استيراد واحد يكفي:**
> ```dart
> import 'package:sukoon_ui/sukoon_ui.dart';
> ```
> منه تأتي كل ويدجت Material 3 **و** كل مكوّنات Sukoon. لا حاجة لاستيراد
> `material.dart` بجانبه.

## لقطات من التطبيق التجريبي

| الرئيسية | المكوّنات | الثيمات الجاهزة |
|:---:|:---:|:---:|
| ![الرئيسية](docs/assets/01-home.png) | ![المكوّنات](docs/assets/02-components.png) | ![الثيمات](docs/assets/03-presets.png) |

| التأثيرات | مشغّل الموسيقى | جزيرة سكون |
|:---:|:---:|:---:|
| ![التأثيرات](docs/assets/04-effects.png) | ![الموسيقى](docs/assets/05-music.png) | ![جزيرة سكون](docs/assets/06-island.png) |

| الإعدادات | الوضع الليلي |
|:---:|:---:|
| ![الإعدادات](docs/assets/07-settings.png) | ![الوضع الليلي](docs/assets/08-home-dark.png) |

| المحفظة الرائدة — زيتوني ليلي (v6.1) |
|:---:|
| ![محفظة سكون](docs/assets/41-wallet-dark.png) |

| المنصات — v8 (Flutter رائدة + SwiftUI/RN/Web/Tokens) |
|:---:|
| ![المنصات](docs/assets/65-platforms.png) |

## لماذا سكون؟

| الميزة | التفاصيل |
|---|---|
| 🎨 **١٠ ثيمات جاهزة** | `sukoon`، `ocean`، `sunset`، `violet`، `rose`، `mono`، `aurora`، `pearl`، `midnight`، `onyxOlive` (زيتوني ليلي) — كلٌّ منها فاتح وداكن بالكامل، مع منتقي ثيمات حيّ `SukoonPresetPicker` |
| 💳 **محفظة رائدة (v6.1)** | `SukoonWalletScreen` كاملة: رصيد بعدّ متحرك ومبدّل عملات، أصول ورسوم، إرسال/تحويل/إضافة، مكافآت، وجزيرة حية — بيانات محاكاة، [الدليل](docs/WALLET.md) |
| 🧩 **Material 3 كاملة** | كل ويدجت Material 3 من السورس المطوَّر، بهوية سكون — بدون كسر أي API تعرفه |
| 🫧 **زجاج سائل حقيقي** | شريط تنقّل زجاجي عائم، أسطح وأزرار زجاجية بضبابية ولمعة حافة وفيزياء هلامية |
| 🏝️ **جزيرة سكون** | كبسولة عائمة حية للتنبيهات والأنشطة الحية: مكالمة، موسيقى، مؤقّت، تنزيل، ملاحة… تتحول بنابض بين حالاتها |
| 🍏 **لمسات آيفونية** | قوائم إعدادات مجمّعة، عنوان كبير منهار، قائمة سياقية، أوراق إجراءات ومشاركة، تنبيهات، وفيزياء تمرير مطاطية |
| 🌱 **حركة «إزهار البذرة»** | منحنيات حركة خاصة: انكماش قصير نحو البذرة، تفتّح، ثم استقرار هادئ |
| 🌙 **وضع ليلي عميق** | ليس مجرد قلب ألوان — لوحة داكنة مصممة بعناية ومريحة للعين |
| 🇸🇦 **عربي أولًا** | RTL كامل، خط IBM Plex Sans Arabic، وخط Inter للنصوص اللاتينية |
| 🎞️ **رسوم Lottie أصلية** | ٥ رسوم متحركة صُنعت خصيصًا لسكون، حرة الاستخدام داخل تطبيقك |
| 🔊 **أصوات واجهة اختيارية** | ٧ أصوات مُركّبة أصلية، معطّلة افتراضيًا وتُفعَّل بسطر واحد |
| ✨ **تأثيرات جاهزة** | قصاصات احتفالية، عدّادات متحركة، خلفيات متدرجة حية، سحب للتحديث بشكل بذرة |
| 📱 **تكيّفي** | شريط زجاجي سفلي على الهاتف، وسكة تنقّل (Rail) على التابلت والديسكتوب تلقائيًا |
| ♿ **إمكانية وصول** | تباين WCAG AA للنصوص الأساسية، واحترام إعداد تقليل الحركة في النظام |

## التثبيت

المستودع الرسمي: [github.com/sasahussein01/sukoon-ui](https://github.com/sasahussein01/sukoon-ui)
— والنشر على pub.dev مخطط له لاحقًا.

أضف المكتبة إلى `pubspec.yaml` في تطبيقك:

```yaml
dependencies:
  flutter:
    sdk: flutter
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v36.0.0   # اختياري: ثبّت على إصدار محدد
```

أو من مسار محلي أثناء التطوير:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v3
```

ثم:

```bash
flutter pub get
```

## البدء السريع — ٣ خطوات

### ١) غلّف تطبيقك بـ `SukoonApp`

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: SukoonPreset.sukoon,     // الثيم الجاهز
      themeMode: ThemeMode.system,     // فاتح / داكن / حسب النظام
      locale: const Locale('ar'),      // عربي + RTL تلقائيًا
      island: true,                    // جزيرة سكون العائمة
      home: const HomeScreen(),
    );
  }
}
```

`SukoonApp` يغلّف `MaterialApp` ويضبط لك: الثيم الفاتح والداكن من الـ preset
المختار، اتجاه RTL حسب اللغة، ومفوّضات الترجمة (localization delegates).

### ٢) ابنِ شاشة عادية — كل شيء يرث الهوية

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.lg),
        children: [
          Text('أهلًا بك في سكون', style: context.textTheme.headlineMedium),
          const SizedBox(height: SukoonSpacing.md),
          FilledButton(
            onPressed: () {},
            child: const Text('ابدأ الآن'),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonGlassCard(
            child: ListTile(
              leading: const SukoonAvatar(name: 'سارة'),
              title: const Text('بطاقة زجاجية'),
              subtitle: const Text('ضبابية حقيقية ولمعة حافة'),
            ),
          ),
        ],
      ),
    );
  }
}
```

### ٣) بدّل الثيم حيًّا (اختياري)

```dart
SukoonPresetPicker(
  value: currentPreset,
  onChanged: (preset) => setState(() => currentPreset = preset),
)
```

مرّر `currentPreset` إلى `SukoonApp(preset: ...)` وسيتغير التطبيق كله فورًا —
ألوانًا ووضعًا ليليًا ومكوّنات.

> تفضّل التحكم اليدوي؟ استخدم `MaterialApp` عاديًا مع
> `theme: SukoonTheme.light(preset: SukoonPreset.ocean)` و
> `darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean)`.
> التفاصيل في [دليل البدء](docs/GETTING_STARTED.md).

## أمثلة سريعة على المكوّنات

**زر زجاجي + زر أساسي:**

```dart
Row(
  children: [
    Expanded(
      child: FilledButton(onPressed: () {}, child: const Text('تأكيد')),
    ),
    const SizedBox(width: SukoonSpacing.sm),
    SukoonGlassButton(
      onPressed: () {},
      child: const Text('إلغاء'),
    ),
  ],
)
```

**مفتاح تبديل وسلايدر (بهوية سكون):**

```dart
Switch(value: notifications, onChanged: (v) => setState(() => notifications = v))

Slider(value: volume, onChanged: (v) => setState(() => volume = v))

// أو داخل صف إعدادات جاهز:
SukoonToggleTile(
  title: 'الإشعارات',
  subtitle: 'تنبيهات فورية عند وصول جديد',
  value: notifications,
  onChanged: (v) => setState(() => notifications = v),
)
SukoonSliderTile(
  title: 'مستوى الصوت',
  value: volume,
  onChanged: (v) => setState(() => volume = v),
)
```

**شريط تنقّل زجاجي سفلي:**

```dart
Scaffold(
  body: pages[index],
  bottomNavigationBar: SukoonGlassNavBar(
    currentIndex: index,
    onTap: (i) => setState(() => index = i),
    items: const [
      GlassTab(icon: Icons.home_rounded, label: 'الرئيسية'),
      GlassTab(icon: Icons.explore_rounded, label: 'اكتشف'),
      GlassTab(icon: Icons.person_rounded, label: 'حسابي'),
    ],
  ),
)
```

> أو استخدم `SukoonAdaptiveScaffold` ليتحول التنقّل تلقائيًا إلى Rail على
> الشاشات الكبيرة. راجع [دليل المكوّنات](docs/COMPONENTS.md) للكتالوج الكامل.


## كتالوج المكوّنات

كل مكوّنات سكون تبدأ بـ `Sukoon`، وإلى جانبها تعمل كل ويدجت Material 3
(`FilledButton`، `Switch`، `Slider`، `Card`، `TextField`…) بهوية سكون من
الاستيراد نفسه.

| الفئة | المكوّنات |
|---|---|
| **الزجاج** | `SukoonGlassSurface` · `SukoonGlassNavBar` · `SukoonGlassIconButton` · `SukoonGlassCard` · `SukoonGlassButton` |
| **جزيرة سكون** | `SukoonIsland` + `SukoonIslandHost` — تنبيهات وأنشطة حية: مكالمة، موسيقى، مؤقّت، شحن، تنزيل، ملاحة، تسجيل… |
| **لمسات آيفونية** | `SukoonGroupedList` · `SukoonLargeTitleAppBar` · `SukoonContextMenu` · `SukoonActionSheet` · `SukoonShareSheet` · `SukoonAlert` · `SukoonScrollPhysics` |
| **الهوية والحركة** | `SukoonPetalBorder` · `SukoonSeedDot` · `SukoonPressable` · `SukoonBloomIn` · `SukoonSeedLoader` |
| **الإدخال** | `SukoonOtpInput` · `SukoonRatingStars` · `SukoonStepper` · `SukoonSearchField` · `SukoonSegmentedControl` · `SukoonChipGroup` |
| **العرض** | `SukoonTimeline` · `SukoonSkeleton` / `SukoonSkeletonList` · `SukoonEmptyState` · `SukoonAccordion` · `SukoonAvatar` / `SukoonAvatarStack` |
| **البيانات** | `SukoonProgressRing` · `SukoonSparkline` · `SukoonStatCard` · `SukoonAnimatedCounter` |
| **التنقّل والتخطيط** | `SukoonAdaptiveScaffold` · `SukoonSpeedDialFab` · `SukoonCarousel` + `SukoonPageDots` · `SukoonWeekCalendarStrip` |
| **الإعدادات** | `SukoonSectionHeader` · `SukoonSettingsTile` · `SukoonToggleTile` · `SukoonSliderTile` · `SukoonPresetPicker` · `SukoonColorSwatches` |
| **الطبقات العائمة** | `SukoonToast.show(...)` · `SukoonDialogs.confirm(...)` · `SukoonSheets.show(...)` |
| **التأثيرات** | `SukoonConfetti` · `SukoonGradientMesh` · `SukoonShimmer` · `SukoonPullRefresh` · `SukoonSwipeAction` · `SukoonMarquee` |
| **Lottie** | `SukoonLottie` · `SukoonSuccessAnimation` · `SukoonEmptyAnimation` · `SukoonLoadingAnimation` · `SukoonHeartBurst` · `SukoonOnboardingAnimation` |

شرح كل مكوّن مع مثال قصير في [docs/COMPONENTS.md](docs/COMPONENTS.md)،
وشاشات كاملة جاهزة للنسخ في [docs/RECIPES.md](docs/RECIPES.md).

## التخصيص

### الثيمات الجاهزة (Presets)

```dart
enum SukoonPreset {
  sukoon, ocean, sunset, violet, rose, mono,
  aurora, pearl, midnight, onyxOlive, // زيتوني ليلي — ثيم المحفظة
}
```

| الـ preset | الروح |
|---|---|
| `sukoon` | أخضر مريمية عميق كجوهرة + بذرة ذهبية على عاجي دافئ (الهوية الأساسية) |
| `ocean` | أزرق-مخضرّ عميق، هدوء البحر |
| `sunset` | مرجاني وكهرماني، دفء الغروب |
| `violet` | بنفسجي ملكي |
| `rose` | وردي ناعم |
| `mono` | غرافيت أحادي، للواجهات الجادة |
| `aurora` | أخضر مزرقّ متلألئ يذوب في بنفسجي، كضوء قطبي |
| `pearl` | محايد دافئ مضيء بلمسة ذهب شامبين |
| `midnight` | كحلي ليلي عميق بذهب منصهر |
| `onyxOlive` | **زيتوني ليلي**: فحم زيتوني داكن بروح فينتك فاخرة + فاتح كامل — ثيم المحفظة الرائدة |

كل preset لوحة كاملة للوضعين الفاتح والداكن. أو ابنِ ثيمك من لون بذرة واحد:

```dart
MaterialApp(
  theme: SukoonTheme.fromSeed(seedColor: const Color(0xFF0E6B5C), brightness: Brightness.light),
  darkTheme: SukoonTheme.fromSeed(seedColor: const Color(0xFF0E6B5C), brightness: Brightness.dark),
  home: const HomeScreen(),
)
```

### رموز التصميم (Tokens)

```dart
SukoonColors      // لوحة الهوية الأساسية
SukoonRadius      // زوايا البتلة 28/28/28/10 ومشتقاتها
SukoonSpacing     // سلّم مسافات متناسق (xs … xl)
SukoonMotion      // مدد ومنحنيات «إزهار البذرة»
SukoonElevation   // ظلال ناعمة بلا قسوة
SukoonType        // سلّم الخطوط: Inter + IBM Plex Sans Arabic
```

### اختصارات على `context`

```dart
context.colors        // ColorScheme الحالي
context.textTheme     // أنماط النصوص
context.isDark        // هل الوضع الليلي مفعّل؟
context.isTablet      // عرض متوسط؟
context.isDesktop     // عرض واسع؟
```

نقاط التحوّل: `SukoonBreakpoints` — مدمج `< 600`، متوسط `< 1024`، موسّع بعد ذلك.
التفاصيل الكاملة في [docs/THEMING.md](docs/THEMING.md).

## العربية واتجاه RTL

- مرّر `locale: const Locale('ar')` إلى `SukoonApp` وسيصبح التطبيق RTL
  بالكامل: التخطيط، الأيقونات الاتجاهية، الحوارات، والأوراق السفلية.
- الخط العربي **IBM Plex Sans Arabic** مضمّن في المكتبة (رخصة OFL)، واللاتيني
  **Inter** (OFL أيضًا) بمقاييس قريبة من خطوط آيفون وتتبّع (tracking) مضبوط.
  خط Apple ‏SF Pro ملكية خاصة ولا يُوزَّع مع المكتبة.
- زاوية البتلة تنعكس تلقائيًا مع الاتجاه، فتبقى الهوية صحيحة في العربية
  والإنجليزية معًا.
- للتبديل بين اللغات أثناء التشغيل، غيّر قيمة `locale` في `SukoonApp` عبر
  حالة (state) في تطبيقك — لا حاجة لإعادة تشغيل.

## الوضع الليلي

```dart
SukoonApp(
  preset: SukoonPreset.sukoon,
  themeMode: ThemeMode.dark,   // أو light / system
  home: const HomeScreen(),
)
```

اللوحة الداكنة ليست قلبًا آليًا للألوان: أسطح حجرية عميقة، أخضر جوهرة مضيء
بهدوء، وبذرة ذهبية تبقى مقروءة. الزجاج في الوضع الليلي يلتقط لمعة حافة أفتح
ليبقى منفصلًا عن الخلفية دون توهّج مزعج.

## جزيرة سكون 🏝️

كبسولة زجاجية عائمة في أعلى الشاشة، مستوحاة من فكرة Dynamic Island لكن
بهوية سكون الأصلية: نقطة بذرة ذهبية، زوايا بتلة، وتحوّل نابضي بين الحالات
(مدمجة، مصغّرة، موسّعة، نشاط حي). فعّلها بـ `island: true` في `SukoonApp`
أو لفّ محتواك بـ `SukoonIslandHost`، ثم:

```dart
SukoonIsland.success(context, title: 'تم الحفظ');

final music = SukoonIsland.music(
  context,
  title: 'ليلة هادئة',
  artist: 'فرقة سكون',
  isPlaying: true,
  onPlayPause: () {},
  onNext: () {},
);

SukoonIsland.incomingCall(
  context,
  callerName: 'أحمد سامي',
  onAccept: () {},
  onDecline: () {},
);
```

أنواع جاهزة: مكالمة واردة، موسيقى بموجة صوتية حية، مؤقّت، شحن، تقدم تنزيل،
نجاح/خطأ، رسالة، ملاحة، تسجيل، فتح قفل، مشاركة، وضع صامت — مع طابور
وأولوية واختفاء تلقائي، ولمس للتوسيع وسحب للإخفاء. الدليل الكامل والوصفات
في [docs/ISLAND.md](docs/ISLAND.md).

## الحركة — «إزهار البذرة» Seed Bloom

كل حركة في سكون تتبع إيقاعًا واحدًا: **انكماش قصير نحو نقطة البذرة ← تفتّح ←
استقرار هادئ**. لا قفزات صاخبة ولا ارتداد مبالغ فيه.

```dart
SukoonBloomIn(
  child: SukoonGlassCard(child: /* ... */),
)

SukoonPressable(
  magnetic: true,               // انجذاب مغناطيسي خفيف نحو الإصبع
  onPressed: () {},
  child: const Text('اضغطني'),
)
```

المدد والمنحنيات موثقة في [docs/MOTION.md](docs/MOTION.md)، والمكتبة تحترم
إعداد **تقليل الحركة** في النظام: عند تفعيله تختفي الحركات الزخرفية وتبقى
الواجهة واضحة ومباشرة.

## رسوم Lottie الأصلية

خمس رسوم متحركة صُنعت خصيصًا لسكون (ليست من مكتبات خارجية)، حرة الاستخدام
داخل تطبيقك:

| الرسم | الويدجت | الاستخدام |
|---|---|---|
| `seed_loader.json` | `SukoonLoadingAnimation` | تحميل على شكل بذرة تنبض |
| `success_bloom.json` | `SukoonSuccessAnimation` | نجاح عملية / إتمام دفع |
| `heart_burst.json` | `SukoonHeartBurst` | إعجاب / مفضلة |
| `empty_seed.json` | `SukoonEmptyAnimation` | حالة فارغة لطيفة |
| `onboarding_bloom.json` | `SukoonOnboardingAnimation` | شاشات التعريف |

```dart
const SukoonSuccessAnimation(size: 160)

SukoonLottie(
  asset: 'assets/lottie/success_bloom.json',
  controller: myController,   // تشغيل / إيقاف / عكس / تكرار
)
```

عند تفعيل تقليل الحركة تظهر الرسوم كإطار ثابت بدل الحركة. التفاصيل في
[docs/EFFECTS_AND_SOUND.md](docs/EFFECTS_AND_SOUND.md).

## أصوات الواجهة (اختيارية)

سبعة أصوات قصيرة مُركّبة خصيصًا لسكون (`tap`، `toggleOn`، `toggleOff`،
`success`، `error`، `bloom`، `tick`)، **معطّلة افتراضيًا** احترامًا للمستخدم:

```dart
SukoonSounds.instance.enabled = true;   // تفعيل اختياري
SukoonSounds.instance.volume = 0.6;
SukoonSounds.instance.play(SukoonSound.success);
```

تعمل عبر قناة منصّة `sukoon_ui/sounds` (SoundPool على أندرويد)، وتتحول إلى
لا-عمل صامت وآمن على أي منصّة لا تربط القناة. خطوات ربط أندرويد مع مثال
Kotlin قصير في [docs/EFFECTS_AND_SOUND.md](docs/EFFECTS_AND_SOUND.md).

## إمكانية الوصول

- أزواج النصوص الأساسية تحقق **WCAG AA**: الحبر على العاجي بنسبة تباين تقارب
  **13:1**، والأبيض على الأخضر الجوهري الأساسي تقارب **6.5:1** (قيم تقريبية
  للأزواج المُتحقق منها).
- احترام إعداد **تقليل الحركة** في النظام في الحركات ورسوم Lottie.
- أهداف لمس مريحة، وتسميات دلالية (semantics) على المكوّنات التفاعلية.
- الصوت اختياري ومعطّل افتراضيًا، ولا يحمل أي معلومة وحده دون بديل بصري.

## التوثيق

| الدليل | ماذا فيه؟ |
|---|---|
| [المنصات](docs/PLATFORMS.md) | مصفوفة Flutter/SwiftUI/Compose/RN/Web/Tokens (v8) |
| [البدء](docs/GETTING_STARTED.md) | التثبيت، أول تطبيق، `SukoonApp` مقابل الإعداد اليدوي |
| [المكوّنات](docs/COMPONENTS.md) | كل مكوّن مع مثال قصير |
| [جزيرة سكون](docs/ISLAND.md) | الكبسولة العائمة: الأنواع الجاهزة والأنشطة الحية والوصفات |
| [الثيمات](docs/THEMING.md) | الـ presets، لون البذرة، الرموز، الخطوط، التكيّف |
| [المحفظة الرائدة](docs/WALLET.md) | شاشة المحفظة، العملات، التدفقات، الجزيرة، الخصوصية (v6.1) |
| [الحركة](docs/MOTION.md) | فلسفة Seed Bloom والمدد والمنحنيات |
| [التأثيرات والصوت](docs/EFFECTS_AND_SOUND.md) | Confetti، Lottie، الأصوات وربط أندرويد |
| [وصفات](docs/RECIPES.md) | شاشات كاملة: دخول، إعدادات، موسيقى، محادثة، محفظة، تعريف |
| [الهجرة من Material](docs/MIGRATION_FROM_MATERIAL.md) | نقل تطبيق Material قائم إلى سكون |

## أسئلة شائعة

**هل أحتاج استيراد `material.dart` بجانب سكون؟**
لا. `package:sukoon_ui/sukoon_ui.dart` يصدّر كل ويدجت Material 3 إضافة إلى
مكوّنات سكون. استيراد الاثنين معًا قد يسبب تعارض أسماء.

**هل تعمل على iOS والويب والديسكتوب؟**
نعم، هي مكتبة Flutter عادية. صُممت أولًا لتجربة أندرويد، لكن الثيمات
والمكوّنات تعمل على كل المنصّات. الصوت يحتاج ربط قناة المنصّة (موثق لأندرويد)
ويصمت بأمان في غيرها.

**هل أستطيع استخدام لون علامتي التجارية؟**
نعم: `SukoonTheme.fromSeed(seedColor: ...)` يولّد لوحة فاتحة وداكنة كاملة من
لون واحد، مع الحفاظ على زوايا البتلة والخطوط والحركة.

**هل الخطوط والرسوم والأصوات حرة الاستخدام تجاريًا؟**
الخطوط برخصة OFL، ورسوم Lottie والأصوات أصلية صُنعت لهذا المشروع. أبقِ ملفات
الرخص والإشعارات كما هي (انظر [التراخيص](#التراخيص)).

**كيف أبدّل بين العربية والإنجليزية أثناء التشغيل؟**
احتفظ بـ `locale` في حالة تطبيقك ومرّره إلى `SukoonApp`؛ سيتحدث الاتجاه
والخطوط فورًا.

**هل النشر على pub.dev متاح؟**
مخطط له. حاليًا التثبيت عبر Git أو مسار محلي كما في [التثبيت](#التثبيت).

## خارطة الطريق

- [x] حزمة Jetpack Compose (v8 — `packages/sukoon-compose`)
- [ ] النشر على pub.dev وnpm
- [ ] مكوّنات إضافية: منتقي تاريخ/وقت بهوية سكون، جداول بيانات
- [ ] قوالب شاشات جاهزة أكثر في الوصفات
- [ ] دعم أعمق للألوان الديناميكية من خلفية الجهاز (Material You)
- [ ] موقع توثيق تفاعلي مع معاينة حية للمكوّنات

## المساهمة

المساهمات مرحّب بها — راجع [CONTRIBUTING.md](CONTRIBUTING.md). وجدت خطأ أو
لديك فكرة؟ افتح Issue من القوالب الجاهزة في `.github/ISSUE_TEMPLATE/`.

## التراخيص

- **Sukoon UI**: مبنية بتطوير سورس `material_ui 1.14.0` — رخصة BSD-style،
  انظر [LICENSE](LICENSE) و[LICENSE-MATERIAL_UI](LICENSE-MATERIAL_UI)
  و[AUTHORS-MATERIAL_UI](AUTHORS-MATERIAL_UI) و[UPSTREAM.md](UPSTREAM.md)
  و[MODIFICATIONS.md](MODIFICATIONS.md).
- **liquid_glass_widgets 1.33.0**: رخصة MIT، انظر
  [LICENSE-LIQUID_GLASS_WIDGETS](LICENSE-LIQUID_GLASS_WIDGETS)
  و[THIRD_PARTY_NOTICES-LIQUID_GLASS](THIRD_PARTY_NOTICES-LIQUID_GLASS).
- **lottie 3.8.2**: تبعية خارجية برخصتها الخاصة (MIT).
- **الخطوط** Inter وIBM Plex Sans Arabic: رخصة SIL OFL 1.1 (ملفات OFL مرفقة
  بجانب الخطوط).
- **رسوم Lottie والأصوات**: أعمال أصلية أُنتجت لمشروع Sukoon UI وحرة
  الاستخدام ضمن شروط رخصة المشروع.

أبقِ إشعارات حقوق النشر والرخص عند إعادة التوزيع. هذا المشروع غير تابع
لـ Google أو Apple ولا يحظى بتأييدهما؛ Material وAndroid علامتان تجاريتان
لأصحابهما.

---

## English

**Sukoon UI** is a calm, distinctive design system for Flutter apps. It is not
a thin widget pack on top of Material — it is a professional upgrade of the
**Material 3 source itself** (`material_ui 1.14.0`), with integrated
**Liquid Glass** elements (`liquid_glass_widgets 1.33.0`) and original
**Lottie** animations (`lottie 3.8.2`). Every Material 3 widget you know works
exactly as before, wearing Sukoon's identity — colors, typography, petal
corners (`28 / 28 / 28 / 10`), and **Seed Bloom** motion — plus 40+ new
components.

One import gives you everything:

```dart
import 'package:sukoon_ui/sukoon_ui.dart';
```

### Install

Official repository:
[github.com/sasahussein01/sukoon-ui](https://github.com/sasahussein01/sukoon-ui)
— a pub.dev release is planned.

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v36.0.0
```

Or, for local development: `sukoon_ui: { path: ../sukoon-ui-v3 }`.

### Quick start

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'My App',
      preset: SukoonPreset.sukoon,
      themeMode: ThemeMode.system,
      locale: const Locale('en'),
      home: const HomeScreen(),
    );
  }
}
```

Prefer manual control? Use a plain `MaterialApp` with
`theme: SukoonTheme.light(preset: SukoonPreset.ocean)` and
`darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean)`, or generate a full
theme from one brand color with
`SukoonTheme.fromSeed(seedColor: ..., brightness: ...)`.

### Highlights

- **10 presets** — `sukoon` (jewel sage-teal + gold seed), `ocean` (deep
  blue-teal), `sunset` (coral/amber), `violet` (royal purple), `rose`,
  `mono` (graphite), `aurora`, `pearl`, `midnight`, and `onyxOlive`
  (dark olive-charcoal fintech + light) — each with complete light and
  dark palettes, plus a live `SukoonPresetPicker` and
  `SukoonColorSwatches`.
- **Wallet Flagship (v6.1)** — `SukoonWalletScreen`: animated balance
  with USD/EGP/SAR/EUR switcher, assets with big charts, send/convert/
  add flows, rewards, privacy blur, and wallet live activities on the
  Island. Simulated data only. See [docs/WALLET.md](docs/WALLET.md).
- **Liquid Glass** — floating glass nav bar, glass surfaces, cards, icon
  buttons and buttons with real blur, specular edge light and jelly physics.
- **Sukoon Island** — a Dynamic-Island-inspired floating glass pill with
  original Sukoon styling: spring morph between compact / minimal / expanded /
  live-activity states, queue & priority, tap to expand, swipe to dismiss.
  Ready-made presets: incoming call, now-playing music with live waveform,
  timer, charging, download progress, success/error, message, navigation,
  recording, unlock check, share, silent mode. Enable with
  `SukoonApp(island: true)` or wrap content in `SukoonIslandHost`.
  See [docs/ISLAND.md](docs/ISLAND.md).
- **iPhone-style polish pack** — `SukoonGroupedList` (inset grouped
  settings), `SukoonLargeTitleAppBar` (collapsing), `SukoonContextMenu`
  (long-press), `SukoonActionSheet`, `SukoonShareSheet`, `SukoonAlert`,
  search field with cancel, and rubber-band `SukoonScrollPhysics`.
- **Seed Bloom motion** — anticipation toward the seed point, bloom, calm
  settle; magnetic press, staggered entrances, reduced-motion respected.
- **Arabic-first RTL** — IBM Plex Sans Arabic + Inter bundled (OFL; Apple
  SF Pro is proprietary and not bundled).
- **Original Lottie** — 5 animations made for Sukoon (loader, success, heart
  burst, empty state, onboarding), free to use in your app.
- **Optional UI sounds** — 7 original synthesized sounds, off by default,
  played via the `sukoon_ui/sounds` platform channel (Android SoundPool;
  graceful no-op elsewhere).
- **Effects** — seed-particle confetti, animated counters, gradient-mesh
  backgrounds, shimmer, seed pull-to-refresh, swipe actions, marquee.
- **Adaptive** — `SukoonAdaptiveScaffold`: glass bottom nav on phones,
  navigation rail on tablet/desktop (`SukoonBreakpoints`: compact < 600,
  medium < 1024, expanded beyond).
- **Accessible** — main text pairs meet WCAG AA (ink on ivory ≈ 13:1, white
  on jewel-teal primary ≈ 6.5:1, approximate verified pairs).

### Documentation

- [Platforms](docs/PLATFORMS.md) · [v8 notes](docs/V8.md) · [Getting started](docs/GETTING_STARTED.md) ·
  [Components](docs/COMPONENTS.md) ·
  [Sukoon Island](docs/ISLAND.md) ·
  [Theming](docs/THEMING.md) ·
  [Motion](docs/MOTION.md) ·
  [Effects & sound](docs/EFFECTS_AND_SOUND.md) ·
  [Recipes](docs/RECIPES.md) ·
  [Migration from Material](docs/MIGRATION_FROM_MATERIAL.md) ·
  [Wallet Flagship](docs/WALLET.md) · [دليل المبتدئين](docs/BEGINNER.md)

### Contributing & license

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) and the
issue templates in `.github/ISSUE_TEMPLATE/`.

Sukoon UI is built by upgrading `material_ui 1.14.0` (BSD-style license; see
[LICENSE](LICENSE), [LICENSE-MATERIAL_UI](LICENSE-MATERIAL_UI),
[UPSTREAM.md](UPSTREAM.md), [MODIFICATIONS.md](MODIFICATIONS.md)) and
integrates `liquid_glass_widgets 1.33.0` (MIT; see
[LICENSE-LIQUID_GLASS_WIDGETS](LICENSE-LIQUID_GLASS_WIDGETS)) and
`lottie 3.8.2` (MIT). Fonts are SIL OFL 1.1. The bundled Lottie animations and
UI sounds are original works created for Sukoon UI. Keep all copyright and
license notices when redistributing. This project is not affiliated with or
endorsed by Google or Apple.

<div align="center">

**🌿 Sukoon UI — هدوءٌ يُرى، ويُلمَس.**

</div>


## الجديد في v6.1.0 💳 — المحفظة الرائدة Wallet Flagship

![محفظة سكون — زيتوني ليلي](docs/assets/41-wallet-dark.png)

- **ثيم زيتوني ليلي** `SukoonPreset.onyxOlive`: فحم زيتوني داكن
  بروح فينتك فاخرة مع لوحة فاتحة كاملة — الـ presets الآن **عشرة**
- **شاشة محفظة كاملة** `SukoonWalletScreen`: هيدر ببطاقة ذات خامة
  مرسومة وحساب مقنّع وزر عين، ورصيد بعدّ متحرك ومبدّل عملات
  (USD/EGP/SAR/EUR) وشريحة ٢٤ ساعة وتفصيل دونات
- **إجراءات وتدفقات**: إضافة/إرسال (لوحة أرقام مخصصة ورسوم
  وتأكيد بالوجه)/دعوة/تحويل بقلبة، وبطاقتا كسب ومكافآت
  (قصاصات + صوت عملة + جزيرة)
- **أصول ومعاملات**: `SukoonAssetTile`/`SukoonAssetSheet` برسم
  كبير وشراء/بيع، وخط معاملات زمني ببحث وفلترة
- **جزيرة وخصوصية**: `SukoonWalletIsland` (تنبيه سعر/نشاط تحويل
  حي/مكافآت)، `SukoonPrivacyBlur`، `SukoonAutoTheme`، وتنسيق
  أموال بأرقام عربية/إنجليزية
- تبويب «المحفظة» في التطبيق التجريبي ولقطات 41–46

> كل بيانات المحفظة **محاكاة للعرض** — لا أموال حقيقية ولا APIs
> مالية. التفاصيل في [docs/WALLET.md](docs/WALLET.md).

### 🤖 سكون AI — محادثة ذكاء اصطناعي بسطر واحد

![سكون AI — ترحيب هادئ](docs/assets/47-ai-greeting-light.png)

- **تطبيق كامل بسطر واحد**: `SukoonAIChatApp(userName: 'سارة')`
  أو `SukoonWalletApp()` — تصميم بمستوى الشركات العالمية تلقائيًا،
  حتى لو كنت مبتدئًا تمامًا في التصميم
- **شاشة محادثة رائدة** `SukoonAIChatScreen`: ترحيب هادئ متحرك،
  اقتراحات، مؤلّف رسائل بأوضاع (بحث/تفكير بعمق/صوت)، منتقي
  نماذج، بثّ كتابي، مؤشر تفكير بذرة، كتل كود، درج سجل، إعدادات
- **أسلوبان**: Calm Light الهادئ الفاتح وWarm Dark الدافئ الداكن
- **حماية للمبتدئين**: `SukoonPage`/`SukoonSection`/`SukoonStack`
  بمسافات مضبوطة، و`SukoonGuard` ينبّه لضعف التباين في وضع التطوير،
  ومعرض قوالب `SukoonTemplateGallery`
- دليل عربي: [docs/BEGINNER.md](docs/BEGINNER.md) — «صمّم زي
  الشركات العالمية في ٣ خطوات»

> ردود الذكاء الاصطناعي **محاكاة للعرض** — اربط خدمتك عبر `onSend`.

## الجديد في v6.0.0 ✨

- **٣ ثيمات جديدة** (أورورا، لؤلؤي، منتصف الليل) فوق الستة، مع نظام
  تدرّجات وأربع خامات: مطفي، زجاج مصنفر، لؤلؤي، لامع
- **٤٢ أيقونة بذرة أصلية** مرسومة خصيصًا لهوية سكون
- **حزمة الارتقاء**: ويدجت شاشة رئيسية بمكدس وشبكة تحرير مهتزة،
  وضع انتظار، مركز تحكم، شاشة قفل، دفع بتأكيد بالوجه ومحفظة
  بطاقات، كاميرا، كلمات كاريوكي وبودكاست ومذكرات صوتية
- **رادار وبوصلة وميزان، منشئ اختصارات، لوحات وقت شاشة وبطارية
  وتركيز ومكتبة تطبيقات، وملاحظات وبريد وملفات وترجمة وخرائط**
- **الجزيرة ٣**: بث، نقطة اتصال، VPN، استقبال مشاركة، تشغيل
  سيارة، حلقات تمرين حية

التفاصيل في [docs/V6.md](docs/V6.md) و[docs/ELEVATION.md](docs/ELEVATION.md).

## الجديد في v5.0.0 🚀

- **إصلاح كراش الإطلاق**: الـ APK التجريبي الآن يتضمن تبعيات AndroidX
  الكاملة (coroutines/lifecycle/…) مع فحص dex آلي قبل كل إصدار
- **ذكاء تكيّفي**: إيقاع اليوم (ألوان تتبع الوقت)، وعي البطارية،
  وضع اليد الواحدة، لمس دقيق، إجراءات تتعلم منك محليًا
- **تصدير لكل المنصات**: Figma Tokens وCSS وCompose وSwiftUI وReact Native
- **نماذج من مخطط**: نموذج متعدد الخطوات من تعريف واحد بتحقق عربي
- **خلفيات شيدر حيّة**: شفق حريري، معدن سائل، تدرّج حُبيبي، كوكبة البذور
- **حزم جديدة**: تحفيز وعادات وتركيز، كانبان، جدول قابل للفرز، توقيع،
  موجة صوتية، بانر عدم اتصال
- **لمسات وصوت**: أنماط اهتزاز مسماة + أصوات أصلية جديدة + ملحّن تسلسل
- **مولّد شاشات**: `dart run tool/sukoon_gen.dart login`

التفاصيل الكاملة في [docs/V5.md](docs/V5.md).

## الجديد في v4.0.0 🚀

- **استوديو سكون**: صمّم ثيمك حيًّا وانسخ الكود — `SukoonStudio()`
- **رسوم بيانية** متحركة أصلية + حلقات نشاط وعدّادات
- **حزم تطبيقات جاهزة**: ترحيب، اشتراك، PIN، قصص، محادثة، متجر، بنك، منزل ذكي، طقس
- **جزيرة منقسمة** لنشاطين معًا + حالات جديدة وبطاقة نشاط مباشر
- **حركة وفيزياء**: بطاقة ثلاثية الأبعاد، كومة بطاقات، بارالاكس
- تقويم عربي، قرص وقت، سلايدر نطاق، معرض صور، لوحة ألوان

التفاصيل الكاملة في [docs/V4.md](docs/V4.md).

## v13 — هوية لا تُشبه أحدًا 🌿

هوية بصرية مميزة لا تُخطأ: بتلة غير متماثلة، حجر حي، بذرة ذهبية
عاملة في كل عنصر (`SukoonSigButton/Toggle/Slider/Dock/Card/Input`).
انظر `docs/IDENTITY_V2.md` و`docs/V13.md`. Lottie موسّع بـ12
أنيميشن أصلية ومحرّر (`docs/LOTTIE.md`)، سلاسة `SukoonSmooth`
(`docs/PERFORMANCE.md`)، وحزم جديدة: motion_plus، ml،
backend_plus، maps_plus. الاستخدام: `ref: v73.0.0`.

## v70 — Composition / تنسيق بلا سلوب

`SukoonHeroApp(...)`: عالم لوني واحد، مشهد بطل بخط سير، سؤال بشري، حقل واحد، زر أساسي واحد، صف ثقة بشعارات حقيقية. التفاصيل docs/COMPOSITION.md ومهارة skills/sukoon-composition/SKILL.md — ref: v73.0.0

## v71 — Hero Flow / تدفّق كامل بلا سلوب

`SukoonHeroSceneV2` متحرّك (قوس، بذرة مسافرة، بارالاكس، جزيرة حالة) +
`SukoonHeroFlow`: رئيسية ← تفاصيل دفترية ← تأكيد ← جزيرة نجاح، مع حالات
تحميل/فراغ/خطأ/غير متصل وتطبيقات شحن/مال/صحة/سفر بسطر واحد، وحوار
`SukoonLogoSheetDialogV2` وتدقيق `SukoonCompositionAuditV2`. ابدأ من
`templates/hero_flow_app.dart`. التفاصيل docs/V71.md وdocs/COMPOSITION.md
ومهارة skills/sukoon-composition/SKILL.md — ref: v73.0.0


## Design intelligence (v71) — read the pattern library first

Before designing any screen: `skills/sukoon-patterns/SKILL.md` +
`skills/sukoon-patterns/references/` per app type (finance, music,
agent, tracking, dialog, wallet). 90/9/1 color law, locked rhythm,
decision trees, mandatory screenshot critique (redesign > 5/30),
build from intelligence primitives (`SukoonRhythmScaffold`,
`SukoonAccentGuard`, shelves/dock/tool tree), and gate with
`python3 tool/slop_code_checker.py <dart files>`.
