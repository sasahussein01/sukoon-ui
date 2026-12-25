# أداء ونعومة Sukoon UI — كتاب وصفات السلاسة (v13)

هدف Sukoon UI: 60/120 إطارًا ثابتة على الهاتف والويب، بحركة هادئة لا
تتقطع. هذا الدليل يجمع نظام **Sukoon Smooth** الجديد في وصفات عملية.

> The smoothness cookbook: one-call setup, repaint isolation, scroll
> physics, page transitions, skeleton morphs, deferred loading,
> virtualized lists and a live jank overlay.

## 1. إعداد من سطر واحد عند بدء التطبيق

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SukoonSmooth.apply(); // كاش صور متوازن + إحماء شيدرز سكون
  runApp(const MyApp());
}
```

- **كاش الصور:** `SukoonSmooth.tuneImageCache(preset)` —
  `calm` (100 صورة/50MB للهواتف الضعيفة)، `balanced` (250/120MB،
  الافتراضي)، `gallery` (500/250MB لتطبيقات الصور).
- **إحماء الشيدرز:** `SukoonSmooth.warmUpShaders()` يجمّع شيدرز
  الزجاج/الشفق الخمسة قبل أول استخدام فلا يتعثر أول إطار. مرّر قائمة
  خاصة لشيدرزك. الفشل لا يوقف بدء التطبيق أبدًا.

## 2. عزل إعادة الرسم

أي شيء يتحرك وحده (جزيرة، محمّل، رسم بياني، زجاج) يجب ألا يعيد رسم
الصفحة خلفه:

```dart
SukoonRepaintBoundary(child: SukoonIslandPulse())
myChart.isolated() // اختصار
```

قاعدة: حدود حول كل منطقة متحركة مستقلة، ولا حدود حول كل ويدجت
(الحدود نفسها لها كلفة ذاكرة).

## 3. فيزياء التمرير

```dart
ListView(
  physics: SukoonScrollPreset.calm.physics,   // مقاومة هادئة (افتراضي سكون)
  // أو .bounce لارتداد حيوي بأسلوب iOS، أو .paging لصفحات كاملة
  children: ...,
)
```

`SukoonCalmScrollPhysics` مقاومة حواف أقوى وتباطؤ طبيعي — القائمة
تستقر كبتلة. `SukoonBounceScrollPhysics` ارتداد iOS: تباطؤ سريع
ومقاومة خفيفة. (`SukoonScrollPhysics` الأصلية من v5 ما زالت موجودة.)

## 4. انتقالات الصفحات

```dart
Navigator.of(context).push(SukoonPageTransitions.route<void>(
  kind: SukoonPageTransition.bloom, // تفتّح البذرة (توقيع سكون)
  builder: (_) => const DetailsScreen(),
));

// أو على مستوى التطبيق كله:
ThemeData(pageTransitionsTheme: SukoonPageTransitions.theme())
```

الأنواع: `bloom` (تكبير هادئ + تلاشي)، `fade`، `slide` (من حافة
نهاية القراءة — يعكس تلقائيًا في RTL)، `sharedAxis` (محور مشترك مع
بارالاكس للصفحة الخارجة).

## 5. هيكل → محتوى بدون قفزات

```dart
SukoonSkeletonMorph(
  loading: state.isLoading,
  skeleton: const SukoonSkeleton(height: 120),
  child: ProductCard(product),
)
```

تحوّل تلاشي + تفتّح مع ثبات الحجم، ويحترم تقليل الحركة.

## 6. تحميل كسول للشاشات الثقيلة

```dart
SukoonDeferred(
  loader: () async => const HeavyChart(), // أو import مؤجل
  placeholder: const SukoonSkeleton(height: 220),
  delay: Duration(milliseconds: 300), // توزيع الأقسام الثقيلة
)
```

لا ينافس أول إطار ولا انتقال الصفحة أبدًا.

## 7. قوائم افتراضية

```dart
SukoonVirtualList(
  itemCount: products.length,
  cacheExtent: SukoonCacheExtentPreset.balanced, // tight/balanced/generous
  scrollPreset: SukoonScrollPreset.calm,
  itemBuilder: (_, i) => ProductTile(products[i]),
)
```

- `itemExtent` ثابت = أسرع تخطيط عندما تتساوى العناصر.
- اجعل `itemBuilder` رخيصًا و`const` قدر الإمكان؛ العناصر معزولة
  إعادة الرسم تلقائيًا وبدون keep-alive.
- `generous` (1200px) لتمرير سريع حريري مقابل ذاكرة أكثر.

## 8. مراقب التقطيع الحي

```dart
SukoonJankOverlay(enabled: kDebugMode, child: MyApp())
```

رسم أعمدة لأزمنة الإطارات الأخيرة (أخضر ≤16.7ms، ذهبي ≤33ms، أحمر
أكثر)، fps ومتوسط وp95 وقائمة أسوأ الإطارات، والمس للطي/التوسيع.
القياس من `SchedulerBinding.addTimingsCallback` (`FrameTiming.totalSpan`)
— أرقام حقيقية لبناء+رسم الإطار؛ وضع **profile** على جهاز حقيقي يعطي
أصدق الأرقام (debug أبطأ دائمًا ولا يُحكم به).

## قواعد ذهبية

1. **قِس قبل أن تحسّن:** فعّل `SukoonJankOverlay` وDevTools Performance
   وحدد الإطارات الحمراء أولًا.
2. **`const` في كل مكان ممكن** — أرخص تحسين في Flutter.
3. **لا `setState` على مستوى الصفحة** لحركة صغيرة؛ اعزل الحالة في
   الويدجت المتحركة + `SukoonRepaintBoundary`.
4. **الصور بحجم عرضها:** `cacheWidth/cacheHeight` أو صور مصغرة من
   الخادم — فكّ صورة 4000px لعرض 100px هو أشهر سبب تقطيع.
5. **الزجاج والضبابية غالية:** `BackdropFilter` واحد كبير أفضل من
   عشرة صغار؛ قلّل `GlassQuality` على الأجهزة الضعيفة.
6. **Lottie صغير وموقوف خارج الشاشة** — انظر `docs/LOTTIE.md`.
7. **اختبر على جهاز حقيقي متوسط** (مثل Galaxy A-series) بوضع
   profile، لا على محاكي ولا debug.
8. **احترم تقليل الحركة** — Sukoon يفعلها تلقائيًا في الانتقالات
   والهياكل وLottie.
