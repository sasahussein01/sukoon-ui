// Pure-logic + widget tests for sukoon_backend. No network, no real
// Supabase/Firebase project: demo mode is the thing under test.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_backend/sukoon_backend.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('Arabic error mapping', () {
    test('Supabase + Firebase auth codes map to Arabic', () {
      expect(
        sukoonArabicAuthError(code: 'invalid_credentials'),
        contains('غير صحيحة'),
      );
      expect(
        sukoonArabicAuthError(code: 'invalid-credential'),
        contains('غير صحيحة'),
      );
      expect(
        sukoonArabicAuthError(code: 'email_not_confirmed'),
        contains('أكّدتش'),
      );
      expect(
        sukoonArabicAuthError(code: 'email-already-in-use'),
        contains('بالفعل'),
      );
      expect(sukoonArabicAuthError(code: 'weak-password'), contains('ضعيفة'));
      expect(
        sukoonArabicAuthError(code: 'too-many-requests'),
        contains('محاولات كتير'),
      );
      expect(
        sukoonArabicAuthError(message: 'Failed host lookup: x.supabase.co'),
        contains('الإنترنت'),
      );
    });

    test('backend codes map to Arabic, unknown stays Arabic', () {
      expect(
        sukoonArabicBackendError(code: 'permission-denied'),
        contains('صلاحية'),
      );
      expect(
        sukoonArabicBackendError(
          message: 'new row violates row-level security',
        ),
        contains('صلاحية'),
      );
      expect(
        sukoonArabicBackendError(message: 'Bucket not found'),
        contains('Bucket'),
      );
      expect(sukoonArabicBackendError(code: '413'), contains('كبير'));
      expect(
        sukoonArabicBackendError(code: 'unavailable'),
        contains('غير متاحة'),
      );
      final String unknown = sukoonArabicBackendError(code: 'xyz-123');
      expect(unknown, contains('حصلت مشكلة'));
      // No raw English vendor text leaks to the UI.
      expect(unknown, isNot(contains('xyz')));
    });

    test('validation is Arabic and total', () {
      expect(sukoonValidateEmailAr(''), isNotNull);
      expect(sukoonValidateEmailAr('not-an-email'), contains('غير صحيح'));
      expect(sukoonValidateEmailAr('sara@example.com'), isNull);
      expect(sukoonValidatePasswordAr('123'), contains('قصيرة'));
      expect(sukoonValidatePasswordAr('secret1'), isNull);
    });
  });

  group('SukoonBackendUser', () {
    test('label + initials (Arabic names)', () {
      const SukoonBackendUser user = SukoonBackendUser(
        id: '1',
        provider: SukoonBackendProvider.supabase,
        displayName: 'سارة أحمد',
        email: 'sara@example.com',
      );
      expect(user.label, 'سارة أحمد');
      expect(user.initials, 'سأ');
      expect(user.isDemo, isFalse);
    });

    test('falls back to email prefix, then guest label', () {
      const SukoonBackendUser byEmail = SukoonBackendUser(
        id: '2',
        provider: SukoonBackendProvider.firebase,
        email: 'omar@example.com',
      );
      expect(byEmail.label, 'omar');
      const SukoonBackendUser guest = SukoonBackendUser(
        id: '3',
        provider: SukoonBackendProvider.firebase,
        isAnonymous: true,
      );
      expect(guest.label, 'زائر');
    });

    test('json round-trip + equality', () {
      final SukoonBackendUser user = SukoonBackendUser.demo(
        email: 'a@b.co',
        displayName: 'ليلة',
      );
      final SukoonBackendUser back = SukoonBackendUser.fromJson(user.toJson());
      expect(back, user);
      expect(back.provider, SukoonBackendProvider.demo);
      expect(back.isDemo, isTrue);
    });
  });

  group('demo mode state', () {
    test('state flags + equality', () {
      const SukoonBackendState demo = SukoonBackendState.demo(
        SukoonBackendProvider.supabase,
      );
      expect(demo.isDemo, isTrue);
      expect(demo.isLive, isFalse);
      expect(demo.messageAr, isNotEmpty);
      const SukoonBackendState live = SukoonBackendState.live(
        SukoonBackendProvider.firebase,
      );
      expect(live.isLive, isTrue);
      expect(live, isNot(demo));
    });

    test('Supabase init with no config → demo, never throws', () async {
      final SukoonSupabase backend = await SukoonSupabase.init();
      expect(backend.isDemo, isTrue);
      expect(backend.client, isNull);
      expect(backend.currentUser, isNull);
    });

    test('Supabase init with bad url → demo; strict → failed', () async {
      final SukoonSupabase demo = await SukoonSupabase.init(
        url: 'not a url',
        anonKey: '',
      );
      expect(demo.isDemo, isTrue);
      final SukoonSupabase strict = await SukoonSupabase.init(
        demoIfMissing: false,
      );
      expect(strict.state.isFailed, isTrue);
      expect(
        () => strict.signIn(email: 'a@b.co', password: 'secret1'),
        throwsA(isA<SukoonBackendException>()),
      );
    });

    test('Firebase init without native config → demo, never throws', () async {
      final SukoonFirebase backend = await SukoonFirebase.init(
        timeout: const Duration(seconds: 3),
      );
      // In the test environment there is no google-services config,
      // so guarded init must land in demo mode.
      expect(backend.isDemo, isTrue);
      expect(backend.app, isNull);
      expect(await backend.pushToken(), isNull);
      expect(await backend.tokenStream.first, isNull);
      expect(await backend.requestPushPermission(), SukoonPushPermission.demo);
    });

    test('demo auth flow: sign in, stream, sign out', () async {
      final SukoonSupabase backend = SukoonSupabase.demo();
      final List<SukoonBackendUser?> seen = <SukoonBackendUser?>[];
      final Stream<SukoonBackendUser?> stream = backend.userChanges;
      final Future<void> done = stream.take(3).forEach(seen.add);
      final SukoonAuthResult result = await backend.signIn(
        email: 'sara@example.com',
        password: 'secret1',
      );
      expect(result.isSignedIn, isTrue);
      expect(result.user!.email, 'sara@example.com');
      expect(backend.currentUser, result.user);
      await backend.signOut();
      await done.timeout(const Duration(seconds: 5));
      expect(seen.first, isNull);
      expect(seen[1]?.email, 'sara@example.com');
      expect(seen.last, isNull);
    });

    test('demo auth rejects bad input in Arabic', () async {
      final SukoonFirebase backend = SukoonFirebase.demo();
      await expectLater(
        backend.signIn(email: 'nope', password: 'secret1'),
        throwsA(
          isA<SukoonBackendException>().having(
            (SukoonBackendException e) => e.messageAr,
            'messageAr',
            contains('غير صحيح'),
          ),
        ),
      );
      await expectLater(
        backend.signUp(email: 'a@b.co', password: '123'),
        throwsA(isA<SukoonBackendException>()),
      );
    });

    test('demo streams serve Arabic seed data', () async {
      final SukoonSupabase backend = SukoonSupabase.demo();
      final List<SukoonAIMessage> chat = await backend.chatStream().first;
      expect(chat, isNotEmpty);
      expect(chat.first.text, contains('سكون'));
      final List<SukoonWalletTx> wallet = await backend.walletStream().first;
      expect(wallet, isNotEmpty);
      expect(wallet.first.incoming, isTrue);

      final SukoonFirebase firebase = SukoonFirebase.demo();
      final List<SukoonFirestoreDoc> docs = await firebase
          .collectionStream('messages')
          .first;
      expect(docs, isNotEmpty);
      expect(docs.first.row['id'], isNotEmpty);
      final List<SukoonFirestoreDoc> unknown = await firebase
          .collectionStream('whatever')
          .first;
      expect(unknown, isEmpty);
    });

    test('demo upload pretends + reports progress', () async {
      final SukoonSupabase backend = SukoonSupabase.demo();
      final List<double> progress = <double>[];
      final SukoonUploadResult result = await backend.uploadBytes(
        bucket: 'avatars',
        path: 'u1/a.txt',
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
        onProgress: progress.add,
      );
      expect(result.demo, isTrue);
      expect(result.publicUrl, isNull);
      expect(progress.last, 1.0);
    });
  });

  group('row + push mappers (pure)', () {
    test('chat row: sender id decides isUser', () {
      final SukoonBackendChatMessage mine = SukoonBackendChatMessage.fromRow(
        <String, dynamic>{
          'id': 'm1',
          'text': 'مرحبًا',
          'sender_id': 'me',
          'created_at': '2026-01-01T10:00:00Z',
        },
        currentUserId: 'me',
      );
      expect(mine.isUser, isTrue);
      expect(mine.toAIMessage().text, 'مرحبًا');
      final SukoonBackendChatMessage theirs = SukoonBackendChatMessage.fromRow(
        <String, dynamic>{'id': 'm2', 'body': 'أهلًا', 'role': 'assistant'},
      );
      expect(theirs.isUser, isFalse);
      expect(theirs.text, 'أهلًا');
    });

    test('wallet row: string amount + sign-derived incoming', () {
      final SukoonWalletTx tx = sukoonWalletTxFromRow(<String, dynamic>{
        'title': 'قهوة',
        'amount': '-4.50',
        'created_at': '2026-01-02T08:00:00Z',
      });
      expect(tx.amountUsd, -4.5);
      expect(tx.incoming, isFalse);
      expect(tx.dayLabel, contains('2026'));
    });

    test('backend date shapes', () {
      expect(sukoonParseBackendDate('2026-01-01T00:00:00Z')?.year, 2026);
      expect(sukoonParseBackendDate(1767225600000)?.year, 2026);
      expect(
        sukoonParseBackendDate(<String, dynamic>{
          'seconds': 1767225600,
          'nanoseconds': 0,
        })?.year,
        2026,
      );
      expect(sukoonParseBackendDate('garbage'), isNull);
      expect(sukoonParseBackendDate(null), isNull);
    });

    test('push payload: data fallbacks + brand resolution', () {
      final SukoonPushPayload payload = SukoonPushPayload.fromData(
        data: <String, dynamic>{
          'title': 'سارة',
          'message': 'وصلت الرسالة',
          'brand': 'whatsapp',
          'category': 'الرسائل',
        },
      );
      expect(payload.title, 'سارة');
      expect(payload.body, 'وصلت الرسالة');
      expect(payload.brand, SukoonBrand.whatsapp);
      expect(payload.category, 'الرسائل');
      expect(payload.toNotification().title, 'سارة');

      final SukoonPushPayload empty = SukoonPushPayload.fromData();
      expect(empty.title, 'إشعار جديد');
      expect(sukoonBrandFromName('GitHub'), SukoonBrand.github);
      expect(sukoonBrandFromName('fcm'), SukoonBrand.firebase);
      expect(sukoonBrandFromName('supabase'), isNull);
      expect(sukoonBrandFromName('unknown-app'), isNull);
    });
  });

  group('widgets', () {
    testWidgets('AuthGate: login when signed out, home after demo sign-in', (
      WidgetTester tester,
    ) async {
      final SukoonSupabase backend = SukoonSupabase.demo();
      await tester.pumpWidget(
        SukoonApp(
          island: true,
          home: SukoonAuthGate(
            adapter: backend,
            homeBuilder: (BuildContext context, SukoonBackendUser user) =>
                Scaffold(body: Center(child: Text('الرئيسية: ${user.label}'))),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.textContaining('وضع تجريبي'), findsWidgets);

      await backend.signIn(email: 'sara@example.com', password: 'secret1');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('الرئيسية:'), findsOneWidget);
    });

    testWidgets('login screen validates in Arabic', (
      WidgetTester tester,
    ) async {
      final SukoonFirebase backend = SukoonFirebase.demo();
      await tester.pumpWidget(
        SukoonApp(
          island: true,
          home: SukoonBackendLoginScreen(adapter: backend),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();
      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('mode banner hides when live', (WidgetTester tester) async {
      await tester.pumpWidget(
        const SukoonApp(
          home: Scaffold(
            body: SukoonBackendModeBanner(
              state: SukoonBackendState.live(SukoonBackendProvider.firebase),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SukoonBackendModeBanner), findsOneWidget);
      expect(find.textContaining('تجريبي'), findsNothing);
    });
  });
}
