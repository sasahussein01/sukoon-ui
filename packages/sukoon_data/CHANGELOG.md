# Changelog

## 12.0.0

- **Bloc integration** (flutter_bloc ^9.1.4): `SukoonBlocState<T>` async
  phases, guarded `SukoonCubit.run` (loading→success/empty/Arabic
  failure, never throws), `SukoonBlocBuilder` / `SukoonAsyncBlocBuilder`
  with calm skeleton/empty/error+retry defaults,
  `SukoonBlocIslandListener` (failures on the Island), and
  `SukoonBlocObserver` Sukoon-styled logging (`🌿 [Cubit] → state`,
  debug-only by default, custom sink supported).
- **i18n** (easy_localization ^3.0.8 — chosen over slang: runtime JSON,
  zero codegen): `SukoonI18n.wrap/ensureInitialized`, ar/en sample
  translations with tested key parity (`sampleTranslationsJson`),
  `context.sukoonTr`, `SukoonLocaleToggle` (عربي/EN, guarded).
- **Time/money** (intl ^0.20.2, timezone ^0.11.2): Arabic relative time
  with correct plurals («منذ ٥ دقائق»، «منذ ساعتين»، «بعد ساعة»),
  Arabic-Indic ⇄ Latin digits, `SukoonMoney` EGP/SAR/USD (+compact),
  number/compact/percent formatting, `SukoonTimeZones` IANA conversion
  (Cairo/Riyadh/Dubai…, UTC fallback on unknown zones).

## 10.0.0

First release of `sukoon_data`, the optional adapter package for
Sukoon UI v10. The core `sukoon_ui` stays dependency-light; this
package adds the integrations:

- **SukoonApiClient** (dio ^5.11.1) — base URL, auth-token callback
  refreshed per attempt with one-shot 401 refresh-and-replay, retries
  with exponential backoff + jitter for idempotent methods
  (`Retry-After` honored), in-memory ETag/Last-Modified/
  Cache-Control GET cache, typed `get`/`post`/`put`/`patch`/`delete`
  helpers, one localized `SukoonApiException` (Arabic by default),
  error/loading/success Islands.
- **SukoonLiveStream** (web_socket_channel ^3.0.3) — connect/reconnect
  with capped backoff, decoded JSON message stream, offline send
  queue, heartbeat, Island status announcements, agent-token
  streaming (`streamAgent`, `agentTokens`, `agentText`) across common
  server frame shapes.
- **SukoonRouter** (go_router ^18.2.1) — factory with Sukoon page
  transitions on every route, pure `SukoonAuthGuard` redirect logic
  (return-path + open-redirect protection), stateful pill-nav shell,
  Arabic route-error page.
- **SukoonProviders** (flutter_riverpod ^3.5.0) — preset, theme-mode
  and adaptive notifiers (adaptive state mirrored into the core
  `SukoonAdaptiveController`), derived theme providers, and the
  `SukoonRiverpodApp` shell bridge for router or plain-home apps.
- **SukoonMarkdown** (flutter_markdown ^0.7.7+1) — Sukoon typography,
  RTL-first alignment, seed-dot bullets, golden-edge blockquotes,
  LTR code cards with language label + copy-to-Island, link taps on
  the Island, graceful images, and a Material-theme shim so it works
  inside Sukoon's forked theme.

Shared `SukoonBackoffPolicy` and guarded `SukoonIslandFeedback`
underpin the network adapters. Arabic is the default everywhere;
everything degrades gracefully without a context, token or server.
