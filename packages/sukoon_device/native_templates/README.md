# Sukoon native templates — media & rich notifications (v21)

Copy-in templates, **not compiled in this repo** (no Gradle/Swift
toolchain in the build environment). The Dart side
(`lib/src/media_session.dart`) is guarded: until you wire the native
side, every call returns `false` / empty instead of crashing.
Full guide: `docs/MEDIA_NOTIFICATIONS.md` in the repo root.

## Files

| File | Platform | What |
|---|---|---|
| `SukoonMediaSessionService.kt` | Android | MediaSession + MediaStyle card; v21 queue/speed/shuffle/repeat |
| `SukoonRichNotifications.kt` | Android | Channels, badge, RemoteViews builder, RemoteInput reply receiver, progress, group summary, MethodChannel dispatch |
| `SukoonCallNotification.kt` | Android | CallStyle + full-screen intent incoming call |
| `res/layout/sukoon_notification_collapsed.xml` | Android | RemoteViews collapsed slab (sage glass, petal badge) |
| `res/layout/sukoon_notification_expanded.xml` | Android | RemoteViews expanded slab (+ progress row) |
| `res/drawable/sukoon_notification_bg.xml` | Android | Sage gradient + gold hairline background |
| `res/drawable/sukoon_petal_badge.xml` | Android | Petal + gold seed (plain shapes, RemoteViews-safe) |
| `res/drawable/sukoon_progress_bar.xml` | Android | Gold progress track |
| `SukoonNowPlaying.swift` | iOS app | MPNowPlayingInfoCenter + remote commands; v21 queue/speed/shuffle/repeat; Live Activity start/update |
| `SukoonLiveActivityWidget.swift` | iOS Widget Extension | Dynamic Island compact/minimal/expanded + lock-screen square art |
| `SukoonNotificationContentExtension.swift` | iOS Content Extension | Expanded notification card (big image, sage/gold) |

## Android steps

1. Copy the three `.kt` files into your app source; fix `package`.
   Copy `res/` into your app's `res/` (merge folders).
2. `AndroidManifest.xml` permissions (only what you use):

   ```xml
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
   <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
   <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
   <!-- only for full-screen incoming calls: -->
   <uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>
   ```

   Inside `<application>`:

   ```xml
   <receiver android:name=".SukoonNotificationActionReceiver"
       android:exported="false"/>
   <receiver android:name=".SukoonMediaReceiver"
       android:exported="false"/>
   <!-- your media foreground service, e.g.: -->
   <service android:name=".SukoonPlaybackService"
       android:foregroundServiceType="mediaPlayback"
       android:exported="false"/>
   ```

3. Wire the channels in `MainActivity.configureFlutterEngine`:

   ```kotlin
   val rich = MethodChannel(
       flutterEngine.dartExecutor.binaryMessenger,
       "sukoon/rich_notifications")
   SukoonRichNotifications.smallIconRes = R.drawable.ic_sukoon_seed
   SukoonRichNotifications.onAction = { id, actionId, reply, payload ->
       rich.invokeMethod("action", mapOf(
           "notificationId" to id, "actionId" to actionId,
           "replyText" to reply, "payload" to payload))
   }
   rich.setMethodCallHandler { call, result ->
       result.success(SukoonRichNotifications.dispatch(
           this, call.method, call.arguments, contentIntent()))
   }
   ```

   Wire `sukoon/media_session` the same way to
   `SukoonMediaNotifications.mediaNotification(...)` (pass the v21
   `queueTitle/queueItems/queueIndex/playbackSpeed/shuffle/repeatMode`
   payload values through) and forward its `onCommand`/`onSeek`
   callbacks as `invokeMethod("command", name)` / `("seek", ms)`.

4. Create channels once at startup from Dart
   (`SukoonRichNotifications.createChannels(SukoonNotificationChannels.presets)`).
   Remember: after first creation the user owns importance/sound/
   vibration in system settings.

### RemoteViews limits (honesty)

RemoteViews is a **slab inside the system's notification**, not a
restyle of the shade: Android keeps the header row (app name, time,
chevron), action buttons and reply field; only a small view set is
allowed (no ConstraintLayout/custom views); there is no blur or
refraction; collapsed content is cropped around 64dp and expanded
around 256dp; custom fonts are effectively system families only.
`DecoratedCustomViewStyle` is the maximum the platform allows —
that is what the builder uses.

### Badge honesty

Android has no universal badge-count API. `setBadgeCount` stores the
count and stamps `Notification.setNumber`; whether a number or just
a dot appears depends on the launcher and the channel's
`showBadge`. iOS has the true app-icon badge.

### Full-screen call honesty

Android 14+ auto-grants `USE_FULL_SCREEN_INTENT` only to calling/
alarm apps; others must send the user to special app-access
settings, and it can be revoked. Without it the CallStyle
notification still posts as heads-up. Pass a `fullScreenIntent`
(opening your `showWhenLocked` call activity) to
`SukoonCallNotification.show` for the takeover behaviour.

## iOS steps

1. Add `SukoonNowPlaying.swift` to the app target. Enable Background
   Modes: Audio; Info.plist `NSSupportsLiveActivities = YES`.
2. Wire `sukoon/media_session` to `SukoonNowPlaying.update(...)`
   (pass v21 `playbackSpeed/shuffle/repeatMode/queueTitle/
   queueIndex/queueCount`) and
   `SukoonMusicLiveActivity.startOrUpdate(...)`; forward commands as
   `invokeMethod("command", name)`.
3. Widget Extension target (Include Live Activity): add
   `SukoonLiveActivityWidget.swift`, register
   `SukoonMusicLiveActivityWidget()` in the `WidgetBundle`, share an
   App Group with the app, and write current square artwork to
   `<AppGroup>/sukoon_now_playing_art.jpg` per track (a Live
   Activity cannot receive a `UIImage` in its content state).
   `SukoonMusicAttributes` must match in both targets — share one
   file via target membership if you can.
4. Notification Content Extension target: add
   `SukoonNotificationContentExtension.swift`, set category
   `SUKOON_RICH` in its Info.plist (see file header), and register
   the category + actions in the app:

   ```swift
   let reply = UNTextInputNotificationAction(
       identifier: "reply", title: "رد",
       options: [], textInputButtonTitle: "إرسال",
       textInputPlaceholder: "اكتب ردّك…")
   let read = UNNotificationAction(
       identifier: "read", title: "تمت القراءة", options: [])
   let category = UNNotificationCategory(
       identifier: "SUKOON_RICH", actions: [reply, read],
       intentIdentifiers: [], options: [])
   UNUserNotificationCenter.current()
       .setNotificationCategories([category])
   ```

   In `UNUserNotificationCenterDelegate.didReceive`, forward
   `response.actionIdentifier` and, for
   `UNTextInputNotificationResponse`, `userText` to Dart as
   `invokeMethod("action", ...)` on `sukoon/rich_notifications` —
   that is `SukoonRichNotifications.actionEvents`. Set
   `UIApplication.shared.applicationIconBadgeNumber` for
   `setBadgeCount`/`clearBadgeCount` (request badge permission).

### iOS limits (honesty)

No notification channels, no custom collapsed banner (the content
extension only renders the expanded long-press view), Dynamic
Island region shapes/sizes are the system's, and Live Activity
updates are rate-limited — update on state change, not per second.
