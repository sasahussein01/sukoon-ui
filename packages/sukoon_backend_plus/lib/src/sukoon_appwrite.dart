// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محوّل Appwrite: حساب + قواعد بيانات + تخزين + بث لحظي، محمي بالكامل.
// Appwrite adapter (appwrite ^29): auth / databases / storage /
// realtime, guarded — empty endpoint/project = demo mode, never a crash.

import 'dart:async';
import 'dart:typed_data';

import 'package:appwrite/appwrite.dart' as aw;
import 'package:appwrite/models.dart' as awm;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// نتيجة رفع ملف — upload outcome (demo uploads are simulated).
@immutable
class SukoonAppwriteUpload {
  const SukoonAppwriteUpload({
    required this.bucketId,
    required this.fileId,
    required this.name,
    required this.sizeBytes,
    required this.demo,
  });

  final String bucketId;
  final String fileId;
  final String name;
  final int sizeBytes;
  final bool demo;
}

/// Appwrite behind the Sukoon contract.
///
/// ```dart
/// final backend = SukoonAppwrite.init(
///   endpoint: const String.fromEnvironment('APPWRITE_ENDPOINT'),
///   projectId: const String.fromEnvironment('APPWRITE_PROJECT'),
/// );
/// if (backend.state.isDemo) { /* in-memory demo, Arabic seeds */ }
/// final user = await backend.signIn(email: e, password: p);
/// final docs = await backend.listDocuments(
///   databaseId: 'main', collectionId: 'wallet');
/// ```
///
/// Live calls throw [SukoonPlusException] with an Arabic message on
/// failure; demo calls succeed locally. The raw SDK objects stay
/// reachable via [client]/[account]/[databases]/[storage] (null in
/// demo) for anything this wrapper does not cover.
class SukoonAppwrite {
  SukoonAppwrite._(this.state, this._client);

  /// Guarded init: blank [endpoint]/[projectId] → demo; a malformed
  /// endpoint → failed state (still no throw).
  factory SukoonAppwrite.init({
    String endpoint = '',
    String projectId = '',
    bool selfSigned = false,
  }) {
    if (sukoonPlusIsBlankConfig(endpoint) ||
        sukoonPlusIsBlankConfig(projectId)) {
      return SukoonAppwrite._(
        const SukoonPlusState.demo(
          SukoonPlusService.appwrite,
          messageAr:
              'وضع تجريبي: APPWRITE_ENDPOINT / APPWRITE_PROJECT غير مُعدّين.',
        ),
        null,
      );
    }
    final Uri? uri = Uri.tryParse(endpoint.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return SukoonAppwrite._(
        const SukoonPlusState.failed(
          SukoonPlusService.appwrite,
          messageAr: 'رابط Appwrite غير صحيح، راجع APPWRITE_ENDPOINT.',
          errorCode: 'bad-endpoint',
        ),
        null,
      );
    }
    try {
      final aw.Client client = aw.Client(selfSigned: selfSigned)
        ..setEndpoint(endpoint.trim())
        ..setProject(projectId.trim());
      return SukoonAppwrite._(
        const SukoonPlusState.live(SukoonPlusService.appwrite),
        client,
      );
    } catch (e) {
      return SukoonAppwrite._(
        SukoonPlusState.failed(
          SukoonPlusService.appwrite,
          messageAr: sukoonPlusArabicError(message: '$e'),
          errorCode: 'init-failed',
        ),
        null,
      );
    }
  }

  /// Explicit demo instance (tests, design reviews).
  factory SukoonAppwrite.demo() => SukoonAppwrite.init();

  final SukoonPlusState state;
  final aw.Client? _client;

  SukoonPlusUser? _demoUser;
  final List<SukoonPlusDoc> _demoDocs = <SukoonPlusDoc>[];
  final StreamController<SukoonPlusDoc> _demoEvents =
      StreamController<SukoonPlusDoc>.broadcast();

  bool get isLive => state.isLive && _client != null;

  /// Raw SDK escape hatches (null in demo/failed).
  aw.Client? get client => _client;
  aw.Account? get account => _client == null ? null : aw.Account(_client);
  aw.Databases? get databases => _client == null ? null : aw.Databases(_client);
  aw.Storage? get storage => _client == null ? null : aw.Storage(_client);
  aw.Realtime? get realtime => _client == null ? null : aw.Realtime(_client);

  SukoonPlusException _wrap(Object e) {
    if (e is aw.AppwriteException) {
      return SukoonPlusException(
        messageAr: sukoonPlusArabicError(code: e.type, message: e.message),
        code: e.type ?? '${e.code}',
        service: SukoonPlusService.appwrite,
        cause: e,
      );
    }
    return SukoonPlusException(
      messageAr: sukoonPlusArabicError(message: '$e'),
      service: SukoonPlusService.appwrite,
      cause: e,
    );
  }

  SukoonPlusUser _mapUser(awm.User u) => SukoonPlusUser(
    id: u.$id,
    email: u.email.isEmpty ? null : u.email,
    name: u.name.isEmpty ? null : u.name,
    raw: <String, dynamic>{'emailVerification': u.emailVerification},
  );

  SukoonPlusDoc _mapDoc(awm.Document d) => SukoonPlusDoc(
    id: d.$id,
    collection: d.$collectionId,
    createdAt: DateTime.tryParse(d.$createdAt),
    updatedAt: DateTime.tryParse(d.$updatedAt),
    data: Map<String, dynamic>.from(d.data),
  );

  // ---- Auth ---------------------------------------------------------

  /// Current user, or null when signed out (demo: the demo user).
  Future<SukoonPlusUser?> currentUser() async {
    if (!isLive) return _demoUser;
    try {
      return _mapUser(await account!.get());
    } on aw.AppwriteException catch (e) {
      if (e.code == 401) return null;
      throw _wrap(e);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusUser> signIn({
    required String email,
    required String password,
  }) async {
    if (!isLive) {
      return _demoUser = SukoonPlusUser(
        id: 'demo-user',
        email: email,
        name: email.split('@').first,
      );
    }
    try {
      await account!.createEmailPasswordSession(
        email: email,
        password: password,
      );
      return _mapUser(await account!.get());
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusUser> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    if (!isLive) {
      return _demoUser = SukoonPlusUser(
        id: 'demo-user',
        email: email,
        name: name ?? email.split('@').first,
      );
    }
    try {
      await account!.create(
        userId: aw.ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      return await signIn(email: email, password: password);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusUser> signInAnonymous() async {
    if (!isLive) {
      return _demoUser = const SukoonPlusUser(
        id: 'demo-guest',
        name: 'زائر سكون',
        isAnonymous: true,
      );
    }
    try {
      await account!.createAnonymousSession();
      final SukoonPlusUser user = _mapUser(await account!.get());
      return SukoonPlusUser(
        id: user.id,
        email: user.email,
        name: user.name,
        isAnonymous: true,
        raw: user.raw,
      );
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<void> signOut() async {
    _demoUser = null;
    if (!isLive) return;
    try {
      await account!.deleteSession(sessionId: 'current');
    } catch (e) {
      throw _wrap(e);
    }
  }

  // ---- Database -----------------------------------------------------

  Future<List<SukoonPlusDoc>> listDocuments({
    required String databaseId,
    required String collectionId,
    List<String>? queries,
  }) async {
    if (!isLive) {
      return <SukoonPlusDoc>[
        ..._demoDocs.where((SukoonPlusDoc d) => d.collection == collectionId),
        ...sukoonPlusDemoDocs(collectionId),
      ];
    }
    try {
      final awm.DocumentList list = await databases!.listDocuments(
        databaseId: databaseId,
        collectionId: collectionId,
        queries: queries,
      );
      return list.documents.map(_mapDoc).toList();
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusDoc> createDocument({
    required String databaseId,
    required String collectionId,
    required Map<String, dynamic> data,
    String? documentId,
    List<String>? permissions,
  }) async {
    if (!isLive) {
      final SukoonPlusDoc doc = SukoonPlusDoc(
        id: documentId ?? 'demo-${DateTime.now().millisecondsSinceEpoch}',
        collection: collectionId,
        createdAt: DateTime.now(),
        data: Map<String, dynamic>.from(data),
      );
      _demoDocs.insert(0, doc);
      _demoEvents.add(doc);
      return doc;
    }
    try {
      final awm.Document doc = await databases!.createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId ?? aw.ID.unique(),
        data: data,
        permissions: permissions,
      );
      return _mapDoc(doc);
    } catch (e) {
      throw _wrap(e);
    }
  }

  /// Realtime document events for one collection. Demo mode emits the
  /// documents you create locally. Live mode subscribes to the
  /// Appwrite channel and closes the subscription with the stream.
  Stream<SukoonPlusDoc> watchCollection({
    required String databaseId,
    required String collectionId,
  }) {
    if (!isLive) {
      return _demoEvents.stream.where(
        (SukoonPlusDoc d) => d.collection == collectionId,
      );
    }
    late StreamController<SukoonPlusDoc> controller;
    aw.RealtimeSubscription? sub;
    controller = StreamController<SukoonPlusDoc>(
      onListen: () {
        try {
          sub = realtime!.subscribe(<String>[
            'databases.$databaseId.collections.$collectionId.documents',
          ]);
          sub!.stream.listen((aw.RealtimeMessage msg) {
            controller.add(
              SukoonPlusDoc(
                id: '${msg.payload[r'$id'] ?? ''}',
                collection: collectionId,
                data: msg.payload,
              ),
            );
          }, onError: (Object e) => controller.addError(_wrap(e)));
        } catch (e) {
          controller.addError(_wrap(e));
        }
      },
      onCancel: () async {
        await sub?.close();
      },
    );
    return controller.stream;
  }

  // ---- Storage ------------------------------------------------------

  Future<SukoonAppwriteUpload> uploadBytes({
    required String bucketId,
    required String filename,
    required Uint8List bytes,
    String? contentType,
    List<String>? permissions,
  }) async {
    if (!isLive) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      return SukoonAppwriteUpload(
        bucketId: bucketId,
        fileId: 'demo-file-${bytes.length}',
        name: filename,
        sizeBytes: bytes.length,
        demo: true,
      );
    }
    try {
      final awm.File file = await storage!.createFile(
        bucketId: bucketId,
        fileId: aw.ID.unique(),
        file: aw.InputFile.fromBytes(
          bytes: bytes,
          filename: filename,
          contentType: contentType,
        ),
        permissions: permissions,
      );
      return SukoonAppwriteUpload(
        bucketId: bucketId,
        fileId: file.$id,
        name: file.name,
        sizeBytes: bytes.length,
        demo: false,
      );
    } catch (e) {
      throw _wrap(e);
    }
  }

  void dispose() {
    unawaited(_demoEvents.close());
  }
}
