# Changelog

## 10.0.0

First release of the optional `sukoon_device` adapter for Sukoon UI v10.

- `SukoonBattery` — level/state stream, pure intensity/budget mapping,
  `bindAdaptive` feeding `SukoonAdaptiveController`, battery chip.
- `SukoonConnectivity` — online/offline state, automatic offline Island
  pill (banner fallback) + «عاد الاتصال», offline banner widget.
- `SukoonTilt` sensor-parallax wrapper and `SukoonShakePrivacy`
  shake-to-blur veil with a pure, testable shake detector.
- `SukoonRichHaptics` — 13 named amplitude waveforms plus a bridge
  from core `SukoonHapticPattern`.
- `SukoonBiometric` — bool/detailed authenticate, Sukoon prompt sheet,
  Island confirmation.
- `SukoonPermissions` — Arabic explanation sheet before the OS dialog,
  settings trip on permanent denial.
- `SukoonLocation` — guarded snapshot/stream, haversine + Arabic
  distance, live location card, labelled demo fallback.
- `SukoonShare` — text/link/files with Island confirmation.
- `SukoonDeepLinks` — parsed route stream + Island announcement.
- `SukoonReview` — pure right-moment gate + warm-up sheet.
- `SukoonBackgroundSync` — workmanager periodic/one-off registration,
  guarded dispatcher, Island/system completion notices.
- `SukoonSystemNotifications` — init/show/schedule/cancel mirrored
  into `SukoonNotifyCenter`, tap → Island.
- Everything guarded (desktop/tests degrade to no-op), Arabic labels
  by default, RTL-aware.
- `connectivity_plus` pinned to `^7.3.1`: 7.3.2 conflicts with
  `geolocator 14.2.0` over the `dbus` version.
