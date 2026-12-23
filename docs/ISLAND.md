# جزيرة سكون — SukoonIsland

![جزيرة سكون](assets/06-island.png)

**جزيرة سكون** كبسولة عائمة حية في أعلى الشاشة، مستوحاة من فكرة
Dynamic Island لكن بهوية سكون الأصلية: زجاج داكن هادئ، نقطة بذرة ذهبية،
وزوايا بتلة — تتحول بنابض سلس (spring morph) بين حالاتها، وتعرض التنبيهات
والأنشطة الحية دون أن تقطع ما يفعله المستخدم.

> هي مكوّن داخل تطبيقك (in-app overlay)، لا ويدجت نظام: تعمل على أندرويد
> وiOS وكل منصّات Flutter بنفس التجربة.

## التفعيل

أسهل طريق — عبر `SukoonApp`:

```dart
SukoonApp(
  title: 'تطبيقي',
  preset: SukoonPreset.sukoon,
  locale: const Locale('ar'),
  island: true,
  home: const HomeScreen(),
)
```

أو يدويًا بلفّ محتوى التطبيق بالمضيف:

```dart
MaterialApp(
  theme: SukoonTheme.light(preset: SukoonPreset.sukoon),
  darkTheme: SukoonTheme.dark(preset: SukoonPreset.sukoon),
  builder: (context, child) => SukoonIslandHost(child: child!),
  home: const HomeScreen(),
)
```

المضيف يرسم الجزيرة فوق كل الشاشات والحوارات، ويحترم المنطقة الآمنة
(safe area) واتجاه RTL.

## الحالات الأربع

| الحالة | الشكل | متى؟ |
|---|---|---|
| **مدمجة** Compact | كبسولة صغيرة: أيقونة + نص قصير | تنبيه عابر، تأكيد سريع |
| **مصغّرة** Minimal | نقطة بذرة نابضة فقط | نشاط حي في الخلفية لا يحتاج انتباهًا |
| **موسّعة** Expanded | بطاقة زجاجية كاملة بالتفاصيل والأزرار | عند اللمس، أو لتنبيه مهم |
| **نشاط حي** Live Activity | كبسولة مستمرة تتحدث لحظيًا | مكالمة، موسيقى، مؤقّت، تنزيل، ملاحة |

التحول بين الحالات نابضي على إيقاع «إزهار البذرة»: انكماش خفيف، تفتّح،
استقرار — بلا قفزات.

## الاستخدام الأساسي

```dart
// تنبيه بسيط يختفي تلقائيًا
SukoonIsland.show(
  context,
  icon: Icons.check_circle_rounded,
  title: 'تم الحفظ',
  message: 'حُفظت تغييراتك بنجاح',
);

// مع إجراء عند اللمس ومدة مخصصة
SukoonIsland.show(
  context,
  icon: Icons.mail_rounded,
  title: 'رسالة جديدة',
  message: 'سارة: أهلًا! هل وصلت؟',
  duration: const Duration(seconds: 5),
  onTap: () => openChat(),
);

// إغلاق يدوي
SukoonIsland.dismiss();
```

## الأنشطة الحية — Live Activities

نشاط مستمر يتحدث أثناء حدوثه، ويبقى حتى تُنهيه:

```dart
final activity = SukoonIsland.liveActivity(
  context,
  icon: Icons.timer_rounded,
  title: 'المؤقّت',
  subtitle: '04:59 متبقية',
);

// حدّثه لحظيًا
activity.update(subtitle: '04:58 متبقية', progress: 0.2);

// وأنهِه عند الانتهاء
activity.end();
```

المستخدم يستطيع لمس النشاط لتوسيعه، ولمسه مجددًا لتصغيره، وسحبه للأعلى
لإخفائه مؤقتًا إلى الحالة المصغّرة (نقطة البذرة) دون إنهائه.

## الأنواع الجاهزة (Presets)

أنواع مصممة جاهزة بأيقوناتها وألوانها وحركتها — مرّر البيانات فقط:

### مكالمة واردة
```dart
SukoonIsland.incomingCall(
  context,
  callerName: 'أحمد سامي',
  callerAvatar: const SukoonAvatar(name: 'أحمد سامي'),
  onAccept: () {},
  onDecline: () {},
);
```

### موسيقى — الآن يُشغَّل
```dart
final music = SukoonIsland.music(
  context,
  title: 'ليلة هادئة',
  artist: 'فرقة سكون',
  isPlaying: true,
  onPlayPause: () {},
  onNext: () {},
);
// موجة صوتية متحركة + أزرار تشغيل/إيقاف وتالٍ داخل الجزيرة
music.update(isPlaying: false);
```

### مؤقّت
```dart
SukoonIsland.timer(context, remaining: const Duration(minutes: 5));
```

### شحن
```dart
SukoonIsland.charging(context, level: 0.82); // ٨٢٪ مع أيقونة بطارية حية
```

### تقدم تنزيل
```dart
final download = SukoonIsland.download(
  context,
  fileName: 'sukoon-ui-v3.zip',
  progress: 0.0,
);
download.update(progress: 0.45);
download.end(success: true);
```

### نجاح / خطأ
```dart
SukoonIsland.success(context, title: 'تم الدفع', message: 'رقم العملية ١٢٣٤');
SukoonIsland.error(context, title: 'فشل الاتصال', message: 'تحقق من الشبكة');
```

### رسالة
```dart
SukoonIsland.message(
  context,
  senderName: 'سارة',
  text: 'وصلت إلى البيت 🏠',
  onTap: () => openChat(),
);
```

### ملاحة
```dart
final nav = SukoonIsland.navigation(
  context,
  instruction: 'انعطف يمينًا',
  distance: 'بعد ٢٠٠ متر',
  icon: Icons.turn_right_rounded,
);
nav.update(instruction: 'تابع مستقيمًا', distance: '١٫٢ كم');
```

### تسجيل صوتي
```dart
final rec = SukoonIsland.recording(context);
// نبض أحمر هادئ + عدّاد زمني حي
rec.end();
```

### فتح القفل
```dart
SukoonIsland.unlock(context); // علامة صح تتفتّح كبذرة
```

### مشاركة
```dart
SukoonIsland.share(context, title: 'تمت المشاركة', message: 'أُرسل الرابط');
```

### الوضع الصامت
```dart
SukoonIsland.silentMode(context, enabled: true);
```

## الطابور والأولوية

إن وصلت عدة تنبيهات معًا، تُدار تلقائيًا:

- **الأولوية**: المكالمة الواردة تتقدم على الرسالة، والخطأ على النجاح.
  مرّر `priority` عند الحاجة للتحكم اليدوي.
- **الطابور**: التنبيهات الأقل أولوية تنتظر دورها بدل أن تتصارع على الشاشة.
- **النشاط الحي** لا يُزاح؛ التنبيهات العابرة تظهر فوقه لحظيًا ثم يعود.

```dart
SukoonIsland.show(
  context,
  icon: Icons.warning_amber_rounded,
  title: 'تنبيه مهم',
  priority: SukoonIslandPriority.high,
);
```

## التفاعل

| الإيماءة | النتيجة |
|---|---|
| لمس الجزيرة | توسيع ⇄ تصغير |
| سحب للأعلى | إخفاء (أو تصغير النشاط الحي إلى نقطة بذرة) |
| سحب للأسفل | توسيع كامل |
| الانتظار | اختفاء تلقائي للتنبيهات العابرة بعد مدتها |

## وصفات سريعة

**تأكيد بعد إجراء:**

```dart
onPressed: () async {
  await save();
  if (context.mounted) {
    SukoonIsland.success(context, title: 'تم الحفظ');
  }
}
```

**تنزيل ملف من البداية للنهاية:**

```dart
final download = SukoonIsland.download(context, fileName: 'تقرير.pdf', progress: 0);
await for (final p in downloadStream) {
  download.update(progress: p);
}
download.end(success: true);
SukoonIsland.success(context, title: 'اكتمل التنزيل');
```

**مؤقّت تركيز (Pomodoro):**

```dart
final timer = SukoonIsland.timer(context, remaining: const Duration(minutes: 25));
// حدّث كل ثانية، وعند الصفر:
timer.end();
SukoonIsland.success(context, title: 'انتهت الجلسة', message: 'خذ استراحة 🌿');
```

## ملاحظات

- الجزيرة تحترم **تقليل الحركة**: التحولات تصبح فورية هادئة، والموجة
  الصوتية ونبض البذرة يتوقفان.
- النصوص الطويلة تُختصر في الحالة المدمجة وتظهر كاملة عند التوسيع.
- لا تُغرق المستخدم: الجزيرة للمعلومة العابرة والنشاط الحي، لا بديل عن
  شاشة كاملة للمحتوى المهم.
- إن لم تُفعّل المضيف (`island: true` أو `SukoonIslandHost`)، تتحول
  الاستدعاءات إلى لا-عمل آمن بدل أن ترمي خطأ.
