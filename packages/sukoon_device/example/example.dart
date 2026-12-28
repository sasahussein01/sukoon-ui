// Sukoon Device — usage snippets (not a full app).
//
// Copy the pieces you need into your Sukoon app. Every call is
// guarded: on desktop / unsupported devices these degrade to calm
// no-ops instead of crashing. See README.md for the AndroidManifest
// permissions and iOS Info.plist keys each plugin needs.

import 'package:sukoon_device/sukoon_device.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonDeepLink is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonDeepLink;

/// Background-sync entry point: must be top-level and annotated.
@pragma('vm:entry-point')
void sukoonSyncDispatcher() {
  SukoonBackgroundSync.dispatcher((
    String task,
    Map<String, dynamic>? input,
  ) async {
    // TODO: your real sync (network, database, …). No UI here.
    return true; // false → OS retries with backoff
  });
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final SukoonNotifyCenter center = SukoonNotifyCenter();
final SukoonAdaptiveController adaptive = SukoonAdaptiveController();

/// Wire everything once, e.g. in `main()` / your home screen's
/// `initState`. Returns the watchers to cancel on dispose.
Future<List<Object>> wireSukoonDevice(BuildContext context) async {
  // Background sync + system notifications (mirror into the center,
  // Island on tap).
  await SukoonBackgroundSync.initialize(sukoonSyncDispatcher);
  await SukoonBackgroundSync.registerPeriodic();
  await SukoonSystemNotifications.init(
    center: center,
    contextProvider: () => navigatorKey.currentContext,
    onTap: (SukoonSystemNotificationTap tap) {
      // e.g. router.go(tap.payload ?? '/');
    },
  );

  if (!context.mounted) return <Object>[];

  // Battery → adaptive effects (glass/shaders calm down as charge
  // drains, low-battery Island under 15%).
  final batterySub = SukoonBattery.bindAdaptive(adaptive, context: context);

  // Offline Island pill + «عاد الاتصال» on reconnect.
  final connectivity = SukoonConnectivity.watchIsland(context, center: center);

  // Deep links → Island announcement + your router.
  final links = SukoonDeepLinks.listen(
    context,
    center: center,
    onLink: (SukoonDeepLink link) {
      // e.g. router.go(link.route, extra: link.query);
    },
  );

  return <Object>[batterySub, connectivity, links];
}

/// One-liners you sprinkle through the app.
Future<void> sukoonDeviceActions(BuildContext context) async {
  // Biometrics with Sukoon sheet + Island confirmation.
  final bool verified = await SukoonBiometric.prompt(
    context,
    reason: 'تأكيد عملية الدفع',
    center: center,
  );
  if (!verified || !context.mounted) return;

  // Permission with Arabic explanation sheet first.
  final PermissionStatus camera = await SukoonPermissions.request(
    context,
    Permission.camera,
  );
  if (!context.mounted) return;

  // Location snapshot (never throws; check status when unavailable).
  final SukoonLocationSnapshot location = await SukoonLocation.current();
  if (!context.mounted) return;

  // Share with Island confirmation.
  if (camera.isGranted && location.isAvailable) {
    await SukoonShare.text(context, 'موقعي: ${location.mapsUrl}');
  }
  if (!context.mounted) return;

  // Named rich haptics.
  await SukoonRichHaptics.play(SukoonRichHapticPattern.bloom);

  // System notification now + scheduled reminder.
  await SukoonSystemNotifications.show(
    title: 'طلبك في الطريق',
    body: 'سيصل خلال ٣٠ دقيقة',
    payload: 'sukoon://orders/42',
    category: 'الطلبات',
  );
  await SukoonSystemNotifications.schedule(
    at: DateTime.now().add(const Duration(hours: 1)),
    title: 'تذكير',
    body: 'موعدك بعد ساعة',
    category: 'المواعيد',
  );

  // Review prompt only at the right moment (persist launchCount /
  // lastAskedAt in your own storage).
  if (!context.mounted) return;
  await SukoonReview.maybeAsk(context, launchCount: 5);
}

/// Widgets: tilt parallax card, shake-to-hide balance, live location
/// card, battery chip, offline banner.
class SukoonDeviceShowcase extends StatelessWidget {
  const SukoonDeviceShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonConnectivityBanner(
      child: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[Text('محفظتي'), SukoonBatteryIndicator()],
          ),
          const SizedBox(height: SukoonSpacing.md),
          const SukoonTilt(
            child: SukoonGlassCard(
              child: SukoonShakePrivacy(child: Text('الرصيد: ١٢٬٥٠٠ ر.س')),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          const SukoonLocationCard.live(),
        ],
      ),
    );
  }
}
