# تصدير الاستوديو لكل المنصات

صمّم ثيمك مرة في `SukoonStudio`، ثم صدّره لأي منصة:

```dart
final config = SukoonStudioConfig(preset: SukoonPreset.sukoon);

config.toDartCode();        // Flutter (من v4)
config.toFigmaTokensJson(); // W3C Design Tokens ($type/$value)
config.toCssVariables();    // متغيرات CSS للويب
config.toComposeKotlin();   // Jetpack Compose
config.toSwiftUI();         // SwiftUI
config.toReactNativeTs();   // React Native TypeScript
```

كل مخرج يتضمن 28 لونًا (كل أدوار ColorScheme + الخلفية + البذرة)،
أنصاف الأقطار البتلية مضروبة في `radiusScale`، ومقاييس الخط والحركة
والزجاج. المخرجات حتمية (نفس الإعداد = نفس النص) ومناسبة للحفظ في Git
ومقارنة الفروق. سكون يصبح مصدر رموز التصميم الوحيد لكل منتجاتك.
