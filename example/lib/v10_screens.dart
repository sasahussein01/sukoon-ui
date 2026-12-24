import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v10 demo screens: «التكاملات» — optional API adapter packages.
// The demo APK is packaged manually, so native plugins are NOT bundled
// here; these screens are an honest catalog + simulated showcases.
// Real wiring lives in packages/sukoon_device|media|data|backend.

class _Adapter {
  const _Adapter(this.icon, this.name, this.arabic, this.plugins, this.snippet);
  final IconData icon;
  final String name;
  final String arabic;
  final String plugins;
  final String snippet;
}

const _adapters = <_Adapter>[
  _Adapter(
    Icons.phone_android_rounded,
    'sukoon_device',
    'الجهاز: بطارية وشبكة وبصمة وإشعارات نظام وموقع ومشاركة',
    'battery · connectivity · sensors · vibration · local_auth · '
        'permissions · geolocator · share · app_links · review · '
        'workmanager · local_notifications',
    'SukoonConnectivity.watchIsland(context);\n'
        'final ok = await SukoonBiometric\n'
        '    .authenticate(context);',
  ),
  _Adapter(
    Icons.play_circle_outline_rounded,
    'sukoon_media',
    'الوسائط: Rive وصوت وفيديو وكاميرا مسح وQR وصور شبكية',
    'rive · flutter_animate · confetti · cached_network_image · '
        'just_audio · video_player · image/file picker · '
        'mobile_scanner · qr_flutter',
    'SukoonScannerScreen(\n'
        '  onResult: (code) => ...);\n'
        'const SukoonQrCode(data: url);',
  ),
  _Adapter(
    Icons.cloud_outlined,
    'sukoon_data',
    'البيانات: API وبث مباشر وتنقل وحالة وماركداون',
    'dio · web_socket_channel · go_router · riverpod · '
        'flutter_markdown',
    'final api = SukoonApiClient(\n'
        '  baseUrl: url, context: context);\n'
        'await api.get(\'/wallet\');',
  ),
  _Adapter(
    Icons.storage_rounded,
    'sukoon_backend',
    'الخادم: Supabase وFirebase حسابات ومزامنة ودفع للجزيرة',
    'supabase_flutter · firebase_core/auth/firestore/messaging',
    'await SukoonSupabase.init(\n'
        '  url: url, anonKey: key);\n'
        'SukoonAuthGate(home: Home());',
  ),
];

Widget _header(BuildContext context, String title, String subtitle) {
  final theme = Theme.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Flexible(child: Text(title, style: theme.textTheme.headlineMedium)),
          const SizedBox(width: 8),
          const SukoonSeedDot(size: 9),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
    ],
  );
}

Widget _codeBox(BuildContext context, String code) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        code,
        style: const TextStyle(fontFamily: 'SukoonSans', fontSize: 12.5, height: 1.45),
      ),
    ),
  );
}

/// «التكاملات» — v10 optional adapter catalog.
class IntegrationsScreenV10 extends StatelessWidget {
  const IntegrationsScreenV10({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          _header(
            context,
            'التكاملات',
            'حزم اختيارية أنيقة — القلب خفيف، والقوة عند الحاجة',
          ),
          for (final a in _adapters) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(a.icon, color: scheme.onPrimaryContainer),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  a.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(a.arabic, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        Chip(
                          label: const Text('اختيارية'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        a.plugins,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _codeBox(context, a.snippet),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'ملحوظة صادقة: هذا الـ APK التجريبي لا يضمّن الإضافات الأصلية؛ '
            'الشاشة كتالوج ومحاكاة، والتوصيل الحقيقي في الحزم نفسها.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Simulated biometric + scanner + notifications showcase.
class IntegrationsShowcaseV10 extends StatelessWidget {
  const IntegrationsShowcaseV10({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          _header(context, 'تكاملات حية', 'بصمة ومسح وإشعارات ووسائط بهوية سكون'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.fingerprint_rounded, size: 64, color: scheme.primary),
                  const SizedBox(height: 10),
                  Text('تأكيد بالبصمة', style: theme.textTheme.titleMedium),
                  Text(
                    'local_auth مربوط بدفع سكون وقفل PIN',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {},
                    child: const Text('تأكيد الدفع'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 72,
                        color: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('ماسح QR', style: theme.textTheme.titleMedium),
                  Text(
                    'mobile_scanner بإطار سكون وفلاش ونتيجة للجزيرة',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const SukoonBrandIcon(SukoonBrand.gmail, size: 34),
              title: const Text('إشعار نظام → جزيرة'),
              subtitle: const Text('flutter_local_notifications وFCM بشعار حقيقي'),
              trailing: const Icon(Icons.notifications_active_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.battery_charging_full_rounded, color: scheme.primary),
              title: const Text('بطارية وشبكة حقيقية'),
              subtitle: const Text('الذكاء التكيفي يخفف التأثيرات تلقائيًا'),
              trailing: const Text('82%'),
            ),
          ),
        ],
      ),
    );
  }
}
