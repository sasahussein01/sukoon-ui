// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Backend Plus — optional Appwrite, PocketBase, GraphQL,
/// Socket.IO, MQTT and Algolia/Typesense search adapters for Sukoon UI.
///
/// One import, six guarded adapters, zero crashes without config:
///
/// ```dart
/// import 'package:sukoon_backend_plus/sukoon_backend_plus.dart';
///
/// final appwrite = SukoonAppwrite.init(
///   endpoint: const String.fromEnvironment('APPWRITE_ENDPOINT'),
///   projectId: const String.fromEnvironment('APPWRITE_PROJECT'),
/// );
/// final pocket = SukoonPocketBase.init(
///   baseUrl: const String.fromEnvironment('POCKETBASE_URL'));
/// final search = SukoonSearch.mock(); // or .algolia(...) / .typesense(...)
/// ```
///
/// No config = graceful demo/mock mode: in-memory auth, Arabic seed
/// rows, echo sockets, loopback MQTT, local search — see the README.
/// Companion to `sukoon_backend` (Supabase + Firebase).
library;

export 'src/plus_core.dart';
export 'src/sukoon_appwrite.dart';
export 'src/sukoon_graphql.dart';
export 'src/sukoon_mqtt.dart';
export 'src/sukoon_pocketbase.dart';
export 'src/sukoon_search.dart';
export 'src/sukoon_socketio.dart';
