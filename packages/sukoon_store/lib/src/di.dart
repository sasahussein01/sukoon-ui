// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// حقن التبعيات — calm get_it helpers: registration is idempotent
// (re-registering replaces instead of throwing), lookups can be
// guarded, and one call wires the whole Sukoon storage stack.

import 'package:get_it/get_it.dart';

import 'cache.dart';
import 'secure_vault.dart';
import 'store.dart';

/// مساعدات get_it بأسلوب سكون.
///
/// ```dart
/// await SukoonDI.setupStorage();
/// final store = SukoonDI.get<SukoonStore>();
/// SukoonDI.lazy<MyApi>(() => MyApi(store));
/// ```
abstract final class SukoonDI {
  /// The shared container (get_it's global instance).
  static GetIt get instance => GetIt.instance;

  /// تسجيل نسخة جاهزة — replaces any previous registration of [T]
  /// (handy in tests / hot restart) instead of throwing.
  static void singleton<T extends Object>(T value, {String? name}) {
    if (instance.isRegistered<T>(instanceName: name)) {
      instance.unregister<T>(instanceName: name);
    }
    instance.registerSingleton<T>(value, instanceName: name);
  }

  /// تسجيل كسول — created on first [get], then cached.
  static void lazy<T extends Object>(T Function() create, {String? name}) {
    if (instance.isRegistered<T>(instanceName: name)) {
      instance.unregister<T>(instanceName: name);
    }
    instance.registerLazySingleton<T>(create, instanceName: name);
  }

  /// تسجيل مصنع — a fresh instance on every [get].
  static void factory<T extends Object>(T Function() create, {String? name}) {
    if (instance.isRegistered<T>(instanceName: name)) {
      instance.unregister<T>(instanceName: name);
    }
    instance.registerFactory<T>(create, instanceName: name);
  }

  static T get<T extends Object>({String? name}) =>
      instance.get<T>(instanceName: name);

  /// بحث آمن — null instead of throwing when [T] was never registered.
  static T? tryGet<T extends Object>({String? name}) =>
      instance.isRegistered<T>(instanceName: name)
      ? instance.get<T>(instanceName: name)
      : null;

  static bool isRegistered<T extends Object>({String? name}) =>
      instance.isRegistered<T>(instanceName: name);

  /// إعداد حزمة التخزين كاملة في سطر واحد: store + cache + vault +
  /// settings, all registered as singletons and returned for convenience.
  /// Pass [store] to inject a memory store in tests.
  static Future<
    ({SukoonStore store, SukoonCache cache, SukoonSecureVault vault})
  >
  setupStorage({SukoonStore? store, SukoonSecureVault? vault}) async {
    final SukoonStore resolvedStore = store ?? await SukoonStore.open();
    final SukoonCache cache = SukoonCache(resolvedStore);
    final SukoonSecureVault resolvedVault = vault ?? SukoonSecureVault();
    singleton<SukoonStore>(resolvedStore);
    singleton<SukoonCache>(cache);
    singleton<SukoonSecureVault>(resolvedVault);
    singleton<SukoonSettings>(SukoonSettings(resolvedStore));
    return (store: resolvedStore, cache: cache, vault: resolvedVault);
  }

  /// تصفير الحاوية — tests / account switch. Guarded, never throws.
  static Future<void> reset() async {
    try {
      await instance.reset();
    } catch (_) {}
  }
}
