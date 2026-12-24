// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Backend — optional Supabase + Firebase adapters for Sukoon UI.
///
/// One import, two guarded adapters, zero crashes without config:
///
/// ```dart
/// import 'package:sukoon_backend/sukoon_backend.dart';
///
/// final backend = await SukoonSupabase.init(
///   url: const String.fromEnvironment('SUPABASE_URL'),
///   anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
/// );
/// // …or: final backend = await SukoonFirebase.init(options: …);
///
/// runApp(SukoonApp(
///   island: true,
///   home: SukoonAuthGate(
///     adapter: backend,
///     homeBuilder: (context, user) => HomePage(user: user),
///   ),
/// ));
/// ```
///
/// No config (or a failed init) = graceful demo mode: in-memory auth,
/// Arabic seed streams, simulated push/upload — see the README.
library;

export 'src/backend_core.dart';
export 'src/sukoon_auth_widgets.dart';
export 'src/sukoon_firebase.dart';
export 'src/sukoon_supabase.dart';
