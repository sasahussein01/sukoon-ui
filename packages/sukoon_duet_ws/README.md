# Sukoon Duet WS — النقل الحقيقي لمزامنة الدويتو

حزمة اختيارية بتوصّل رياضيات مزامنة الساعة في Sukoon UI v28
(`SukoonClockSyncEstimator`) بسوكت WebSocket حقيقي، من غير أي
dependency جديدة: العميل والسيرفر المرجعي بـ `dart:io` بس.

## الاستخدام

```dart
import 'package:sukoon_duet_ws/sukoon_duet_ws.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

final transport = SukoonDuetWsTransport(
  uri: Uri.parse('wss://links.example.com/duet'),
  headers: {'authorization': 'Bearer …'}, // توكنك انت، المكتبة ما بتخترعش
);

// قياس فرق الساعة (٨ جولات ping بطوابع أربعة)
final estimate = await transport.syncClock(rounds: 8);
print(estimate.verdictAr); // حكم عربي بهامش الخطأ معلن

// إرسال بداية موحّدة واستقبال بدايات الشريك
transport.onStartCue.listen((cue) {
  final startLocalMs = cue.countInStartClientMs(estimate);
  // شغّل العدّ عند اللحظة دي على ساعة جهازك
});
final sync = SukoonDuetClockSync(transport: transport);
await sync.scheduleCue(
  cueId: 'take-1',
  nowClientMs: DateTime.now().millisecondsSinceEpoch.toDouble(),
);

// حالة الاتصال وإعادة الاتصال التلقائية (backoff أسي + jitter)
transport.onStateChanged.listen((s) => print(s.labelAr));

await transport.close();
```

## البروتوكول (JSON نصي)

| الاتجاه | الرسالة |
|---|---|
| عميل ← سيرفر | `{"type":"ping","id":N,"t0":<ms ساعة العميل>}` |
| سيرفر ← عميل | `{"type":"pong","id":N,"t0":..,"t1":<استلام السيرفر>,"t2":<إرسال السيرفر>}` |
| أي اتجاه | `{"type":"start_cue","cueId":"..","startAtServerMs":..,"countInBeats":4,"bpm":90}` |

أي سيرفر بيرد على الرسايل التلاتة دول يشتغل — العميل ما يهموش مين
بيرد، يهمه إن `t1/t2` من ساعة واحدة ثابتة.

## السيرفر المرجعي

`SukoonDuetWsRoomServer` بيرد على الـ ping بساعته وبيذيع الـ
start_cue لباقي العملاء. معمول للاختبارات وبروفات نفس الشبكة:

```dart
final server = SukoonDuetWsRoomServer();
await server.start(); // loopback، بورت حر
print(server.uri);
```

## حدود صريحة

- **`dart:io` يعني مش Flutter Web.** أندرويد/iOS/ديسكتوب بس.
  للويب هتحتاج transport تاني ورا نفس واجهة
  `SukoonDuetSocketTransport`.
- **السيرفر المرجعي من غير auth ومن غير TLS.** ما تعرّضوش على
  الإنترنت كده؛ للنشر العام نفّذ البروتوكول ورا `wss://` بتاعك
  بمصادقتك.
- **جودة المزامنة مربوطة بالشبكة.** الـ estimator بيعلن هامش
  عدم اليقين (±ms) بدل ما يخبيه؛ شبكة مهزوزة = حكم «ضعيفة»
  وأجّلوا البداية الموحّدة.
- إعادة الاتصال: لحد ٨ محاولات بـ backoff أسي (٥٠٠ms ← ١٥ث)
  مع jitter، والـ ping اللي كان شغال وقت الوقوع بيفشل بصوت
  عالي بدل ما يعلّق.
