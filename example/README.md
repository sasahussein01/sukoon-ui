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

# Sukoon UI — Example / Demo App

The full Arabic RTL showcase of Sukoon UI v6.2: every component, kit, and
flagship surface in one app. If you are an AI agent, this is the best
real-usage reference after [../AI_AGENT_GUIDE.md](../AI_AGENT_GUIDE.md) —
grep it for any class to see it used in context.

## Run it

```bash
cd example
flutter pub get
flutter run            # on a device/emulator
flutter build apk --release
```

The example depends on the library by path (`sukoon_ui: path: ../`), so
local library changes show up immediately. Version: `6.2.0+8`.

## App structure

`SukoonDemoApp` (`lib/main.dart`) holds the preset + theme mode in state
above `SukoonApp(island: true)` and switches six tabs with a
`SukoonGlassNavBar` over an `IndexedStack`:

| Tab | Screen | Source |
|---|---|---|
| الرئيسية (Home) | `HomeScreen` | `lib/main.dart` |
| المحفظة (Wallet) | `WalletFlagshipTab` | `lib/v61_screens.dart` |
| سكون AI | `AIChatTab` | `lib/v61_screens.dart` |
| العناصر (Components) | `ComponentsScreen` | `lib/main.dart` |
| الإشعارات (Notifications) | `NotificationsScreen` | `lib/v62_screens.dart` |
| حسابي (Profile/Settings) | `ProfileScreen` | `lib/main.dart` |

Deeper galleries (studio, charts, kits, elevation pack, v6.2 pack,
template gallery) are pushed as routes from the home/components/profile
screens.

## File by file (`lib/`)

### `main.dart` (2190 lines)

Entry point and core showcase. `main()` → `SukoonDemoApp` (stateful
shell: preset, `ThemeMode`, tab index; `SukoonApp` + `SukoonGlassNavBar`
+ `IndexedStack`). Shared private pieces (`_Page`, `_Header`,
`_SectionTitle`, `_SeedArt`, `_Avatar`). Screens: `HomeScreen`
(hero, widget stack, quick actions, bloom-in entrances),
`ComponentsScreen` (the component gallery: buttons, toggles, sliders,
slide-to-confirm, inputs, feedback…), `MusicScreen`, `ChatScreen`,
`ProfileScreen` (preset picker + dark toggle wired to the shell state),
`WalletCard` / `WalletScreen` (earlier wallet composition),
`LoginScreen`, `IslandScreen` (island presets playground).
Imports `v4_screens.dart`, `v6_screens.dart`, `v61_screens.dart`,
`v62_screens.dart`.

### `v4_screens.dart` (953 lines)

v4 flagship galleries. Shared `V4Page` / `V4Header` / `V4Card`
(petal-border card). `StudioScreen` (`SukoonStudio`), `ChartsScreen`
(line/bar/donut/gauge/activity rings/animated counter), `KitsHubScreen`
(hub + live-activity/split-island demos), and one page per kit:
`OnboardingKitPage`, `PaywallKitPage`, `PinKitPage`, `StoryKitPage`,
`ChatKitPage`, `ShopKitPage`, `BankingKitPage`, `SmartHomeKitPage`,
`WeatherKitPage`, `CalendarKitPage`, `MotionKitPage`, plus
`CatalogScreen` (searchable component catalog).

### `v5_screens.dart` (604 lines)

v5 galleries. `AdaptiveScreen` (`SukoonAdaptiveController`,
circadian, learned quick actions), `FormsScreen` (`SukoonSchemaForm`
from a declared `SukoonFormSchema`), `ShadersScreen`
(`SukoonShaderBackground` kinds), `GamificationScreen` (XP/level/
streak/habits/achievements/signature), `KitsV5Screen` (focus timer,
kanban, table, drawing, offline banner…). Imports `v4_screens.dart`
for the shared page chrome. Note: as of v6.2 this file is **not wired
into the demo navigation** (nothing imports it) — treat it as reference
usage for the v5 APIs, and wire it in if you want those galleries live.

### `v6_screens.dart` (443 lines)

v6 visual-flagship + elevation pack. `ElevationScreen` hub with tiles
into private demos: `_WidgetsDemo` (`SukoonWidgetStack`/`SukoonWidgetGrid`
of home widgets), `_StandByDemo` (`SukoonStandBy`), `_LockDemo`
(`SukoonLockScreen` + `SukoonIslandClock`), `_PayDemo`
(`SukoonPaySheet` + `SukoonPassStack`), `_AudioDemo`
(`SukoonLyricsView`, `SukoonPodcastPlayer`, `SukoonVoiceMemoRecorder`),
`_RadarDemo` (`SukoonRadarKit`, `SukoonCompassKit`, `SukoonLevelKit`),
plus control center and camera entries. Uses `SukoonMaterialCard` +
`SukoonIconContainer` + `SukoonIcon` hub tiles.

### `v61_screens.dart` (47 lines)

v6.1 flagship tabs, deliberately thin: `WalletFlagshipTab`
(`SukoonWalletScreen` forced into onyx-olive dark for the money shot),
`AIChatTab` (`SukoonAIChatScreen`), `TemplatesTab`
(`SukoonTemplateGallery` with an `onPick` callback).

### `v62_screens.dart` (385 lines)

v6.2 showcase. `NotificationsScreen`: a `SukoonNotifyCenter` seeded
with sample `SukoonNotification`s, send buttons per channel
(island/banner/toast), quiet-hours toggle (`SukoonQuietHours`), and the
`SukoonNotificationCenter` list. `V62PackScreen`: the v6.2 pack in one
scrolling page — `SukoonPullToRefresh`, `SukoonSlideToConfirm` (with
controller), `SukoonSmartSearch`, `SukoonFilterSortBar` +
`SukoonSortOption`, `SukoonEmojiRating`, `SukoonProgressSteps`,
`SukoonPresenceAvatar`, `SukoonAnimatedCheck`, `SukoonCopyButton`,
`SukoonWizard` + `SukoonWizardStep`, states and detent sheet.

## Android host (`android/`)

Standard Flutter Android project (AGP 9.3.1, Kotlin 2.4.20) with one
important file:

- `android/app/src/main/java/com/sukoon/sukoon_demo/MainActivity.java` —
  reference implementation of the two optional Sukoon platform channels:
  `sukoon_ui/sounds` (`play` → SoundPool playback of the bundled WAVs)
  and `sukoon_ui/battery` (`getLevel` → `BatteryManager` capacity).
  Copy this pattern into your own app to enable UI sounds and battery
  awareness; without it both are silent no-ops. See
  [../docs/EFFECTS_AND_SOUND.md](../docs/EFFECTS_AND_SOUND.md) and
  [../AI_AGENT_GUIDE.md](../AI_AGENT_GUIDE.md) §10.

No manual coroutines/lifecycle declarations are needed — Gradle brings
them transitively through the Flutter embedding. Manual-packaging
pitfalls (missing coroutines crash, `resources.arsc` stored+aligned)
are documented in [BUILD_NOTES.md](BUILD_NOTES.md) and
[../BUILD_NOTES.md](../BUILD_NOTES.md); they do not affect normal
Gradle builds.

## Notes

- All wallet/AI/camera/pay data in the demo is **simulated**.
- Screenshots in the repo README/docs are golden renders of these actual
  screens, not emulator captures; the distributed demo APK is
  debug-signed and arm64-only.
- Starter apps for your own project live in [../templates/](../templates/)
  (AI chat, wallet, shop) — single files you can copy to `lib/main.dart`.
