# Sukoon UI v9 — المنصات / Platforms

منذ v9.0.0 أصبحت «سكون» عائلة متعددة المنصات بهوية واحدة: زوايا
«بتلة» `28/28/28/10` (الزاوية الصغيرة أسفل جهة البداية وتُعكس في
RTL)، نقطة البذرة الذهبية، أخضر مريمية وذهب، **10 هويات لونية**
(فاتح + داكن)، وحركة «إزهار البذرة» Seed Bloom، وعربي RTL أولًا.

**Flutter هي المنصة الرائدة** وتبقى في جذر المستودع كما هي تمامًا —
نفس تبعية git ونفس الاستيراد الواحد. الحزم الأخرى في `packages/`
وتشاركها الهوية والرموز، لكنها ليست نسخًا كاملة من كتالوج Flutter
(629 نوعًا + 14 موديولًا)؛ كل واحدة تحمل مكوّنات الأساس الموثقة
أدناه وفي README الخاص بها.

## المصفوفة

| المنصة | المسار | المكوّنات | مستوى التحقق | التثبيت |
|---|---|---|---|---|
| **Flutter** (رائدة) | جذر المستودع | Material 3 كاملة بهوية سكون + 629 نوع سكون + 14 موديول v7 + جزيرة/محفظة/AI | `flutter analyze` نظيف، اختبارات ويدجت، 65 لقطة golden، APK تجريبي موقّع debug (arm64) مفحوص dex/arsc | تبعية git `ref: v11.0.0` (أدناه) |
| **SwiftUI** | `packages/sukoon-swiftui` | Button/Style، Toggle، Slider، Card، Chip، SectionHeader، SettingsRow، TextField، SearchBar، OTPField، TabBar، Island، Sheet/Alert، Rating، ProgressRing/Bar، Avatar/Badge، Segmented، SeedLoader، PetalShape، الثيمات العشر | **مراجعة فقط** — لا مترجم Swift في بيئة البناء؛ لم يُبنَ ولم تُشغَّل اختباراته هنا | حزمة محلية SPM (أدناه) |
| **React Native** | `packages/sukoon-react-native` | Provider + Button، Toggle، Slider، Card، TextField، Chip، BottomNav، Island، Toast، Dialog، Sheet، Rating، ProgressBar/Ring، Avatar/Badge، Segmented، SearchBar، OtpInput، Stepper، SeedLoader، SectionHeader، SettingsRow | `tsc` بوضع strict ناجح + `dist/` مبني؛ بلا تبعيات أصلية (Animated فقط)؛ لم يُشغَّل على جهاز/محاكي هنا | `file:` من هذا المستودع (أدناه) |
| **Web** | `packages/sukoon-web` | CSS بلا إطار (`.sk-btn`، `.sk-card`، `.sk-toggle`، `.sk-slider`، `.sk-chip`، `.sk-input`، `.sk-bottom-nav`، `.sk-island`، `.sk-toast`، `.sk-dialog`، `.sk-rating`، `.sk-progress`، `.sk-avatar`، `.sk-segmented`…) + React: Provider، Button، Toggle، Slider، Chip، Segmented، Rating، Toast، Dialog، TextField، SearchBar، OtpInput، Card، Avatar، Progress، Island، BottomNav | `tsc --noEmit` ناجح + صفحة demo ثابتة في `demo/index.html` | CSS مباشرة أو npm عند النشر (أدناه) |
| **Tokens** | `packages/sukoon-tokens` | مصدر الحقيقة `tokens.json` → CSS + TypeScript + Swift + Kotlin + Dart (10 هويات × فاتح/داكن، مسافات، أنصاف أقطار بتلة، خطوط، حركة) | `check_consistency.py`: **2603 فحص** اتساق hex/هوية ناجح عبر الملفات الخمسة المولّدة | انسخ ملف `dist/` المناسب أو اربط CSS |
| **Jetpack Compose** | `packages/sukoon-compose` | ثيمات عشر فاتح/داكن + PetalShape + Seed Bloom + 22 مكوّنًا: Button، Toggle، Slider، Card، TextField، SearchBar، Chip، Segmented، OTP، Stepper، BottomNav، Island (قائمة أولويات)، Toast، Dialog، BottomSheet، Rating، Progress، Avatar/Badge، SectionHeader، SettingsTile، SeedLoader + مثال معرض كامل و@Preview | فحص صياغة kotlinc 2.0.21 (لا أخطاء syntax؛ كل الأخطاء مراجع AndroidX بلا تبعيات) + مراجعة كود — لم يُبنَ بـ Gradle هنا (تنزيل التبعيات محجوب) ولم يُشغَّل على جهاز بعد | موديول محلي / includeBuild (أدناه) |

## التثبيت لكل منصة

### Flutter (الرائدة)

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v11.0.0
```

```dart
import 'package:sukoon_ui/sukoon_ui.dart';
// SukoonApp(island: true, preset: SukoonPreset.sukoon,
//           locale: Locale('ar'), home: HomeScreen())
```

### SwiftUI (iOS 17+ / macOS 14+)

SPM لا يشير إلى مجلد فرعي داخل مستودع git مباشرة، فاستخدم حزمة
محلية: استنسخ المستودع ثم في Xcode اختر
*File → Add Package Dependencies → Add Local…* وحدّد
`packages/sukoon-swiftui`، أو في `Package.swift`:

```swift
dependencies: [
    .package(path: "../sukoon-ui/packages/sukoon-swiftui"),
],
targets: [
    .target(name: "MyApp", dependencies: ["SukoonUI"]),
]
```

```swift
import SukoonUI
// ContentView().sukoonTheme(.sukoon).sukoonIsland(island)
```

### React Native / Expo

```bash
npm install file:../path/to/sukoon-ui/packages/sukoon-react-native
```

> التثبيت من GitHub مباشرة لا يعمل لمجلد فرعي في monorepo — npm
> يثبّت جذر المستودع. استخدم مسار `file:` أو workspace، أو انشر
> الحزمة على npm (`@sukoon/ui-react-native`؛ لم تُنشر بعد).

```tsx
import { SukoonProvider, Button } from '@sukoon/ui-react-native';
// <SukoonProvider preset="sukoon" colorScheme="system">…</SukoonProvider>
```

### Web (CSS + React)

```html
<link rel="stylesheet" href="packages/sukoon-web/src/sukoon.css">
<html lang="ar" dir="rtl" data-sukoon-preset="sukoon">
<body class="sk-root">
  <button class="sk-btn sk-btn--primary">ابدأ الآن</button>
</body>
```

أو React: `npm install @sukoon/ui-web react` (عند نشرها على npm؛
حاليًا من هذا المستودع) ثم `import '@sukoon/ui-web/css'` و
`<SukoonProvider preset="sukoon" dir="rtl">`.

### Tokens

```html
<link rel="stylesheet" href="packages/sukoon-tokens/dist/sukoon-tokens.css">
<html data-sukoon-preset="ocean" dir="rtl" lang="ar">
```

```sh
cd packages/sukoon-tokens
python3 generate.py            # يعيد توليد dist/ من tokens.json
python3 check_consistency.py   # يجب أن يطبع OK (2603 فحص)
```

لـ Kotlin/Swift/Dart/TypeScript انسخ الملف المناسب من `dist/`
(`SukoonTokens.kt` / `SukoonTokens.swift` / `tokens.dart` /
`tokens.ts`) إلى مشروعك. لا تحرّر `dist/` يدويًا أبدًا.

### Jetpack Compose (أندرويد أصلي)

الحزمة في `packages/sukoon-compose` (موديول `:sukoon-ui`،
namespace `com.sukoon.ui`، minSdk 24). غير منشورة على Maven/JitPack
بعد؛ استخدمها بموديول محلي أو includeBuild:

```kotlin
// settings.gradle.kts
includeBuild("path/to/sukoon-ui/packages/sukoon-compose")
// app/build.gradle.kts
dependencies { implementation("com.sukoon:sukoon-ui:8.0.0") }
```

أو انسخ مجلد `sukoon-ui/` إلى مشروعك مع `include(":sukoon-ui")`
و`implementation(project(":sukoon-ui"))`. البدء السريع وقائمة
المكوّنات وملاحظات RTL في `packages/sukoon-compose/README.md`،
ومثال معرض كامل في `packages/sukoon-compose/example/`.

## حدود صريحة

- الكتالوج الكامل (629 نوعًا، الموديولات، الجزيرة، المحفظة، AI)
  خاص بـ Flutter؛ الحزم الأخرى مكوّنات أساس بنفس الهوية.
- SwiftUI مراجعة كود فقط في هذه البيئة (لا Swift toolchain) —
  يحتاج بناءً في Xcode قبل أي ادعاء تشغيل.
- React Native وWeb مُتحقق منهما بفحص الأنواع (`tsc`) فقط هنا،
  لا بتشغيل على جهاز أو متصفح حقيقي ضمن هذا الإصدار.
- أسماء npm (`@sukoon/ui-web`، `@sukoon/ui-react-native`) معلنة في
  `package.json` لكن الحزم **غير منشورة** بعد؛ التثبيت من المستودع.
- APK الديمو debug-signed وarm64 فقط، واللقطات golden renders
  لشاشات التطبيق الفعلية لا لقطات جهاز.


## v11 — تماثل الويب الفاخر
`packages/sukoon-web` بتماثل بصري مع قلب Flutter (266 صنف CSS،
مكونات React للتنقّل/الإدخال/الطبقات/البيانات/الرسوم/الوكيل/المحفظة/
لوحة الأوامر/الإيموجي) و6 قوالب مواقع في `templates/web/`.
جدول التماثل الكامل في `packages/sukoon-web/README.md`.
