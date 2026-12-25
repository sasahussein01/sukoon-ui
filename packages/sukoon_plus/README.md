# Sukoon Plus — سكون بلس

The mega adapter package for **Sukoon UI v12**: AI providers, payments,
ads, crash/analytics, voice, device, in-app browser, BLE/NFC, video,
background audio, home widgets, quick actions, background service and
directions UI — Arabic RTL first.

**Contract: guarded APIs, mock/demo mode by default.** Nothing here
crashes because an account, a device capability, a permission or a
config value is missing. Every integration starts in
`SukoonPlusMode.mock` (deterministic Arabic demo data, no network, no
keys, no permissions) and opts into `SukoonPlusMode.live` explicitly,
per integration. Even in live mode, failures degrade to a status or a
mock fallback instead of throwing into your UI.

## Install

Optional monorepo package (`publish_to: none`); depend on it by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v12
  sukoon_plus:
    path: ../sukoon-ui-v12/packages/sukoon_plus
```

```dart
import 'package:sukoon_plus/sukoon_plus.dart';

// All of these work instantly — no keys, no accounts:
SukoonAiChatPanel()
SukoonPaywall()
SukoonPlusVoicePanel()
SukoonDirectionsCard()
SukoonBannerAdCard()
```

See `example/main.dart` for every integration on one screen.

## Dependencies (verified latest on pub.dev, 2026-12-24)

| Package | Version | Used for |
|---|---|---|
| `http` | ^1.7.0 | AI streaming clients |
| `in_app_purchase` | ^3.3.2 | Store payments |
| `flutter_stripe` | ^17.0.0 | Stripe Payment Sheet |
| `google_mobile_ads` | ^9.3.0 | AdMob banner/native |
| `sentry_flutter` | ^10.10.0 | Crash reporting |
| `firebase_analytics` | ^13.2.0 | Analytics sink (firebase_core resolves to 5.3.0, matching `sukoon_backend`) |
| `flutter_tts` | ^4.2.5 | Arabic text-to-speech |
| `speech_to_text` | ^7.5.0 | Arabic speech recognition |
| `device_info_plus` | ^13.3.0 | Device info |
| `package_info_plus` | ^10.2.2 | App info |
| `url_launcher` | ^6.3.3 | External links |
| `webview_flutter` | ^4.14.1 | In-app browser |
| `geocoding` | ^5.1.0 | Address ⇄ coordinates |
| `network_info_plus` | ^8.2.2 | Wi-Fi info |
| `nfc_manager` | ^4.4.0 | NFC reader |
| `chewie` | ^1.18.1 | Video player UI |
| `video_player` | ^2.14.1 | Video engine |
| `audio_service` | ^0.18.19 | Background audio |
| `home_widget` | ^0.11.0 | Home-screen widgets |
| `quick_actions` | ^1.1.1 | App-icon shortcuts |
| `flutter_background_service` | ^5.1.0 | Background service |
| `material_ui` | ^1.14.0 | Direct dep: chewie/flutter_stripe build on it; `SukoonVideoPlayer` wraps Chewie in a material_ui `Theme` derived from the Sukoon scheme |

**Dropped: `flutter_blue_plus` (2.3.17, latest).** It cannot resolve
together with `network_info_plus` 8.2.2: `flutter_blue_plus_linux →
bluez → dbus ^0.6.0/^0.7.0` vs `network_info_plus → nm → dbus
^0.8.0` (verified with `flutter pub get`). Rather than pinning an
older `network_info_plus`, BLE ships as an interface
(`SukoonBleScanner`) + mock scanner/UI, with drop-in wiring below.
Everything else above resolves together in one `pub get`.

> This is a heavy package by design. If you only need one area, the
> sibling packages (`sukoon_maps`, `sukoon_media`, `sukoon_device`,
> `sukoon_backend`, `sukoon_store`) are lighter. Adding `sukoon_plus`
> pulls every plugin above into your app's native build, including
> ones you keep in mock mode.

---

## 1. AI providers — OpenAI / Anthropic / Gemini

Streaming chat over plain `http` with SSE parsing
(`SukoonSseParser`, `sukoonAiDeltaText`), pure request builders
(`SukoonAiRequests`), model lists (`SukoonAiModels`, replaceable),
`SukoonAiProviderCard`, `SukoonAiProviderPicker`, `SukoonAiChatPanel`.

```dart
final client = SukoonAiClient(
  config: SukoonAiConfig(
    mode: SukoonPlusMode.live,
    // Keys come from YOUR secure storage / backend — never hardcode.
    keyProvider: (provider) => secureStore.read(provider.keyName),
  ),
);
await for (final chunk in client.streamChat(
  provider: SukoonAiProvider.anthropic,
  modelId: 'claude-sonnet-4-5',
  messages: [SukoonAiMessage.user('لخّص هذا النص')],
)) {
  buffer.write(chunk.textDelta);
}
```

Key storage: implement `SukoonAiKeyStore` over
`flutter_secure_storage` (already used by `sukoon_store`'s vault):

```dart
class SecureKeyStore implements SukoonAiKeyStore {
  final _storage = const FlutterSecureStorage();
  @override
  Future<String?> read(SukoonAiProvider p) => _storage.read(key: p.keyName);
  @override
  Future<void> write(SukoonAiProvider p, String key) =>
      _storage.write(key: p.keyName, value: key);
  @override
  Future<void> delete(SukoonAiProvider p) => _storage.delete(key: p.keyName);
}
```

**Platform setup:** Android `INTERNET` permission. No iOS keys.

**Honest limits:** a key shipped in a mobile app can be extracted —
for production, proxy through your own backend (`baseUrlOverride`)
and keep keys server-side. Default model ids are editable defaults;
verify current ids/pricing with each provider. No function-calling,
vision input or embeddings yet — text chat streaming only. On any
error (no key, HTTP failure) the client streams the Arabic mock reply
flagged `isMock: true` instead of throwing; check that flag if you
must distinguish.

## 2. Payments

### In-app purchase (`SukoonPayments`, `SukoonPaywall`, `SukoonProductCard`)

Pure purchase state machine (`sukoonPurchaseReduce`) + mock store by
default; live mode bridges `in_app_purchase` (product query, buy
consumable/non-consumable/subscription, restore, complete, optional
`verifyPurchase` server check before granting).

```dart
final payments = SukoonPayments(
  config: SukoonPaymentsConfig(
    mode: SukoonPlusMode.live,
    productIds: {'sukoon_plus_monthly', 'sukoon_plus_yearly'},
    verifyPurchase: (id, purchaseId) => myServer.verify(id, purchaseId),
  ),
);
```

**Platform setup:** create the products in Play Console / App Store
Connect with exactly these ids; Android needs the
`com.android.vending.BILLING` permission (added by the plugin) and a
signed release build on a real device to test; iOS needs the In-App
Purchase capability and a sandbox tester account.

**Honest limits:** client-side granting without `verifyPurchase` is
demo-grade — verify receipts/entitlements on your server. Subscription
state (renewal, grace, refunds) needs store server notifications;
this bridge only handles the purchase flow.

### Stripe (`SukoonStripe`, `SukoonStripeCard`)

Guarded Payment Sheet launcher. Only the **publishable** key
(`pk_…`) goes in the app; your server creates the PaymentIntent and
returns its client secret.

```dart
final stripe = SukoonStripe(
  config: SukoonStripeConfig(
    mode: SukoonPlusMode.live,
    publishableKey: 'pk_live_…',
    merchantDisplayName: 'متجر سكون',
  ),
);
final outcome = await stripe.pay(
  clientSecretProvider: () => myServer.createPaymentIntent(amount: 4900),
);
```

**Platform setup:** Android — `FlutterFragmentActivity` in
`MainActivity`, minSdk per flutter_stripe docs, ProGuard rules if you
shrink; iOS — Apple Pay merchant id + entitlement if you enable it,
URL scheme for redirect payment methods.

**Honest limits:** no server code is included — you must build the
PaymentIntent endpoint. Card data never touches your app (Stripe
sheet), which is the point; do not collect raw card numbers yourself.

## 3. Ads (`SukoonAds`, `SukoonBannerAdCard`, `SukoonNativeAdCard`)

Mock cards by default. Live mode initializes `google_mobile_ads`
(guarded) and loads a real banner; native ads load once you register
a platform factory and pass `nativeFactoryId`.

**Platform setup (required for live ads, the app crashes at startup
without the app id):**

Android `AndroidManifest.xml` inside `<application>`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>
```

iOS `Info.plist`: `GADApplicationIdentifier` with your app id, plus
`SKAdNetworkItems` per Google's docs. Native ads additionally need a
`NativeAdFactory` implementation registered in `MainActivity` /
`AppDelegate` under the same `factoryId` you pass in config.

**Honest limits:** no interstitial/rewarded formats yet (banner +
native only). Consent (UMP/GDPR) and ATT prompts are your app's job
before requesting ads in regulated regions.

## 4. Crash & analytics

### Sentry (`SukoonCrash`)

Without a DSN: local breadcrumb log only, app runs normally. With
`SukoonCrashConfig(mode: live, dsn: …)`, `crash.init(appRunner)`
wraps your app in `SentryFlutter.init`; `breadcrumb()`,
`captureException()`, `captureMessage()` are guarded no-ops until
initialized.

**Platform setup:** none required beyond the DSN (native crash
symbolication/dSYM upload is a release-pipeline step in Sentry's
docs).

### Analytics (`SukoonAnalytics`)

One facade over sinks: `SukoonMemoryAnalyticsSink` (default, debug
card included), `SukoonConsoleAnalyticsSink`,
`SukoonFirebaseAnalyticsSink` (real `firebase_analytics`, guarded —
silently no-ops if Firebase was never initialized), or your own
`SukoonAnalyticsSink`. Event names are sanitized to Firebase rules;
`funnelStep()` + `funnelCompletion()` track conversion funnels.

Mixpanel (or Amplitude/PostHog/…) wiring — no extra forced dep:

```dart
class MixpanelSink implements SukoonAnalyticsSink {
  MixpanelSink(this._mixpanel);
  final Mixpanel _mixpanel; // from mixpanel_flutter, added by YOUR app
  @override String get nameAr => 'Mixpanel';
  @override Future<void> log(SukoonAnalyticsEvent e) =>
      _mixpanel.track(e.name, properties: e.parameters);
  @override Future<void> setUserId(String? id) async =>
      id == null ? _mixpanel.reset() : _mixpanel.identify(id);
  @override Future<void> setUserProperty(String n, String? v) async =>
      _mixpanel.getPeople().set(n, v);
}
```

**Platform setup (Firebase):** `google-services.json` (Android) /
`GoogleService-Info.plist` (iOS) + `Firebase.initializeApp()` before
adding the sink — `sukoon_backend` already wires this with matching
versions (firebase_core 5.3.0).

**Honest limits:** the memory sink is for debug/tests, not reporting.
Firebase event parameters must be String/num/bool.

## 5. Voice (`SukoonVoice`, `SukoonPlusVoicePanel`)

`flutter_tts` + `speech_to_text`, Arabic `ar-EG`/`ar_EG` by default,
wired to the core `SukoonVoiceOrb` (state + normalized sound level).
Mock mode simulates listening (deterministic Arabic phrase) and
speaking, so the panel works with no permission at all.

**Platform setup (live mode):**

Android `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
<queries>
  <intent>
    <action android:name="android.speech.RecognitionService"/>
  </intent>
</queries>
```

iOS `Info.plist`: `NSMicrophoneUsageDescription` and
`NSSpeechRecognitionUsageDescription` (Arabic strings recommended).

**Honest limits:** recognition quality/availability depends on the
device's speech engine and installed Arabic language packs; TTS voices
vary by device. Request microphone permission in your app flow before
live listening.

## 6. Device, links, browser, geocoding, Wi-Fi

- `SukoonDeviceInfo` / `SukoonDeviceInfoCard`: device + app + Wi-Fi
  snapshot, each source guarded independently.
- `SukoonLinks.open/call/email/whatsapp`: guarded external links.
- `SukoonBrowserScreen`: webview_flutter with a floating Sukoon
  island bar (HTTPS lock, host, progress, back/reload/open-external).
  `enableWebView: false` renders a calm placeholder (tests/previews).
  `sukoonNormalizeUrl` turns bare domains into https and free text
  into a search.
- `SukoonGeocoder`: address ⇄ coordinates with Arabic locale, Cairo
  mock by default.

**Platform setup:** Android `INTERNET` for the browser. Wi-Fi SSID on
Android 8+ requires location permission + GPS on, and iOS requires the
Access Wi-Fi Information capability + location authorization —
otherwise `wifiName` is simply null. Geocoding uses the OS geocoder
(no API key; availability varies, results are best-effort). iOS
`Info.plist` needs `LSApplicationQueriesSchemes` entries for
`tel`/`mailto` detection in some flows.

**Honest limits:** the browser is a simple in-app webview — no tabs,
downloads, or file-upload handling. Cleartext http pages may be
blocked by platform policy.

## 7. Hardware — BLE & NFC

### BLE (`SukoonBleScanner`, `SukoonMockBleScanner`, `SukoonBleScannerCard`)

Interface + mock UI (see the dependency-conflict note above). If your
app's dependency set allows `flutter_blue_plus`, implement the
interface in your app:

```dart
class RealBleScanner implements SukoonBleScanner {
  @override
  SukoonPlusStatus get status => SukoonPlusStatus.ready;

  @override
  Stream<List<SukoonBleDevice>> scan({Duration timeout = const Duration(seconds: 8)}) {
    FlutterBluePlus.startScan(timeout: timeout);
    return FlutterBluePlus.scanResults.map(
      (results) => sukoonSortBleDevices([
        for (final r in results)
          SukoonBleDevice(
            id: r.device.remoteId.str,
            nameAr: r.advertisementData.advName.isEmpty
                ? 'جهاز غير مسمّى'
                : r.advertisementData.advName,
            rssi: r.rssi,
            isConnectable: r.advertisementData.connectable,
          ),
      ]),
    );
  }

  @override
  Future<void> stop() => FlutterBluePlus.stopScan();
}
```

**Platform setup (real BLE):** Android `BLUETOOTH_SCAN` /
`BLUETOOTH_CONNECT` (+ location on older Android), iOS
`NSBluetoothAlwaysUsageDescription`. Request permissions before
scanning.

### NFC (`SukoonNfcReader`, `SukoonNfcCard`)

Real `nfc_manager` bridge, guarded: availability check, session
start/stop, Arabic card; mock simulation by default.

**Platform setup:** Android `android.permission.NFC` + a
`uses-feature` for `android.hardware.nfc` (required=false if NFC is
optional); iOS needs the Near Field Communication Tag Reading
capability/entitlement and `NFCReaderUsageDescription`.

**Honest limits:** this reads tag presence only — NDEF parsing,
writing, and payment-card protocols are out of scope. iOS shows the
system NFC sheet; there is no silent background reading.

## 8. Media & system

- `SukoonVideoPlayer`: Chewie + video_player, petal corner, Arabic
  title, calm poster on error/`enablePlayer: false`.
- `SukoonAudioHandler` + `sukoonInitBackgroundAudio`: audio_service
  queue/playback-state/notification skeleton; actual decoding is
  delegated to your player via callbacks (e.g. just_audio from
  `sukoon_media`).
- `SukoonHomeWidget`: save data + update home-screen widgets, with an
  in-memory mock mirror.
- `SukoonQuickActions`: app-icon shortcuts with Arabic defaults.
- `SukoonBackgroundService`: guarded configure/start/invoke/on.

**Platform setup:**

- Video: Android `INTERNET`; iOS ATS for non-https streams.
- Background audio: Android manifest service + receiver entries and
  `AudioServiceActivity` per audio_service docs; iOS Background Modes
  → Audio. Without this, `sukoonInitBackgroundAudio` returns null
  instead of crashing — but no notification will appear.
- Home widgets: you must still write the native widget (Android
  `AppWidgetProvider`/Glance, iOS WidgetKit extension + App Group);
  this bridge only moves data and triggers updates.
- Quick actions: icon names must exist as Android drawables / iOS
  assets; max ~4 shortcuts.
- Background service: the entry point must be a top-level function in
  your app annotated `@pragma('vm:entry-point')`, plus Android
  foreground-service permissions/types and iOS background modes per
  flutter_background_service docs. iOS background execution is
  heavily limited by the OS (short fetch windows) — design for it.

**Honest limits:** the audio handler is a skeleton (no decoder, no
gapless/crossfade). Home-widget and background-service native halves
are yours to write; the bridges keep Dart-side code guarded and
testable in mock mode.

## 9. Directions (`SukoonRoute`, `SukoonDirectionsCard`)

Pure steps/ETA model: maneuvers with Arabic labels/icons (including
`SukoonManeuverStyle.fromOsrm`), total distance/duration, traffic
delay, arrival time, progress. Cairo mock route included. Pair with
`sukoon_maps` for the map itself; feed steps from OSRM/Google/your
server — no routing dependency is forced.

**Honest limits:** no live traffic, rerouting, or turn-by-turn voice
guidance; ETA is only as good as the durations you feed it.

---

## What's real vs interface/mock

| Area | Real code | Mock/interface |
|---|---|---|
| AI | 3 streaming clients, SSE, request builders, UI | Deterministic mock reply (default) |
| IAP | Full bridge + state machine + paywall | Mock store (default) |
| Stripe | Payment Sheet launcher + card | Mock pay (default); server endpoint is yours |
| Ads | Init + real banner + real native (with factory) | Mock cards (default) |
| Sentry | Guarded init/breadcrumbs/capture | Local log without DSN |
| Analytics | Facade, memory/console/Firebase sinks, funnels | Mixpanel = documented custom sink |
| Voice | TTS + STT bridges + orb panel | Mock listen/speak (default) |
| Device/browser/geo/Wi-Fi | All bridges + browser screen | Mock snapshot/placeholder modes |
| BLE | Scanner UI, sorting, signal model | Interface + mock (dep conflict, see above) |
| NFC | Real reader bridge + card | Mock tag (default) |
| Video | Chewie player + fallback poster | Poster mode for tests |
| Background audio | Handler skeleton + guarded init | Decoder delegated to your player |
| Home widget / quick actions / bg service | Guarded bridges | Native halves are yours; mock mirrors |
| Directions | Model, ETA math, card | Cairo mock route |

## Tests

```bash
flutter analyze   # clean
flutter test      # unit (SSE fixtures ×3, state machine, analytics,
                  # directions, parsers) + widget tests for every card
```

All tests run with mock data — no network, accounts, devices or
permissions.
