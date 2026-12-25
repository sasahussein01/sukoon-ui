// Sukoon Store — مثال كامل: إعدادات محفوظة (وضع ليلي/إشعارات) + كاش.
//
// Run inside a Flutter app that depends on sukoon_store by path.

import 'package:sukoon_store/sukoon_store.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // سطر واحد يجهّز المخزن والكاش والخزنة والإعدادات.
  await SukoonDI.setupStorage();
  runApp(const SukoonStoreExample());
}

class SukoonStoreExample extends StatelessWidget {
  const SukoonStoreExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SukoonTheme.light(),
      darkTheme: SukoonTheme.dark(),
      home: const _SettingsHome(),
    );
  }
}

class _SettingsHome extends StatefulWidget {
  const _SettingsHome();

  @override
  State<_SettingsHome> createState() => _SettingsHomeState();
}

class _SettingsHomeState extends State<_SettingsHome> {
  SukoonSetting<bool>? _notifications;
  String _cached = '—';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SukoonStore store = SukoonDI.get<SukoonStore>();
    final SukoonSetting<bool> notifications = await SukoonSetting.boolean(
      store,
      'notifications',
      fallback: true,
    );
    // كاش بمهلة: أول مرة يجلب، وبعدها يقرأ من المخزن لمدة ساعة.
    final Object? greeting = await SukoonDI.get<SukoonCache>().getOrFetch(
      'greeting',
      ttl: const Duration(hours: 1),
      fetcher: () async => 'أهلًا بك في سكون',
    );
    if (!mounted) return;
    setState(() {
      _notifications = notifications;
      _cached = '$greeting';
    });
  }

  @override
  Widget build(BuildContext context) {
    final SukoonSetting<bool>? notifications = _notifications;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مخزن سكون — الإعدادات')),
        body: notifications == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  Text(_cached, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 20),
                  ValueListenableBuilder<bool>(
                    valueListenable: notifications,
                    builder: (BuildContext context, bool value, Widget? _) {
                      return SwitchListTile(
                        title: const Text('الإشعارات'),
                        subtitle: const Text('تُحفظ تلقائيًا في مخزن سكون'),
                        value: value,
                        onChanged: notifications.set,
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
