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

1. انسخ قوالب أندرويد من `packages/sukoon_device/native_templates/`
   (`SukoonMediaSessionService.kt` + `SukoonRichNotifications.kt` +
   `SukoonCallNotification.kt` + مجلد `res/`) إلى مصدر تطبيقك
   وعدّل الحزمة — الخطوات الكاملة في `native_templates/README.md`.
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
3. أضف Widget Extension (`SukoonLiveActivityWidget.swift`) لعرض
   الـ Live Activity في Dynamic Island وشاشة القفل بصورة مربعة
   واسم الأغنية وموجات هادئة، وNotification Content Extension
   (`SukoonNotificationContentExtension.swift`) للبطاقة الموسّعة.

## حدود صريحة

القوالب الأصلية (Kotlin/Swift) **مش مترجمة في بيئة البناء دي**
(مفيش Gradle/Swift toolchain) — هي كود نسخ جاهز بمراجعة دقيقة،
وأول تشغيل على جهازك هو التحقق الحقيقي. جانب Dart محروس:
لو الجانب الأصلي مش موجود، كل استدعاء يرجع `false` بهدوء.
بيانات العرض محاكاة، وصورة الألبوم الإجرائية بديل لحد ما تمرّر
صورة حقيقية.

## جديد v21: قنوات، رد سريع، تقدّم، مجموعات، مكالمات، قائمة تشغيل

### قنوات الإشعارات (Channels)

أنشئ القنوات مرة واحدة عند بدء التطبيق. **تنبيه أندرويد:** بعد أول
إنشاء، المستخدم هو مالك الأهمية والصوت والاهتزاز من إعدادات النظام —
إعادة الإنشاء تحدّث الاسم والوصف فقط. اختر القيم صح من أول مرة.
iOS مفيهوش قنوات أصلًا؛ الاستدعاءات آمنة وبتتتجاهل هناك.

```dart
await SukoonRichNotifications.createChannels(
  SukoonNotificationChannels.presets, // الجاهزة الخمسة تحت
);
await SukoonRichNotifications.createChannel(
  const SukoonNotificationChannelSpec(
    id: 'orders',
    name: 'الطلبات',
    description: 'حالة طلباتك خطوة بخطوة',
    importance: SukoonChannelImportance.high,
    enableVibration: true,
    vibrationPattern: [0, 80, 60, 80],
    showBadge: true,
  ),
);
final channels = await SukoonRichNotifications.listChannels();
await SukoonRichNotifications.deleteChannel('orders');
```

| القناة الجاهزة | id | الأهمية | اهتزاز | شارة |
|---|---|---|---|---|
| إشعارات سكون | `sukoon_default` | default | نعم | نعم |
| تشغيل الموسيقى | `sukoon_media` | low | لا | لا |
| الرسائل | `sukoon_messages` | high | نعم | نعم |
| المكالمات | `sukoon_calls` | max (+ تجاوز عدم الإزعاج) | نعم | نعم |
| التنزيلات | `sukoon_downloads` | low | لا | لا |

### شارة العدد (Badge)

```dart
await SukoonRichNotifications.setBadgeCount(3);
final count = await SukoonRichNotifications.badgeCount(); // int? 
await SukoonRichNotifications.clearBadge();
```

بصراحة: iOS عنده شارة حقيقية على أيقونة التطبيق. أندرويد مفيهوش
API موحّد للعدد — القالب بيخزّن العدد وبيختمه بـ `setNumber`،
واللانشر هو اللي يقرر يعرض رقم ولا نقطة حسب قناة `showBadge`.

### أزرار إجراءات ورد سريع (RemoteInput)

```dart
SukoonRichNotifications.actionEvents.listen((event) {
  if (event.isReply) sendReply(event.payload, event.replyText!);
  // event.actionId: 'reply' / 'read' / 'answer' / 'decline' ...
});

await SukoonRichNotifications.show(
  id: 7,
  kind: SukoonRichNotificationKind.messaging,
  title: 'سارة',
  body: 'سمعت الأغنية الجديدة؟',
  channelId: 'sukoon_messages',
  payload: 'chat:3',
  richActions: const [
    SukoonRichNotificationAction(
      id: 'reply', label: 'رد', replyInput: true, replyHint: 'اكتب ردّك…',
    ),
    SukoonRichNotificationAction(
      id: 'read', label: 'تمت القراءة', showsUserInterface: false,
    ),
  ],
);
```

على أندرويد ده `RemoteInput` حقيقي (حقل كتابة داخل الدرج)، وعلى
iOS `UNTextInputNotificationAction`. بعد الرد، حدّث الإشعار أو
الغيه من Dart — أندرويد بيعرض مؤشر انتظار لحد ما تعمل كده.

### تقدّم التنزيل والمجموعات

```dart
await SukoonRichNotifications.showProgress(
  id: 21, title: 'تنزيل الألبوم', body: 'بيانو الغروب',
  progress: 0.42, // null = غير محدد
);
await SukoonRichNotifications.updateProgress(
  id: 21, title: 'تنزيل الألبوم', progress: 0.87,
);
await SukoonRichNotifications.cancelProgress(21);

// مجموعة رسائل: أبناء بنفس groupKey + ملخص واحد
await SukoonRichNotifications.show(
  id: 31, kind: SukoonRichNotificationKind.messaging,
  title: 'سارة', body: 'وصلت؟',
  channelId: 'sukoon_messages', groupKey: 'chat',
);
await SukoonRichNotifications.showGroupSummary(
  id: 30, groupKey: 'chat', title: 'الرسائل',
  summaryText: '٥ رسائل جديدة', channelId: 'sukoon_messages',
);
```

حدّث التقدّم مرة في الثانية بالكتير — الدرج ومحدّد معدل أندرويد
مش بيحبوا التحديث الأسرع.

### مكالمة واردة بملء الشاشة

```dart
await SukoonRichNotifications.showIncomingCall(
  id: 41,
  callerName: 'سارة الحلبي',
  callerNumber: '+20…',
  isVideo: false,
  fullScreen: true,
  timeout: const Duration(seconds: 45),
);
// الرد/الرفض بيوصلوا على actionEvents بـ 'answer' / 'decline'
await SukoonRichNotifications.cancelCall(41);
```

أندرويد: `CallStyle` (API 31+) + Full-Screen Intent. من أندرويد 14
إذن `USE_FULL_SCREEN_INTENT` بيتمنح تلقائيًا لتطبيقات المكالمات
والمنبهات بس؛ غيرها لازم يوجّه المستخدم لصفحة الوصول الخاص،
والمستخدم يقدر يسحبه. من غيره الإشعار بيظهر Heads-up عادي.
تطبيق مكالمات حقيقي محتاج كمان Telecom/CallKit — ده سطح الإشعار بس.

### قائمة التشغيل والسرعة والعشوائي والتكرار

```dart
await SukoonMediaSession.update(
  track,
  artUrl: artUrl,
  queue: const SukoonMediaQueue(
    title: 'قائمة المساء',
    currentIndex: 2,
    items: [
      SukoonMediaQueueItem(id: 't1', title: 'بيانو الغروب', artist: 'سارة'),
      SukoonMediaQueueItem(id: 't2', title: 'موج هادئ', artist: 'سارة'),
    ],
  ),
  playbackSpeed: 1.5,
  shuffle: true,
  repeatMode: SukoonRepeatMode.all, // off / all / one
);
// أوامر النظام الجديدة: SukoonMediaCommand.shuffle / .repeat
```

أندرويد: `MediaSession.setQueue` + `setShuffleMode/setRepeatMode`
+ سرعة `PlaybackState`. iOS: مفاتيح QueueIndex/QueueCount ومعدل
التشغيل وأوامر `changeShuffleModeCommand`/`changeRepeatModeCommand`
و`changePlaybackRateCommand`.

## حدود RemoteViews بصراحة (أندرويد)

قوالب v21 فيها تخطيطات RemoteViews حقيقية
(`native_templates/res/layout/sukoon_notification_collapsed.xml`
و`..._expanded.xml`): لوح زجاجي أخضر مريمي متدرج، بتلة وبذرة
ذهبية، شريط تقدّم ذهبي. لكن **درج أندرويد مش بيتصمم بالكامل من
تطبيق**: RemoteViews لوح جوه إشعار النظام، والنظام محتفظ بصف
الهيدر (اسم التطبيق والوقت والسهم) وأزرار الإجراءات وحقل الرد
وسلوك التوسيع. مفيش Blur ولا انكسار ضوء في RemoteViews،
والمشاهد المسموحة قليلة (مفيش ConstraintLayout ولا Views
مخصصة)، والمحتوى المطوي بيتقص حوالين 64dp والموسّع حوالين
256dp. `DecoratedCustomViewStyle` هو أقصى ما تسمح به المنصة —
وهو اللي القالب بيستخدمه. الإشعارات الافتراضية «القبيحة» مش
بتتمسح؛ إحنا بنعظّم المسموح.

## خطوات iOS الكاملة (v21)

1. `SukoonNowPlaying.swift` في هدف التطبيق + Background Mode:
   Audio + `NSSupportsLiveActivities = YES`.
2. Widget Extension (مع Live Activity): ضيف
   `SukoonLiveActivityWidget.swift` — Dynamic Island مضغوط
   (صورة مربعة + موجات)، مصغّر (بتلة)، موسّع (بطاقة كاملة
   بتقدّم وعشوائي/تكرار/سرعة)، وبطاقة شاشة قفل بصورة مربعة.
   الصورة بتتوصل عبر App Group
   (`sukoon_now_playing_art.jpg`) لأن الـ Live Activity مش بيستقبل
   `UIImage` في حالته. `SukoonMusicAttributes` لازم يتطابق في
   الهدفين — شارك ملف واحد بعضوية الهدفين لو تقدر.
3. Notification Content Extension: ضيف
   `SukoonNotificationContentExtension.swift` بفئة `SUKOON_RICH`
   لعرض البطاقة الموسّعة (صورة كبيرة + أخضر/ذهبي). ده العرض
   الموسّع بالضغط المطوّل بس؛ البانر المطوي دايمًا تصميم النظام.
4. سجّل فئة الإشعار وأزرارها (رد نصي + تمت القراءة) في التطبيق
   ومرّر `didReceive` لدارت كحدث `action` — التفاصيل والكود في
   `packages/sukoon_device/native_templates/README.md`.

## خريطة قنوات المنصة

| قناة MethodChannel | الطرق |
|---|---|
| `sukoon/media_session` | `update` (مع queue/speed/shuffle/repeat)، `stop`؛ وارد: `command`، `seek` |
| `sukoon/rich_notifications` | `createChannel(s)`، `listChannels`، `deleteChannel`، `setBadgeCount`، `clearBadgeCount`، `badgeCount`، `show`، `showProgress`، `showGroupSummary`، `showIncomingCall`، `cancel`، `cancelAll`؛ وارد: `action` |

كل الطرق محروسة: من غير جانب أصلي موصّل، البوليان `false`
والقائمة فاضية والعدد `null` — مفيش Crash أبدًا.
