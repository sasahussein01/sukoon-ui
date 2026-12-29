# البدء مع Sukoon UI — Getting Started

دليل عملي من الصفر إلى أول شاشة بهوية «سكون» في دقائق.

## المتطلبات

- Flutter على قناة **stable** (ومعه Dart).
- تطبيق Flutter قائم أو جديد (`flutter create my_app`).
- تعمل المكتبة على أندرويد وiOS والويب والديسكتوب؛ صُممت أولًا لتجربة أندرويد
  مع دعم عربي/RTL كامل.

## ١) التثبيت

أضف المكتبة إلى `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v73.0.1   # اختياري: ثبّت على إصدار محدد
```

أو من مسار محلي أثناء التطوير على المكتبة نفسها:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v3
```

ثم:

```bash
flutter pub get
```

> النشر على pub.dev مخطط له؛ حتى ذلك الحين التثبيت عبر Git هو الطريق الرسمي.

## ٢) أول تطبيق — `SukoonApp`

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: SukoonPreset.sukoon,
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      island: true,               // تفعيل جزيرة سكون العائمة
      home: const HomeScreen(),
    );
  }
}
```

ماذا يفعل `SukoonApp` نيابة عنك؟

| الإعداد | النتيجة |
|---|---|
| `preset` | ثيم فاتح وداكن كاملان من أحد الـ presets الستة |
| `themeMode` | فاتح / داكن / حسب نظام الجهاز |
| `locale` | لغة التطبيق واتجاهه (RTL للعربية تلقائيًا) |
| `island: true` | تركيب مضيف «جزيرة سكون» فوق المحتوى (راجع [ISLAND.md](ISLAND.md)) |
| — | مفوّضات الترجمة (localization delegates) جاهزة |

> **استيراد واحد فقط:** `package:sukoon_ui/sukoon_ui.dart` يصدّر كل ويدجت
> Material 3 إضافة إلى مكوّنات سكون. لا تستورد `material.dart` بجانبه حتى لا
> تتعارض الأسماء.

## ٣) أول شاشة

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
          Text('أهلًا بك 🌿', style: context.textTheme.headlineMedium),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            'هذه شاشة عادية تمامًا — لكن كل عنصر فيها يرتدي هوية سكون.',
            style: context.textTheme.bodyLarge,
          ),
          const SizedBox(height: SukoonSpacing.lg),
          FilledButton(
            onPressed: () => SukoonToast.show(context, message: 'تم بنجاح'),
            child: const Text('جرّبني'),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonGlassCard(
            child: ListTile(
              leading: const SukoonAvatar(name: 'سارة'),
              title: const Text('بطاقة زجاجية'),
              subtitle: const Text('ضبابية حقيقية ولمعة حافة'),
              trailing: const Icon(Icons.chevron_left_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
```

## ٤) الإعداد اليدوي (بدون `SukoonApp`)

إن كنت تحتاج تحكمًا كاملًا في `MaterialApp` (راوتر خاص، إعدادات متقدمة…):

```dart
MaterialApp(
  title: 'تطبيقي',
  theme: SukoonTheme.light(preset: SukoonPreset.ocean),
  darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean),
  themeMode: ThemeMode.system,
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) => SukoonIslandHost(child: child!),
  home: const HomeScreen(),
)
```

ولثيم من لون علامتك التجارية:

```dart
theme: SukoonTheme.fromSeed(
  seedColor: const Color(0xFF7A4FA3),
  brightness: Brightness.light,
),
darkTheme: SukoonTheme.fromSeed(
  seedColor: const Color(0xFF7A4FA3),
  brightness: Brightness.dark,
),
```

## ٥) تبديل الثيم والوضع الليلي أثناء التشغيل

احتفظ بالحالة في أعلى تطبيقك ومرّرها إلى `SukoonApp`:

```dart
class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  SukoonPreset _preset = SukoonPreset.sukoon;
  ThemeMode _mode = ThemeMode.system;
  Locale _locale = const Locale('ar');

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: _preset,
      themeMode: _mode,
      locale: _locale,
      island: true,
      home: SettingsScreen(
        preset: _preset,
        onPresetChanged: (p) => setState(() => _preset = p),
        onModeChanged: (m) => setState(() => _mode = m),
        onLocaleChanged: (l) => setState(() => _locale = l),
      ),
    );
  }
}
```

وفي شاشة الإعدادات:

```dart
SukoonPresetPicker(
  value: preset,
  onChanged: onPresetChanged,
)
```

## ٦) اختصارات مفيدة على `context`

```dart
context.colors        // ColorScheme الحالي (اختصار Theme.of(context).colorScheme)
context.textTheme     // أنماط النصوص
context.isDark        // true في الوضع الليلي
context.isTablet      // عرض متوسط (600–1024)
context.isDesktop     // عرض واسع (> 1024)
```

## الخطوات التالية

- كتالوج المكوّنات كاملًا: [COMPONENTS.md](COMPONENTS.md)
- الثيمات والرموز والخطوط: [THEMING.md](THEMING.md)
- جزيرة سكون: [ISLAND.md](ISLAND.md)
- شاشات جاهزة للنسخ: [RECIPES.md](RECIPES.md)
- نقل تطبيق Material قائم: [MIGRATION_FROM_MATERIAL.md](MIGRATION_FROM_MATERIAL.md)
