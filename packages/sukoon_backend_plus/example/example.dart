// Sukoon Backend Plus example — runs fully in demo/mock mode with
// zero config. Go live per service with --dart-define (see README):
//   flutter run -t example/example.dart \
//     --dart-define=APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1 \
//     --dart-define=APPWRITE_PROJECT=YOUR_PROJECT \
//     --dart-define=POCKETBASE_URL=https://pb.example.com \
//     --dart-define=GRAPHQL_URL=https://api.example.com/graphql \
//     --dart-define=SOCKET_URL=https://socket.example.com \
//     --dart-define=MQTT_BROKER=broker.example.com \
//     --dart-define=ALGOLIA_APP_ID=... --dart-define=ALGOLIA_SEARCH_KEY=...

import 'package:sukoon_backend_plus/sukoon_backend_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final SukoonAppwrite appwrite = SukoonAppwrite.init(
    endpoint: const String.fromEnvironment('APPWRITE_ENDPOINT'),
    projectId: const String.fromEnvironment('APPWRITE_PROJECT'),
  );
  final SukoonPocketBase pocket = SukoonPocketBase.init(
    baseUrl: const String.fromEnvironment('POCKETBASE_URL'),
  );
  final SukoonGraphQL graphql = SukoonGraphQL.init(
    endpoint: const String.fromEnvironment('GRAPHQL_URL'),
  );
  final SukoonSocketIo socket = SukoonSocketIo.init(
    url: const String.fromEnvironment('SOCKET_URL'),
  );
  final SukoonMqtt mqtt = SukoonMqtt.init(
    broker: const String.fromEnvironment('MQTT_BROKER'),
  );
  final SukoonSearch search = SukoonSearch.algolia(
    appId: const String.fromEnvironment('ALGOLIA_APP_ID'),
    apiKey: const String.fromEnvironment('ALGOLIA_SEARCH_KEY'),
    index: 'products',
  );

  runApp(
    graphql.wrap(
      child: SukoonApp(
        title: 'سكون باك إند بلس',
        island: true,
        home: _Home(
          appwrite: appwrite,
          pocket: pocket,
          socket: socket,
          mqtt: mqtt,
          search: search,
        ),
      ),
    ),
  );
}

class _Home extends StatefulWidget {
  const _Home({
    required this.appwrite,
    required this.pocket,
    required this.socket,
    required this.mqtt,
    required this.search,
  });

  final SukoonAppwrite appwrite;
  final SukoonPocketBase pocket;
  final SukoonSocketIo socket;
  final SukoonMqtt mqtt;
  final SukoonSearch search;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  String _query = '';
  String _log = 'جرّب أي خدمة — الكل شغال تجريبي بدون مفاتيح.';

  void _say(String text) => setState(() => _log = text);

  @override
  void initState() {
    super.initState();
    widget.socket.connect();
    widget.socket.on('chat:message').listen((SukoonSocketEvent e) {
      if (mounted) _say('Socket.IO وصل: ${e.dataMap['text']}');
    });
    widget.mqtt.subscribe('sukoon/demo/+').listen((SukoonMqttMessage m) {
      if (mounted) _say('MQTT ${m.topic}: ${m.payload}');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سكون باك إند بلس'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: SukoonSocketStatusChip(socket: widget.socket),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SukoonPlusModeBanner(state: widget.appwrite.state),
          SukoonPlusModeBanner(state: widget.pocket.state),
          SukoonPlusModeBanner(state: widget.search.state),
          const SizedBox(height: 12),
          Text(_log, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonal(
                onPressed: () async {
                  final SukoonPlusUser user = await widget.appwrite.signIn(
                    email: 'demo@sukoon.app',
                    password: 'demo-password',
                  );
                  _say('Appwrite: أهلًا ${user.label}');
                },
                child: const Text('Appwrite دخول'),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  final List<SukoonPlusDoc> rows = await widget.pocket.list(
                    'wallet',
                  );
                  _say(
                    'PocketBase: ${rows.length} صف — ${rows.first.stringOf('title')}',
                  );
                },
                child: const Text('PocketBase صفوف'),
              ),
              FilledButton.tonal(
                onPressed: () => widget.socket.emit(
                  'chat:message',
                  <String, dynamic>{'text': 'أهلًا من سكون'},
                ),
                child: const Text('Socket.IO إرسال'),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  await widget.mqtt.connect();
                  widget.mqtt.publish('sukoon/demo/temp', '٢٤ درجة');
                },
                child: const Text('MQTT نشر'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SukoonQuery(
            document: 'query { wallet { title } }',
            mockData: const <String, dynamic>{
              'wallet': <Map<String, dynamic>>[
                <String, dynamic>{'title': 'محفظة تجريبية من GraphQL'},
              ],
            },
            builder:
                (
                  BuildContext context,
                  Map<String, dynamic> data,
                  Future<void> Function() refetch,
                ) {
                  final List<dynamic> wallet =
                      (data['wallet'] as List<dynamic>?) ?? const <dynamic>[];
                  return Text(
                    'GraphQL: ${wallet.isEmpty ? 'لا بيانات' : (wallet.first as Map)['title']}',
                  );
                },
          ),
          const SizedBox(height: 20),
          SukoonPlusSearchField(
            onQuery: (String q) => setState(() => _query = q),
          ),
          const SizedBox(height: 12),
          SukoonSearchResults(
            search: widget.search,
            query: _query,
            onHitTap: (SukoonSearchHit hit) =>
                SukoonIsland.success(context, hit.title),
          ),
        ],
      ),
    );
  }
}
