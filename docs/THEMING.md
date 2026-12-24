# الثيمات والتخصيص — Theming

نظام ألوان «سكون» مبني على فكرة **البذرة**: لون واحد صغير يولّد لوحة كاملة
متناسقة للوضعين الفاتح والداكن، فوق أسطح حجرية دافئة لا تتغير روحها.

## الـ Presets العشرة

```dart
enum SukoonPreset {
  sukoon, ocean, sunset, violet, rose, mono,
  aurora, pearl, midnight, onyxOlive,
}
```

| الـ preset | البذرة والروح | يناسب |
|---|---|---|
| `sukoon` | أخضر مريمية عميق كجوهرة + بذرة ذهبية على عاجي دافئ | الهوية الأساسية، تطبيقات هادئة فاخرة |
| `ocean` | أزرق-مخضرّ عميق | إنتاجية، صحة، سفر |
| `sunset` | مرجاني وكهرماني | اجتماعي، طعام، ترفيه دافئ |
| `violet` | بنفسجي ملكي | إبداع، موسيقى، تقنية |
| `rose` | وردي ناعم | جمال، تسوق، مجتمع |
| `mono` | غرافيت أحادي | أعمال، أدوات جادة، قراءة |
| `aurora` | أخضر مزرقّ متلألئ يذوب في بنفسجي | إبداع، موسيقى، تجارب ليلية |
| `pearl` | محايد دافئ مضيء + ذهب شامبين | فخامة هادئة، تحريري |
| `midnight` | كحلي ليلي عميق + ذهب منصهر | تطبيقات ليلية فاخرة |
| `onyxOlive` | **زيتوني ليلي**: فحم زيتوني داكن بروح فينتك + فاتح كامل | المحفظة الرائدة والمالية (v6.1) — انظر [WALLET.md](WALLET.md) |

كل preset لوحة **كاملة** للفاتح والداكن: أسطح، حاويات، نصوص، حدود، حالات
خطأ/نجاح، وألوان الزجاج والبذرة الذهبية مضبوطة لكل وضع على حدة — الوضع
الداكن ليس قلبًا آليًا.

```dart
SukoonApp(preset: SukoonPreset.ocean, home: const HomeScreen())

// أو يدويًا:
MaterialApp(
  theme: SukoonTheme.light(preset: SukoonPreset.ocean),
  darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean),
)
```

### التبديل الحيّ

```dart
SukoonPresetPicker(
  value: currentPreset,
  onChanged: (preset) => setState(() => currentPreset = preset),
)

SukoonColorSwatches(
  colors: const [Color(0xFF0E6B5C), Color(0xFF1D5FA8), Color(0xFFB8542E)],
  selected: brandColor,
  onSelected: (color) => setState(() => brandColor = color),
)
```

## ثيم من لون بذرة خاص

```dart
final light = SukoonTheme.fromSeed(
  seedColor: const Color(0xFF7A4FA3),
  brightness: Brightness.light,
);
final dark = SukoonTheme.fromSeed(
  seedColor: const Color(0xFF7A4FA3),
  brightness: Brightness.dark,
);
```

تحصل على لوحة Material 3 كاملة مولّدة من لونك، مع الحفاظ على بصمات سكون:
زوايا البتلة، الخطوط، حركة Seed Bloom، وأسطح الزجاج.

## رموز التصميم (Design Tokens)

استخدم الرموز بدل الأرقام والألوان المباشرة، ليعمل تصميمك مع كل preset
والوضعين معًا:

### `SukoonColors`
لوحة الهوية الأساسية (الأخضر الجوهري، البذرة الذهبية، العاجي، الحبر،
ومشتقاتها). للأسطح والنصوص داخل الويدجت فضّل `context.colors` لأنه يتبع
الـ preset والوضع الحاليين؛ و`SukoonColors` للهوية الثابتة (شعار، رسوم).

### `SukoonRadius` — زاوية البتلة
البصمة الشكلية لسكون: ثلاث زوايا واسعة وزاوية واحدة صغيرة
(`28 / 28 / 28 / 10`)، تنعكس تلقائيًا مع اتجاه RTL.

```dart
Container(
  decoration: BoxDecoration(
    color: context.colors.surfaceContainer,
    borderRadius: SukoonRadius.petal,
  ),
  child: /* ... */,
)

// أو كحدّ جاهز:
ShapeDecoration(shape: SukoonPetalBorder())
```

### `SukoonSpacing`
سلّم مسافات متناسق: `xs`، `sm`، `md`، `lg`، `xl` (وما فوقها للمساحات
الكبيرة). استخدمه للحشو والفواصل بدل أرقام عشوائية.

```dart
Padding(
  padding: const EdgeInsets.all(SukoonSpacing.lg),
  child: Column(
    children: [
      const Text('عنوان'),
      const SizedBox(height: SukoonSpacing.sm),
      const Text('نص توضيحي'),
    ],
  ),
)
```

### `SukoonMotion`
مدد ومنحنيات «إزهار البذرة» — راجع [MOTION.md](MOTION.md).

### `SukoonElevation`
ظلال ناعمة دافئة بدرجات متدرجة، بلا حواف قاسية. الزجاج والبطاقات تستخدمها
تلقائيًا؛ استخدمها عند بناء أسطح خاصة.

### `SukoonType`
سلّم الخطوط: **Inter** للنصوص اللاتينية والأرقام (مقاييس قريبة من خطوط
آيفون مع تتبّع مضبوط)، و**IBM Plex Sans Arabic** للعربية. الخطّان مضمّنان في
المكتبة برخصة OFL؛ خط Apple ‏SF Pro ملكية خاصة ولا يُوزَّع. داخل الويدجت
استخدم `context.textTheme` (`displayLarge` … `labelSmall`) بدل أحجام يدوية.

## اختصارات `context` ونقاط التحوّل

```dart
context.colors      // ColorScheme
context.textTheme   // TextTheme
context.isDark      // الوضع الليلي؟
context.isTablet    // 600 ≤ العرض < 1024
context.isDesktop   // العرض ≥ 1024
```

```dart
// SukoonBreakpoints
// compact  : العرض < 600    (هاتف)
// medium   : العرض < 1024   (تابلت)
// expanded : ما فوق ذلك     (ديسكتوب / شاشات واسعة)
```

`SukoonAdaptiveScaffold` يطبّق هذه النقاط تلقائيًا: شريط زجاجي سفلي على
الهاتف، وسكة تنقّل (Rail) على التابلت والديسكتوب.

## الوضع الليلي

```dart
SukoonApp(themeMode: ThemeMode.system)  // أو light / dark
```

اللوحة الداكنة مصممة بذاتها: أسطح حجرية عميقة، أخضر جوهرة مضيء بهدوء، بذرة
ذهبية مقروءة، وزجاج بلمعة حافة أوضح لينفصل عن الخلفية دون توهّج.

## التباين وإمكانية الوصول

أزواج النصوص الأساسية تحقق **WCAG AA**: الحبر على العاجي بنسبة تباين تقارب
**13:1**، والأبيض على الأخضر الجوهري الأساسي تقارب **6.5:1** (قيم تقريبية
للأزواج المُتحقق منها). عند بناء ثيم من لون بذرة خاص، تحقق من تباين لونك
الأساسي مع النص فوقه خصوصًا في الوضع الداكن.

## نصائح عملية

- لا تخلط ألوانًا يدوية مع `context.colors` في الشاشة نفسها؛ اختر مصدرًا
  واحدًا للحقيقة.
- جرّب كل شاشة جديدة في: فاتح + داكن، عربي RTL + إنجليزي LTR، وpreset
  مختلف واحد على الأقل.
- للهوية الثابتة عبر الثيمات (لون شعار مثلًا) استخدم `SukoonColors`،
  ولأي شيء آخر `context.colors`.
