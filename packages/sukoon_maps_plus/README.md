# Sukoon Maps Plus — خرائط جوجل بهوية سكون

Optional **Google Maps** bridge for **Sukoon UI v13**, companion to
`sukoon_maps` (flutter_map / OSM, no key): Sukoon-styled Google Map
(calm light/dark styles), seed markers, marker clustering
(own grid clustering with seed badges), route polylines with casing, and
directions UI with a mockable REST client — Arabic RTL first.

**Guarded API key:** with no key configured the map renders a calm
placeholder (places as tappable chips + setup hint) instead of a
broken grey platform view, and directions serve mock routes. Design
reviews and tests never need a key.

## Install

Monorepo package (`publish_to: none`), depends on `sukoon_ui` by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v13
  sukoon_maps_plus:
    path: ../sukoon-ui-v13/packages/sukoon_maps_plus
```

Resolved versions (verified on pub.dev, 2026-12-24):

| Package | Version |
| --- | --- |
| `google_maps_flutter` | 2.20.1 |
| `http` | 1.7.0 |

## API key setup (required for the real map)

1. In [Google Cloud Console](https://console.cloud.google.com),
   enable **Maps SDK for Android**, **Maps SDK for iOS**, and
   (for live directions) **Directions API**. Create API keys and
   restrict them (Android package + SHA-1, iOS bundle id).
2. **Android** — `android/app/src/main/AndroidManifest.xml`, inside
   `<application>`:

   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_ANDROID_MAPS_KEY"/>
   <!-- Only if you enable myLocationEnabled: -->
   <!-- <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/> -->
   ```

3. **iOS** — `ios/Runner/AppDelegate.swift`:

   ```swift
   import GoogleMaps
   // inside application(_:didFinishLaunchingWithOptions:), before super:
   GMSServices.provideAPIKey("YOUR_IOS_MAPS_KEY")
   ```

   Plus `NSLocationWhenInUseUsageDescription` in `Info.plist` only
   if you enable `myLocationEnabled` (this package never requests
   location permission itself).
4. Tell Dart the key is wired (the key itself stays native):

   ```dart
   const config = SukoonGoogleMapConfig(apiKeyConfigured: true);
   // or: bool.fromEnvironment('GOOGLE_MAPS_KEY') with
   // --dart-define=GOOGLE_MAPS_KEY=true
   ```

## Usage

```dart
import 'package:sukoon_maps_plus/sukoon_maps_plus.dart';

final map = SukoonGoogleMapController();
SukoonGoogleMap(
  config: const SukoonGoogleMapConfig(apiKeyConfigured: true),
  places: SukoonGoogleCairoDemo.places, // or your SukoonGooglePlace list
  selectedId: selected?.id,
  route: directions?.points,
  clustered: true,                      // seed cluster badges
  controller: map,
  onPlaceTap: (place) => setState(() => selected = place),
)
// overlay SukoonGooglePlaceCard(place: selected, onDirections: ...)
```

Directions (mock without a key, Arabic steps with one):

```dart
final client = SukoonDirectionsClient.google(
  apiKey: const String.fromEnvironment('GOOGLE_DIRECTIONS_KEY'));
final route = await client.route(
  origin: myPosition, destination: place.position,
  mode: SukoonTravelMode.walking, destinationLabel: place.title);
SukoonDirectionsCard(directions: route, mode: mode,
    destinationLabel: place.title, onModeChanged: reRoute)
```

The Directions **web-service** key is separate from the Maps SDK
keys; restrict it by API and consider proxying via your backend in
production. Instructions come back in Arabic (`language: 'ar'`).

## Styles

`SukoonGoogleMapConfig.styleLight/styleDark` default to the calm
Sukoon styles (`sukoonGoogleMapStyleLight/Dark`); pass your own JSON
or `null` for Google defaults. The widget follows the Sukoon theme
brightness automatically.

## Limits

- Real map rendering needs the native keys above + a device/emulator
  with Google Play services (Android) — tests cover logic, parsers,
  clustering model/bitmaps and placeholder/card widgets only.
- Clustering is implemented in-package (`sukoonClusterPlaces`, grid
  by zoom): google_maps_cluster_manager 3.1.0 does not compile
  against google_maps_flutter 2.20's platform interface (its own
  `ClusterManager`/`Cluster` types now clash inside that package),
  verified 2026-12-24, so the dependency was dropped.
- Directions is route-only (no Places autocomplete/geocoding yet).
