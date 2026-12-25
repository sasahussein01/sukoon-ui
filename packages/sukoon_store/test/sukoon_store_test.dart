// Sukoon Store tests — everything runs on the in-memory backend, plus
// one real Hive round-trip in a temp directory.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_store/sukoon_store.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('SukoonStore (memory)', () {
    test('typed round-trips', () async {
      final SukoonStore store = SukoonStore.memory();
      expect(store.isPersistent, isFalse);
      await store.setString('name', 'سارة');
      await store.setInt('age', 30);
      await store.setDouble('score', 9.5);
      await store.setBool('dark', true);
      await store.setStringList('tags', <String>['أ', 'ب']);
      await store.setJson('user', <String, Object?>{
        'id': 7,
        'city': 'القاهرة',
      });

      expect(await store.getString('name'), 'سارة');
      expect(await store.getInt('age'), 30);
      expect(await store.getDouble('age'), 30.0);
      expect(await store.getDouble('score'), 9.5);
      expect(await store.getBool('dark'), isTrue);
      expect(await store.getStringList('tags'), <String>['أ', 'ب']);
      expect((await store.getJson('user'))?['city'], 'القاهرة');
      await store.close();
    });

    test('missing/wrong-typed reads return fallback, never throw', () async {
      final SukoonStore store = SukoonStore.memory(<String, Object?>{
        'n': 'not-a-number',
        'broken': '{invalid json',
      });
      expect(await store.getString('missing', fallback: 'ضيف'), 'ضيف');
      expect(await store.getInt('n', fallback: 3), 3);
      expect(
        await store.getJson('broken', fallback: <String, Object?>{}),
        isEmpty,
      );
      expect(await store.contains('n'), isTrue);
      await store.remove('n');
      expect(await store.contains('n'), isFalse);
      await store.close();
    });

    test('changes stream emits written keys', () async {
      final SukoonStore store = SukoonStore.memory();
      final Future<String> first = store.changes.first;
      await store.setString('k', 'v');
      expect(await first, 'k');
      await store.close();
    });
  });

  group('SukoonStore (Hive, temp dir)', () {
    test('persists across reopen', () async {
      final Directory dir = await Directory.systemTemp.createTemp(
        'sukoon_store_test',
      );
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      SukoonStore store = await SukoonStore.open(
        boxName: 'test_box',
        directory: dir.path,
      );
      expect(store.isPersistent, isTrue);
      await store.setString('name', 'مصطفى');
      await store.close();

      store = await SukoonStore.open(boxName: 'test_box', directory: dir.path);
      expect(await store.getString('name'), 'مصطفى');
      await store.close();
    });
  });

  group('SukoonCache TTL', () {
    test('fresh hit skips fetcher; expiry refetches', () async {
      final SukoonCache cache = SukoonCache(SukoonStore.memory());
      int fetches = 0;
      Future<Object?> fetch() async => 'v${++fetches}';

      expect(
        await cache.getOrFetch(
          'k',
          ttl: const Duration(minutes: 5),
          fetcher: fetch,
        ),
        'v1',
      );
      expect(
        await cache.getOrFetch(
          'k',
          ttl: const Duration(minutes: 5),
          fetcher: fetch,
        ),
        'v1',
      );
      expect(fetches, 1);

      await cache.put('old', 'stale', ttl: const Duration(milliseconds: -1));
      expect(await cache.get('old'), isNull);
      expect(await cache.get('old', allowStale: true), 'stale');
      expect(await cache.isFresh('k'), isTrue);
      expect(await cache.isFresh('old'), isFalse);
    });

    test('fetcher failure falls back to stale value', () async {
      final SukoonCache cache = SukoonCache(SukoonStore.memory());
      await cache.put('k', 'قديم', ttl: const Duration(milliseconds: -1));
      final Object? value = await cache.getOrFetch(
        'k',
        ttl: const Duration(minutes: 1),
        fetcher: () async => throw StateError('offline'),
      );
      expect(value, 'قديم');
    });

    test('clear only removes cache keys', () async {
      final SukoonStore store = SukoonStore.memory();
      await store.setString('setting', 'keep');
      final SukoonCache cache = SukoonCache(store);
      await cache.put('a', 1, ttl: const Duration(minutes: 1));
      await cache.clear();
      expect(await store.getString('setting'), 'keep');
      expect(await cache.get('a'), isNull);
    });
  });

  group('settings', () {
    test('SukoonSettings save/load round-trip', () async {
      final SukoonStore store = SukoonStore.memory();
      final SukoonSettings settings = SukoonSettings(store)
        ..themeMode = ThemeMode.dark
        ..locale = 'ar'
        ..notifications = false
        ..onboarded = true;
      expect(await settings.save(), isTrue);

      final SukoonSettings loaded = await SukoonSettings(store).load();
      expect(loaded.themeMode, ThemeMode.dark);
      expect(loaded.notifications, isFalse);
      expect(loaded.onboarded, isTrue);
    });

    test('SukoonSetting persists on set', () async {
      final SukoonStore store = SukoonStore.memory();
      final SukoonSetting<bool> dark = await SukoonSetting.boolean(
        store,
        'dark',
        fallback: false,
      );
      expect(dark.value, isFalse);
      dark.set(true);
      // Persistence is fire-and-forget; give it a microtask turn.
      await Future<void>.delayed(Duration.zero);
      final SukoonSetting<bool> reloaded = await SukoonSetting.boolean(
        store,
        'dark',
      );
      expect(reloaded.value, isTrue);
    });
  });

  group('SukoonSecureVault (memory backend)', () {
    test('write/read/delete/contains', () async {
      final SukoonSecureVault vault = SukoonSecureVault.memory();
      expect(await vault.read('token'), isNull);
      expect(await vault.write('token', 'abc'), isTrue);
      expect(await vault.read('token'), 'abc');
      expect(await vault.contains('token'), isTrue);
      expect(await vault.delete('token'), isTrue);
      expect(await vault.read('token'), isNull);
    });
  });

  group('SukoonDI', () {
    tearDown(() => SukoonDI.reset());

    test('singleton/lazy/factory + guarded tryGet', () {
      expect(SukoonDI.tryGet<String>(), isNull);
      SukoonDI.singleton<String>('سكون');
      expect(SukoonDI.get<String>(), 'سكون');
      // Re-registering replaces instead of throwing.
      SukoonDI.singleton<String>('جديد');
      expect(SukoonDI.get<String>(), 'جديد');

      int created = 0;
      SukoonDI.lazy<int>(() => ++created);
      expect(SukoonDI.get<int>(), 1);
      expect(SukoonDI.get<int>(), 1);

      SukoonDI.factory<List<int>>(() => <int>[]);
      expect(
        identical(SukoonDI.get<List<int>>(), SukoonDI.get<List<int>>()),
        isFalse,
      );
    });

    test('setupStorage wires store/cache/vault/settings', () async {
      final ({SukoonStore store, SukoonCache cache, SukoonSecureVault vault})
      stack = await SukoonDI.setupStorage(
        store: SukoonStore.memory(),
        vault: SukoonSecureVault.memory(),
      );
      expect(SukoonDI.get<SukoonStore>(), same(stack.store));
      expect(SukoonDI.isRegistered<SukoonSettings>(), isTrue);
      await stack.store.setString('x', 'y');
      expect(await SukoonDI.get<SukoonStore>().getString('x'), 'y');
    });
  });
}
