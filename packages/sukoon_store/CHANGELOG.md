# Changelog

## 12.0.0

- Initial release: typed `SukoonStore` (Hive CE + in-memory fallback),
  TTL `SukoonCache` with stale-on-error, `SukoonSettings` /
  `SukoonSetting<T>`, guarded `SukoonSecureVault`, `SukoonDI` get_it
  helpers with one-call `setupStorage()`. Drift intentionally omitted
  (codegen) — rationale + template in README.
