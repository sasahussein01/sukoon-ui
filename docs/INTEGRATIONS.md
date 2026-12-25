# Sukoon UI v10 — التكاملات Integrations 🔌

القلب `sukoon_ui` خفيف كما هو. كل مكتبات API القوية حزم **اختيارية**
في `packages/` تعتمد على القلب + إضافاتها، بواجهات أنيقة قليلة الأسطر
مربوطة بجزيرة سكون والدفع والذكاء التكيفي والإشعارات. أضف ما تحتاجه
فقط. كل حزمة: README بإعداد Android/iOS وأمثلة، وكل API محروس —
الفشل هادئ ولا يكسر التطبيق.

## المصفوفة

| الحزمة | الإضافات (إصدارات محلولة) | أبرز الواجهات |
|---|---|---|
| `sukoon_device` | battery_plus 7.1.2 · connectivity_plus 7.3.1* · sensors_plus 7.1.1 · vibration 3.3.0 · local_auth 3.0.4 · permission_handler 13.1.1 · geolocator 14.2.0 · share_plus 13.3.1 · app_links 7.2.2 · in_app_review 2.0.12 · workmanager 0.10.11 · flutter_local_notifications 23.2.0 | `SukoonBattery` · `SukoonConnectivity.watchIsland` · `SukoonTilt` · `SukoonShakePrivacy` · `SukoonRichHaptics` · `SukoonBiometric` · `SukoonPermissions` · `SukoonLocation` · `SukoonShare` · `SukoonDeepLinks` · `SukoonReview` · `SukoonBackgroundSync` · `SukoonSystemNotifications` |
| `sukoon_media` | rive 0.14.11 · flutter_animate 4.5.2 · confetti 0.8.0 · cached_network_image 4.1.2 · just_audio 0.10.6 · video_player 2.14.1 · image_picker 1.2.4 · file_picker 13.6.3 · mobile_scanner 7.5.1 · qr_flutter 4.1.0 | `SukoonRive` · bloomIn/seedPop/petalSlide · `SukoonCelebration` · `SukoonNetworkImage` · `SukoonAudioPlayer` · `SukoonVideo` · `SukoonAttachments` · `SukoonScannerScreen` · `SukoonQrCode`/`SukoonQrData` |
| `sukoon_data` | dio 5.11.1 · web_socket_channel 3.0.3 · go_router 18.2.1 · flutter_riverpod 3.5.0 · flutter_markdown 0.7.7+1 | `SukoonApiClient` · `SukoonLiveStream` (+ agent tokens) · `SukoonRouter` · `SukoonProviders`/`SukoonRiverpodApp` · `SukoonMarkdown` |
| `sukoon_backend` | supabase_flutter 2.18.6 · firebase_core 5.3.0 · firebase_auth 7.2.0 · cloud_firestore 7.3.0 · firebase_messaging 17.2.0 | `SukoonSupabase` · `SukoonFirebase` · `SukoonAuthGate` · `SukoonBackendLoginScreen` · FCM → جزيرة بشعار |

\* connectivity_plus 7.3.2 يتعارض (dbus) مع geolocator 14.2.0؛
استُخدم 7.3.1 كأصغر تنزيل مقترح من الحلّال.

## التثبيت (من المستودع)

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
  sukoon_device:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
      path: packages/sukoon_device
  # وبالمثل sukoon_media / sukoon_data / sukoon_backend
```

## أمثلة سريعة

```dart
// شبكة: جزيرة «لا اتصال» تلقائيًا و«عاد الاتصال» عند الرجوع
SukoonConnectivity.watchIsland(context);

// بصمة حقيقية لدفع سكون
final ok = await SukoonBiometric.authenticate(context);

// إشعار نظام يظهر في الجزيرة ومركز الإشعارات
await SukoonSystemNotifications.show(title: 'طلبك وصل', body: '...');

// مسح QR بإطار سكون
SukoonScannerScreen(onResult: (code) => print(code));

// API بأخطاء عربية في الجزيرة وإعادة محاولة وكاش
final api = SukoonApiClient(baseUrl: 'https://api.example.com', context: context);
final wallet = await api.get('/wallet');

// بث وكيل مباشر
await for (final token in SukoonLiveStream(url).agentTokens()) { /* ... */ }

// خادم: بدون إعداد = وضع تجريبي آمن، بالإعداد = حقيقي
await SukoonSupabase.init(url: url, anonKey: key);
SukoonAuthGate(home: HomeScreen());
```

## ملاحظات صادقة

- إعداد المنصة (أذونات AndroidManifest وInfo.plist وgoogle-services)
  في README كل حزمة — ضروري قبل التشغيل الحقيقي.
- مميزات الجهاز (بصمة/كاميرا/إشعارات/خلفية) لم تُختبر على جهاز هنا؛
  التحقق analyze + اختبارات منطق/ويدجت لكل حزمة.
- `flutter_markdown` متوقفة upstream (البديل flutter_markdown_plus)؛
  مثبتة كما هي وتعمل، والهجرة موثقة في README الحزمة.
- التطبيق التجريبي لا يضمّن الإضافات الأصلية (تجميع يدوي)؛ شاشة
  «التكاملات» كتالوج ومحاكاة صادقة.

## v12 — حزم إضافية
- `sukoon_maps`: flutter_map + latlong2 (خرائط هادئة وتجميع).
- `sukoon_docs`: pdf/printing/excel_community/csv/archive.
- `sukoon_store`: hive_ce + flutter_secure_storage + get_it.
- `sukoon_data`+: flutter_bloc + easy_localization + timezone.
- `sukoon_media`+: photo_view + table_calendar + fl_chart + pinput
  + image_cropper.
