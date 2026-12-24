# Sukoon Device — محوّل الجهاز لسكون

Optional device adapter for **Sukoon UI v10**. One import wires the phone
into Sukoon: battery-driven adaptive effects, an offline Island, sensor
parallax, shake-to-hide privacy, named rich haptics, biometrics, calm
permission sheets, location, sharing, deep links, right-moment review
prompts, background sync, and system notifications that mirror into the
Sukoon notification center.

**Contract:** every API is guarded. Unsupported platforms (desktop,
tests, missing permissions, no sensors) degrade to a calm no-op or an
"unavailable" result — never a crash. Labels are Arabic by default and
all widgets are RTL-aware.

## Install

This is an optional monorepo package (`publish_to: none`); depend on it
by path from your app inside (or next to) the Sukoon repo:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v10          # adjust to your layout
  sukoon_device:
    path: ../sukoon-ui-v10/packages/sukoon_device
```

```dart
import 'package:sukoon_device/sukoon_device.dart';
```

That single import also re-exports the plugin value types used in the
signatures (`Permission`, `Position`, `XFile`, `BiometricType`, …).

> Version note: `connectivity_plus` is pinned to `^7.3.1` (not 7.3.2)
> because 7.3.2 needs `dbus ^0.8.0` via `nm`, which conflicts with
> `geolocator 14.2.0`'s `dbus ^0.7.3`. `timezone` is a direct dependency
> because `flutter_local_notifications`' `zonedSchedule` needs
> `TZDateTime`.

## Platform setup

Only add what you use. Everything degrades gracefully when a permission
or key is missing, but the feature then reports "unavailable".

### Android — `android/app/src/main/AndroidManifest.xml`

```xml
<!-- Connectivity (also declared by the plugin itself) -->
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>

<!-- Rich haptics (also declared by the plugins) -->
<uses-permission android:name="android.permission.VIBRATE"/>

<!-- Biometrics -->
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>

<!-- Location -->
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<!-- only if you truly need background location: -->
<!-- <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/> -->

<!-- Permissions you request through SukoonPermissions, e.g.: -->
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<!-- System notifications: reschedule after reboot -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<!-- only for schedule(exact: true) reminders: -->
<!-- <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/> -->
```

Inside `<application>`:

```xml
<!-- flutter_local_notifications scheduled-notification receivers -->
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>

<!-- Deep links: add to your main activity (custom scheme example) -->
<!-- <intent-filter>
        <action android:name="android.intent.action.VIEW"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <category android:name="android.intent.category.BROWSABLE"/>
        <data android:scheme="sukoon"/>
     </intent-filter> -->
```

Biometrics also require your activity to be a `FlutterFragmentActivity`
(in `MainActivity.kt`: `class MainActivity : FlutterFragmentActivity()`),
and a theme compatible with the biometric prompt.

Battery, sensors, share, in-app review and background sync need no
extra Android permissions (WorkManager schedules through the OS).

### iOS — `ios/Runner/Info.plist`

```xml
<!-- Biometrics (Face ID) -->
<key>NSFaceIDUsageDescription</key>
<string>نستخدم Face ID لتأكيد هويتك بأمان</string>

<!-- Location -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>نستخدم موقعك لعرض ما هو قريب منك</string>
<!-- background location only: NSLocationAlwaysAndWhenInUseUsageDescription -->

<!-- Sensors (required by sensors_plus; missing key crashes on access) -->
<key>NSMotionUsageDescription</key>
<string>نستخدم الحركة لتأثيرات الميلان وإخفاء المحتوى الخاص</string>

<!-- Permissions you request, e.g. camera / microphone / photos -->
<key>NSCameraUsageDescription</key>
<string>نحتاج الكاميرا لالتقاط الصور ومسح الرموز</string>
<key>NSMicrophoneUsageDescription</key>
<string>نحتاج الميكروفون للرسائل الصوتية</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>نحتاج صورك لاختيار ما تريد مشاركته</string>

<!-- Deep links: custom URL scheme -->
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array><string>sukoon</string></array>
  </dict>
</array>
```

Notes per plugin:

| Plugin | Extra setup |
|---|---|
| `battery_plus`, `connectivity_plus` | none |
| `sensors_plus` | `NSMotionUsageDescription` (above) |
| `vibration` | `VIBRATE` permission (plugin declares it) |
| `local_auth` | `USE_BIOMETRIC`, `FlutterFragmentActivity`, `NSFaceIDUsageDescription` |
| `permission_handler` | declare each permission in the manifest; on iOS each permission group needs its usage-description key (with SPM, presence of the key compiles the permission in) |
| `geolocator` | location permissions + `NSLocationWhenInUseUsageDescription`; add `BYPASS_PERMISSION_LOCATION_ALWAYS=1` (Podfile/SPM env) if you never need background location |
| `share_plus` | none (iPad popover anchor is handled for you) |
| `app_links` | intent-filter / `CFBundleURLTypes` above; https App Links / Universal Links additionally need `assetlinks.json` / associated-domains entitlement |
| `in_app_review` | none; the store decides whether the prompt actually shows |
| `workmanager` | iOS: enable Background Modes (fetch/processing) and register your task identifiers with `BGTaskScheduler` per the plugin docs; Android: none |
| `flutter_local_notifications` | `POST_NOTIFICATIONS`, boot receivers (above); exact alarms need `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` — this package schedules inexactly by default so you usually need neither |

## Quick start

Full snippets live in [`example/example.dart`](example/example.dart).

### Battery → adaptive effects

```dart
final snap = await SukoonBattery.current();        // level, state, intensity
SukoonBattery.watch().listen((s) => print(s.arabicLabel)); // «٨٥٪ — يتم الشحن»
final sub = SukoonBattery.bindAdaptive(adaptive, context: context);
const SukoonBatteryIndicator()                      // chip widget
```

Intensity mapping: ≥50% → 1.0, 35–49% → 0.85, 20–34% → 0.55,
15–19% → 0.40, <15% → 0.20; plugged-in lifts the floor, power-save
caps at 0.20, unknown level stays 1.0.

### Connectivity → offline Island

```dart
final watcher = SukoonConnectivity.watchIsland(context, center: center);
// offline → persistent Island pill «غير متصل بالإنترنت»
// online  → pill dismissed + «عاد الاتصال»
final state = await SukoonConnectivity.current();   // isOnline, primary, …
SukoonConnectivityBanner(child: HomePage())         // slim offline bar
```

Unknown connectivity (desktop) fails open: treated as online, no pill.

### Sensors: tilt parallax + shake privacy

```dart
SukoonTilt(child: SukoonGlassCard(child: WalletSummary()))
SukoonShakePrivacy(child: BalanceCard()) // shake → frosted veil, tap reveals
```

Both honour reduced-motion and stay still/visible without sensors.

### Rich haptics

```dart
await SukoonRichHaptics.play(SukoonRichHapticPattern.bloom);
await SukoonRichHaptics.playCore(SukoonHapticPattern.success); // core bridge
await SukoonRichHaptics.custom(pattern: [0, 40, 60, 40], intensities: [0, 180, 0, 240]);
```

Patterns: `seedTap, bloom, success, error, warning, heartbeat, coin,
levelUp, islandPop, toggleOn, toggleOff, longPress, notification`.
Falls back to `HapticFeedback`, then silence. (The enum is
`SukoonRichHapticPattern` because core Sukoon already owns
`SukoonHapticPattern`; `playCore` upgrades core call sites.)

### Biometrics

```dart
if (await SukoonBiometric.prompt(context, reason: 'تأكيد الدفع')) { … }
final ok = await SukoonBiometric.authenticate();          // plain bool
final outcome = await SukoonBiometric.authenticateDetailed(); // + Arabic reason
```

`prompt` shows the Sukoon sheet first, then the OS dialog, then an
Island confirmation. `SukoonBiometricSheet` is embeddable on its own.

### Permissions

```dart
final status = await SukoonPermissions.request(context, Permission.camera);
if (status.isGranted) { … }
await SukoonPermissions.requestAll(context, [Permission.camera, Permission.microphone]);
```

Already-granted returns instantly; otherwise an Arabic explanation
sheet precedes the OS dialog, and permanent denial offers
«فتح الإعدادات». Pass `context: null` for a bare OS request.

### Location

```dart
final snap = await SukoonLocation.current();        // never throws
print(snap.arabicCoordinates);                      // «٣٠٫٠٤٤٤، ٣١٫٢٣٥٧»
SukoonLocation.watch().listen((s) { … });
const SukoonLocationCard.live()                     // fetch + refresh card
SukoonLocation.arabicDistance(2400);                // «على بعد ٢٫٤ كم»
```

`demoFallback: true` returns a clearly-labelled Cairo demo point when
the platform has no location (screenshots/desktop).

### Share

```dart
await SukoonShare.text(context, 'جرّب سكون!');
await SukoonShare.link(context, Uri.parse('https://sukoon.app'));
await SukoonShare.filePaths(context, [receiptPath], text: 'إيصالك');
```

Success pops an Island «تمت المشاركة»; dismissal stays silent.

### Deep links

```dart
final watcher = SukoonDeepLinks.listen(context, onLink: (link) {
  router.go(link.route, extra: link.query);   // sukoon://wallet/send → /wallet/send
});
final first = await SukoonDeepLinks.initial();
```

### In-app review (right moment only)

```dart
await SukoonReview.maybeAsk(context, launchCount: launches, lastAskedAt: lastAsk);
await SukoonReview.openStore(appStoreId: '123456789'); // settings row
```

Gate: ≥3 launches, 90-day cooldown, never after reviewing, optional
«يعجبك التطبيق؟» warm-up sheet. Persist counts in your own storage.

### Background sync

```dart
@pragma('vm:entry-point')
void sukoonSyncDispatcher() {
  SukoonBackgroundSync.dispatcher((task, input) async {
    await MySync.run();
    return true;
  });
}

// in main():
await SukoonBackgroundSync.initialize(sukoonSyncDispatcher);
await SukoonBackgroundSync.registerPeriodic();       // 6h, network, battery-kind
await SukoonBackgroundSync.registerOnce(expedited: true);
SukoonBackgroundSync.announceComplete(context, center: center); // Island
await SukoonBackgroundSync.notifyComplete();         // from inside the handler
```

### System notifications (mirrored into Sukoon)

```dart
await SukoonSystemNotifications.init(
  center: center,
  contextProvider: () => navigatorKey.currentContext,
  onTap: (tap) => router.go(tap.payload ?? '/'),
);
await SukoonSystemNotifications.show(title: 'طلبك وصل', body: '…', category: 'الطلبات');
await SukoonSystemNotifications.schedule(
  at: DateTime.now().add(Duration(hours: 1)),
  title: 'تذكير', body: 'موعدك بعد ساعة',
);
await SukoonSystemNotifications.cancelAll();
```

Showing files the notification in your `SukoonNotifyCenter`; tapping it
marks it read and pops the Island. Scheduling is inexact by default
(no exact-alarm permission); `exact: true` for minute-critical
reminders.

## Limitations (honest list)

- **Not device-verified here.** This package is analyze- and unit-test
  verified; plugin behaviour on real Android/iOS hardware (biometric
  prompts, WorkManager timing, notification delivery) needs an
  on-device pass in a host app with the manifest/plist setup above.
- **Battery level is polled** (default 30 s) because `battery_plus`
  only streams state changes; `bindAdaptive` feeds the level through
  the adaptive controller's override, so clear
  `adaptive.batteryOverride` yourself if you cancel and want the
  platform channel to take over again.
- **Background sync cannot show the Island** (background isolate has
  no UI). Use `notifyComplete()` (system notification) inside the
  handler and/or `announceComplete()` when the app next foregrounds.
  iOS background execution is opportunistic and quota-limited.
- **Scheduled notifications** preserve the exact instant you pass;
  recurring wall-clock schedules across time-zone changes would need a
  device-timezone source this package does not bundle.
- **Review prompt visibility** is store-controlled; `ask()` returning
  true means "requested", not "seen".
- **Share result** on some platforms only reports success/dismissed
  coarsely; the Island confirmation follows the reported status.
- **Shake privacy** is a visual veil, not encryption — pair it with
  `SukoonBiometric.prompt` for real locking.

## Tests

```bash
flutter test     # pure-logic mapping/parsing/gate tests + widget tests
flutter analyze
```
