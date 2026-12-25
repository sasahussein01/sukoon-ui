// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// مخزن سكون — typed key-value store over Hive CE with an in-memory
// fallback. Reads never throw: a missing/corrupt/wrong-typed value
// returns your default, so a bad write can never brick app startup.

import 'dart:async';
import 'dart:convert';

import 'package:hive_ce/hive.dart' as hive;
import 'package:path_provider/path_provider.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'backends.dart';

/// مخزن مفاتيح مكتوب الأنواع — typed key-value API.
///
/// ```dart
/// final store = await SukoonStore.open();
/// await store.setString('name', 'سارة');
/// final name = await store.getString('name', fallback: 'ضيف');
/// ```
///
/// For tests/web use [SukoonStore.memory]. [open] is guarded: if Hive
/// or the documents directory is unavailable it silently returns a
/// memory store (check [isPersistent] if you care).
class SukoonStore {
  SukoonStore(this._backend);

  /// In-memory store — tests, previews, web.
  factory SukoonStore.memory([Map<String, Object?>? seed]) =>
      SukoonStore(SukoonMemoryBackend(seed));

  final SukoonKvBackend _backend;
  final StreamController<String> _changes =
      StreamController<String>.broadcast();

  /// هل البيانات تبقى بعد إعادة التشغيل؟
  bool get isPersistent => _backend.isPersistent;

  /// بث المفاتيح المتغيرة — emits the key on every write/delete/clear
  /// (`'*'` for clear). Handy for reactive settings screens.
  Stream<String> get changes => _changes.stream;

  /// Opens the on-device Hive store. [directory] overrides the app
  /// documents folder (tests with a temp dir). Guarded fallback to
  /// memory on any failure — never throws.
  static Future<SukoonStore> open({
    String boxName = 'sukoon_store',
    String? directory,
  }) async {
    try {
      final String dir =
          directory ?? (await getApplicationDocumentsDirectory()).path;
      hive.Hive.init(dir);
      final hive.Box<dynamic> box = await hive.Hive.openBox<dynamic>(boxName);
      return SukoonStore(SukoonHiveBackend(box));
    } catch (_) {
      return SukoonStore.memory();
    }
  }

  Future<Object?> _read(String key) async {
    try {
      return await _backend.read(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> _write(String key, Object? value) async {
    try {
      await _backend.write(key, value);
      _changes.add(key);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---- typed reads (default on missing/wrong type, never throw) ----

  Future<String?> getString(String key, {String? fallback}) async {
    final Object? value = await _read(key);
    return value is String ? value : fallback;
  }

  Future<int?> getInt(String key, {int? fallback}) async {
    final Object? value = await _read(key);
    return value is num ? value.toInt() : fallback;
  }

  Future<double?> getDouble(String key, {double? fallback}) async {
    final Object? value = await _read(key);
    return value is num ? value.toDouble() : fallback;
  }

  Future<bool?> getBool(String key, {bool? fallback}) async {
    final Object? value = await _read(key);
    return value is bool ? value : fallback;
  }

  Future<List<String>?> getStringList(
    String key, {
    List<String>? fallback,
  }) async {
    final Object? value = await _read(key);
    if (value is List) {
      return <String>[for (final Object? e in value) '$e'];
    }
    return fallback;
  }

  /// JSON object read — stored as an encoded string so Hive/memory agree.
  Future<Map<String, Object?>?> getJson(
    String key, {
    Map<String, Object?>? fallback,
  }) async {
    final Object? value = await _read(key);
    try {
      if (value is String) {
        final Object? decoded = jsonDecode(value);
        if (decoded is Map) return decoded.cast<String, Object?>();
      }
      if (value is Map) return value.cast<String, Object?>();
    } catch (_) {
      // Corrupt JSON → fallback, calmly.
    }
    return fallback;
  }

  /// Raw read for advanced use (JSON-safe values only).
  Future<Object?> getRaw(String key) => _read(key);

  // ---- typed writes (false on backend failure, never throw) ----

  Future<bool> setString(String key, String value) => _write(key, value);
  Future<bool> setInt(String key, int value) => _write(key, value);
  Future<bool> setDouble(String key, double value) => _write(key, value);
  Future<bool> setBool(String key, bool value) => _write(key, value);
  Future<bool> setStringList(String key, List<String> value) =>
      _write(key, value);
  Future<bool> setJson(String key, Map<String, Object?> value) =>
      _write(key, jsonEncode(value));
  Future<bool> setRaw(String key, Object? value) => _write(key, value);

  Future<bool> remove(String key) async {
    try {
      await _backend.delete(key);
      _changes.add(key);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> contains(String key) async {
    try {
      return await _backend.contains(key);
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> keys() async {
    try {
      return await _backend.keys();
    } catch (_) {
      return const <String>[];
    }
  }

  /// يمسح كل شيء في هذا المخزن — use with care (settings reset etc.).
  Future<bool> clear() async {
    try {
      await _backend.clear();
      _changes.add('*');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> close() async {
    await _changes.close();
    try {
      await _backend.close();
    } catch (_) {}
  }
}

/// ValueNotifier مربوط بالمخزن — a setting that loads once, persists on
/// every change, and rebuilds listeners. Guarded throughout.
class SukoonSetting<T> extends ValueNotifier<T> {
  SukoonSetting._(this._store, this.key, this._encode, this._decode, T value)
    : super(value);

  final SukoonStore _store;
  final String key;
  final Object? Function(T value) _encode;
  final T? Function(Object? raw) _decode;

  /// Loads [key] from [store] (or [fallback]) and returns the notifier.
  static Future<SukoonSetting<T>> load<T>({
    required SukoonStore store,
    required String key,
    required T fallback,
    required Object? Function(T value) encode,
    required T? Function(Object? raw) decode,
  }) async {
    final T initial = decode(await store.getRaw(key)) ?? fallback;
    return SukoonSetting<T>._(store, key, encode, decode, initial);
  }

  /// Convenience constructors for the common types.
  static Future<SukoonSetting<bool>> boolean(
    SukoonStore store,
    String key, {
    bool fallback = false,
  }) => load<bool>(
    store: store,
    key: key,
    fallback: fallback,
    encode: (bool v) => v,
    decode: (Object? raw) => raw is bool ? raw : null,
  );

  static Future<SukoonSetting<String>> string(
    SukoonStore store,
    String key, {
    String fallback = '',
  }) => load<String>(
    store: store,
    key: key,
    fallback: fallback,
    encode: (String v) => v,
    decode: (Object? raw) => raw is String ? raw : null,
  );

  /// Sets + persists (fire-and-forget persistence; UI updates instantly).
  void set(T newValue) {
    value = newValue;
    unawaited(_store.setRaw(key, _encode(newValue)));
  }

  /// Reloads from the store (e.g. after an external write).
  Future<void> reload() async {
    final T? decoded = _decode(await _store.getRaw(key));
    if (decoded != null) value = decoded;
  }
}

/// إعدادات سكون الجاهزة — the settings every Sukoon app ends up needing,
/// persisted in one call. Values are plain fields; call [save] after
/// mutating, or use [SukoonSetting] for reactive single values.
class SukoonSettings {
  SukoonSettings(this._store);

  final SukoonStore _store;

  static const String _themeKey = 'sukoon.settings.themeMode';
  static const String _localeKey = 'sukoon.settings.locale';
  static const String _notificationsKey = 'sukoon.settings.notifications';
  static const String _onboardedKey = 'sukoon.settings.onboarded';

  ThemeMode themeMode = ThemeMode.system;
  String locale = 'ar';
  bool notifications = true;
  bool onboarded = false;

  /// Loads all settings (defaults when absent/corrupt — never throws).
  Future<SukoonSettings> load() async {
    final String? theme = await _store.getString(_themeKey);
    themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    locale = await _store.getString(_localeKey, fallback: 'ar') ?? 'ar';
    notifications =
        await _store.getBool(_notificationsKey, fallback: true) ?? true;
    onboarded = await _store.getBool(_onboardedKey, fallback: false) ?? false;
    return this;
  }

  /// Persists all settings. False if any write failed.
  Future<bool> save() async {
    final List<bool> results = await Future.wait(<Future<bool>>[
      _store.setString(_themeKey, themeMode.name),
      _store.setString(_localeKey, locale),
      _store.setBool(_notificationsKey, notifications),
      _store.setBool(_onboardedKey, onboarded),
    ]);
    return results.every((bool ok) => ok);
  }
}
