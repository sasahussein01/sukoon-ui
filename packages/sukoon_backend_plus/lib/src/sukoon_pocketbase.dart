// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محوّل PocketBase: مصادقة + سجلات + بث لحظي (SSE)، محمي بالكامل.
// PocketBase adapter (pocketbase ^0.26): auth / records / realtime,
// guarded — blank base URL = demo mode, never a crash.

import 'dart:async';

import 'package:pocketbase/pocketbase.dart' as pb;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// حدث بث لحظي — one realtime record event.
@immutable
class SukoonPocketEvent {
  const SukoonPocketEvent({required this.action, required this.doc});

  /// `create` / `update` / `delete` (PocketBase action names).
  final String action;
  final SukoonPlusDoc doc;

  bool get isCreate => action == 'create';
  bool get isUpdate => action == 'update';
  bool get isDelete => action == 'delete';
}

/// PocketBase behind the Sukoon contract.
///
/// ```dart
/// final backend = SukoonPocketBase.init(
///   baseUrl: const String.fromEnvironment('POCKETBASE_URL'),
/// );
/// final user = await backend.signIn(
///   identity: 'a@b.com', password: 'secret'); // collection: users
/// final rows = await backend.list('wallet', filter: 'incoming = true');
/// backend.watch('wallet').listen((e) => print(e.action));
/// ```
///
/// Auth state lives in PocketBase's own [pb.AuthStore]; pass a
/// persistent store (e.g. `AsyncAuthStore` with shared_preferences in
/// the host app) via [SukoonPocketBase.init]'s `authStore` to survive
/// restarts. Demo mode keeps everything in memory.
class SukoonPocketBase {
  SukoonPocketBase._(this.state, this._client, this.authCollection);

  factory SukoonPocketBase.init({
    String baseUrl = '',
    String authCollection = 'users',
    pb.AuthStore? authStore,
  }) {
    if (sukoonPlusIsBlankConfig(baseUrl)) {
      return SukoonPocketBase._(
        const SukoonPlusState.demo(
          SukoonPlusService.pocketbase,
          messageAr: 'وضع تجريبي: POCKETBASE_URL غير مُعدّ.',
        ),
        null,
        authCollection,
      );
    }
    final Uri? uri = Uri.tryParse(baseUrl.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return SukoonPocketBase._(
        const SukoonPlusState.failed(
          SukoonPlusService.pocketbase,
          messageAr: 'رابط PocketBase غير صحيح، راجع POCKETBASE_URL.',
          errorCode: 'bad-url',
        ),
        null,
        authCollection,
      );
    }
    try {
      return SukoonPocketBase._(
        const SukoonPlusState.live(SukoonPlusService.pocketbase),
        pb.PocketBase(baseUrl.trim(), authStore: authStore),
        authCollection,
      );
    } catch (e) {
      return SukoonPocketBase._(
        SukoonPlusState.failed(
          SukoonPlusService.pocketbase,
          messageAr: sukoonPlusArabicError(message: '$e'),
          errorCode: 'init-failed',
        ),
        null,
        authCollection,
      );
    }
  }

  factory SukoonPocketBase.demo() => SukoonPocketBase.init();

  final SukoonPlusState state;
  final pb.PocketBase? _client;

  /// Auth collection name (`users` by default).
  final String authCollection;

  SukoonPlusUser? _demoUser;
  final List<SukoonPlusDoc> _demoDocs = <SukoonPlusDoc>[];
  final StreamController<SukoonPocketEvent> _demoEvents =
      StreamController<SukoonPocketEvent>.broadcast();

  bool get isLive => state.isLive && _client != null;

  /// Raw SDK escape hatch (null in demo/failed).
  pb.PocketBase? get client => _client;

  SukoonPlusException _wrap(Object e) {
    if (e is pb.ClientException) {
      final Object? data = e.response['data'];
      return SukoonPlusException(
        messageAr: sukoonPlusArabicError(
          code: '${e.statusCode}',
          message: '${e.response['message'] ?? ''} $data',
        ),
        code: '${e.statusCode}',
        service: SukoonPlusService.pocketbase,
        cause: e,
      );
    }
    return SukoonPlusException(
      messageAr: sukoonPlusArabicError(message: '$e'),
      service: SukoonPlusService.pocketbase,
      cause: e,
    );
  }

  SukoonPlusUser _mapUser(pb.RecordModel r) => SukoonPlusUser(
    id: r.id,
    email: r.get<String?>('email'),
    name: r.get<String?>('name'),
    raw: Map<String, dynamic>.from(r.data),
  );

  SukoonPlusDoc _mapDoc(pb.RecordModel r, String collection) => SukoonPlusDoc(
    id: r.id,
    collection: collection,
    data: Map<String, dynamic>.from(r.data),
  );

  // ---- Auth ---------------------------------------------------------

  SukoonPlusUser? get currentUser {
    if (!isLive) return _demoUser;
    final pb.RecordModel? record = _client!.authStore.record;
    if (record == null || !_client.authStore.isValid) return null;
    return _mapUser(record);
  }

  /// Auth changes (sign-in/out/refresh). Demo emits on local changes.
  Stream<SukoonPlusUser?> get authChanges {
    if (!isLive) {
      return _demoEvents.stream.map((_) => _demoUser);
    }
    return _client!.authStore.onChange.map(
      (pb.AuthStoreEvent e) => e.record == null ? null : _mapUser(e.record!),
    );
  }

  Future<SukoonPlusUser> signIn({
    required String identity,
    required String password,
  }) async {
    if (!isLive) {
      _demoUser = SukoonPlusUser(
        id: 'demo-user',
        email: identity.contains('@') ? identity : null,
        name: identity.split('@').first,
      );
      _demoEvents.add(
        SukoonPocketEvent(
          action: 'update',
          doc: SukoonPlusDoc(id: _demoUser!.id, data: const {}),
        ),
      );
      return _demoUser!;
    }
    try {
      final pb.RecordAuth auth = await _client!
          .collection(authCollection)
          .authWithPassword(identity, password);
      return _mapUser(auth.record);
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
      _demoUser = SukoonPlusUser(
        id: 'demo-user',
        email: email,
        name: name ?? email.split('@').first,
      );
      return _demoUser!;
    }
    try {
      await _client!
          .collection(authCollection)
          .create(
            body: <String, dynamic>{
              'email': email,
              'password': password,
              'passwordConfirm': password,
              'name': ?name,
            },
          );
      return await signIn(identity: email, password: password);
    } catch (e) {
      throw _wrap(e);
    }
  }

  void signOut() {
    _demoUser = null;
    _client?.authStore.clear();
  }

  // ---- Records ------------------------------------------------------

  Future<List<SukoonPlusDoc>> list(
    String collection, {
    int page = 1,
    int perPage = 30,
    String? filter,
    String? sort,
  }) async {
    if (!isLive) {
      return <SukoonPlusDoc>[
        ..._demoDocs.where((SukoonPlusDoc d) => d.collection == collection),
        ...sukoonPlusDemoDocs(collection),
      ].take(perPage).toList();
    }
    try {
      final pb.ResultList<pb.RecordModel> result = await _client!
          .collection(collection)
          .getList(page: page, perPage: perPage, filter: filter, sort: sort);
      return result.items
          .map((pb.RecordModel r) => _mapDoc(r, collection))
          .toList();
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusDoc> create(
    String collection,
    Map<String, dynamic> body,
  ) async {
    if (!isLive) {
      final SukoonPlusDoc doc = SukoonPlusDoc(
        id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
        collection: collection,
        createdAt: DateTime.now(),
        data: Map<String, dynamic>.from(body),
      );
      _demoDocs.insert(0, doc);
      _demoEvents.add(SukoonPocketEvent(action: 'create', doc: doc));
      return doc;
    }
    try {
      final pb.RecordModel record = await _client!
          .collection(collection)
          .create(body: body);
      return _mapDoc(record, collection);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<SukoonPlusDoc> update(
    String collection,
    String id,
    Map<String, dynamic> body,
  ) async {
    if (!isLive) {
      final SukoonPlusDoc doc = SukoonPlusDoc(
        id: id,
        collection: collection,
        updatedAt: DateTime.now(),
        data: Map<String, dynamic>.from(body),
      );
      _demoEvents.add(SukoonPocketEvent(action: 'update', doc: doc));
      return doc;
    }
    try {
      final pb.RecordModel record = await _client!
          .collection(collection)
          .update(id, body: body);
      return _mapDoc(record, collection);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<void> delete(String collection, String id) async {
    if (!isLive) {
      _demoDocs.removeWhere((SukoonPlusDoc d) => d.id == id);
      _demoEvents.add(
        SukoonPocketEvent(
          action: 'delete',
          doc: SukoonPlusDoc(id: id, collection: collection, data: const {}),
        ),
      );
      return;
    }
    try {
      await _client!.collection(collection).delete(id);
    } catch (e) {
      throw _wrap(e);
    }
  }

  /// Realtime events for [collection] (`*` topic). Unsubscribes when
  /// the stream subscription is cancelled. Demo emits local changes.
  Stream<SukoonPocketEvent> watch(String collection) {
    if (!isLive) {
      return _demoEvents.stream.where(
        (SukoonPocketEvent e) =>
            e.doc.collection == collection || e.doc.collection == null,
      );
    }
    late StreamController<SukoonPocketEvent> controller;
    pb.UnsubscribeFunc? unsubscribe;
    controller = StreamController<SukoonPocketEvent>(
      onListen: () async {
        try {
          unsubscribe = await _client!.collection(collection).subscribe('*', (
            pb.RecordSubscriptionEvent e,
          ) {
            if (e.record != null) {
              controller.add(
                SukoonPocketEvent(
                  action: e.action,
                  doc: _mapDoc(e.record!, collection),
                ),
              );
            }
          });
        } catch (e) {
          controller.addError(_wrap(e));
        }
      },
      onCancel: () async {
        await unsubscribe?.call();
      },
    );
    return controller.stream;
  }

  void dispose() {
    unawaited(_demoEvents.close());
  }
}
