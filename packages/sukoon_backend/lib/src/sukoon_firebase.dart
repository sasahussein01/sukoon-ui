// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محوّل Firebase لسكون: تهيئة محروسة (بدون إعدادات = وضع تجريبي)،
// مصادقة موحّدة، بث Firestore، وإشعارات FCM تظهر في جزيرة سكون
// بشعار العلامة وتُحفظ في مركز الإشعارات.
// Firebase adapter for Sukoon: guarded init (no config = demo mode),
// unified auth, Firestore streams, and FCM push rendered in the
// Sukoon Island with a brand logo + saved to the notification center.

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_auth/firebase_auth.dart' as fba;
import 'package:firebase_core/firebase_core.dart' as fbc;
import 'package:firebase_messaging/firebase_messaging.dart' as fbm;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'backend_core.dart';

/// Push-permission outcome, vendor-free.
enum SukoonPushPermission {
  authorized,
  provisional,
  denied,
  notDetermined,
  demo,
  failed;

  bool get granted =>
      this == SukoonPushPermission.authorized ||
      this == SukoonPushPermission.provisional;
}

/// One Firestore document as plain data.
@immutable
class SukoonFirestoreDoc {
  const SukoonFirestoreDoc({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  /// Data with the document id merged in (row-mapper friendly).
  Map<String, dynamic> get row => <String, dynamic>{'id': id, ...data};
}

/// Handle for a live FCM → Island binding; call [cancel] on dispose.
class SukoonPushBinding {
  SukoonPushBinding._(this._subscriptions);

  final List<StreamSubscription<dynamic>> _subscriptions;
  bool _cancelled = false;

  bool get isActive => !_cancelled;

  Future<void> cancel() async {
    _cancelled = true;
    for (final StreamSubscription<dynamic> s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
  }
}

/// Background FCM handler. Register it in `main()` **before**
/// `runApp`, exactly like this (it must stay a top-level function):
///
/// ```dart
/// FirebaseMessaging.onBackgroundMessage(sukoonFirebaseBackgroundHandler);
/// ```
///
/// Honest scope: a background isolate has no UI, so this cannot show
/// the Island. Notification-payload messages are shown by the system
/// tray automatically (Android/iOS); when the user taps one,
/// [SukoonFirebase.bindPushToIsland] surfaces it in the Island +
/// center via `onMessageOpenedApp` / `getInitialMessage`.
@pragma('vm:entry-point')
Future<void> sukoonFirebaseBackgroundHandler(fbm.RemoteMessage message) async {
  // Intentionally minimal: no UI here. Data-only messages that need
  // local processing can be handled by the app's own top-level
  // handler instead of this one.
  debugPrint(
    'Sukoon FCM background message: ${message.messageId ?? '(no id)'}',
  );
}

/// Sukoon ⇄ Firebase adapter (Auth + Firestore + Messaging).
///
/// ```dart
/// final backend = await SukoonFirebase.init(
///   options: DefaultFirebaseOptions.currentPlatform, // flutterfire configure
/// );
/// ```
///
/// With no `google-services.json` / `GoogleService-Info.plist` /
/// options — or if initialization fails for any reason — the adapter
/// lands in demo mode instead of crashing: in-memory auth, seed
/// Firestore streams, simulated push. See the README for the full
/// Firebase setup (gradle plugins, plist, APNs…).
class SukoonFirebase implements SukoonAuthAdapter {
  SukoonFirebase._(this._state, this._app)
    : _demoAuth = SukoonDemoAuth(provider: SukoonBackendProvider.firebase);

  static SukoonFirebase? _instance;

  /// The adapter created by the last [init] call.
  static SukoonFirebase get instance {
    final SukoonFirebase? current = _instance;
    if (current == null) {
      throw StateError(
        'SukoonFirebase.init() لم تُستدعَ بعد — استدعها في main() أولًا.',
      );
    }
    return current;
  }

  static bool get isInitialized => _instance != null;

  final SukoonBackendState _state;
  final fbc.FirebaseApp? _app;
  final SukoonDemoAuth _demoAuth;

  /// Guarded initialization. Never throws.
  ///
  /// Pass [options] from `flutterfire configure`
  /// (`DefaultFirebaseOptions.currentPlatform`), or omit them to read
  /// the native config files. If Firebase is already initialized
  /// (by the app or a previous call) that app is reused.
  static Future<SukoonFirebase> init({
    fbc.FirebaseOptions? options,
    String? name,
    bool demoIfMissing = true,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      fbc.FirebaseApp? app;
      if (fbc.Firebase.apps.isNotEmpty && name == null) {
        app = fbc.Firebase.apps.first;
      } else {
        app = await fbc.Firebase.initializeApp(
          name: name,
          options: options,
        ).timeout(timeout);
      }
      _instance = SukoonFirebase._(
        const SukoonBackendState.live(SukoonBackendProvider.firebase),
        app,
      );
    } catch (error) {
      _instance = SukoonFirebase._(
        demoIfMissing
            ? SukoonBackendState.demo(
                SukoonBackendProvider.firebase,
                messageAr:
                    'وضع تجريبي: تعذّرت تهيئة Firebase '
                    '(راجع google-services.json / GoogleService-Info.plist). '
                    '${sukoonArabicBackendError(message: error.toString())}',
              )
            : SukoonBackendState.failed(
                SukoonBackendProvider.firebase,
                messageAr: sukoonArabicBackendError(message: error.toString()),
                errorCode: 'init_failed',
              ),
        null,
      );
    }
    return _instance!;
  }

  /// A demo-mode adapter without touching Firebase at all.
  factory SukoonFirebase.demo() {
    _instance = SukoonFirebase._(
      const SukoonBackendState.demo(SukoonBackendProvider.firebase),
      null,
    );
    return _instance!;
  }

  @override
  SukoonBackendProvider get provider => SukoonBackendProvider.firebase;

  @override
  SukoonBackendState get state => _state;

  @override
  bool get isLive => _state.isLive;

  @override
  bool get isDemo => _state.isDemo;

  /// Escape hatches (null in demo/failed mode). Prefer the guarded
  /// helpers; use these for anything they don't cover.
  fbc.FirebaseApp? get app => _app;
  fba.FirebaseAuth? get auth =>
      _app == null ? null : fba.FirebaseAuth.instanceFor(app: _app);
  fs.FirebaseFirestore? get firestore =>
      _app == null ? null : fs.FirebaseFirestore.instanceFor(app: _app);
  fbm.FirebaseMessaging? get messaging =>
      _app == null ? null : fbm.FirebaseMessaging.instance;

  void _requireLive() {
    if (!isLive) {
      throw SukoonBackendException(
        messageAr: _state.messageAr.isEmpty
            ? 'Firebase غير مُعدّ بعد.'
            : _state.messageAr,
        code: _state.errorCode ?? 'not_configured',
        provider: provider,
      );
    }
  }

  SukoonBackendException _wrap(Object e, {bool auth = false}) {
    if (e is fba.FirebaseAuthException) {
      return SukoonBackendException(
        messageAr: sukoonArabicAuthError(code: e.code, message: e.message),
        code: e.code,
        provider: provider,
        cause: e,
      );
    }
    if (e is fbc.FirebaseException) {
      return SukoonBackendException(
        messageAr: sukoonArabicBackendError(code: e.code, message: e.message),
        code: e.code,
        provider: provider,
        cause: e,
      );
    }
    return sukoonWrapBackendError(e, provider: provider, auth: auth);
  }

  // -------------------------------------------------------------------------
  // Auth
  // -------------------------------------------------------------------------

  static SukoonBackendUser? _mapUser(fba.User? user) {
    if (user == null) return null;
    return SukoonBackendUser(
      id: user.uid,
      provider: SukoonBackendProvider.firebase,
      email: user.email,
      displayName: user.displayName,
      avatarUrl: user.photoURL,
      phone: user.phoneNumber,
      isAnonymous: user.isAnonymous,
      emailVerified: user.emailVerified,
      createdAt: user.metadata.creationTime,
      lastSignInAt: user.metadata.lastSignInTime,
    );
  }

  @override
  SukoonBackendUser? get currentUser =>
      isLive ? _mapUser(auth!.currentUser) : _demoAuth.currentUser;

  @override
  Stream<SukoonBackendUser?> get userChanges {
    return Stream<SukoonBackendUser?>.multi((
      MultiStreamController<SukoonBackendUser?> controller,
    ) {
      controller.add(currentUser);
      final Stream<SukoonBackendUser?> source = isLive
          ? auth!.authStateChanges().map(_mapUser)
          : _demoAuth.userChanges.skip(1);
      final StreamSubscription<SukoonBackendUser?> sub = source.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  void _checkNotFailed() {
    if (_state.isFailed) {
      throw SukoonBackendException(
        messageAr: _state.messageAr,
        code: _state.errorCode,
        provider: provider,
      );
    }
  }

  Future<SukoonAuthResult> _guardAuth(
    Future<SukoonAuthResult> Function() run,
  ) async {
    if (_state.isFailed) {
      throw SukoonBackendException(
        messageAr: _state.messageAr,
        code: _state.errorCode,
        provider: provider,
      );
    }
    try {
      return await run();
    } catch (e) {
      throw _wrap(e, auth: true);
    }
  }

  @override
  Future<SukoonAuthResult> signIn({
    required String email,
    required String password,
  }) {
    _checkNotFailed();
    if (!isLive) return _demoAuth.signIn(email: email, password: password);
    return _guardAuth(() async {
      final fba.UserCredential cred = await auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return SukoonAuthResult(
        user: _mapUser(cred.user),
        messageAr: 'أهلًا بعودتك 👋',
      );
    });
  }

  @override
  Future<SukoonAuthResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    _checkNotFailed();
    if (!isLive) {
      return _demoAuth.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
    }
    return _guardAuth(() async {
      final fba.UserCredential cred = await auth!
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      if (displayName != null && displayName.trim().isNotEmpty) {
        await cred.user?.updateDisplayName(displayName.trim());
        await cred.user?.reload();
      }
      return SukoonAuthResult(
        user: _mapUser(auth!.currentUser ?? cred.user),
        messageAr: 'تم إنشاء حسابك، أهلًا بك في سكون 🎉',
      );
    });
  }

  @override
  Future<SukoonAuthResult> signInAnonymously() {
    _checkNotFailed();
    if (!isLive) return _demoAuth.signInAnonymously();
    return _guardAuth(() async {
      final fba.UserCredential cred = await auth!.signInAnonymously();
      return SukoonAuthResult(
        user: _mapUser(cred.user),
        messageAr: 'أهلًا بك كزائر.',
      );
    });
  }

  @override
  Future<void> signOut() async {
    _checkNotFailed();
    if (!isLive) return _demoAuth.signOut();
    try {
      await auth!.signOut();
    } catch (e) {
      throw _wrap(e, auth: true);
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    _checkNotFailed();
    if (!isLive) return _demoAuth.resetPassword(email);
    try {
      await auth!.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw _wrap(e, auth: true);
    }
  }

  // -------------------------------------------------------------------------
  // Firestore streams
  // -------------------------------------------------------------------------

  /// Live documents of the collection at [path] (`messages`,
  /// `users/42/transactions`, …). Demo mode serves Arabic seed rows
  /// for chat/wallet-shaped collections, else an empty list.
  Stream<List<SukoonFirestoreDoc>> collectionStream(
    String path, {
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    if (_state.isFailed) {
      return Stream<List<SukoonFirestoreDoc>>.error(
        SukoonBackendException(
          messageAr: _state.messageAr,
          code: _state.errorCode,
          provider: provider,
        ),
      );
    }
    if (!isLive) {
      final List<Map<String, dynamic>> rows = SukoonDemoData.rowsFor(path);
      return Stream<List<SukoonFirestoreDoc>>.value(
        rows
            .map(
              (Map<String, dynamic> r) => SukoonFirestoreDoc(
                id: r['id']?.toString() ?? '',
                data: Map<String, dynamic>.of(r)..remove('id'),
              ),
            )
            .toList(growable: false),
      );
    }
    fs.Query<Map<String, dynamic>> query = firestore!.collection(path);
    if (orderBy != null) query = query.orderBy(orderBy, descending: descending);
    if (limit != null) query = query.limit(limit);
    return query
        .snapshots()
        .map(
          (fs.QuerySnapshot<Map<String, dynamic>> snap) => snap.docs
              .map(
                (fs.QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                    SukoonFirestoreDoc(id: d.id, data: d.data()),
              )
              .toList(growable: false),
        )
        .handleError((Object e) {
          throw _wrap(e);
        });
  }

  /// Typed version of [collectionStream]; [mapper] receives the doc
  /// id merged into the data map.
  Stream<List<T>> collectionStreamOf<T>(
    String path, {
    required T Function(Map<String, dynamic> row) mapper,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    return collectionStream(
      path,
      orderBy: orderBy,
      descending: descending,
      limit: limit,
    ).map(
      (List<SukoonFirestoreDoc> docs) =>
          docs.map((SukoonFirestoreDoc d) => mapper(d.row)).toList(),
    );
  }

  /// Chat sync from Firestore (default collection `messages`,
  /// ordered by `createdAt` ascending).
  Stream<List<SukoonAIMessage>> chatStream({
    String collection = 'messages',
    int limit = 100,
  }) {
    return collectionStreamOf<SukoonBackendChatMessage>(
      collection,
      mapper: (Map<String, dynamic> row) =>
          SukoonBackendChatMessage.fromRow(row, currentUserId: currentUser?.id),
      orderBy: isLive ? 'createdAt' : null,
      limit: limit,
    ).map(
      (List<SukoonBackendChatMessage> msgs) =>
          msgs.map((SukoonBackendChatMessage m) => m.toAIMessage()).toList(),
    );
  }

  /// Wallet sync from Firestore (default `wallet_transactions`,
  /// newest first by `createdAt`).
  Stream<List<SukoonWalletTx>> walletStream({
    String collection = 'wallet_transactions',
    int limit = 50,
  }) {
    return collectionStreamOf<SukoonWalletTx>(
      collection,
      mapper: sukoonWalletTxFromRow,
      orderBy: isLive ? 'createdAt' : null,
      descending: true,
      limit: limit,
    );
  }

  /// Adds a document; returns its id (a demo id in demo mode).
  Future<String> addDocument(
    String collection,
    Map<String, dynamic> data,
  ) async {
    _checkNotFailed();
    if (!isLive) return 'demo-${DateTime.now().microsecondsSinceEpoch}';
    try {
      final fs.DocumentReference<Map<String, dynamic>> ref = await firestore!
          .collection(collection)
          .add(data);
      return ref.id;
    } catch (e) {
      throw _wrap(e);
    }
  }

  /// Writes (merges by default) the document at `collection/docId`.
  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = true,
  }) async {
    _checkNotFailed();
    if (!isLive) return;
    try {
      await firestore!
          .collection(collection)
          .doc(docId)
          .set(data, fs.SetOptions(merge: merge));
    } catch (e) {
      throw _wrap(e);
    }
  }

  // -------------------------------------------------------------------------
  // FCM push → Sukoon Island + notification center
  // -------------------------------------------------------------------------

  /// Asks for notification permission (Android 13+ / iOS). Demo mode
  /// reports [SukoonPushPermission.demo] without prompting.
  Future<SukoonPushPermission> requestPushPermission() async {
    if (!isLive) return SukoonPushPermission.demo;
    try {
      final fbm.NotificationSettings settings = await messaging!
          .requestPermission();
      return switch (settings.authorizationStatus) {
        fbm.AuthorizationStatus.authorized => SukoonPushPermission.authorized,
        fbm.AuthorizationStatus.provisional => SukoonPushPermission.provisional,
        fbm.AuthorizationStatus.denied ||
        fbm.AuthorizationStatus.deniedPermanently =>
          SukoonPushPermission.denied,
        fbm.AuthorizationStatus.notDetermined =>
          SukoonPushPermission.notDetermined,
      };
    } catch (_) {
      return SukoonPushPermission.failed;
    }
  }

  /// Current FCM registration token (send it to your server), or
  /// null in demo mode / when unavailable. Never throws.
  Future<String?> pushToken({String? vapidKey}) async {
    if (!isLive) return null;
    try {
      return await messaging!.getToken(vapidKey: vapidKey);
    } catch (_) {
      return null;
    }
  }

  /// Token now + every refresh. Demo mode emits a single null so
  /// listeners can settle without a fake token reaching a server.
  Stream<String?> get tokenStream async* {
    yield await pushToken();
    if (!isLive) return;
    yield* messaging!.onTokenRefresh;
  }

  Future<void> subscribeTopic(String topic) async {
    if (!isLive) return;
    try {
      await messaging!.subscribeToTopic(topic);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<void> unsubscribeTopic(String topic) async {
    if (!isLive) return;
    try {
      await messaging!.unsubscribeFromTopic(topic);
    } catch (e) {
      throw _wrap(e);
    }
  }

  /// Maps an FCM message to the vendor-free payload. Pure.
  static SukoonPushPayload payloadFromMessage(fbm.RemoteMessage message) {
    return SukoonPushPayload.fromData(
      id: message.messageId,
      title: message.notification?.title,
      body: message.notification?.body,
      data: message.data,
    );
  }

  /// Shows one push in the Island (brand logo when the payload names
  /// a brand, else [brand], else the Firebase logo) and stores it in
  /// [center] when given. Safe to call in demo mode — that is how
  /// [simulatePush] works.
  void showPush(
    BuildContext context,
    SukoonPushPayload payload, {
    SukoonNotifyCenter? center,
    SukoonBrand? brand,
    void Function(SukoonPushPayload payload)? onTap,
  }) {
    center?.add(payload.toNotification(onTap: () => onTap?.call(payload)));
    if (!context.mounted) return;
    SukoonLogoNotify.show(
      context,
      brand: payload.brand ?? brand ?? SukoonBrand.firebase,
      title: payload.title,
      subtitle: payload.body.isEmpty ? null : payload.body,
      detail: payload.body.isEmpty ? null : payload.body,
      actions: onTap == null
          ? const <SukoonLogoIslandAction>[]
          : <SukoonLogoIslandAction>[
              SukoonLogoIslandAction(
                label: 'فتح',
                primary: true,
                onTap: () {
                  center?.markRead(payload.id);
                  onTap(payload);
                },
              ),
            ],
    );
  }

  /// Demo/testing helper: fires a fake push through the exact same
  /// Island + center path as a real FCM message.
  void simulatePush(
    BuildContext context, {
    String title = 'رسالة جديدة من سكون',
    String body = 'ده إشعار تجريبي — نفس شكل إشعار FCM الحقيقي.',
    Map<String, dynamic> data = const <String, dynamic>{'brand': 'whatsapp'},
    SukoonNotifyCenter? center,
    void Function(SukoonPushPayload payload)? onTap,
  }) {
    showPush(
      context,
      SukoonPushPayload.fromData(title: title, body: body, data: data),
      center: center,
      onTap: onTap,
    );
  }

  /// Wires FCM into Sukoon: foreground messages, taps that reopen
  /// the app, and the cold-start message all land in the Island +
  /// [center]. [contextOf] must return a live context (e.g. from a
  /// `GlobalKey<NavigatorState>`); unmounted contexts are skipped.
  ///
  /// In demo mode this is a no-op binding (use [simulatePush]).
  /// Cancel the returned [SukoonPushBinding] when done.
  SukoonPushBinding bindPushToIsland({
    required BuildContext? Function() contextOf,
    SukoonNotifyCenter? center,
    SukoonBrand? brand,
    void Function(SukoonPushPayload payload)? onTap,
  }) {
    if (!isLive) return SukoonPushBinding._(<StreamSubscription<dynamic>>[]);

    void deliver(fbm.RemoteMessage message) {
      final BuildContext? context = contextOf();
      if (context == null || !context.mounted) return;
      showPush(
        context,
        payloadFromMessage(message),
        center: center,
        brand: brand,
        onTap: onTap,
      );
    }

    final List<StreamSubscription<dynamic>> subs =
        <StreamSubscription<dynamic>>[
          fbm.FirebaseMessaging.onMessage.listen(deliver),
          fbm.FirebaseMessaging.onMessageOpenedApp.listen(deliver),
        ];
    // Cold start: the message that launched the app, if any.
    messaging!
        .getInitialMessage()
        .then((fbm.RemoteMessage? message) {
          if (message != null) deliver(message);
        })
        .catchError((Object _) {});
    return SukoonPushBinding._(subs);
  }

  /// Throws the Arabic not-configured error when an operation truly
  /// needs a live Firebase (kept for app code that wants strictness).
  void ensureLive() => _requireLive();
}
