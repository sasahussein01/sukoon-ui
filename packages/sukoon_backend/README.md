# Sukoon Backend — محوّلات Supabase و Firebase لسكون

Optional backend adapters for **Sukoon UI v10**: Supabase and Firebase
behind one calm, guarded API — unified auth user, the core Sukoon
login/register/forgot screens wired for you, an auth gate, realtime
chat/wallet sync, storage upload with Island progress, and FCM push
that lands in the Sukoon Island (brand logo) + notification center.

**No config = graceful demo mode, never a crash.** Forget the keys,
ship before the backend exists, or open the app offline in a design
review: auth becomes in-memory, streams serve Arabic seed data, push
and upload simulate — and a banner honestly says «وضع تجريبي».

> حزمة اختيارية: التطبيق يشتغل بالكامل بدون أي باك إند (وضع تجريبي)،
> ولما تجهّز Supabase أو Firebase تبدّل سطر التهيئة فقط — نفس الشاشات،
> نفس الأخطاء العربية، بيانات حقيقية.

## Install

`sukoon_backend` lives in the Sukoon UI monorepo and depends on
`sukoon_ui` by path, so depend on it the same way:

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
  sukoon_backend:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
      path: packages/sukoon_backend
```

(Inside the monorepo itself it is simply `path: ../../` for
`sukoon_ui`, which is how this package's own `pubspec.yaml` is wired.)

Resolved versions this release was built and tested against:

| Package | Version |
| --- | --- |
| `supabase_flutter` | 2.18.6 |
| `firebase_core` | 5.3.0 |
| `firebase_auth` | 7.2.0 |
| `cloud_firestore` | 7.3.0 |
| `firebase_messaging` | 17.2.0 |

## Quick start (either backend, same app code)

```dart
import 'package:sukoon_backend/sukoon_backend.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pick ONE. Empty/missing config → demo mode, no crash.
  final backend = await SukoonSupabase.init(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  // final backend = await SukoonFirebase.init(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  runApp(SukoonApp(
    island: true, // Island host for push / upload / success pills
    home: SukoonAuthGate(
      adapter: backend,
      allowAnonymous: true,
      homeBuilder: (context, user) => HomePage(user: user),
      // signed out → core Sukoon login/register/forgot screens,
      // already wired to the adapter with Arabic errors
    ),
  ));
}
```

Both adapters implement `SukoonAuthAdapter`, so everything below
works identically for Supabase, Firebase, and demo mode:

```dart
backend.state            // SukoonBackendState: live / demo / failed + Arabic note
backend.isDemo           // show SukoonBackendModeBanner(state: backend.state)
backend.currentUser      // SukoonBackendUser? (one model for both vendors)
backend.userChanges      // Stream<SukoonBackendUser?> — current value first
await backend.signIn(email: email, password: password);
await backend.signUp(email: email, password: password, displayName: name);
await backend.signInAnonymously();
await backend.resetPassword(email);
await backend.signOut();
```

`signUp` returns a `SukoonAuthResult`; when Supabase requires email
confirmation, `result.needsEmailConfirmation` is true and
`result.messageAr` explains it in Arabic (the login screen shows it
for you). All failures throw `SukoonBackendException` with a
user-safe Arabic `messageAr` — raw vendor English never reaches the
UI. The original error is kept in `exception.cause` for logs.

## Demo mode (the graceful default)

`init()` never throws. You land in demo mode when:

- Supabase: `url`/`anonKey` are empty or malformed, or init fails.
- Firebase: native config (`google-services.json` /
  `GoogleService-Info.plist` / options) is missing, or init fails.

In demo mode: any well-formed email + 6-character password signs in
a demo user; chat/wallet streams emit Arabic seed rows; uploads
simulate staged Island progress and upload nothing; FCM token is
`null` (no fake token ever reaches your server) and
`simulatePush(...)` fires a fake push through the real Island +
center path. `SukoonBackendModeBanner` renders the honest Arabic
note and hides itself when live.

Prefer strictness in production? Pass `demoIfMissing: false`: the
adapter lands in a `failed` state whose operations throw
`SukoonBackendException` in Arabic instead of pretending.

You can also force demo for previews/tests: `SukoonSupabase.demo()` /
`SukoonFirebase.demo()`.

## Supabase setup

1. Create a project at [supabase.com](https://supabase.com).
2. **Project Settings → API**: copy the **Project URL** and the
   **anon / publishable key** (never the service-role key in an app).
3. Pass them via `--dart-define` (as above) or your config of choice.
4. **Authentication → Providers**: enable Email (and Anonymous if you
   use guest sign-in). Decide whether email confirmation is required.
5. Create the tables the sync helpers expect (rename freely — every
   helper takes a `table:` parameter):

```sql
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  room_id text,
  sender_id uuid references auth.users (id),
  text text not null,
  created_at timestamptz not null default now()
);

create table public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id),
  title text not null,
  subtitle text default '',
  amount numeric not null,          -- signed: + in, - out
  incoming boolean,
  created_at timestamptz not null default now()
);

alter table public.messages enable row level security;
alter table public.wallet_transactions enable row level security;

create policy "read messages" on public.messages
  for select to authenticated using (true);
create policy "send messages" on public.messages
  for insert to authenticated with check (sender_id = auth.uid());
create policy "own wallet" on public.wallet_transactions
  for all to authenticated using (user_id = auth.uid());
```

6. **Realtime**: Database → Replication → enable Realtime for
   `messages` and `wallet_transactions` (the `stream()` helpers need
   it, plus a primary key — `id` above).
7. **Storage**: Storage → New bucket (e.g. `avatars`); make it public
   if you want `publicUrl(...)`, and add insert/select policies for
   authenticated users.

### Supabase snippets

```dart
final backend = await SukoonSupabase.init(url: url, anonKey: anonKey);

// Realtime chat → Sukoon AI-chat kit messages (oldest first)
StreamBuilder<List<SukoonAIMessage>>(
  stream: backend.chatStream(roomId: 'room-42'),
  builder: (context, snap) => /* bubbles from snap.data */,
);
await backend.sendChatMessage(text: 'مرحبًا 👋', roomId: 'room-42');

// Realtime wallet → Wallet Flagship kit transactions (newest first)
StreamBuilder<List<SukoonWalletTx>>(
  stream: backend.walletStream(),
  builder: (context, snap) => /* tiles from snap.data */,
);

// Any table, typed
final orders = backend.tableStream<Order>(
  'orders',
  mapper: Order.fromRow,
  eqColumn: 'user_id', eqValue: backend.currentUser!.id,
  orderColumn: 'created_at',
);
await backend.insertRow('orders', {'total': 120});

// Storage upload with Island progress
final result = await backend.uploadBytes(
  bucket: 'avatars',
  path: '${backend.currentUser!.id}/avatar.png',
  bytes: pngBytes,
  contentType: 'image/png',
  context: context,               // Island progress pill
  onProgress: (p) => debugPrint('$p'),
);
print(result.publicUrl);

// Escape hatch for anything not covered (RPC, Edge Functions, …)
backend.client?.rpc('my_function');
```

Honest note: Supabase's `uploadBinary` has no byte-level progress
callback, so live uploads show an indeterminate Island (start →
complete) instead of fake percentages. Demo mode simulates stages.

## Firebase setup

The easy path is the FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure   # creates the Firebase project/apps,
                        # writes google-services.json (Android),
                        # GoogleService-Info.plist (iOS),
                        # and lib/firebase_options.dart
```

Then:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(sukoonFirebaseBackgroundHandler);
  final backend = await SukoonFirebase.init(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(/* … SukoonAuthGate(adapter: backend, …) … */);
}
```

Enable **Authentication → Email/Password** (and Anonymous if needed)
and create a **Firestore** database in the Firebase console. Security
rules are yours to write — start from authenticated-only:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Manual native config (if you skip the CLI)

**Android**

- Put `google-services.json` (from the Firebase console) in
  `android/app/`.
- `android/settings.gradle.kts` — add the plugin:
  ```kotlin
  plugins {
      id("com.google.gms.google-services") version "4.4.2" apply false
  }
  ```
- `android/app/build.gradle.kts` — apply it:
  ```kotlin
  plugins {
      id("com.google.gms.google-services")
  }
  ```
- Notifications on Android 13+: `requestPushPermission()` prompts at
  runtime; no manifest entry is needed for FCM itself.

**iOS**

- Put `GoogleService-Info.plist` in `ios/Runner/` **and add it to the
  Runner target in Xcode** (drag it in; a file on disk alone is not
  bundled).
- Enable **Push Notifications** + **Background Modes → Remote
  notifications** capabilities for the Runner target.
- Upload an **APNs auth key** (.p8) in Firebase console → Project
  settings → Cloud Messaging. Without it, iOS push silently never
  arrives — this is the #1 FCM setup gotcha.

### Firebase snippets

```dart
final backend = await SukoonFirebase.init(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Firestore collection → typed stream (doc id merged into the row)
final messages = backend.chatStream();          // 'messages', by createdAt
final wallet = backend.walletStream();          // 'wallet_transactions'
final docs = backend.collectionStream('users/42/transactions',
    orderBy: 'createdAt', descending: true, limit: 50);
await backend.addDocument('messages', {
  'text': 'مرحبًا 👋',
  'sender_id': backend.currentUser!.id,
  'createdAt': DateTime.now().toIso8601String(),
});
await backend.setDocument('users', backend.currentUser!.id,
    {'lastSeen': DateTime.now().toIso8601String()});

// FCM → Sukoon Island (brand logo) + notification center
final center = SukoonNotifyCenter();
final permission = await backend.requestPushPermission();
final binding = backend.bindPushToIsland(
  contextOf: () => navigatorKey.currentContext,
  center: center,
  brand: SukoonBrand.firebase,   // default logo; payload data['brand'] wins
  onTap: (payload) => openDeepLink(payload.data['route']),
);
// …later: await binding.cancel();

backend.tokenStream.listen((token) => saveTokenToServer(token));
await backend.subscribeTopic('sukoon-news');

// Demo/testing: same Island + center path, no FCM needed
backend.simulatePush(context, center: center);

// Escape hatches
backend.auth; backend.firestore; backend.messaging; backend.app;
```

Push payload conventions: send `notification.title/body` as usual;
in `data`, `brand` (`whatsapp`, `github`, `gmail`, …) selects the
Island logo, `category` groups the notification in the center, and
everything else is passed through to your `onTap`. Foreground
messages, reopen taps, and the cold-start message are all handled.
Background/terminated notification messages are shown by the system
tray (a background isolate has no UI, so no Island there — tapping
the tray notification routes back through `bindPushToIsland`).

## Widgets

| Widget | What it does |
| --- | --- |
| `SukoonAuthGate` | loading → login → home from the adapter stream |
| `SukoonBackendLoginScreen` | core Sukoon login/register/forgot flow wired to an adapter |
| `SukoonBackendModeBanner` | honest demo/failed banner; hidden when live |

## Pure helpers (unit-tested, no vendor types)

- `sukoonArabicAuthError` / `sukoonArabicBackendError` — vendor codes
  and messages → calm Arabic sentences.
- `SukoonBackendChatMessage.fromRow`, `sukoonWalletTxFromRow` —
  tolerant row mappers (snake_case/camelCase, string amounts,
  Firestore timestamp shapes) into the AI-chat and Wallet kits.
- `SukoonPushPayload.fromData`, `sukoonBrandFromName` — push parsing
  and brand-logo resolution.
- `SukoonDemoAuth`, `SukoonDemoData` — the in-memory demo backend.

## Limitations (honest)

- **Not build/device-verified against a live project in this repo's
  CI**: adapters are analyze- and unit-test-clean (demo mode, error
  mapping, mappers, widgets), and every vendor call was checked
  against the installed package sources listed above — but no real
  Supabase/Firebase project, `google-services.json`, or device was
  available here. First live run is yours to confirm.
- Email/password + anonymous auth only. Social/OAuth (Google,
  Apple…) is exposed as the `onSocial` hook on the login screen;
  wiring a provider is app code (Supabase `signInWithOAuth` /
  Firebase credential flow via the escape hatches).
- Supabase upload progress is indeterminate (vendor API limit, see
  above). No Firebase Storage adapter yet — use `backend.app` with
  `firebase_storage` directly if you need it.
- `publish_to: none` while `sukoon_ui` is a path dependency; remove
  it and switch to a hosted constraint to publish on pub.dev.

## Example

`example/example.dart` is a complete app: auth gate, wallet + chat
streams, simulated FCM push into the Island + center, and demo
upload — all running with zero config, and live with two
`--dart-define`s (Supabase) or one init swap (Firebase).
