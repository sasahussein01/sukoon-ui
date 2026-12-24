# الذكاء التكيّفي — Adaptive Intelligence

واجهة تتنفس مع وقتك وبطاريتك وعاداتك. كل شيء محلي على الجهاز.

## إيقاع اليوم — Circadian
```dart
final circadian = SukoonCircadian(); // أو .at(DateTime(...))
final scheme = circadian.applyTo(SukoonTheme.light().colorScheme);
// أو: theme.colorScheme.circadian()
```
ست مراحل: الفجر، الصباح، الظهيرة، الساعة الذهبية، المساء، الليل.
الألوان تدفأ مساءً وتبرد ظهرًا، والسطوع يهدأ ليلًا.
`SukoonCircadianTheme` يعيد البناء تلقائيًا عند تغير المرحلة.

## وعي البطارية
```dart
final battery = SukoonBatteryAwareness();
await battery.refresh();          // عبر قناة sukoon_ui/battery
battery.effectBudget;             // full / reduced / minimal
battery.setOverride(20);          // تجاوز يدوي (إعدادات/تجربة)
```
العتبات: ≥35% كاملة، 15–34% مخفّضة، <15% دنيا. التطبيق المضيف ينفّذ
قناة `sukoon_ui/battery` بطريقة `getLevel` تعيد النسبة (مثال جاهز في
`example/.../MainActivity.java`). بدون القناة يبقى الوضع «كاملة» بأمان.
استخدم `effectIntensity` لتخفيف الزجاج والشيدر والحركة.

## المتحكم الموحد
```dart
final controller = SukoonAdaptiveController();
controller.circadianEnabled = true;
controller.oneHandMode = true;            // يُقرّب المحتوى من الإبهام
controller.precisionTouchEnabled = true;  // يكبّر أهداف اللمس عند الإخفاق
controller.effectIntensity;               // 0..1
controller.islandDockOffset;              // موضع الجزيرة في وضع اليد الواحدة
SukoonAdaptiveScope(controller: controller, child: ...)
```

## لمس دقيق متكيّف
`SukoonPrecisionTouch` يرصد ثلاث لمسات متقاربة سريعة (إخفاق متكرر)
فيرفع مقياس اللمس 1.0 ← 1.12 ← 1.25. `SukoonAdaptiveButton` و
`SukoonTouchPadding` يستهلكانه عبر `SukoonTouchScale.of(context)`.

## إجراءات تتعلم منك
```dart
final learner = SukoonQuickActionsLearner();
SukoonLearnedQuickActions(learner: learner, actions: [...], onSelected: ...)
learner.toJson(); SukoonQuickActionsLearner.fromJson(json); learner.reset();
```
النقاط تتناقص بنصف عمر 7 أيام، فالأكثر استخدامًا حديثًا يتقدم.
**الخصوصية:** التعلم محلي بالكامل، لا يغادر الجهاز أبدًا، وقابل للتصفير.
