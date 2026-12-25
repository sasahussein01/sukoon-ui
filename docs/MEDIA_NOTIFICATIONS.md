# تشغيل الوسائط والإشعارات الغنية — Media & Rich Notifications

لما تبني تطبيق موسيقى بسكون وتشغّل أغنية في الخلفية، الأغنية
تظهر كبطاقة خرافية: **صورة ألبوم مربعة كبيرة + اسم الأغنية
والفنان + شريط تقدّم وأزرار تحكم** على شاشة القفل، ومرآة في
الجزيرة السوداء، وإشعار وسائط في درج الإشعارات — بروح آيفون
وببصمة سكون (بتلة وبذرة ذهبية، من غير توهج).

## الحقيقة أولًا: حدود المنصات

مفيش تطبيق يقدر يعيد تصميم درج إشعارات أندرويد أو شاشة قفل
آيفون بالكامل — النظام مالك الأسطح دي وشكل الإشعار الافتراضي
القبيح مش بإيدنا نمسحه. اللي سكون بيعمله هو **تعظيم ما تسمح به
واجهات المنصة**:

| السطح | أندرويد | iOS |
|---|---|---|
| بطاقة الأغنية | `MediaSession` + `Notification.MediaStyle`: صورة مربعة، عنوان/فنان، تشغيل/إيقاف/التالي/السابق، تقدّم وقابلية سحب، إجراء مفضلة مخصص | `MPNowPlayingInfoCenter`: صورة مربعة، عنوان/فنان، سكرابر، أوامر ريموت (سماعات/CarPlay/ساعة) |
| الجزيرة | مرآة داخل التطبيق `SukoonIslandMusicMirror` | Live Activity + Dynamic Island |
| إشعارات غنية | BigPicture، BigText، Progress، MessagingStyle، CallStyle (API 31+)، أزرار إجراءات، قنوات، شارة عدد، لون وأيقونة سكون | مرفقات صور، إجراءات، Live Activities |
| تخطيط مخصص | RemoteViews ضمن حدود أندرويد (قالب في التوثيق) | غير متاح — النظام يرسم |

## داخل التطبيق (Flutter — جاهز فورًا)

```dart
final track = SukoonNowPlaying(
  title: 'بيانو الغروب',
  artist: 'سارة الحلبي',
  album: 'ألبوم الهدوء',
  artImage: NetworkImage(artUrl), // صورة مربعة حقيقية
  position: position,
  duration: duration,
  isPlaying: true,
);

SukoonLockScreenMusicCard(track: track, onPlayPause: toggle, ...)
SukoonIslandMusicMirror(track: track, expanded: true)
SukoonMediaNotificationCard(track: track)
SukoonRichNotificationCard(
  kind: SukoonRichNotificationKind.messaging,
  title: 'سارة', body: 'سمعت الأغنية الجديدة؟',
  actions: ['رد', 'تمت القراءة'],
)
```

## النظام الحقيقي (sukoon_device)

```dart
import 'package:sukoon_device/sukoon_device.dart';

SukoonMediaSession.listen(
  onCommand: (cmd) { /* play/pause/next/previous/favorite/stop */ },
  onSeek: (pos) => player.seek(pos),
);
await SukoonMediaSession.update(track, artUrl: artUrl);
await SukoonRichNotifications.show(
  id: 7,
  kind: SukoonRichNotificationKind.bigPicture,
  title: 'ذكريات ساحل الزيتون',
  body: 'صورة جديدة من رحلتك',
  bigPictureUrl: photoUrl,
  actions: ['عرض', 'مشاركة'],
);
```

### خطوات أندرويد

1. انسخ `packages/sukoon_device/native_templates/SukoonMediaSessionService.kt`
   إلى مصدر تطبيقك وعدّل الحزمة.
2. في `AndroidManifest.xml`: خدمة foreground من نوع `mediaPlayback`،
   أذونات `FOREGROUND_SERVICE` و`FOREGROUND_SERVICE_MEDIA_PLAYBACK`
   و`POST_NOTIFICATIONS`، واستقبال `SukoonMediaReceiver`.
3. في `MainActivity`: وصّل قناتي `sukoon/media_session` و
   `sukoon/rich_notifications` بدوال القالب، وشغّل الخدمة بـ
   `startForeground` مع إشعار الوسائط أثناء التشغيل في الخلفية.
4. أيقونة صغيرة بلون واحد (بذرة سكون) في `res/drawable` — النظام
   يلوّنها بلون الإشعار الذهبي.

### خطوات iOS

1. انسخ `packages/sukoon_device/native_templates/SukoonNowPlaying.swift`
   إلى هدف التطبيق، وفعّل Background Mode: Audio وLive Activities.
2. وصّل قناة `sukoon/media_session` بـ `SukoonNowPlaying.update`
   و`SukoonMusicLiveActivity.startOrUpdate`.
3. أضف Widget Extension لعرض الـ Live Activity في Dynamic Island
   وشاشة القفل بصورة مربعة صغيرة واسم الأغنية وموجات هادئة.

## حدود صريحة

القوالب الأصلية (Kotlin/Swift) **مش مترجمة في بيئة البناء دي**
(مفيش Gradle/Swift toolchain) — هي كود نسخ جاهز بمراجعة دقيقة،
وأول تشغيل على جهازك هو التحقق الحقيقي. جانب Dart محروس:
لو الجانب الأصلي مش موجود، كل استدعاء يرجع `false` بهدوء.
بيانات العرض محاكاة، وصورة الألبوم الإجرائية بديل لحد ما تمرّر
صورة حقيقية.
