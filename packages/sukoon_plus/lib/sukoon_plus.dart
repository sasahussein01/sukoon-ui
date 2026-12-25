// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Plus — the mega adapter package for Sukoon UI v12.
///
/// One optional package wiring the integrations most apps eventually
/// need, Arabic RTL first, with a strict contract: **guarded APIs and
/// mock/demo mode by default**. Nothing here crashes because an
/// account, a device capability, a permission or a config value is
/// missing; each integration opts into live mode explicitly.
///
/// Inside:
/// - **AI**: OpenAI / Anthropic / Gemini streaming chat clients (plain
///   `http`, SSE parsing, deterministic Arabic mock, key-provider
///   abstraction) + provider card/picker/chat panel.
/// - **Payments**: `in_app_purchase` bridge with a pure purchase state
///   machine and mock store, paywall UI, and a guarded Stripe Payment
///   Sheet launcher.
/// - **Ads**: guarded `google_mobile_ads` init, mock banner/native
///   cards, real banner/native once configured.
/// - **Observability**: analytics abstraction (memory/console/Firebase
///   sinks, funnels) and a guarded Sentry crash bridge.
/// - **Voice**: `flutter_tts` + `speech_to_text` Arabic bridges wired
///   to the core `SukoonVoiceOrb`.
/// - **Device**: device/package/Wi-Fi info, geocoding, link opening,
///   and `SukoonBrowserScreen` (webview with a Sukoon island bar).
/// - **Hardware**: BLE scanner interface + mock UI (flutter_blue_plus
///   conflicts with network_info_plus — see README) and a real guarded
///   NFC reader.
/// - **Media/system**: Chewie `SukoonVideoPlayer`, audio_service
///   background handler skeleton, home-widget data bridge, quick
///   actions, guarded background service.
/// - **Directions**: pure steps/ETA model + Arabic directions card
///   that pairs with sukoon_maps.
///
/// ```dart
/// import 'package:sukoon_plus/sukoon_plus.dart';
///
/// // Works instantly, no keys:
/// SukoonAiChatPanel()
/// SukoonPaywall()
/// SukoonPlusVoicePanel()
/// SukoonDirectionsCard()
/// ```
library;

export 'src/ads/ads.dart';
export 'src/ai/ai.dart';
export 'src/ai/ai_ui.dart';
export 'src/common/guarded.dart';
export 'src/device/browser.dart';
export 'src/device/device.dart';
export 'src/directions/directions.dart';
export 'src/hardware/hardware.dart';
export 'src/media/media.dart';
export 'src/observability/analytics.dart';
export 'src/observability/crash.dart';
export 'src/payments/payments.dart';
export 'src/payments/stripe_bridge.dart';
export 'src/voice/voice.dart';
