# الهجرة من Material إلى Sukoon UI

عندك تطبيق Flutter قائم على Material 3؟ الانتقال إلى «سكون» مصمم ليكون
تدريجيًا وآمنًا: المكتبة تطوير لسورس Material 3 نفسه، فويدجت Material
وواجهاتها تبقى كما هي — ما يتغير هو الهوية: الألوان، الخطوط، زوايا البتلة،
وحركة Seed Bloom.

## الخطوة ١: أضف التبعية

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v73.0.1
```

```bash
flutter pub get
```

## الخطوة ٢: بدّل الاستيراد

في كل ملف يستورد Material:

```dart
// قبل
import 'package:flutter/material.dart';

// بعد
import 'package:sukoon_ui/sukoon_ui.dart';
```

`package:sukoon_ui/sukoon_ui.dart` يصدّر ويدجت Material 3 كاملة إضافة إلى
مكوّنات سكون، فلا حاجة للاستيرادين معًا (بل تجنّبهما حتى لا تتعارض الأسماء).

> تلميح: بحث واستبدال على مستوى المشروع يكفي غالبًا:
> `package:flutter/material.dart` ← `package:sukoon_ui/sukoon_ui.dart`.
> أبقِ `package:flutter/services.dart` و`widgets.dart` و`foundation.dart`
> كما هي إن كنت تستوردها مباشرة.

## الخطوة ٣: بدّل الثيم

**الأسهل — `SukoonApp` بدل `MaterialApp`:**

```dart
// قبل
MaterialApp(
  title: 'تطبيقي',
  theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
  home: const HomeScreen(),
)

// بعد
SukoonApp(
  title: 'تطبيقي',
  preset: SukoonPreset.sukoon,
  themeMode: ThemeMode.system,
  locale: const Locale('ar'),
  island: true,
  home: const HomeScreen(),
)
```

**أو أبقِ `MaterialApp` وبدّل الثيم فقط:**

```dart
MaterialApp(
  title: 'تطبيقي',
  theme: SukoonTheme.light(preset: SukoonPreset.sukoon),
  darkTheme: SukoonTheme.dark(preset: SukoonPreset.sukoon),
  themeMode: ThemeMode.system,
  home: const HomeScreen(),
)
```

**عندك لون علامة تجارية؟** حافظ عليه كبذرة:

```dart
theme: SukoonTheme.fromSeed(
  seedColor: brandColor,           // لونك الحالي
  brightness: Brightness.light,
),
darkTheme: SukoonTheme.fromSeed(
  seedColor: brandColor,
  brightness: Brightness.dark,
),
```

## الخطوة ٤: راجع التخصيصات اليدوية

- **ألوان مكتوبة يدويًا** (`Colors.teal`، `Color(0xFF...)` داخل الويدجت):
  استبدلها تدريجيًا بـ `context.colors` لتعمل مع كل preset والوضع الليلي.
- **`ThemeData` مخصص عميق** (تعديلات على `cardTheme`، `inputDecorationTheme`
  …): أغلبها سيعمل فوق ثيم سكون إن طبّقته بـ `copyWith`، لكن راجع النتيجة
  بصريًا — زوايا البتلة والخطوط قد تتعارض مع تخصيصات قديمة.
- **خطوط خاصة بك**: سكون تضمّن Inter وIBM Plex Sans Arabic. إن كان لديك خط
  علامة تجارية، طبّقه عبر `copyWith` على `textTheme` بعد بناء ثيم سكون.
- **`useMaterial3`**: لم يعد ذا معنى — سكون Material 3 أصلًا.

## الخطوة ٥: ارتقِ بالمكوّنات تدريجيًا (اختياري)

بعد أن يعمل التطبيق بهوية سكون، استبدل على مهل:

| عندك الآن | ارتقِ إلى |
|---|---|
| `NavigationBar` سفلي | `SukoonGlassNavBar` أو `SukoonAdaptiveScaffold` |
| `SnackBar` للتنبيهات | `SukoonToast.show` أو `SukoonIsland.success/error` |
| `showDialog` تأكيد | `SukoonDialogs.confirm` أو `SukoonAlert` |
| `showModalBottomSheet` | `SukoonSheets.show` / `SukoonActionSheet` |
| قوائم إعدادات يدوية | `SukoonGroupedList` + `SukoonToggleTile`/`SukoonSliderTile` |
| `CircularProgressIndicator` | `SukoonSeedLoader` / `SukoonLoadingAnimation` |
| حالة فارغة نصية | `SukoonEmptyState` / `SukoonEmptyAnimation` |
| `RefreshIndicator` | `SukoonPullRefresh` |
| بحث يدوي | `SukoonSearchField` (مع زر إلغاء) |

## قائمة تحقق بعد الهجرة

- [ ] التطبيق يُبنى دون أخطاء (`flutter analyze`)
- [ ] الوضع الفاتح والداكن سليمان في كل شاشة رئيسية
- [ ] العربية RTL والإنجليزية LTR سليمتان (خصوصًا الأيقونات الاتجاهية)
- [ ] النصوص الطويلة لا تنكسر مع الخطوط الجديدة
- [ ] تقليل الحركة مفعّلًا: التجربة كاملة وهادئة
- [ ] لا ألوان يدوية متبقية تكسر الوضع الليلي

## أسئلة شائعة

**هل ستتكسر واجهات Material التي أستخدمها؟**
لا — الهدف الأساسي أن تبقى ويدجت Material 3 بواجهاتها الأصلية. أي استثناء
يُوثَّق في [CHANGELOG.md](../CHANGELOG.md).

**هل أستطيع الهجرة جزئيًا؟**
نعم. ابدأ بالثيم والاستيراد فقط، وارتقِ بالمكوّنات شاشةً شاشة. لا شيء يفرض
استخدام كل مكوّنات سكون دفعة واحدة.

**ماذا عن حزم تعتمد على `material.dart` داخليًا؟**
تعمل كما هي؛ ويدجتها سترث ثيم سكون من `Theme` المحيط بها كالمعتاد.
