/// Sukoon DB (v73) — Drift (typed reactive SQLite) opener +
/// typed shared_preferences settings. Drift tables/codegen live in
/// the host app (build_runner); this package gives the calm opener
/// and settings layer so templates start consistent.
library;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const sukoonDbVersion = '73.0.0';

/// One-line Drift database opener for every platform.
QueryExecutor sukoonDriftExecutor(String name) =>
    driftDatabase(name: name);

/// Typed settings persistence (theme/locale/flags). Not for secrets
/// (use flutter_secure_storage via sukoon_store) or large data.
class SukoonPrefs {
  SukoonPrefs(this._prefs);
  final SharedPreferences _prefs;

  static Future<SukoonPrefs> open() async =>
      SukoonPrefs(await SharedPreferences.getInstance());

  String get locale => _prefs.getString('sukoon.locale') ?? 'ar';
  Future<void> setLocale(String v) => _prefs.setString('sukoon.locale', v);

  String get themeMode => _prefs.getString('sukoon.themeMode') ?? 'system';
  Future<void> setThemeMode(String v) =>
      _prefs.setString('sukoon.themeMode', v);

  bool flag(String key, {bool fallback = false}) =>
      _prefs.getBool('sukoon.flag.$key') ?? fallback;
  Future<void> setFlag(String key, bool v) =>
      _prefs.setBool('sukoon.flag.$key', v);

  Future<void> clear() => _prefs.clear();
}
