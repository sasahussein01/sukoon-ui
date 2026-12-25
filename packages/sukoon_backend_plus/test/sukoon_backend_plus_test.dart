// Mock-only tests for sukoon_backend_plus: demo adapters, parsers,
// topic matching, Arabic errors, search widgets. No network, no keys,
// no real Appwrite/PocketBase/GraphQL/Socket/MQTT/search service.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sukoon_backend_plus/sukoon_backend_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('core', () {
    test('Arabic error mapping covers vendor codes', () {
      expect(
        sukoonPlusArabicError(code: 'user_invalid_credentials'),
        contains('غير صحيحة'),
      );
      expect(
        sukoonPlusArabicError(code: 'user_already_exists'),
        contains('بالفعل'),
      );
      expect(sukoonPlusArabicError(code: '429'), contains('محاولات كتير'));
      expect(sukoonPlusArabicError(code: '403'), contains('صلاحية'));
      expect(
        sukoonPlusArabicError(message: 'SocketException'),
        contains('الإنترنت'),
      );
      expect(sukoonPlusArabicError(code: '???'), contains('مشكلة'));
    });

    test('blank config detection drives demo mode', () {
      expect(sukoonPlusIsBlankConfig(''), isTrue);
      expect(sukoonPlusIsBlankConfig(null), isTrue);
      expect(sukoonPlusIsBlankConfig('YOUR_PROJECT'), isTrue);
      expect(sukoonPlusIsBlankConfig('real-id'), isFalse);
    });

    test('doc helpers read typed values', () {
      const SukoonPlusDoc doc = SukoonPlusDoc(
        id: '1',
        data: <String, dynamic>{'title': 'قهوة', 'amount': '85.5', 'ok': 1},
      );
      expect(doc.stringOf('title'), 'قهوة');
      expect(doc.doubleOf('amount'), 85.5);
      expect(doc.boolOf('ok'), isTrue);
      expect(doc.stringOf('missing', 'بديل'), 'بديل');
    });
  });

  group('Appwrite demo', () {
    test('blank config = demo, auth + docs + upload work locally', () async {
      final SukoonAppwrite backend = SukoonAppwrite.demo();
      expect(backend.state.isDemo, isTrue);
      expect(backend.client, isNull);
      final SukoonPlusUser user = await backend.signIn(
        email: 'a@sukoon.app',
        password: 'secret',
      );
      expect(user.label, 'a');
      expect((await backend.currentUser())?.id, user.id);

      final SukoonPlusDoc created = await backend.createDocument(
        databaseId: 'main',
        collectionId: 'wallet',
        data: <String, dynamic>{'title': 'عملية جديدة', 'amount': 10},
      );
      final List<SukoonPlusDoc> docs = await backend.listDocuments(
        databaseId: 'main',
        collectionId: 'wallet',
      );
      expect(docs.first.id, created.id);
      expect(docs.length, greaterThan(1)); // + Arabic seeds

      final SukoonAppwriteUpload upload = await backend.uploadBytes(
        bucketId: 'avatars',
        filename: 'a.txt',
        bytes: Uint8List.fromList(utf8.encode('hello')),
      );
      expect(upload.demo, isTrue);
      expect(upload.sizeBytes, 5);

      await backend.signOut();
      expect(await backend.currentUser(), isNull);
      backend.dispose();
    });

    test('bad endpoint = failed state, no throw', () {
      final SukoonAppwrite backend = SukoonAppwrite.init(
        endpoint: 'not a url',
        projectId: 'x',
      );
      expect(backend.state.isFailed, isTrue);
      expect(backend.isLive, isFalse);
    });

    test('watchCollection emits demo creates', () async {
      final SukoonAppwrite backend = SukoonAppwrite.demo();
      final Future<SukoonPlusDoc> next = backend
          .watchCollection(databaseId: 'main', collectionId: 'chat')
          .first;
      await backend.createDocument(
        databaseId: 'main',
        collectionId: 'chat',
        data: <String, dynamic>{'text': 'أهلًا'},
      );
      expect((await next).stringOf('text'), 'أهلًا');
      backend.dispose();
    });
  });

  group('PocketBase demo', () {
    test('auth + CRUD + realtime locally', () async {
      final SukoonPocketBase backend = SukoonPocketBase.demo();
      expect(backend.state.isDemo, isTrue);
      final SukoonPlusUser user = await backend.signUp(
        email: 'b@sukoon.app',
        password: 'secret123',
        name: 'سارة',
      );
      expect(user.label, 'سارة');
      expect(backend.currentUser?.id, user.id);

      final Future<SukoonPocketEvent> event = backend.watch('wallet').first;
      final SukoonPlusDoc doc = await backend.create(
        'wallet',
        <String, dynamic>{'title': 'راتب', 'amount': 1000},
      );
      expect((await event).isCreate, isTrue);
      expect((await backend.list('wallet')).first.id, doc.id);

      await backend.delete('wallet', doc.id);
      backend.signOut();
      expect(backend.currentUser, isNull);
      backend.dispose();
    });
  });

  group('GraphQL demo', () {
    test('query/mutate serve mock data', () async {
      final SukoonGraphQL graphql = SukoonGraphQL.demo();
      expect(graphql.state.isDemo, isTrue);
      final Map<String, dynamic> data = await graphql.query(
        'query { ping }',
        mockData: const <String, dynamic>{'ping': 'pong'},
      );
      expect(data['ping'], 'pong');
      final Map<String, dynamic> echo = await graphql.mutate(
        'mutation { x }',
        variables: const <String, dynamic>{'v': 1},
      );
      expect(echo['v'], 1);
    });

    testWidgets('SukoonQuery renders mock data in demo', (
      WidgetTester tester,
    ) async {
      final SukoonGraphQL graphql = SukoonGraphQL.demo();
      await tester.pumpWidget(
        graphql.wrap(
          child: SukoonApp(
            home: Scaffold(
              body: SukoonQuery(
                document: 'query { title }',
                mockData: const <String, dynamic>{'title': 'عنوان تجريبي'},
                builder: (
                  BuildContext context,
                  Map<String, dynamic> data,
                  Future<void> Function() refetch,
                ) => Text('${data['title']}'),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('عنوان تجريبي'), findsOneWidget);
    });
  });

  group('Socket.IO demo', () {
    test('emit echoes, ack returns payload, status connects', () async {
      final SukoonSocketIo socket = SukoonSocketIo.demo();
      expect(socket.state.isDemo, isTrue);
      socket.connect();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(socket.isConnected, isTrue);

      final Future<SukoonSocketEvent> echoed = socket.on('chat').first;
      socket.emit('chat', <String, dynamic>{'text': 'أهلًا'});
      expect((await echoed).dataMap['text'], 'أهلًا');

      final Object? ack = await socket.emitWithAck('ping', <String, dynamic>{
        'n': 1,
      });
      expect((ack! as Map)['n'], 1);
      socket.dispose();
    });
  });

  group('MQTT demo', () {
    test('topic filter matching', () {
      expect(
        sukoonMqttTopicMatches('sukoon/+/temp', 'sukoon/home/temp'),
        isTrue,
      );
      expect(sukoonMqttTopicMatches('sukoon/#', 'sukoon/home/temp'), isTrue);
      expect(
        sukoonMqttTopicMatches('sukoon/+/temp', 'sukoon/home/hum'),
        isFalse,
      );
      expect(sukoonMqttTopicMatches('a/b', 'a/b/c'), isFalse);
    });

    test('publish loops back to subscribers', () async {
      final SukoonMqtt mqtt = SukoonMqtt.demo();
      await mqtt.connect();
      expect(mqtt.isConnected, isTrue);
      final Future<SukoonMqttMessage> next = mqtt
          .subscribe('sukoon/home/+')
          .first;
      mqtt.publish('sukoon/home/temp', '{"v":24}');
      final SukoonMqttMessage msg = await next;
      expect(msg.topic, 'sukoon/home/temp');
      expect(msg.json?['v'], 24);
      mqtt.dispose();
    });
  });

  group('Search', () {
    test('mock search matches Arabic substrings + browse mode', () {
      expect(sukoonSearchMock('قهوة').single.title, contains('قهوة'));
      expect(sukoonSearchMock('').length, sukoonSearchMockCorpus.length);
      expect(sukoonSearchMock('zzz-no-match'), isEmpty);
      expect(sukoonSearchMock('إلكترونيات').length, 2);
    });

    test('missing keys fall back to mock', () async {
      final SukoonSearch search = SukoonSearch.algolia(index: 'products');
      expect(search.state.isDemo, isTrue);
      expect(search.provider, SukoonSearchProvider.mock);
      final SukoonSearchPage page = await search.search('محفظة');
      expect(page.hits.single.title, contains('محفظة'));
    });

    test('Algolia parser normalizes hits', () {
      final SukoonSearchPage page = sukoonParseAlgoliaResponse(
        'قهوة',
        <String, dynamic>{
          'nbHits': 1,
          'page': 0,
          'processingTimeMS': 3,
          'hits': <Map<String, dynamic>>[
            <String, dynamic>{
              'objectID': 'p1',
              'title': 'قهوة',
              'description': 'مختصة',
            },
          ],
        },
      );
      expect(page.total, 1);
      expect(page.hits.single.id, 'p1');
      expect(page.hits.single.subtitle, 'مختصة');
    });

    test('Typesense parser normalizes hits', () {
      final SukoonSearchPage page = sukoonParseTypesenseResponse(
        'قهوة',
        <String, dynamic>{
          'found': 1,
          'page': 1,
          'search_time_ms': 2,
          'hits': <Map<String, dynamic>>[
            <String, dynamic>{
              'text_match': 100,
              'document': <String, dynamic>{'id': 'p2', 'title': 'قهوة عربي'},
            },
          ],
        },
      );
      expect(page.hits.single.id, 'p2');
      expect(page.hits.single.score, 100);
    });

    test('live Algolia path uses REST with injected client', () async {
      late http.Request captured;
      final SukoonSearch search = SukoonSearch.algolia(
        appId: 'APPID',
        apiKey: 'search-key',
        index: 'products',
        httpClient: MockClient((http.Request req) async {
          captured = req;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'nbHits': 1,
                'hits': <Map<String, dynamic>>[
                  <String, dynamic>{'objectID': 'x', 'title': 'نتيجة حية'},
                ],
              }),
            ),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }),
      );
      expect(search.isLive, isTrue);
      final SukoonSearchPage page = await search.search('نتيجة');
      expect(page.hits.single.title, 'نتيجة حية');
      expect(captured.headers['X-Algolia-API-Key'], 'search-key');
      expect(captured.url.host, 'appid-dsn.algolia.net');
    });

    testWidgets('search field + results render mock hits', (
      WidgetTester tester,
    ) async {
      String query = '';
      await tester.pumpWidget(
        SukoonApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  children: <Widget>[
                    SukoonPlusSearchField(
                      debounce: Duration.zero,
                      onQuery: (String q) => setState(() => query = q),
                    ),
                    Expanded(
                      child: SukoonSearchResults(
                        search: SukoonSearch.mock(),
                        query: query,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('محفظة سكون'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'قهوة');
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('قهوة مختصة'), findsOneWidget);
      expect(find.text('محفظة سكون'), findsNothing);
    });
  });

  testWidgets('mode banner shows in demo, hides live', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const SukoonApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              SukoonPlusModeBanner(
                state: SukoonPlusState.demo(SukoonPlusService.appwrite),
              ),
              SukoonPlusModeBanner(
                state: SukoonPlusState.live(SukoonPlusService.mqtt),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.textContaining('وضع تجريبي'), findsOneWidget);
  });
}
