// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Data — optional adapters that connect Sukoon UI to the real
/// world: network, live sockets, routing, state and Markdown.
///
/// The core `sukoon_ui` package stays dependency-light; add this
/// package only when you want the integrations:
///
/// * [SukoonApiClient] — Dio with auth, retries + backoff, ETag cache,
///   Arabic errors on the Island, typed `get`/`post` helpers.
/// * [SukoonLiveStream] — reconnecting WebSocket, JSON messages,
///   Island status, agent-token streaming.
/// * [SukoonRouter] — go_router factory: Sukoon page transitions,
///   auth-guard redirects, pill-nav shell.
/// * [SukoonProviders] / [SukoonRiverpodApp] — Riverpod preset,
///   dark-mode and adaptive providers wired into an app shell.
/// * [SukoonMarkdown] — Markdown in Sukoon typography, RTL-first,
///   code blocks with copy, link taps on the Island.
///
/// * SukoonBloc* — flutter_bloc calm states, guarded Cubit, observer.
/// * SukoonI18n — easy_localization ar/en wiring + sample translations.
/// * SukoonMoney / sukoonRelativeTime / SukoonTimeZones — intl+timezone.
///
/// Everything is guarded graceful and Arabic by default.
library;

export 'src/sukoon_api_client.dart';
export 'src/sukoon_bloc.dart';
export 'src/sukoon_i18n.dart';
export 'src/sukoon_time.dart';
export 'src/sukoon_backoff.dart';
export 'src/sukoon_island_feedback.dart';
export 'src/sukoon_live_stream.dart';
export 'src/sukoon_markdown.dart';
export 'src/sukoon_providers.dart';
export 'src/sukoon_router.dart';
