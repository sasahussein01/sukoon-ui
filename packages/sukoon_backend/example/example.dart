// Sukoon Backend example — runs fully in demo mode with zero config.
//
// Try it:  flutter run -t example/example.dart   (from an app that
// depends on sukoon_backend), or copy this file into your app's lib/.
//
// Go live with Supabase:
//   flutter run --dart-define=SUPABASE_URL=https://YOUR.supabase.co \
//               --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
// Go live with Firebase: run `flutterfire configure`, then swap the
// init below for SukoonFirebase.init(options: DefaultFirebaseOptions
// .currentPlatform) — the rest of the app does not change.

import 'dart:typed_data';

import 'package:sukoon_backend/sukoon_backend.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Guarded: empty defines → demo mode, never a crash.
  final SukoonSupabase backend = await SukoonSupabase.init(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  // Firebase alternative (after `flutterfire configure`):
  // final SukoonFirebase backend = await SukoonFirebase.init(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  // FirebaseMessaging.onBackgroundMessage(
  //   sukoonFirebaseBackgroundHandler,
  // );

  runApp(
    SukoonApp(
      title: 'سكون باك إند',
      island: true,
      home: SukoonAuthGate(
        adapter: backend,
        allowAnonymous: true,
        homeBuilder: (BuildContext context, SukoonBackendUser user) =>
            _Home(backend: backend, user: user),
      ),
    ),
  );
}

class _Home extends StatefulWidget {
  const _Home({required this.backend, required this.user});

  final SukoonSupabase backend;
  final SukoonBackendUser user;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final SukoonNotifyCenter _center = SukoonNotifyCenter();
  final SukoonFirebase _firebaseDemo = SukoonFirebase.demo();

  @override
  Widget build(BuildContext context) {
    final SukoonSupabase backend = widget.backend;
    return Scaffold(
      appBar: AppBar(
        title: Text('أهلًا، ${widget.user.label}'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            tooltip: 'مركز الإشعارات',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => Scaffold(
                  body: SukoonNotificationCenter(controller: _center),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'تسجيل الخروج',
            onPressed: () => backend.signOut(),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          SukoonBackendModeBanner(state: backend.state),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(
                  'المحفظة (بث لحظي)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<SukoonWalletTx>>(
                  stream: backend.walletStream(),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<SukoonWalletTx>> snap,
                      ) {
                        final List<SukoonWalletTx> txs =
                            snap.data ?? const <SukoonWalletTx>[];
                        if (txs.isEmpty) {
                          return const Text('لا عمليات بعد.');
                        }
                        return Column(
                          children: <Widget>[
                            for (final SukoonWalletTx tx in txs)
                              ListTile(
                                leading: Icon(
                                  tx.incoming
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                ),
                                title: Text(tx.title),
                                subtitle: Text(tx.subtitle),
                                trailing: Text(
                                  '${tx.incoming ? '+' : ''}'
                                  '${tx.amountUsd.toStringAsFixed(2)}\$',
                                ),
                              ),
                          ],
                        );
                      },
                ),
                const SizedBox(height: 24),
                Text(
                  'الدردشة (بث لحظي)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<SukoonAIMessage>>(
                  stream: backend.chatStream(),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<SukoonAIMessage>> snap,
                      ) {
                        final List<SukoonAIMessage> msgs =
                            snap.data ?? const <SukoonAIMessage>[];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final SukoonAIMessage m in msgs)
                              Align(
                                alignment: m.isUser
                                    ? AlignmentDirectional.centerEnd
                                    : AlignmentDirectional.centerStart,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: m.isUser
                                        ? Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                        : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(m.text),
                                ),
                              ),
                          ],
                        );
                      },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: const Text('جرّب إشعار دفع (FCM → الجزيرة)'),
                  onPressed: () => _firebaseDemo.simulatePush(
                    context,
                    center: _center,
                    onTap: (SukoonPushPayload payload) {
                      SukoonIsland.success(context, 'فتحنا: ${payload.title}');
                    },
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: const Text('جرّب رفع ملف (تقدم في الجزيرة)'),
                  onPressed: () async {
                    try {
                      final SukoonUploadResult result = await backend
                          .uploadBytes(
                            bucket: 'avatars',
                            path: '${widget.user.id}/demo.txt',
                            bytes: Uint8List.fromList(
                              'Sukoon demo upload'.codeUnits,
                            ),
                            contentType: 'text/plain',
                            context: context,
                          );
                      if (context.mounted) {
                        SukoonIsland.success(
                          context,
                          result.demo
                              ? 'رفع تجريبي اكتمل'
                              : 'تم الرفع: ${result.path}',
                        );
                      }
                    } on SukoonBackendException catch (e) {
                      if (context.mounted) {
                        SukoonIsland.error(context, e.messageAr);
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
