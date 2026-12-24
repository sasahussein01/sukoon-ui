// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Data example — all five adapters in one small app:
// Riverpod identity providers + go_router shell with auth guard,
// a Dio API client, a reconnecting WebSocket with agent streaming,
// and Sukoon-styled Markdown. Network endpoints are placeholders;
// every call is guarded, so the app runs (and fails gracefully on the
// Island) without a server.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sukoon_data/sukoon_data.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// Root navigator key — also how the data layer reaches the Island.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Demo auth state (a ChangeNotifier so the router refreshes on it).
class DemoAuth extends ChangeNotifier {
  bool signedIn = false;

  void signIn() {
    signedIn = true;
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    notifyListeners();
  }
}

final DemoAuth auth = DemoAuth();

final SukoonApiClient api = SukoonApiClient(
  baseUrl: 'https://api.example.com/v1',
  tokenProvider: () => auth.signedIn ? 'demo-token' : null,
  contextProvider: sukoonContextFromNavigator(navigatorKey),
  showLoadingIsland: true,
);

final SukoonLiveStream live = SukoonLiveStream(
  uri: Uri.parse('wss://api.example.com/v1/live'),
  contextProvider: sukoonContextFromNavigator(navigatorKey),
  showStatusOnIsland: true,
  heartbeatInterval: const Duration(seconds: 25),
);

final GoRouter router = SukoonRouter.create(
  navigatorKey: navigatorKey,
  refreshListenable: auth,
  authGuard: SukoonAuthGuard(isAuthenticated: () => auth.signedIn),
  routes: <RouteBase>[
    SukoonRouter.shell(
      tabs: <SukoonShellTab>[
        SukoonShellTab(
          path: '/',
          label: 'الرئيسية',
          icon: Icons.home_rounded,
          builder: (BuildContext context, GoRouterState state) =>
              const HomePage(),
          routes: <RouteBase>[
            SukoonRouter.route(
              path: 'item/:id',
              transition: SukoonPageTransitionKind.petalMorph,
              builder: (BuildContext context, GoRouterState state) =>
                  ItemPage(id: state.pathParameters['id'] ?? ''),
            ),
          ],
        ),
        SukoonShellTab(
          path: '/agent',
          label: 'المساعد',
          icon: Icons.auto_awesome_rounded,
          builder: (BuildContext context, GoRouterState state) =>
              const AgentPage(),
        ),
        SukoonShellTab(
          path: '/settings',
          label: 'الإعدادات',
          icon: Icons.settings_rounded,
          builder: (BuildContext context, GoRouterState state) =>
              const SettingsPage(),
        ),
      ],
    ),
    SukoonRouter.route(
      path: '/login',
      transition: SukoonPageTransitionKind.scale,
      builder: (BuildContext context, GoRouterState state) => const LoginPage(),
    ),
  ],
);

void main() {
  runApp(
    SukoonProviders.scope(
      preset: SukoonPreset.sukoon,
      child: SukoonRiverpodApp(router: router, title: 'سكون داتا'),
    ),
  );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'مرحبًا بك في سكون',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: SukoonSpacing.lg),
            FilledButton(
              onPressed: auth.signIn,
              child: const Text('تسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _loadProfile() async {
    try {
      final String name = await api.get<String>(
        '/me',
        decode: (Object? json) => (json as Map)['name'] as String,
        options: const SukoonRequestOptions(
          successMessage: 'تم تحميل ملفك الشخصي',
        ),
      );
      SukoonIslandFeedback.info(
        sukoonContextFromNavigator(navigatorKey),
        'أهلًا $name',
      );
    } on SukoonApiException {
      // Already reported on the Island in Arabic by the client.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          FilledButton(
            onPressed: _loadProfile,
            child: const Text('تحميل الملف الشخصي (API)'),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          OutlinedButton(
            onPressed: () => context.go('/item/42'),
            child: const Text('فتح عنصر (انتقال بتلة)'),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          const SukoonMarkdown(
            data:
                '## ماركداون سكون\n\n'
                'نص عربي **عريض** مع [رابط](https://example.com) '
                'و`كود` داخل السطر.\n\n'
                '- عنصر أول\n- عنصر ثانٍ\n\n'
                '```dart\nfinal api = SukoonApiClient(baseUrl: url);\n```\n\n'
                '> اقتباس بحافة ذهبية هادئة.',
          ),
        ],
      ),
    );
  }
}

class ItemPage extends StatelessWidget {
  const ItemPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('عنصر $id')),
      body: Center(child: Text('تفاصيل العنصر رقم $id')),
    );
  }
}

class AgentPage extends StatefulWidget {
  const AgentPage({super.key});

  @override
  State<AgentPage> createState() => _AgentPageState();
}

class _AgentPageState extends State<AgentPage> {
  String _reply = '';

  Future<void> _ask() async {
    setState(() => _reply = '');
    await for (final String token in live.streamAgent(<String, dynamic>{
      'prompt': 'اكتب ترحيبًا قصيرًا',
    })) {
      if (!mounted) return;
      setState(() => _reply += token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المساعد')),
      body: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            FilledButton(
              onPressed: _ask,
              child: const Text('اسأل المساعد (بث حي)'),
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Expanded(
              child: SingleChildScrollView(
                child: SukoonMarkdown(
                  data: _reply.isEmpty ? '_الرد سيظهر هنا…_' : _reply,
                  style: SukoonMarkdownStyle.compact,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SukoonPreset preset = ref.watch(sukoonPresetProvider);
    final ThemeMode mode = ref.watch(sukoonThemeModeProvider);
    final SukoonAdaptiveState adaptive = ref.watch(sukoonAdaptiveProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          ListTile(
            title: const Text('لوحة الألوان'),
            subtitle: Text(preset.arabicLabel),
            trailing: const Icon(Icons.palette_rounded),
            onTap: () => ref.read(sukoonPresetProvider.notifier).cycle(),
          ),
          SwitchListTile(
            title: const Text('الوضع الليلي'),
            value: mode == ThemeMode.dark,
            onChanged: (bool dark) =>
                ref.read(sukoonThemeModeProvider.notifier).setDark(dark),
          ),
          SwitchListTile(
            title: const Text('وضع اليد الواحدة'),
            value: adaptive.oneHandMode,
            onChanged: (bool value) =>
                ref.read(sukoonAdaptiveProvider.notifier).setOneHandMode(value),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          OutlinedButton(
            onPressed: auth.signOut,
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}
