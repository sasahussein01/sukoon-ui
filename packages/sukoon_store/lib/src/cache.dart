// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// ذاكرة مؤقتة بمهلة — TTL cache on top of SukoonStore: fresh values are
// served instantly, stale ones refetch, and a failed refetch falls back
// to the stale value instead of an error screen (calm offline-first).

import 'dart:convert';

import 'store.dart';

/// كاش بمهلة صلاحية — JSON values with expiry, stored under a key prefix
/// so it never collides with settings in the same [SukoonStore].
class SukoonCache {
  SukoonCache(this._store, {this.prefix = 'sukoon.cache.'});

  final SukoonStore _store;
  final String prefix;

  String _key(String key) => '$prefix$key';

  /// Stores [value] (JSON-encodable) fresh for [ttl].
  Future<bool> put(String key, Object? value, {required Duration ttl}) async {
    final int expiresAt = DateTime.now().add(ttl).millisecondsSinceEpoch;
    return _store.setJson(_key(key), <String, Object?>{
      'v': jsonEncode(value),
      'exp': expiresAt,
    });
  }

  /// Returns the cached value when present and unexpired, else null.
  /// With [allowStale] an expired value is returned too (offline mode).
  Future<Object?> get(String key, {bool allowStale = false}) async {
    final Map<String, Object?>? entry = await _store.getJson(_key(key));
    if (entry == null) return null;
    final Object? exp = entry['exp'];
    final bool fresh =
        exp is num && DateTime.now().millisecondsSinceEpoch < exp;
    if (!fresh && !allowStale) return null;
    try {
      final Object? raw = entry['v'];
      return raw is String ? jsonDecode(raw) : null;
    } catch (_) {
      return null;
    }
  }

  /// هل توجد قيمة صالحة (غير منتهية)؟
  Future<bool> isFresh(String key) async =>
      await get(key) != null || await _hasFreshNull(key);

  Future<bool> _hasFreshNull(String key) async {
    final Map<String, Object?>? entry = await _store.getJson(_key(key));
    final Object? exp = entry?['exp'];
    return exp is num && DateTime.now().millisecondsSinceEpoch < exp;
  }

  /// النمط الأساسي: قيمة صالحة ← أعدها؛ منتهية/غائبة ← اجلب بـ[fetcher]
  /// وخزّنها. If [fetcher] throws, the stale value (when any) is
  /// returned instead of propagating — pass [rethrowOnError] to opt out.
  Future<Object?> getOrFetch(
    String key, {
    required Duration ttl,
    required Future<Object?> Function() fetcher,
    bool rethrowOnError = false,
  }) async {
    final Object? fresh = await get(key);
    if (fresh != null) return fresh;
    try {
      final Object? value = await fetcher();
      await put(key, value, ttl: ttl);
      return value;
    } catch (_) {
      if (rethrowOnError) rethrow;
      return get(key, allowStale: true);
    }
  }

  Future<bool> invalidate(String key) => _store.remove(_key(key));

  /// يمسح كل مفاتيح الكاش فقط (لا يلمس الإعدادات).
  Future<void> clear() async {
    for (final String key in await _store.keys()) {
      if (key.startsWith(prefix)) await _store.remove(key);
    }
  }
}
