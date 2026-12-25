# Sukoon Maps — خرائط سكون

Optional maps adapter for **Sukoon UI v12**. Calm `flutter_map` tiles
(OSM / CARTO light+dark following the theme), signature seed pins, route
polylines, grid clustering, a place bottom-card, and floating camera
controls — Arabic RTL first, attribution always shown.

**Contract:** guarded APIs. An unmounted controller is a no-op, tiles
degrade to a calm surface offline (or with `enableTiles: false`), and
nothing here requests location permission — wire your own position
source into `onLocate` (e.g. `sukoon_device` location).

## Install

Optional monorepo package (`publish_to: none`); depend on it by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v12
  sukoon_maps:
    path: ../sukoon-ui-v12/packages/sukoon_maps
```

```dart
import 'package:sukoon_maps/sukoon_maps.dart';

SukoonMap(
  points: SukoonCairoDemo.points,   // demo data: Cairo landmarks
  route: SukoonCairoDemo.route,
  selectedId: selected?.id,
  userAgentPackageName: 'com.your.app',  // your real application id
  onPointTap: (point) => setState(() => selected = point),
  onLocate: () => controller.moveTo(myPosition, zoom: 15),
)
```

Overlay `SukoonPlaceCard(point: selected, …)` at the bottom of the same
`Stack` for the tap-to-card flow (see `example/main.dart`).

## Platform setup

### Android — `android/app/src/main/AndroidManifest.xml`

```xml
<!-- Tile downloads (flutter_map). No API key needed for OSM/CARTO. -->
<uses-permission android:name="android.permission.INTERNET"/>
<!-- Only if YOU wire onLocate to real GPS (e.g. via sukoon_device): -->
<!-- <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/> -->
```

### iOS — `ios/Runner/Info.plist`

No keys needed for tiles. Add `NSLocationWhenInUseUsageDescription`
only if you wire `onLocate` to real GPS.

## Tiles & attribution (important)

- `SukoonTileStyle.auto` (default) = CARTO Positron in light theme,
  CARTO Dark Matter in dark theme. `osm`, `cartoLight`, `cartoDark`
  force a style. No API keys.
- Attribution («© OpenStreetMap contributors © CARTO») is rendered on
  the map automatically — providers require it; do not hide it.
- Set `userAgentPackageName` to your real application id: OSM/CARTO may
  block generic agents, and heavy use needs your own tile source per
  their usage policies.

## What's inside

| API | What it does |
|---|---|
| `SukoonMap` | Map widget: tiles, seed pins, route, clustering, controls, attribution |
| `SukoonMapController` | `moveTo` / `zoomIn` / `zoomOut` / `fitPoints`, guarded |
| `SukoonMapPoint` | Place model (Arabic title/subtitle, icon, color, rating) |
| `SukoonSeedPin` / `SukoonClusterBubble` | Signature pin + cluster bubble |
| `SukoonPlaceCard` | Bottom card: rating/distance chips + directions action |
| `SukoonMapControls` | Floating +/−/locate pill |
| `SukoonClusterer` | Pure grid clustering (`cluster(points, zoom: …)`) |
| `SukoonTiles` | Tile URL/attribution table per style + brightness |
| `sukoonDistanceMeters`, `sukoonRouteLengthMeters`, `sukoonArabicDistance` | Haversine + «٢٫٤ كم» formatting |
| `SukoonCairoDemo` | Cairo landmarks + demo route |

## Limits (honest)

- Clustering is a simple lat/lng grid — great for hundreds of pins, not
  a spatial index for tens of thousands.
- Routes are drawn, not computed: bring your own polyline (no routing
  engine / directions API bundled).
- No offline tile caching; `enableTiles: false` is for tests/previews.
- Not device-verified in this repo's CI (no APK build); widget tests
  run offline with tiles disabled.
