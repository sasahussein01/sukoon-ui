# Sukoon v73 dev presets — أدوات تطوير جاهزة الوصفة

Checked on pub.dev 2026-12-28. These are **dev/template** tools:
add them to your app's `dev_dependencies` (or template), never to
the Sukoon core. Pin the tested set together; the shared
build_runner codegen wave is the main version-conflict risk.

| Tool | Version | Use |
|---|---|---|
| build_runner | 2.17.2 | Codegen pipeline (drift/freezed/slang/envied) |
| freezed | 4.0.3 | Immutable models/unions for loading/empty/error states |
| json_serializable | 6.15.2 | JSON models |
| go_router_builder | 4.5.5 | Typed routes |
| slang | 4.19.4 | Type-safe i18n, Arabic plural/gender |
| envied | 1.3.11 | Obfuscated env/API keys (still not a vault) |
| mocktail | 1.0.5 | Mocking without codegen |
| alchemist | 0.15.0 | Golden tests with platform variants |
| widgetbook | 3.25.0 | Component catalog / design QA |
| accessibility_tools | 3.0.0 | Dev a11y overlay (tap targets, semantics) — debug only |
| flutter_native_splash | 2.4.8 | Native splash matching Sukoon launch |
| flutter_launcher_icons | 0.14.4 | Launcher icons incl. adaptive |

Avoid (researched, with reasons): flutter_screenutil and
responsive_framework (fight Sukoon locked rhythm), get_storage
(stale 2023), beamer (stale), Syncfusion charts/datagrid/pdf
(commercial license; use fl_chart/pdfrx), stream_chat_flutter and
onesignal_flutter and flutter_blue_plus (commercial/unknown
license terms — optional only with your own license/keys).
