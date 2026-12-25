// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Store — the optional storage/DI adapter for Sukoon UI v12.
///
/// Typed key-value storage (Hive CE on device, in-memory fallback for
/// tests/web), a TTL cache with stale-on-error behaviour, persisted
/// settings, a guarded secure vault for tokens, and calm get_it helpers.
///
/// ```dart
/// import 'package:sukoon_store/sukoon_store.dart';
///
/// await SukoonDI.setupStorage();
/// final store = SukoonDI.get<SukoonStore>();
/// await store.setString('name', 'سارة');
/// ```
///
/// Contract: reads return defaults instead of throwing, writes report
/// success as `bool`, and opening storage falls back to memory rather
/// than crashing startup. (No drift: it needs code generation — see
/// README for the reasoning and a template if you want it.)
library;

export 'src/backends.dart';
export 'src/cache.dart';
export 'src/di.dart';
export 'src/secure_vault.dart';
export 'src/store.dart';
