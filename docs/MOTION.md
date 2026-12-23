# الحركة — Seed Bloom Motion

## الفلسفة: إزهار البذرة

كل حركة في «سكون» تتبع إيقاع كائن حيّ صغير:

1. **الانكماش (Anticipation)** — تراجع قصير جدًا نحو نقطة البذرة، كأن العنصر
   يأخذ نفَسًا.
2. **التفتّح (Bloom)** — انفتاح واثق نحو الحجم أو المكان النهائي.
3. **الاستقرار (Settle)** — هدوء سريع بلا ارتداد مبالغ فيه ولا اهتزاز.

النتيجة واجهة تشعر أنها «حية» لكنها لا تصرخ. لا قفزات مطاطية صاخبة، ولا
حركات خطية ميتة.

## الرموز: `SukoonMotion`

```dart
SukoonMotion.fast      // لمسات صغيرة: ضغط، تبديل حالة
SukoonMotion.standard  // معظم الانتقالات اليومية
SukoonMotion.slow      // دخول شاشات وعناصر كبيرة
SukoonMotion.bloom     // منحنى الإزهار الأساسي
SukoonMotion.settle    // منحنى الاستقرار الهادئ
```

استخدمها في حركاتك الخاصة لتبقى متناسقة مع المكتبة:

```dart
AnimatedContainer(
  duration: SukoonMotion.standard,
  curve: SukoonMotion.bloom,
  width: expanded ? 240 : 120,
  child: /* ... */,
)
```

## أين ترى Seed Bloom؟

- **الضغط**: `SukoonPressable` ينكمش نحو البذرة مع اهتزاز لمسي خفيف
  (haptics)، ويدعم الانجذاب المغناطيسي `magnetic: true`.
- **الدخول**: `SukoonBloomIn` يُظهر العناصر بتفتّح متدرج — مثالي لقوائم
  وبطاقات تظهر تباعًا.
- **التنقّل الزجاجي**: مؤشر التبويب المحدد ينزلق ويتفتّح حول الأيقونة.
- **جزيرة سكون**: تتحول بين الحالات (مدمجة/موسّعة/نشاط حي) بنابض
  (spring morph) على إيقاع الإزهار — راجع [ISLAND.md](ISLAND.md).
- **التحميل**: `SukoonSeedLoader` بذرة تنبض وتتفتّح بدل دوّارة تقليدية.
- **الحوارات والأوراق**: `SukoonDialogs` و`SukoonSheets` تدخل بتفتّح من
  نقطة البذرة وتخرج بانكماش هادئ.

## أمثلة

**دخول متدرج لقائمة:**

```dart
Column(
  children: [
    for (var i = 0; i < items.length; i++)
      SukoonBloomIn(
        delay: Duration(milliseconds: 60 * i),
        child: SukoonGlassCard(child: ListTile(title: Text(items[i]))),
      ),
  ],
)
```

**زر بضغط حيّ:**

```dart
SukoonPressable(
  magnetic: true,
  onPressed: () {},
  child: Container(
    padding: const EdgeInsets.symmetric(
      horizontal: SukoonSpacing.lg,
      vertical: SukoonSpacing.md,
    ),
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: SukoonRadius.petal,
    ),
    child: Text(
      'ابدأ',
      style: TextStyle(color: context.colors.onPrimary),
    ),
  ),
)
```

**عدّاد متحرك:**

```dart
SukoonAnimatedCounter(value: 12840, suffix: ' نقطة')
```

## تقليل الحركة (Reduced Motion)

المكتبة تحترم إعداد تقليل الحركة في نظام التشغيل
(`MediaQuery.disableAnimations`): عند تفعيله تختفي الحركات الزخرفية
(الدخول المتدرج، الانجذاب المغناطيسي، نبض البذرة)، وتظهر رسوم Lottie
كإطار ثابت، وتبقى الانتقالات الضرورية فورية وواضحة. لا تحتاج أي إعداد
إضافي في تطبيقك.

إن بنيت حركة خاصة بك، احترم الإعداد نفسه:

```dart
final reduceMotion = MediaQuery.disableAnimationsOf(context);
final duration = reduceMotion ? Duration.zero : SukoonMotion.standard;
```

## إرشادات

- حركة واحدة ذات معنى خير من ثلاث حركات زخرفية في الشاشة نفسها.
- لا تُحرّك ما يقرأه المستخدم الآن؛ الحركة ترافق الفعل، لا تقاطعه.
- التدرج (stagger) قصير: عشرات الميلي ثانية بين العناصر، لا مئات.
- اختبر دائمًا مع تقليل الحركة مفعّلًا — يجب أن تبقى التجربة كاملة.
