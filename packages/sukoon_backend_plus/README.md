# Sukoon Backend Plus — أبرايت وبوكيت بيس وجراف كيو إل وأكثر

Optional backend adapters for **Sukoon UI v13**, companion to
`sukoon_backend` (Supabase + Firebase): **Appwrite**, **PocketBase**,
**GraphQL**, **Socket.IO**, **MQTT**, and **Algolia / Typesense**
search — one calm, guarded API, Arabic errors, RTL first.

**No config = graceful demo/mock mode, never a crash.** Forget the
keys and the app still runs: in-memory auth, Arabic seed rows, echo
sockets, loopback MQTT, local search — and `SukoonPlusModeBanner`
honestly says «وضع تجريبي».

> حزمة اختيارية: كل خدمة تشتغل تجريبي بدون أي مفاتيح، ولما تجهّز
> الخدمة الحقيقية تبدّل قيم `--dart-define` فقط — نفس الكود، نفس
> الأخطاء العربية.

## Install

Monorepo package (`publish_to: none`), depends on `sukoon_ui` by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v13
  sukoon_backend_plus:
    path: ../sukoon-ui-v13/packages/sukoon_backend_plus
```

Resolved versions this release was built and tested against
(verified on pub.dev, 2026-12-24):

| Package | Version |
| --- | --- |
| `appwrite` | 29.0.0 |
| `pocketbase` | 0.26.0 |
| `graphql_flutter` | 5.3.0 |
| `socket_io_client` | 3.1.6 |
| `mqtt_client` | 10.14.0 |
| `http` | 1.7.0 |

All keys come from `--dart-define` (never commit real keys):

```bash
flutter run \
  --dart-define=APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1 \
  --dart-define=APPWRITE_PROJECT=YOUR_PROJECT_ID \
  --dart-define=POCKETBASE_URL=https://pb.example.com \
  --dart-define=GRAPHQL_URL=https://api.example.com/graphql \
  --dart-define=SOCKET_URL=https://socket.example.com \
  --dart-define=MQTT_BROKER=broker.example.com \
  --dart-define=ALGOLIA_APP_ID=YOUR_APP_ID \
  --dart-define=ALGOLIA_SEARCH_KEY=YOUR_SEARCH_ONLY_KEY
```

## Appwrite (`SukoonAppwrite`)

Setup: create a project at [cloud.appwrite.io](https://cloud.appwrite.io)
(or self-host), register your app platform (Android package / iOS
bundle id) under project settings, create a database + collections
and a storage bucket, and set collection/bucket permissions.

```dart
final backend = SukoonAppwrite.init(
  endpoint: const String.fromEnvironment('APPWRITE_ENDPOINT'),
  projectId: const String.fromEnvironment('APPWRITE_PROJECT'),
);
final user = await backend.signIn(email: e, password: p); // or signUp / signInAnonymous
final docs = await backend.listDocuments(databaseId: 'main', collectionId: 'wallet');
await backend.createDocument(databaseId: 'main', collectionId: 'wallet',
    data: {'title': 'قهوة', 'amount': 85});
backend.watchCollection(databaseId: 'main', collectionId: 'wallet')
    .listen((doc) => print(doc.stringOf('title')));
await backend.uploadBytes(bucketId: 'avatars', filename: 'a.png', bytes: bytes);
```

Raw SDK escape hatches: `backend.client/account/databases/storage/realtime`
(null in demo). Note the Appwrite SDK targets Appwrite server 2.7.x
(Cloud); older self-hosted servers may need an older SDK.

## PocketBase (`SukoonPocketBase`)

Setup: run PocketBase (`./pocketbase serve`), create an auth
collection (`users` by default) plus your collections, and set API
rules. For auth that survives restarts pass a persistent store:
`SukoonPocketBase.init(baseUrl: ..., authStore: AsyncAuthStore(...))`
from the `pocketbase` package (host app wires shared_preferences).

```dart
final backend = SukoonPocketBase.init(
  baseUrl: const String.fromEnvironment('POCKETBASE_URL'));
final user = await backend.signIn(identity: 'a@b.com', password: p);
final rows = await backend.list('wallet', filter: 'incoming = true', sort: '-created');
await backend.create('wallet', {'title': 'راتب', 'amount': 1000});
backend.watch('wallet').listen((e) => print('${e.action}: ${e.doc.id}'));
backend.authChanges.listen((user) => print(user?.label));
```

## GraphQL (`SukoonGraphQL` + `SukoonQuery`)

Setup: any GraphQL endpoint; pass `tokenProvider` for auth headers.
Cache is in-memory by default; `persistentCache: true` uses Hive
(call `initHiveForFlutter()` from graphql_flutter first).

```dart
final graphql = SukoonGraphQL.init(
  endpoint: const String.fromEnvironment('GRAPHQL_URL'),
  tokenProvider: () async => 'Bearer $token',
);
runApp(graphql.wrap(child: SukoonApp(home: Home())));

// in a screen (demo mode serves mockData):
SukoonQuery(
  document: r'query { wallet { id title amount } }',
  mockData: const {'wallet': []},
  builder: (context, data, refetch) => WalletList(data['wallet']),
)
```

Imperative: `await graphql.query(doc, variables: {...})` /
`graphql.mutate(...)` — Arabic `SukoonPlusException` on failure.

## Socket.IO (`SukoonSocketIo`)

Setup: a Socket.IO server (v4 protocol). Reconnect is wired for you
(attempts + backoff); `SukoonSocketStatusChip` shows حالة الاتصال.

```dart
final socket = SukoonSocketIo.init(
  url: const String.fromEnvironment('SOCKET_URL'),
  auth: {'token': token},
);
socket.on('chat:message').listen((e) => addMessage(e.dataMap));
socket.emit('chat:send', {'text': 'أهلًا'});
final ack = await socket.emitWithAck('ping', {'n': 1});
```

Demo mode echoes emits back on the same event name.

## MQTT (`SukoonMqtt`)

Setup: any MQTT broker (Mosquitto, HiveMQ, EMQX…). Use TLS
(`port: 8883, secure: true`) + username/password in production.
This wrapper uses TCP/TLS (`MqttServerClient`); on web, expose a
websocket listener on the broker and use mqtt_client's browser
client in the host app.

```dart
final mqtt = SukoonMqtt.init(
  broker: const String.fromEnvironment('MQTT_BROKER'),
  port: 8883, secure: true, username: u, password: p);
await mqtt.connect();
mqtt.subscribe('sukoon/home/+/temp').listen((m) => print(m.payload));
mqtt.publish('sukoon/home/living/light', '{"on":true}');
```

Demo mode loops publishes back to matching local subscribers
(`sukoonMqttTopicMatches` implements `+`/`#` wildcards).

## Search — Algolia / Typesense (`SukoonSearch`)

REST bridge, no vendor SDK. **Use search-only keys in apps**
(Algolia search-only API key / Typesense scoped search key), never
admin keys.

```dart
final search = SukoonSearch.algolia(
  appId: const String.fromEnvironment('ALGOLIA_APP_ID'),
  apiKey: const String.fromEnvironment('ALGOLIA_SEARCH_KEY'),
  index: 'products',
);
// or: SukoonSearch.typesense(host: 'https://xxx.a1.typesense.net',
//       apiKey: key, collection: 'products', queryBy: 'title,subtitle')
// or: SukoonSearch.mock()  // Arabic seed corpus, zero keys

SukoonPlusSearchField(onQuery: (q) => setState(() => query = q)),
SukoonSearchResults(search: search, query: query,
    onHitTap: (hit) => open(hit)),
```

Note: the field is `SukoonPlusSearchField` because core `sukoon_ui`
already exports a `SukoonSearchField`. Missing keys automatically
fall back to mock search over an Arabic seed corpus.

## Demo mode contract

Every adapter: blank/placeholder config → `state.isDemo` with local
behavior; malformed config → `state.isFailed` (still no throw);
live failures throw `SukoonPlusException` with a user-safe Arabic
`messageAr`. Tests are mock-only — no network, no accounts.

## Limits

- Live paths need real accounts/servers/keys (Appwrite project,
  PocketBase server, GraphQL endpoint, Socket.IO server, MQTT
  broker, Algolia/Typesense index) — none are exercised in tests.
- MQTT is TCP/TLS only in this wrapper (see web note above).
- Search is query-only; indexing/admin stays on your backend.
