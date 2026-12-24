# خلفيات حيّة — Shader Backgrounds

أربع خلفيات GLSL أصلية تتنفس بهدوء خلف محتواك:

| النوع | الاسم |
|---|---|
| `SukoonShaderKind.auroraSilk` | شفق حريري |
| `SukoonShaderKind.liquidMetal` | معدن سائل |
| `SukoonShaderKind.grainGradient` | تدرّج حُبيبي |
| `SukoonShaderKind.seedConstellation` | كوكبة البذور |

```dart
SukoonShaderBackground(
  kind: SukoonShaderKind.auroraSilk,
  intensity: 1.0,          // قوة التأثير
  speed: 1.0,              // سرعة التنفس
  effectIntensity: controller.effectIntensity, // من وعي البطارية
  child: ...,
)
```

- الألوان تُشتق من ثيمك تلقائيًا (يمكن تجاوزها بـ `colors`).
- **سقوط آمن:** عند تقليل الحركة، أو `effectIntensity < 0.35`
  (بطارية منخفضة)، أو فشل تحميل الشيدر، تتحول الخلفية إلى تدرّج
  ثابت هادئ بنفس الألوان — لا شاشة سوداء أبدًا.
- الشيدرات مسجلة في pubspec وتعمل من الحزمة مباشرة.
