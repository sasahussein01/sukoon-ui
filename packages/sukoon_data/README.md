# Sukoon Data — سكون داتا

Optional adapters that connect [Sukoon UI](../../README.md) to the real
world: network, live sockets, routing, state and Markdown. The core
`sukoon_ui` package stays dependency-light — add this package only when
you want the integrations. Everything is **guarded graceful** (no
context → no Island, no token → no auth header, dead socket → calm
reconnect) and **Arabic by default**.

| Adapter | Wraps | What you get |
|---|---|---|
| `SukoonApiClient` | Dio 5.11 | auth header, retry + backoff, ETag/Cache-Control cache, Arabic errors on the Island, typed `get`/`post` |
| `SukoonLiveStream` | web_socket_channel 3.0 | reconnect with backoff, JSON message stream, Island status, agent-token streaming |
| `SukoonRouter` | go_router 18.2 | Sukoon page transitions, auth-guard redirects, pill-nav shell, Arabic error page |
| `SukoonProviders` | flutter_riverpod 3.5 | preset / dark-mode / adaptive providers + `SukoonRiverpodApp` shell bridge |
| `SukoonMarkdown` | flutter_markdown 0.7 | Sukoon typography, RTL-first, code blocks with copy, link taps on the Island |

## Install

This package lives in the Sukoon UI monorepo at `packages/sukoon_data`
and depends on the core by path. From an app inside the repo:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v10            # the core package (repo root)
  sukoon_data:
    path: ../sukoon-ui-v10/packages/sukoon_data
```

Then one import brings in every adapter:

```dart
import 'package:sukoon_data/sukoon_data.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
```

> Island feedback needs the Island host: use `SukoonApp(island: true)`
> or `SukoonRiverpodApp` (Island on by default), and give data-layer
> objects a context via
> `contextProvider: sukoonContextFromNavigator(navigatorKey)`.

## SukoonApiClient — Dio, calmly

```dart
final api = SukoonApiClient(
  baseUrl: 'https://api.example.com/v1',
  tokenProvider: () => auth.token,                 // sync or async, fresh per attempt
  onUnauthorized: () => auth.refresh(),            // 401 → refresh once, replay
  contextProvider: sukoonContextFromNavigator(navigatorKey),
  showLoadingIsland: true,                         // optional; errors show by default
);

// Typed helpers: decode JSON straight into your model.
final user = await api.get<User>('/me', decode: User.fromJson);

await api.post('/orders',
  data: {'item': 42},
  options: const SukoonRequestOptions(successMessage: 'تم إرسال طلبك'),
);

try {
  await api.get('/wallet');
} on SukoonApiException catch (e) {
  // e.message is already Arabic and user-safe; e.kind is an enum
  // (network / timeout / unauthorized / notFound / server / …).
}
```

Built in:

- **Retries** — idempotent methods only (GET/PUT/DELETE/…), on
  timeouts, connection errors and 408/425/429/5xx, exponential backoff
  with jitter (`SukoonBackoffPolicy.api`: 400ms → 800ms → 1.6s, cap
  8s). A server `Retry-After` header wins. Opt a POST in per request
  with `SukoonRequestOptions(allowRetry: true)`.
- **Cache** — in-memory GET cache honoring `Cache-Control: max-age`
  (fresh entries skip the network), `ETag`/`If-None-Match` and
  `Last-Modified`/`If-Modified-Since` revalidation (304 serves the
  cached body), `no-store`/`no-cache`. Bounded, oldest evicted.
- **Errors** — one `SukoonApiException` with a localized message
  (server `message`/`error`/`detail` fields win), shown on the Island
  automatically. `SukoonApiMessages.english` localizes; pass your own
  `SukoonApiMessages(...)` for anything else.
- **Loading/success Islands** — per client or per request.
- Escape hatches: `api.request(...)` for the raw Dio `Response`,
  `api.dio` / `api.addInterceptor(...)` for anything beyond this API.

## SukoonLiveStream — reconnecting WebSocket

```dart
final live = SukoonLiveStream(
  uri: Uri.parse('wss://api.example.com/live'),
  contextProvider: sukoonContextFromNavigator(navigatorKey),
  showStatusOnIsland: true,              // «تم الاتصال» / «نحاول من جديد…»
  heartbeatInterval: const Duration(seconds: 25),
);

await live.connect();
live.jsonMessages.listen((json) => handle(json));
live.statuses.listen((status) => print(status)); // connecting/connected/reconnecting/…

live.sendJson({'type': 'subscribe', 'channel': 'orders'});

// Agent chat: send a prompt, stream tokens until the done frame.
await for (final token in live.streamAgent({'prompt': 'مرحبًا'})) {
  buffer.write(token);
}
```

- Reconnects with `SukoonBackoffPolicy.reconnect` (1s → 2s → … → 30s
  cap, jittered), resetting after each successful connection.
  `maxReconnectAttempts` bounds it; sends while offline queue and
  flush on reconnect.
- `messages` (decoded frames), `jsonMessages`, `agentTokens`,
  `agentText` (cumulative). Token extraction understands
  `{type:token,text}`, `{delta:{content}}`, OpenAI-style
  `choices[].delta.content`, plain text and the `[DONE]` sentinel.
- Auth: subprotocols (`protocols: ['bearer', token]`) work everywhere.
  `tokenProvider` + `tokenQueryParameter` appends a query token
  (convenient; URLs land in logs — prefer header/subprotocol).
  For real headers on IO platforms inject
  `channelFactory: (uri, {protocols}) => IOWebSocketChannel.connect(uri, headers: {...})`
  from `package:web_socket_channel/io.dart`.

## SukoonRouter — go_router with Sukoon motion

```dart
final router = SukoonRouter.create(
  navigatorKey: navigatorKey,
  refreshListenable: auth,               // re-run the guard on sign-in/out
  authGuard: SukoonAuthGuard(
    isAuthenticated: () => auth.isSignedIn,
    loginPath: '/login',
    publicPaths: {'/about', '/register'},
  ),
  routes: [
    SukoonRouter.shell(tabs: [           // stateful tabs + pill nav
      SukoonShellTab(path: '/', label: 'الرئيسية',
          icon: Icons.home_rounded, builder: (_, __) => HomePage(),
          routes: [
            SukoonRouter.route(path: 'item/:id',
              transition: SukoonPageTransitionKind.petalMorph,
              builder: (_, state) => ItemPage(id: state.pathParameters['id']!)),
          ]),
      SukoonShellTab(path: '/wallet', label: 'المحفظة',
          icon: Icons.wallet_rounded, builder: (_, __) => WalletPage()),
    ]),
    SukoonRouter.route(path: '/login', builder: (_, __) => LoginPage()),
  ],
);
```

- Every route page runs the core Sukoon transition you pick
  (`petalMorph`, `slide`, `scale`, `fade`, `sharedAxis`,
  `circularReveal`), reduced-motion included.
- The guard is pure logic (`SukoonAuthGuard.redirectFor`): signed-out
  → `/login?from=…`, signed-in on `/login` → back to `from` (validated
  against open redirects) or home.
- Unknown locations get a calm Arabic error page with a way home.
- Create the router once (top-level or `State`), never in `build`.

## SukoonProviders — Riverpod identity + app bridge

```dart
void main() => runApp(
  SukoonProviders.scope(
    preset: SukoonPreset.onyxOlive,
    themeMode: ThemeMode.system,
    child: SukoonRiverpodApp(router: router, title: 'تطبيقي'),
    // …or without a router: SukoonRiverpodApp(home: HomePage())
  ),
);

// Anywhere below:
final preset = ref.watch(sukoonPresetProvider);
ref.read(sukoonPresetProvider.notifier).cycle();        // next preset
ref.read(sukoonThemeModeProvider.notifier).toggleDark();
ref.read(sukoonAdaptiveProvider.notifier).setOneHandMode(true);
final lightTheme = ref.watch(sukoonLightThemeProvider); // follows preset
```

`SukoonRiverpodApp` watches preset/mode/adaptive and rebuilds the
shell: Sukoon light/dark themes, Arabic-first localization, Island
host, and a `SukoonAdaptiveScope` around your screens — with a
go_router `router` or a plain `home`. (Core `SukoonApp` has no router
parameter, so the bridge builds `MaterialApp.router` with the same
Sukoon themes when a router is given.)

## SukoonMarkdown — Markdown in Sukoon type

```dart
SukoonMarkdown(
  data: agentReply,                       // Arabic/RTL just works
  style: SukoonMarkdownStyle.compact,     // or .reading, or custom
  onTapLink: (text, href, title) => open(href),
)
```

Headings/body use the Sukoon Arabic type scale, links take the preset
primary, blockquotes get the golden-seed edge, tables/inline code sit
on calm Sukoon surfaces, seed-dot bullets, petal checkboxes, and
fenced code blocks render LTR in a rounded card with a language label
and a copy button (copying confirms on the Island: «تم نسخ الكود»).
With no `onTapLink`, tapping a link shows its destination on the
Island. Images load over http(s) with a graceful placeholder.

> Note: Sukoon's `ThemeData` is its own fork type, while
> flutter_markdown internally looks up Flutter's Material theme.
> `SukoonMarkdown` bridges this with a mirrored Material theme shim,
> so it renders correctly inside `SukoonApp`/`SukoonRiverpodApp`
> with no setup.

## Example & tests

- `example/example.dart` — one small app using all five adapters
  (placeholder endpoints; failures land gracefully on the Island).
- `test/` — pure-logic tests (backoff schedules, retry decisions,
  Arabic error mapping, cache headers, reconnect delay, agent-token
  extraction, route-guard logic, Markdown stylesheet config) plus
  fake-transport client tests and widget tests (Markdown inside
  `SukoonApp`, guard + pill shell end to end).

## Limitations

- `flutter_markdown 0.7.7+1` is discontinued upstream (replaced by
  `flutter_markdown_plus`); it is pinned here per the v10 dependency
  set and works, but plan a migration when the pin lifts.
- The HTTP cache is memory-only (no disk persistence) and GET-only.
- WebSocket headers need a custom `channelFactory` on IO platforms
  (see above); the cross-platform default cannot set headers.
- Island feedback needs a mounted context — without one it silently
  no-ops by design.

## v12 additions — Bloc, i18n, time/money

```dart
// Bloc (flutter_bloc): guarded Cubit + calm builder + observer
void main() { SukoonBlocObserver.install(); runApp(...); }

class OrdersCubit extends SukoonCubit<List<Order>> {
  Future<void> load() => run(() => api.fetchOrders());
}
// In UI: skeleton → empty → data → error+retry, automatically
SukoonAsyncBlocBuilder<OrdersCubit, List<Order>>(
  onRetry: () => context.read<OrdersCubit>().load(),
  builder: (context, orders) => OrdersList(orders),
);

// i18n (easy_localization — runtime JSON, no codegen; slang rejected
// for its build step): assets/translations/ar.json + en.json
await SukoonI18n.ensureInitialized();
runApp(SukoonI18n.wrap(child: MyApp()));   // Arabic start + fallback
Text('wallet.balance'.tr());
const SukoonLocaleToggle();               // عربي / EN

// Time & money (intl + timezone)
sukoonRelativeTime(post.createdAt);       // «منذ ٥ دقائق»
SukoonMoney.format(1250.5, 'EGP');        // ١٬٢٥٠٫٥٠ ج.م
SukoonMoney.format(99, 'SAR');            // ر.س
SukoonTimeZones.inZone(DateTime.now().toUtc(), SukoonTimeZones.cairo);
```

Sample translations: `SukoonI18n.sampleTranslationsJson('ar')` prints a
ready `ar.json` (key parity with `en` is unit-tested).
