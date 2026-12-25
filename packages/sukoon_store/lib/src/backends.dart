// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// خلفيات التخزين — one tiny key-value contract, two backends: Hive CE
// on device, in-memory for tests/web/fallback. Values are JSON-safe
// (String/num/bool/List/Map/null) so both backends behave identically.

import 'package:hive_ce/hive.dart' as hive;

/// عقد التخزين — the minimal async key-value surface [SukoonStore] needs.
abstract interface class SukoonKvBackend {
  /// True when data survives app restarts (Hive), false for memory.
  bool get isPersistent;

  Future<Object?> read(String key);
  Future<void> write(String key, Object? value);
  Future<void> delete(String key);
  Future<bool> contains(String key);
  Future<List<String>> keys();
  Future<void> clear();
  Future<void> close();
}

/// خلفية ذاكرة — tests, web, and the guarded fallback when Hive cannot
/// open (missing directory, unsupported platform). Same semantics,
/// nothing persists.
class SukoonMemoryBackend implements SukoonKvBackend {
  SukoonMemoryBackend([Map<String, Object?>? seed])
    : _data = <String, Object?>{...?seed};

  final Map<String, Object?> _data;

  @override
  bool get isPersistent => false;

  @override
  Future<Object?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, Object? value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<bool> contains(String key) async => _data.containsKey(key);

  @override
  Future<List<String>> keys() async => _data.keys.toList();

  @override
  Future<void> clear() async => _data.clear();

  @override
  Future<void> close() async {}
}

/// خلفية Hive CE — a single box. Open via [SukoonStore.open], which
/// handles directory discovery + fallback; construct directly only when
/// you already manage Hive yourself.
class SukoonHiveBackend implements SukoonKvBackend {
  SukoonHiveBackend(this._box);

  final hive.Box<dynamic> _box;

  @override
  bool get isPersistent => true;

  @override
  Future<Object?> read(String key) async => _box.get(key);

  @override
  Future<void> write(String key, Object? value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<bool> contains(String key) async => _box.containsKey(key);

  @override
  Future<List<String>> keys() async => <String>[
    for (final dynamic key in _box.keys) '$key',
  ];

  @override
  Future<void> clear() async => _box.clear();

  @override
  Future<void> close() => _box.close();
}
