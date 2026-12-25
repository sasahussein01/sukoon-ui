# Changelog

## 12.0.0

- Initial release of Sukoon Plus, the mega adapter package for
  Sukoon UI v12. Guarded APIs with mock/demo mode by default across
  every integration; Arabic RTL UI throughout.
- AI: OpenAI / Anthropic / Gemini streaming chat clients over plain
  `http` with SSE parsing, pure request builders, replaceable model
  lists, key-provider/secure-store abstraction (never hardcoded),
  deterministic Arabic mock replies, provider card/picker and a
  streaming chat panel.
- Payments: `in_app_purchase` bridge with a pure purchase state
  machine, mock store, Arabic paywall/product cards, optional server
  verification hook; guarded Stripe Payment Sheet launcher + card
  (publishable key only, client secret from your server).
- Ads: guarded `google_mobile_ads` init, mock banner/native cards,
  real banner and real native (with a registered platform factory)
  once configured.
- Observability: analytics facade with memory/console/Firebase
  Analytics sinks, event-name sanitization, funnels and a debug card;
  guarded Sentry crash bridge with local breadcrumb log.
- Voice: `flutter_tts` + `speech_to_text` Arabic bridges wired to the
  core `SukoonVoiceOrb`, mock listen/speak without permissions.
- Device: device/package/Wi-Fi info snapshot + card, geocoding
  helpers, guarded link opening (web/phone/email/WhatsApp), and
  `SukoonBrowserScreen` — webview_flutter with a Sukoon island bar.
- Hardware: BLE scanner interface + mock scanner/UI
  (`flutter_blue_plus` 2.3.17 cannot resolve with
  `network_info_plus` 8.2.2 — dbus conflict; wiring documented), and
  a real guarded NFC reader via `nfc_manager`.
- Media/system: Chewie `SukoonVideoPlayer`, audio_service background
  handler skeleton with guarded init, home-widget data bridge, quick
  actions bridge, guarded background-service bridge.
- Directions: pure steps/ETA model (OSRM maneuver mapping, traffic
  delay, arrival time) and Arabic directions card pairing with
  sukoon_maps.
- All dependency versions verified as latest on pub.dev
  (2026-12-24) and resolving together; `flutter analyze` clean,
  unit + widget tests green with mock data only.
