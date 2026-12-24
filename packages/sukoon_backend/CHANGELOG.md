# Changelog

## 10.0.0

First release, alongside Sukoon UI v10.

- `SukoonSupabase` adapter (`supabase_flutter` 2.18.6): guarded
  `init(url, anonKey)` — missing/bad config or init failure lands in
  demo mode instead of crashing (`demoIfMissing: false` for strict
  failed state). Auth sign-in/up/out, anonymous, password reset;
  realtime table streams with chat (`SukoonAIMessage`) and wallet
  (`SukoonWalletTx`) sync helpers; storage `uploadBytes` with Sukoon
  Island progress; raw client escape hatch.
- `SukoonFirebase` adapter (`firebase_core` 5.3.0, `firebase_auth`
  7.2.0, `cloud_firestore` 7.3.0, `firebase_messaging` 17.2.0):
  guarded init, same unified auth, Firestore collection streams
  (chat/wallet helpers included), FCM permission/token/topic APIs and
  `bindPushToIsland` — foreground, reopen, and cold-start pushes in
  the Sukoon Island with brand logo + notification center, plus
  `simulatePush` for demo/testing and a top-level background handler.
- Unified `SukoonBackendUser` + `SukoonAuthAdapter` interface +
  `SukoonAuthResult`; core Sukoon login/register/forgot screens wired
  via `SukoonBackendLoginScreen`; `SukoonAuthGate`
  (loading/login/home); `SukoonBackendModeBanner`.
- Arabic error mapping for Supabase/Firebase auth, database, storage,
  Firestore, and network failures; tolerant pure row/push mappers.
- Graceful demo mode throughout: in-memory auth, Arabic seed
  streams, simulated upload/push, honest banner.
- README with full Supabase + Firebase setup (SQL/RLS/realtime,
  google-services.json / GoogleService-Info.plist, gradle plugins,
  APNs), `example/example.dart`, and pure-logic + widget tests.
