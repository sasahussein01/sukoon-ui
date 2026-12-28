// Sukoon Maps — مثال كامل: خريطة القاهرة بدبابيس البذرة ومسار وبطاقة مكان.
//
// Run inside a Flutter app that depends on sukoon_maps by path; add the
// INTERNET permission on Android (see README). Tiles load from CARTO/OSM.

import 'package:sukoon_maps/sukoon_maps.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonPlaceCard is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonPlaceCard;

void main() => runApp(const SukoonMapsExample());

class SukoonMapsExample extends StatelessWidget {
  const SukoonMapsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SukoonTheme.light(),
      darkTheme: SukoonTheme.dark(),
      home: const _MapHome(),
    );
  }
}

class _MapHome extends StatefulWidget {
  const _MapHome();

  @override
  State<_MapHome> createState() => _MapHomeState();
}

class _MapHomeState extends State<_MapHome> {
  final SukoonMapController _controller = SukoonMapController();
  SukoonMapPoint? _selected;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('خريطة سكون — القاهرة')),
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: SukoonMap(
                controller: _controller,
                points: SukoonCairoDemo.points,
                route: SukoonCairoDemo.route,
                selectedId: _selected?.id,
                // Set your real application id (tile User-Agent).
                userAgentPackageName: 'com.example.sukoon_maps_example',
                onPointTap: (SukoonMapPoint point) =>
                    setState(() => _selected = point),
                onMapTap: (_) => setState(() => _selected = null),
                onLocate: () =>
                    _controller.moveTo(SukoonCairoDemo.center, zoom: 14),
              ),
            ),
            if (_selected != null)
              PositionedDirectional(
                start: 14,
                end: 14,
                bottom: 28,
                child: SukoonPlaceCard(
                  point: _selected!,
                  distanceMeters: sukoonDistanceMeters(
                    SukoonCairoDemo.center,
                    _selected!.position,
                  ),
                  onClose: () => setState(() => _selected = null),
                  onDirections: () =>
                      _controller.moveTo(_selected!.position, zoom: 15),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
