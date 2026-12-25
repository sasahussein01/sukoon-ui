# Sukoon Store — مخزن سكون

Optional storage/DI adapter for **Sukoon UI v12**: typed key-value
storage (Hive CE on device, in-memory fallback for tests/web), a TTL
cache with stale-on-error behaviour, persisted settings, a guarded
secure vault for tokens, and calm `get_it` helpers.

**Contract:** reads return defaults instead of throwing, writes report
success as `bool`, and opening storage falls back to memory rather than
crashing startup (check `store.isPersistent` if you care).

## Install

Optional monorepo package (`publish_to: none`); depend on it by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v12
  sukoon_store:
    path: ../sukoon-ui-v12/packages/sukoon_store
```

```dart
import 'package:sukoon_store/sukoon_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SukoonDI.setupStorage();          // store + cache + vault + settings
  runApp(const MyApp());
}

final store = SukoonDI.get<SukoonStore>();
await store.setString('name', 'سارة');
final name = await store.getString('name', fallback: 'ضيف');
```

## Platform setup

No AndroidManifest permissions. Notes per plugin:

- **Hive CE** stores its box in the app documents directory
  (`path_provider`) — private to your app, no permission needed.
- **flutter_secure_storage** uses Android Keystore-backed AES-GCM and
  the iOS Keychain with default options. On Android, if you enable
  `android:allowBackup`, secure-storage data is excluded by the plugin's
  backup rules; no manifest edits are required for the defaults used
  here. iOS needs no plist keys (Keychain access group only if you
  share secrets across your own apps — not configured here).

## What's inside

| API | What it does |
|---|---|
| `SukoonStore.open()` / `.memory()` | Typed KV: String/int/double/bool/List/JSON, defaults, `changes` stream |
| `SukoonKvBackend` | Backend contract; `SukoonHiveBackend`, `SukoonMemoryBackend` |
| `SukoonCache` | TTL cache: `getOrFetch`, stale-on-error, prefix-isolated `clear` |
| `SukoonSettings` | themeMode/locale/notifications/onboarded, `load()`/`save()` |
| `SukoonSetting<T>` | `ValueNotifier` that persists on `set` (`.boolean`, `.string`) |
| `SukoonSecureVault` | Guarded token storage (`.memory()` for tests — not secure) |
| `SukoonDI` | Idempotent `singleton`/`lazy`/`factory`, guarded `tryGet`, `setupStorage()` |

## Why no drift?

`drift` (SQLite ORM) is excellent, but it **requires code generation**
(`build_runner` + generated `.g.dart` files) in every consuming app,
plus a native SQLite bundle. For an optional adapter that must drop
into any Sukoon app with zero build steps, that cost is wrong — Hive CE
covers key-value/settings/cache with no codegen. If your app grows
relational data (queries, joins, migrations), add drift in the app
itself; this template is the shape:

```yaml
# in YOUR app, not in sukoon_store
dependencies:
  drift: ^2.0.0
  sqlite3_flutter_libs: ^0.5.0
dev_dependencies:
  drift_dev: ^2.0.0
  build_runner: ^2.0.0
```

```dart
// lib/db.dart — then run: dart run build_runner build
import 'package:drift/drift.dart';
part 'db.g.dart';

class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  RealColumn get total => real()();
}

@DriftDatabase(tables: [Orders])
class AppDb extends _$AppDb {
  AppDb(super.e);
  @override
  int get schemaVersion => 1;
}
```

Register it next to the store: `SukoonDI.lazy<AppDb>(() => AppDb(...))`.

## Limits (honest)

- Values must be JSON-safe (String/num/bool/List/Map/null); arbitrary
  objects need your own `toJson` (use `setJson`).
- Hive CE here is a single unencrypted box — secrets belong in
  `SukoonSecureVault`, not the store.
- The memory fallback means a broken storage setup degrades silently;
  log `store.isPersistent` at startup if persistence is critical.
- `hive_ce` is the maintained community fork; the original `hive`
  2.2.3 requires Dart <3 and cannot be used.
