// Sukoon Maps Plus example — runs with zero config: the map shows the
// calm no-key placeholder, directions are mock. Go live:
// 1) Add the Maps SDK key natively (AndroidManifest + AppDelegate,
//    exact snippets in the package README).
// 2) flutter run -t example/example.dart \
//      --dart-define=GOOGLE_MAPS_KEY=true \
//      --dart-define=GOOGLE_DIRECTIONS_KEY=YOUR_DIRECTIONS_KEY

import 'package:sukoon_maps_plus/sukoon_maps_plus.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonRouteStep, SukoonTravelMode is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart'
    hide SukoonRouteStep, SukoonTravelMode;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SukoonApp(title: 'خرائط سكون بلس', island: true, home: _Home()));
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final SukoonGoogleMapController _map = SukoonGoogleMapController();
  final SukoonDirectionsClient _directions = SukoonDirectionsClient.google(
    apiKey: const String.fromEnvironment('GOOGLE_DIRECTIONS_KEY'),
  );
  SukoonGooglePlace? _selected;
  SukoonDirections? _route;
  SukoonTravelMode _mode = SukoonTravelMode.driving;

  Future<void> _routeTo(SukoonGooglePlace place) async {
    setState(() {
      _selected = place;
      _route = null;
    });
    final SukoonDirections route = await _directions.route(
      origin: SukoonGoogleCairoDemo.center,
      destination: place.position,
      mode: _mode,
      destinationLabel: place.title,
    );
    if (!mounted) return;
    setState(() => _route = route);
    final LatLngBounds? bounds = route.bounds;
    if (bounds != null) await _map.fitBounds(bounds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خرائط سكون بلس — القاهرة')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: SukoonGoogleMap(
              config: const SukoonGoogleMapConfig(
                apiKeyConfigured: bool.fromEnvironment('GOOGLE_MAPS_KEY'),
              ),
              places: SukoonGoogleCairoDemo.places,
              selectedId: _selected?.id,
              route: _route?.points,
              clustered: true,
              controller: _map,
              onPlaceTap: (SukoonGooglePlace place) =>
                  setState(() => _selected = place),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _selected == null
                ? const Text('اختار مكانًا من الخريطة بهدوء.')
                : _route == null
                ? SukoonGooglePlaceCard(
                    place: _selected!,
                    onDirections: () => _routeTo(_selected!),
                    onClose: () => setState(() => _selected = null),
                  )
                : SukoonDirectionsCard(
                    directions: _route,
                    mode: _mode,
                    destinationLabel: _selected!.title,
                    onModeChanged: (SukoonTravelMode mode) {
                      setState(() => _mode = mode);
                      _routeTo(_selected!);
                    },
                    onStart: () => SukoonIsland.success(context, 'رحلة هادئة!'),
                  ),
          ),
        ],
      ),
    );
  }
}
