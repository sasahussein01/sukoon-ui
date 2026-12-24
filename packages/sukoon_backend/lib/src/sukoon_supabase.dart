// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محوّل Supabase لسكون: تهيئة محروسة (بدون إعدادات = وضع تجريبي،
// بدون أي انهيار)، مصادقة موحّدة، بث لحظي للجداول (دردشة/محفظة)،
// ورفع ملفات مع تقدم في جزيرة سكون.
// Supabase adapter for Sukoon: guarded init (no config = demo mode,
// never a crash), unified auth, realtime table streams (chat/wallet),
// and storage upload with Island progress.

import 'dart:async';
import 'dart:typed_data';

import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'backend_core.dart';

/// Result of a storage upload.
@immutable
class SukoonUploadResult {
  const SukoonUploadResult({
    required this.bucket,
    required this.path,
    this.publicUrl,
    this.demo = false,
  });

  final String bucket;
  final String path;

  /// Public URL when the bucket is public (null in demo mode).
  final String? publicUrl;

  /// True when nothing was actually uploaded (demo mode).
  final bool demo;
}

/// Sukoon ⇄ Supabase adapter.
///
/// ```dart
/// final backend = await SukoonSupabase.init(
///   url: const String.fromEnvironment('SUPABASE_URL'),
///   anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
/// );
/// runApp(SukoonApp(island: true, home: SukoonAuthGate(
///   adapter: backend,
///   homeBuilder: (context, user) => HomePage(user: user),
/// )));
/// ```
///
/// With empty/missing [url]/[anonKey] — or if initialization fails —
/// the adapter lands in demo mode instead of crashing: auth is
/// in-memory, streams serve Arabic seed data, uploads pretend.
/// Check [state]/[isDemo] and show [SukoonBackendModeBanner] so the
/// user knows. Pass `demoIfMissing: false` to get a `failed` state
/// whose operations throw [SukoonBackendException] in Arabic instead.
class SukoonSupabase implements SukoonAuthAdapter {
  SukoonSupabase._(this._state, this._client)
    : _demoAuth = SukoonDemoAuth(provider: SukoonBackendProvider.supabase);

  static SukoonSupabase? _instance;

  /// The adapter created by the last [init] call. Throws a
  /// [StateError] with an Arabic hint if [init] was never called —
  /// prefer keeping the value [init] returns.
  static SukoonSupabase get instance {
    final SukoonSupabase? current = _instance;
    if (current == null) {
      throw StateError(
        'SukoonSupabase.init() لم تُستدعَ بعد — استدعها في main() أولًا.',
      );
    }
    return current;
  }

  /// Whether [init] has run at least once.
  static bool get isInitialized => _instance != null;

  final SukoonBackendState _state;
  final sb.SupabaseClient? _client;
  final SukoonDemoAuth _demoAuth;

  /// Guarded initialization. Never throws.
  ///
  /// [anonKey] is the publishable/anon key from the Supabase
  /// dashboard (Project Settings → API) — never the service-role key.
  /// [publishableKey] is the newer name for the same thing; either
  /// works. Safe to call again (e.g. hot restart): Supabase itself
  /// skips re-initialization.
  static Future<SukoonSupabase> init({
    String? url,
    String? anonKey,
    String? publishableKey,
    bool demoIfMissing = true,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final String cleanUrl = url?.trim() ?? '';
    final String cleanKey = (publishableKey ?? anonKey)?.trim() ?? '';
    final Uri? parsed = Uri.tryParse(cleanUrl);
    final bool urlOk =
        parsed != null &&
        (parsed.scheme == 'https' || parsed.scheme == 'http') &&
        parsed.host.isNotEmpty;

    if (!urlOk || cleanKey.isEmpty) {
      _instance = SukoonSupabase._(
        demoIfMissing
            ? const SukoonBackendState.demo(
                SukoonBackendProvider.supabase,
                messageAr:
                    'وضع تجريبي: لم تُمرَّر بيانات Supabase (url / anonKey)، '
                    'البيانات محلية فقط.',
              )
            : const SukoonBackendState.failed(
                SukoonBackendProvider.supabase,
                messageAr:
                    'بيانات Supabase ناقصة: مرّر url و anonKey من لوحة التحكم.',
                errorCode: 'missing_config',
              ),
        null,
      );
      return _instance!;
    }

    try {
      await sb.Supabase.initialize(
        url: cleanUrl,
        publishableKey: cleanKey,
      ).timeout(timeout);
      _instance = SukoonSupabase._(
        const SukoonBackendState.live(SukoonBackendProvider.supabase),
        sb.Supabase.instance.client,
      );
    } catch (error) {
      _instance = SukoonSupabase._(
        demoIfMissing
            ? SukoonBackendState.demo(
                SukoonBackendProvider.supabase,
                messageAr:
                    'تعذّر الاتصال بـ Supabase، شغّالين في الوضع التجريبي. '
                    '${sukoonArabicBackendError(message: error.toString())}',
              )
            : SukoonBackendState.failed(
                SukoonBackendProvider.supabase,
                messageAr: sukoonArabicBackendError(message: error.toString()),
                errorCode: 'init_failed',
              ),
        null,
      );
    }
    return _instance!;
  }

  /// A demo-mode adapter without touching Supabase at all (previews,
  /// tests, design reviews).
  factory SukoonSupabase.demo() {
    _instance = SukoonSupabase._(
      const SukoonBackendState.demo(SukoonBackendProvider.supabase),
      null,
    );
    return _instance!;
  }

  @override
  SukoonBackendProvider get provider => SukoonBackendProvider.supabase;

  @override
  SukoonBackendState get state => _state;

  @override
  bool get isLive => _state.isLive;

  @override
  bool get isDemo => _state.isDemo;

  /// Escape hatch: the raw Supabase client, or null in demo/failed
  /// mode. Prefer the guarded helpers; use this for anything they
  /// don't cover (RPC, Edge Functions, presence…).
  sb.SupabaseClient? get client => _client;

  sb.SupabaseClient get _requireClient {
    final sb.SupabaseClient? c = _client;
    if (c == null) {
      throw SukoonBackendException(
        messageAr: _state.messageAr.isEmpty
            ? 'Supabase غير مُعدّ بعد.'
            : _state.messageAr,
        code: _state.errorCode ?? 'not_configured',
        provider: provider,
      );
    }
    return c;
  }

  // -------------------------------------------------------------------------
  // Auth
  // -------------------------------------------------------------------------

  static SukoonBackendUser? _mapUser(sb.User? user) {
    if (user == null) return null;
    final Map<String, dynamic> meta =
        user.userMetadata ?? const <String, dynamic>{};
    String? str(Object? v) =>
        v == null || v.toString().trim().isEmpty ? null : v.toString();
    return SukoonBackendUser(
      id: user.id,
      provider: SukoonBackendProvider.supabase,
      email: user.email,
      displayName: str(
        meta['full_name'] ?? meta['name'] ?? meta['display_name'],
      ),
      avatarUrl: str(meta['avatar_url'] ?? meta['picture']),
      phone: user.phone,
      isAnonymous: user.isAnonymous,
      emailVerified: user.emailConfirmedAt != null,
      createdAt: DateTime.tryParse(user.createdAt),
      lastSignInAt: user.lastSignInAt == null
          ? null
          : DateTime.tryParse(user.lastSignInAt!),
      metadata: meta,
    );
  }

  @override
  SukoonBackendUser? get currentUser =>
      isLive ? _mapUser(_client!.auth.currentUser) : _demoAuth.currentUser;

  @override
  Stream<SukoonBackendUser?> get userChanges {
    return Stream<SukoonBackendUser?>.multi((
      MultiStreamController<SukoonBackendUser?> controller,
    ) {
      controller.add(currentUser);
      final Stream<SukoonBackendUser?> source = isLive
          ? _client!.auth.onAuthStateChange.map(
              (sb.AuthState s) => _mapUser(s.session?.user),
            )
          : _demoAuth.userChanges.skip(1);
      final StreamSubscription<SukoonBackendUser?> sub = source.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  /// Failed mode (strict init, bad config) must not silently behave
  /// like demo: operations throw the Arabic reason instead.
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
    } on sb.AuthException catch (e) {
      throw SukoonBackendException(
        messageAr: sukoonArabicAuthError(code: e.code, message: e.message),
        code: e.code ?? e.statusCode,
        provider: provider,
        cause: e,
      );
    } catch (e) {
      throw sukoonWrapBackendError(e, provider: provider, auth: true);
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
      final sb.AuthResponse res = await _requireClient.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return SukoonAuthResult(
        user: _mapUser(res.user),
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
      final sb.AuthResponse res = await _requireClient.auth.signUp(
        email: email.trim(),
        password: password,
        data: displayName == null || displayName.trim().isEmpty
            ? null
            : <String, dynamic>{'full_name': displayName.trim()},
      );
      final SukoonBackendUser? user = _mapUser(res.user);
      final bool needsConfirmation = res.session == null;
      return SukoonAuthResult(
        user: needsConfirmation ? null : user,
        needsEmailConfirmation: needsConfirmation,
        messageAr: needsConfirmation
            ? 'تم إنشاء الحساب، افتح بريدك وأكّد الحساب عشان تسجّل دخولك.'
            : 'تم إنشاء حسابك، أهلًا بك في سكون 🎉',
      );
    });
  }

  @override
  Future<SukoonAuthResult> signInAnonymously() {
    _checkNotFailed();
    if (!isLive) return _demoAuth.signInAnonymously();
    return _guardAuth(() async {
      final sb.AuthResponse res = await _requireClient.auth.signInAnonymously();
      return SukoonAuthResult(
        user: _mapUser(res.user),
        messageAr: 'أهلًا بك كزائر.',
      );
    });
  }

  @override
  Future<void> signOut() async {
    _checkNotFailed();
    if (!isLive) return _demoAuth.signOut();
    try {
      await _requireClient.auth.signOut();
    } catch (e) {
      throw sukoonWrapBackendError(e, provider: provider, auth: true);
    }
  }

  @override
  Future<void> resetPassword(String email, {String? redirectTo}) async {
    _checkNotFailed();
    if (!isLive) return _demoAuth.resetPassword(email);
    try {
      await _requireClient.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: redirectTo,
      );
    } on sb.AuthException catch (e) {
      throw SukoonBackendException(
        messageAr: sukoonArabicAuthError(code: e.code, message: e.message),
        code: e.code ?? e.statusCode,
        provider: provider,
        cause: e,
      );
    } catch (e) {
      throw sukoonWrapBackendError(e, provider: provider, auth: true);
    }
  }

  // -------------------------------------------------------------------------
  // Realtime table streams (chat / wallet sync)
  // -------------------------------------------------------------------------

  /// Live rows of [table] via Supabase Realtime (`stream()`), newest
  /// ordering/limit/filter optional. In demo mode emits Arabic seed
  /// rows for chat/wallet-shaped tables, else an empty list.
  ///
  /// Requires Realtime enabled on the table (Database → Replication)
  /// and a primary key column named in [primaryKey].
  Stream<List<Map<String, dynamic>>> tableRowsStream(
    String table, {
    List<String> primaryKey = const <String>['id'],
    String? eqColumn,
    Object? eqValue,
    String? orderColumn,
    bool ascending = false,
    int? limit,
  }) {
    if (_state.isFailed) {
      return Stream<List<Map<String, dynamic>>>.error(
        SukoonBackendException(
          messageAr: _state.messageAr,
          code: _state.errorCode,
          provider: provider,
        ),
      );
    }
    if (!isLive) {
      return Stream<List<Map<String, dynamic>>>.value(
        SukoonDemoData.rowsFor(table),
      );
    }
    sb.SupabaseStreamBuilder query = _requireClient
        .from(table)
        .stream(primaryKey: primaryKey);
    if (eqColumn != null && eqValue != null) {
      query = (query as sb.SupabaseStreamFilterBuilder).eq(eqColumn, eqValue);
    }
    if (orderColumn != null) {
      query = query.order(orderColumn, ascending: ascending);
    }
    if (limit != null) query = query.limit(limit);
    return query.handleError((Object e) {
      throw sukoonWrapBackendError(e, provider: provider);
    });
  }

  /// Typed version of [tableRowsStream].
  Stream<List<T>> tableStream<T>(
    String table, {
    required T Function(Map<String, dynamic> row) mapper,
    List<String> primaryKey = const <String>['id'],
    String? eqColumn,
    Object? eqValue,
    String? orderColumn,
    bool ascending = false,
    int? limit,
  }) {
    return tableRowsStream(
      table,
      primaryKey: primaryKey,
      eqColumn: eqColumn,
      eqValue: eqValue,
      orderColumn: orderColumn,
      ascending: ascending,
      limit: limit,
    ).map(
      (List<Map<String, dynamic>> rows) =>
          rows.map(mapper).toList(growable: false),
    );
  }

  /// Chat sync: rows of [table] (default `messages`) as Sukoon
  /// AI-chat messages, oldest first. Pass [roomId] to filter on
  /// `room_id`. Expected columns: `id, text, sender_id, room_id,
  /// created_at` (see README for the SQL).
  Stream<List<SukoonAIMessage>> chatStream({
    String table = 'messages',
    String? roomId,
    int limit = 100,
  }) {
    return tableStream<SukoonBackendChatMessage>(
      table,
      mapper: (Map<String, dynamic> row) =>
          SukoonBackendChatMessage.fromRow(row, currentUserId: currentUser?.id),
      eqColumn: roomId == null ? null : 'room_id',
      eqValue: roomId,
      orderColumn: 'created_at',
      ascending: true,
      limit: limit,
    ).map(
      (List<SukoonBackendChatMessage> msgs) =>
          msgs.map((SukoonBackendChatMessage m) => m.toAIMessage()).toList(),
    );
  }

  /// Wallet sync: rows of [table] (default `wallet_transactions`) as
  /// Wallet-kit transactions, newest first. Expected columns:
  /// `id, title, subtitle, amount, incoming, created_at`.
  Stream<List<SukoonWalletTx>> walletStream({
    String table = 'wallet_transactions',
    int limit = 50,
  }) {
    return tableStream<SukoonWalletTx>(
      table,
      mapper: sukoonWalletTxFromRow,
      orderColumn: 'created_at',
      ascending: false,
      limit: limit,
    );
  }

  /// Inserts one row and returns it (with server defaults applied).
  /// Demo mode echoes the row back with a demo id.
  Future<Map<String, dynamic>> insertRow(
    String table,
    Map<String, dynamic> values,
  ) async {
    _checkNotFailed();
    if (!isLive) {
      return <String, dynamic>{
        'id': 'demo-${DateTime.now().microsecondsSinceEpoch}',
        ...values,
      };
    }
    try {
      final Map<String, dynamic> row = await _requireClient
          .from(table)
          .insert(values)
          .select()
          .single();
      return row;
    } on sb.PostgrestException catch (e) {
      throw SukoonBackendException(
        messageAr: sukoonArabicBackendError(code: e.code, message: e.message),
        code: e.code,
        provider: provider,
        cause: e,
      );
    } catch (e) {
      throw sukoonWrapBackendError(e, provider: provider);
    }
  }

  /// Sends one chat message (see [chatStream] for the schema).
  Future<Map<String, dynamic>> sendChatMessage({
    required String text,
    String table = 'messages',
    String? roomId,
  }) {
    return insertRow(table, <String, dynamic>{
      'text': text,
      'sender_id': ?currentUser?.id,
      'room_id': ?roomId,
    });
  }

  // -------------------------------------------------------------------------
  // Storage upload with Island progress
  // -------------------------------------------------------------------------

  /// Public URL for [path] in [bucket] (bucket must be public).
  /// Null in demo mode.
  String? publicUrl(String bucket, String path) {
    if (!isLive) return null;
    return _requireClient.storage.from(bucket).getPublicUrl(path);
  }

  /// Uploads [bytes] to `bucket/path`, showing progress in the Sukoon
  /// Island (logo island with a progress ring) when [context] is
  /// given, and reporting 0→1 through [onProgress].
  ///
  /// Honest note: Supabase's `uploadBinary` exposes no byte-level
  /// progress callback, so live uploads show an indeterminate island
  /// (0.05 → 1.0 on completion) rather than fake percentages. Demo
  /// mode simulates staged progress and uploads nothing.
  Future<SukoonUploadResult> uploadBytes({
    required String bucket,
    required String path,
    required Uint8List bytes,
    String? contentType,
    bool upsert = false,
    BuildContext? context,
    void Function(double progress)? onProgress,
    bool showIsland = true,
    String title = 'جارٍ رفع الملف',
  }) async {
    _checkNotFailed();
    SukoonLogoIslandController? island;
    void report(double p, {String? subtitle, bool done = false}) {
      onProgress?.call(p.clamp(0, 1));
      if (context != null && showIsland && context.mounted) {
        final SukoonLogoIslandConfig config = SukoonLogoIslandConfig(
          title: done ? 'تم رفع الملف بنجاح' : title,
          subtitle: subtitle ?? path.split('/').last,
          progress: p.clamp(0, 1),
          autoDismiss: done ? const Duration(seconds: 4) : null,
        );
        if (island == null) {
          island = SukoonLogoNotify.show(
            context,
            title: config.title,
            subtitle: config.subtitle,
            progress: config.progress,
            autoDismiss: config.autoDismiss,
          );
        } else {
          island!.update(config);
        }
      }
    }

    report(0.05);
    try {
      if (!isLive) {
        for (final double p in <double>[0.35, 0.7, 1.0]) {
          await Future<void>.delayed(const Duration(milliseconds: 220));
          report(p, done: p >= 1, subtitle: 'وضع تجريبي — لم يُرفع شيء فعليًا');
        }
        return SukoonUploadResult(bucket: bucket, path: path, demo: true);
      }
      await _requireClient.storage
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: sb.FileOptions(
              contentType: contentType,
              upsert: upsert,
            ),
          );
      report(1, done: true);
      return SukoonUploadResult(
        bucket: bucket,
        path: path,
        publicUrl: publicUrl(bucket, path),
      );
    } on sb.StorageException catch (e) {
      island?.dismiss();
      throw SukoonBackendException(
        messageAr: sukoonArabicBackendError(
          code: e.statusCode ?? e.error,
          message: e.message,
        ),
        code: e.statusCode ?? e.error,
        provider: provider,
        cause: e,
      );
    } catch (e) {
      island?.dismiss();
      throw sukoonWrapBackendError(e, provider: provider);
    }
  }
}
