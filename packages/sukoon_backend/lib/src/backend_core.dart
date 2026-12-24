// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قلب سكون باك إند: نموذج مستخدم موحّد، وضع تجريبي آمن (Demo Mode)
// عند غياب الإعدادات، أخطاء عربية، ومحوّلات صفوف (دردشة/محفظة/دفع).
// Sukoon Backend core: one unified user model, a graceful demo mode
// when no backend is configured, Arabic error mapping, and pure row /
// push-payload mappers. Everything in this file is vendor-free and
// unit-testable without a network or a platform channel.

import 'dart:async';

import 'package:sukoon_ui/sukoon_ui.dart';

/// Which backend an adapter talks to (or [demo] when none is wired).
enum SukoonBackendProvider {
  supabase('Supabase', 'سوبابيس'),
  firebase('Firebase', 'فايربيس'),
  demo('Demo', 'تجريبي');

  const SukoonBackendProvider(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// Whether an adapter is really connected, running on in-memory demo
/// data, or configured-but-broken. Adapters never throw from `init`:
/// they land in [demo] (default) or [failed] and say so in Arabic.
enum SukoonBackendMode { live, demo, failed }

/// Immutable snapshot of an adapter's connection state.
@immutable
class SukoonBackendState {
  const SukoonBackendState({
    required this.provider,
    required this.mode,
    this.messageAr = '',
    this.errorCode,
  });

  const SukoonBackendState.live(SukoonBackendProvider provider)
    : this(provider: provider, mode: SukoonBackendMode.live);

  const SukoonBackendState.demo(
    SukoonBackendProvider provider, {
    String messageAr = 'وضع تجريبي: لا يوجد باك إند مُعدّ، البيانات محلية فقط.',
  }) : this(
         provider: provider,
         mode: SukoonBackendMode.demo,
         messageAr: messageAr,
       );

  const SukoonBackendState.failed(
    SukoonBackendProvider provider, {
    required String messageAr,
    String? errorCode,
  }) : this(
         provider: provider,
         mode: SukoonBackendMode.failed,
         messageAr: messageAr,
         errorCode: errorCode,
       );

  final SukoonBackendProvider provider;
  final SukoonBackendMode mode;

  /// Human-readable Arabic explanation (empty when [isLive]).
  final String messageAr;

  /// Vendor error code that caused [SukoonBackendMode.failed], if any.
  final String? errorCode;

  bool get isLive => mode == SukoonBackendMode.live;
  bool get isDemo => mode == SukoonBackendMode.demo;
  bool get isFailed => mode == SukoonBackendMode.failed;

  SukoonBackendState copyWith({
    SukoonBackendProvider? provider,
    SukoonBackendMode? mode,
    String? messageAr,
    String? errorCode,
  }) {
    return SukoonBackendState(
      provider: provider ?? this.provider,
      mode: mode ?? this.mode,
      messageAr: messageAr ?? this.messageAr,
      errorCode: errorCode ?? this.errorCode,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonBackendState &&
      other.provider == provider &&
      other.mode == mode &&
      other.messageAr == messageAr &&
      other.errorCode == errorCode;

  @override
  int get hashCode => Object.hash(provider, mode, messageAr, errorCode);

  @override
  String toString() =>
      'SukoonBackendState(${provider.name}, ${mode.name}'
      '${messageAr.isEmpty ? '' : ', $messageAr'})';
}

/// The one exception type adapters throw. [messageAr] is always safe to
/// show to the user; [cause] keeps the original vendor error for logs.
class SukoonBackendException implements Exception {
  const SukoonBackendException({
    required this.messageAr,
    this.code,
    this.provider,
    this.cause,
  });

  /// Arabic, user-facing message.
  final String messageAr;

  /// Vendor error code (`invalid_credentials`, `permission-denied`, …).
  final String? code;

  final SukoonBackendProvider? provider;

  /// Original vendor exception, kept for debugging only.
  final Object? cause;

  @override
  String toString() => 'SukoonBackendException($code): $messageAr';
}

/// One user, whichever backend produced it.
///
/// Supabase `User` and Firebase `User` both map onto this model, so
/// app code (and [SukoonAuthGate] — see the widgets library) never
/// branches on the vendor.
@immutable
class SukoonBackendUser {
  const SukoonBackendUser({
    required this.id,
    required this.provider,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.phone,
    this.isAnonymous = false,
    this.emailVerified = false,
    this.createdAt,
    this.lastSignInAt,
    this.metadata = const <String, dynamic>{},
  });

  /// The in-memory demo user (demo mode sign-in).
  factory SukoonBackendUser.demo({String? email, String? displayName}) {
    final String mail = (email == null || email.trim().isEmpty)
        ? 'demo@sukoon.app'
        : email.trim();
    return SukoonBackendUser(
      id: 'sukoon-demo-user',
      provider: SukoonBackendProvider.demo,
      email: mail,
      displayName: (displayName == null || displayName.trim().isEmpty)
          ? 'مستخدم سكون التجريبي'
          : displayName.trim(),
      emailVerified: true,
      createdAt: DateTime.utc(2026),
      metadata: const <String, dynamic>{'demo': true},
    );
  }

  factory SukoonBackendUser.fromJson(Map<String, dynamic> json) {
    DateTime? parse(Object? v) => v is String ? DateTime.tryParse(v) : null;
    return SukoonBackendUser(
      id: json['id']?.toString() ?? '',
      provider: SukoonBackendProvider.values.firstWhere(
        (SukoonBackendProvider p) => p.name == json['provider'],
        orElse: () => SukoonBackendProvider.demo,
      ),
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      phone: json['phone'] as String?,
      isAnonymous: json['isAnonymous'] == true,
      emailVerified: json['emailVerified'] == true,
      createdAt: parse(json['createdAt']),
      lastSignInAt: parse(json['lastSignInAt']),
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const <String, dynamic>{},
    );
  }

  final String id;
  final SukoonBackendProvider provider;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final String? phone;
  final bool isAnonymous;
  final bool emailVerified;
  final DateTime? createdAt;
  final DateTime? lastSignInAt;

  /// Vendor metadata (Supabase `userMetadata`, Firebase claims, …).
  final Map<String, dynamic> metadata;

  bool get isDemo => provider == SukoonBackendProvider.demo;

  /// Best label for UI: display name, else email prefix, else «زائر».
  String get label {
    final String? name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final String? mail = email?.trim();
    if (mail != null && mail.isNotEmpty) return mail.split('@').first;
    return isAnonymous ? 'زائر' : 'مستخدم سكون';
  }

  /// One-or-two-letter initials for avatars («سارة أحمد» → «سأ»).
  String get initials {
    final List<String> parts = label
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'س';
    String first(String w) => String.fromCharCode(w.runes.first);
    if (parts.length == 1) return first(parts.first);
    return '${first(parts.first)}${first(parts[1])}';
  }

  SukoonBackendUser copyWith({
    String? email,
    String? displayName,
    String? avatarUrl,
    String? phone,
    bool? isAnonymous,
    bool? emailVerified,
    DateTime? createdAt,
    DateTime? lastSignInAt,
    Map<String, dynamic>? metadata,
  }) {
    return SukoonBackendUser(
      id: id,
      provider: provider,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      lastSignInAt: lastSignInAt ?? this.lastSignInAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'provider': provider.name,
    'email': email,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'phone': phone,
    'isAnonymous': isAnonymous,
    'emailVerified': emailVerified,
    'createdAt': createdAt?.toIso8601String(),
    'lastSignInAt': lastSignInAt?.toIso8601String(),
    'metadata': metadata,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonBackendUser &&
      other.id == id &&
      other.provider == provider &&
      other.email == email &&
      other.displayName == displayName &&
      other.avatarUrl == avatarUrl &&
      other.phone == phone &&
      other.isAnonymous == isAnonymous &&
      other.emailVerified == emailVerified;

  @override
  int get hashCode => Object.hash(
    id,
    provider,
    email,
    displayName,
    avatarUrl,
    phone,
    isAnonymous,
    emailVerified,
  );

  @override
  String toString() => 'SukoonBackendUser($id, ${provider.name}, $label)';
}

/// Result of a sign-in / sign-up attempt.
///
/// [user] is null only when the backend accepted the request but
/// needs an out-of-band step first — today that means Supabase email
/// confirmation ([needsEmailConfirmation] is true and [messageAr]
/// explains it in Arabic).
@immutable
class SukoonAuthResult {
  const SukoonAuthResult({
    this.user,
    this.needsEmailConfirmation = false,
    this.messageAr = '',
  });

  final SukoonBackendUser? user;
  final bool needsEmailConfirmation;
  final String messageAr;

  bool get isSignedIn => user != null;
}

/// The auth surface both adapters implement, so widgets and app code
/// depend on this interface — never on a vendor type.
abstract interface class SukoonAuthAdapter {
  SukoonBackendProvider get provider;
  SukoonBackendState get state;
  bool get isLive;
  bool get isDemo;

  /// The signed-in user right now, or null.
  SukoonBackendUser? get currentUser;

  /// Emits the current user immediately, then every change.
  Stream<SukoonBackendUser?> get userChanges;

  Future<SukoonAuthResult> signIn({
    required String email,
    required String password,
  });

  Future<SukoonAuthResult> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  Future<SukoonAuthResult> signInAnonymously();

  Future<void> signOut();

  /// Sends a password-reset email. In demo mode this is a no-op that
  /// still succeeds, so the UI flow can be exercised end to end.
  Future<void> resetPassword(String email);
}

/// In-memory auth used whenever no backend is configured.
///
/// Accepts any well-formed email + a password of 6+ characters and
/// signs in a [SukoonBackendUser.demo]. Nothing leaves the device,
/// nothing crashes — the app stays fully browsable while the real
/// Supabase/Firebase project is being set up.
class SukoonDemoAuth implements SukoonAuthAdapter {
  SukoonDemoAuth({this.provider = SukoonBackendProvider.demo});

  @override
  final SukoonBackendProvider provider;
  final StreamController<SukoonBackendUser?> _changes =
      StreamController<SukoonBackendUser?>.broadcast();
  SukoonBackendUser? _user;

  @override
  SukoonBackendState get state => SukoonBackendState.demo(provider);

  @override
  bool get isLive => false;

  @override
  bool get isDemo => true;

  @override
  SukoonBackendUser? get currentUser => _user;

  @override
  Stream<SukoonBackendUser?> get userChanges {
    // Stream.multi subscribes synchronously on listen, so a sign-in
    // that happens right after listening is never lost (an async*
    // yield-then-yield* would race the broadcast controller).
    return Stream<SukoonBackendUser?>.multi((
      MultiStreamController<SukoonBackendUser?> controller,
    ) {
      controller.add(_user);
      final StreamSubscription<SukoonBackendUser?> sub = _changes.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  void _setUser(SukoonBackendUser? user) {
    _user = user;
    if (!_changes.isClosed) _changes.add(user);
  }

  void _validate(String email, String password) {
    final String? emailError = sukoonValidateEmailAr(email);
    if (emailError != null) {
      throw SukoonBackendException(
        messageAr: emailError,
        code: 'invalid_email',
        provider: provider,
      );
    }
    final String? passwordError = sukoonValidatePasswordAr(password);
    if (passwordError != null) {
      throw SukoonBackendException(
        messageAr: passwordError,
        code: 'weak_password',
        provider: provider,
      );
    }
  }

  @override
  Future<SukoonAuthResult> signIn({
    required String email,
    required String password,
  }) async {
    _validate(email, password);
    final SukoonBackendUser user = SukoonBackendUser.demo(email: email);
    _setUser(user);
    return SukoonAuthResult(
      user: user,
      messageAr: 'تم تسجيل الدخول في الوضع التجريبي.',
    );
  }

  @override
  Future<SukoonAuthResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _validate(email, password);
    final SukoonBackendUser user = SukoonBackendUser.demo(
      email: email,
      displayName: displayName,
    );
    _setUser(user);
    return SukoonAuthResult(
      user: user,
      messageAr: 'تم إنشاء الحساب التجريبي وتسجيل الدخول.',
    );
  }

  @override
  Future<SukoonAuthResult> signInAnonymously() async {
    const SukoonBackendUser user = SukoonBackendUser(
      id: 'sukoon-demo-guest',
      provider: SukoonBackendProvider.demo,
      displayName: 'زائر سكون',
      isAnonymous: true,
    );
    _setUser(user);
    return const SukoonAuthResult(user: user, messageAr: 'أهلًا بك كزائر.');
  }

  @override
  Future<void> signOut() async => _setUser(null);

  @override
  Future<void> resetPassword(String email) async {
    final String? error = sukoonValidateEmailAr(email);
    if (error != null) {
      throw SukoonBackendException(
        messageAr: error,
        code: 'invalid_email',
        provider: provider,
      );
    }
    // Demo mode: pretend the email was sent so the flow completes.
  }

  Future<void> dispose() => _changes.close();
}

// ---------------------------------------------------------------------------
// Validation + Arabic error mapping (pure)
// ---------------------------------------------------------------------------

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Arabic validation message for [email], or null when it looks fine.
String? sukoonValidateEmailAr(String? email) {
  final String value = email?.trim() ?? '';
  if (value.isEmpty) return 'اكتب البريد الإلكتروني أولًا.';
  if (!_emailPattern.hasMatch(value)) {
    return 'البريد الإلكتروني غير صحيح، راجعه وحاول مرة أخرى.';
  }
  return null;
}

/// Arabic validation message for [password], or null when acceptable.
String? sukoonValidatePasswordAr(String? password, {int minLength = 6}) {
  final String value = password ?? '';
  if (value.isEmpty) return 'اكتب كلمة المرور أولًا.';
  if (value.length < minLength) {
    return 'كلمة المرور قصيرة، لازم تكون $minLength أحرف على الأقل.';
  }
  return null;
}

/// Maps a vendor auth error (Supabase GoTrue code, Firebase Auth code,
/// or a raw English message) to a calm Arabic sentence.
///
/// Pure and total: unknown input yields a generic Arabic message, so
/// the UI never shows raw English vendor text.
String sukoonArabicAuthError({String? code, String? message}) {
  final String c = (code ?? '').trim().toLowerCase();
  final String m = (message ?? '').trim().toLowerCase();
  bool has(String needle) => c.contains(needle) || m.contains(needle);

  if (has('invalid_credentials') ||
      has('invalid-credential') ||
      has('invalid login credentials') ||
      has('wrong-password') ||
      has('user-not-found') ||
      has('invalid_grant')) {
    return 'البريد أو كلمة المرور غير صحيحة، راجعها وحاول مرة أخرى.';
  }
  if (has('email_not_confirmed') || has('email not confirmed')) {
    return 'لسه ما أكّدتش بريدك الإلكتروني، افتح رسالة التأكيد وحاول تاني.';
  }
  if (has('user_already_exists') ||
      has('email-already-in-use') ||
      has('already registered') ||
      has('already exists')) {
    return 'في حساب مسجل بالبريد ده بالفعل، جرّب تسجيل الدخول.';
  }
  if (has('weak_password') || has('weak-password') || has('password should')) {
    return 'كلمة المرور ضعيفة، اختار كلمة أطول وأقوى.';
  }
  if (has('invalid_email') ||
      has('invalid-email') ||
      has('unable to validate email')) {
    return 'البريد الإلكتروني غير صحيح، راجعه وحاول مرة أخرى.';
  }
  if (has('over_request_rate_limit') ||
      has('too-many-requests') ||
      has('rate limit') ||
      has('too many')) {
    return 'محاولات كتير في وقت قصير، استنى شوية وحاول تاني.';
  }
  if (has('network') ||
      has('socket') ||
      has('failed host lookup') ||
      has('connection') ||
      has('fetch failed') ||
      has('timeout')) {
    return 'مفيش اتصال بالإنترنت دلوقتي، اتأكد من الشبكة وحاول تاني.';
  }
  if (has('user_disabled') || has('user-disabled') || has('banned')) {
    return 'الحساب ده موقوف حاليًا، تواصل مع الدعم لو شايف إن ده خطأ.';
  }
  if (has('signup_disabled') ||
      has('signups not allowed') ||
      has('operation-not-allowed')) {
    return 'إنشاء حسابات جديدة مقفول حاليًا.';
  }
  if (has('session') && (has('missing') || has('expired') || has('invalid'))) {
    return 'انتهت جلستك، سجّل دخولك مرة أخرى.';
  }
  if (has('otp_expired') || has('expired') || has('invalid token')) {
    return 'الرابط أو الرمز انتهت صلاحيته، اطلب واحد جديد.';
  }
  return 'حصلت مشكلة أثناء تسجيل الدخول، حاول مرة أخرى بعد شوية.';
}

/// Maps any backend error (database, storage, Firestore, FCM, network)
/// to Arabic. Auth codes are delegated to [sukoonArabicAuthError].
String sukoonArabicBackendError({String? code, String? message}) {
  final String c = (code ?? '').trim().toLowerCase();
  final String m = (message ?? '').trim().toLowerCase();
  bool has(String needle) => c.contains(needle) || m.contains(needle);

  if (has('permission-denied') ||
      has('42501') ||
      has('row-level security') ||
      has('row level security') ||
      has('insufficient permissions') ||
      has('unauthorized') ||
      c == '401' ||
      c == '403') {
    return 'معندكش صلاحية للعملية دي، سجّل دخولك أو راجع إعدادات الأمان.';
  }
  if (has('bucket not found') || has('bucket_not_found')) {
    return 'مساحة التخزين (Bucket) غير موجودة، أنشئها من لوحة التحكم أولًا.';
  }
  if (has('not-found') || has('not found') || c == '404' || has('pgrst116')) {
    return 'العنصر المطلوب غير موجود.';
  }
  if (has('already-exists') || has('duplicate') || has('23505')) {
    return 'العنصر ده موجود بالفعل.';
  }
  if (has('payload too large') ||
      has('entity too large') ||
      has('file size') ||
      c == '413') {
    return 'الملف كبير زيادة عن الحد المسموح، جرّب ملف أصغر.';
  }
  if (has('invalid mime') || has('mime type') || has('unsupported')) {
    return 'نوع الملف ده غير مدعوم هنا.';
  }
  if (has('unavailable') || has('503') || has('service unavailable')) {
    return 'الخدمة غير متاحة مؤقتًا، حاول مرة أخرى بعد شوية.';
  }
  if (has('deadline-exceeded') || has('timeout') || has('timed out')) {
    return 'العملية أخدت وقت طويل، اتأكد من الشبكة وحاول تاني.';
  }
  if (has('network') ||
      has('socket') ||
      has('failed host lookup') ||
      has('connection') ||
      has('fetch failed') ||
      has('offline')) {
    return 'مفيش اتصال بالإنترنت دلوقتي، اتأكد من الشبكة وحاول تاني.';
  }
  if (has('invalid-argument') || has('invalid input') || has('22p02')) {
    return 'في بيانات غير صحيحة في الطلب، راجعها وحاول مرة أخرى.';
  }
  if (has('resource-exhausted') || has('quota') || has('rate limit')) {
    return 'وصلنا لحد الاستخدام المسموح حاليًا، حاول لاحقًا.';
  }
  if (has('aborted') || has('cancelled') || has('canceled')) {
    return 'تم إلغاء العملية.';
  }
  if (has('no-app') ||
      has('core/not-initialized') ||
      has('not initialized') ||
      has('missingpluginexception')) {
    return 'الباك إند لسه ما اتهيّأش، راجع إعدادات المشروع (README).';
  }
  // Fall back to the auth mapper for auth-flavoured codes, else generic.
  final String auth = sukoonArabicAuthError(code: code, message: message);
  if (!auth.startsWith('حصلت مشكلة أثناء تسجيل الدخول')) return auth;
  return 'حصلت مشكلة غير متوقعة، حاول مرة أخرى بعد شوية.';
}

/// Wraps any thrown object as a [SukoonBackendException] with Arabic
/// text. Already-wrapped exceptions pass through untouched.
SukoonBackendException sukoonWrapBackendError(
  Object error, {
  String? code,
  String? message,
  SukoonBackendProvider? provider,
  bool auth = false,
}) {
  if (error is SukoonBackendException) return error;
  final String text = message ?? error.toString();
  return SukoonBackendException(
    messageAr: auth
        ? sukoonArabicAuthError(code: code, message: text)
        : sukoonArabicBackendError(code: code, message: text),
    code: code,
    provider: provider,
    cause: error,
  );
}

// ---------------------------------------------------------------------------
// Row mappers: backend rows → Sukoon kits (chat / wallet)
// ---------------------------------------------------------------------------

/// One chat row from Supabase/Firestore, ready for the AI-chat kit.
@immutable
class SukoonBackendChatMessage {
  const SukoonBackendChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.senderId,
    this.createdAt,
    this.code,
    this.codeLanguage,
  });

  /// Tolerant row mapper: accepts `text`/`body`/`content`,
  /// `sender_id`/`user_id`/`author_id`, `created_at`/`createdAt`
  /// (ISO string, epoch millis, or Firestore-like `{seconds: …}` map),
  /// and `role: 'user'|'assistant'` when there is no sender id.
  factory SukoonBackendChatMessage.fromRow(
    Map<String, dynamic> row, {
    String? currentUserId,
  }) {
    final Object? sender =
        row['sender_id'] ?? row['user_id'] ?? row['author_id'] ?? row['uid'];
    final String? role = row['role']?.toString();
    final bool isUser = sender != null
        ? currentUserId != null && sender.toString() == currentUserId
        : role == 'user' || row['is_user'] == true;
    return SukoonBackendChatMessage(
      id: row['id']?.toString() ?? '',
      text: (row['text'] ?? row['body'] ?? row['content'] ?? '').toString(),
      isUser: isUser,
      senderId: sender?.toString(),
      createdAt: sukoonParseBackendDate(
        row['created_at'] ?? row['createdAt'] ?? row['timestamp'],
      ),
      code: row['code'] as String?,
      codeLanguage: (row['code_language'] ?? row['codeLanguage']) as String?,
    );
  }

  final String id;
  final String text;
  final bool isUser;
  final String? senderId;
  final DateTime? createdAt;
  final String? code;
  final String? codeLanguage;

  /// Bridge into the Sukoon AI-chat kit.
  SukoonAIMessage toAIMessage() => SukoonAIMessage(
    text: text,
    isUser: isUser,
    code: code,
    codeLanguage: codeLanguage,
  );

  Map<String, dynamic> toRow({String? roomId}) => <String, dynamic>{
    if (id.isNotEmpty) 'id': id,
    'text': text,
    'sender_id': ?senderId,
    'room_id': ?roomId,
    'role': isUser ? 'user' : 'assistant',
  };
}

/// Parses the date shapes backends actually return: ISO-8601 string,
/// epoch milliseconds (int), or a Firestore Timestamp-shaped map
/// (`{seconds: …, nanoseconds: …}` / `{_seconds: …}`). Null otherwise.
DateTime? sukoonParseBackendDate(Object? value) {
  if (value is DateTime) return value;
  if (value is int) {
    // Seconds vs milliseconds heuristic (year 2001 in ms ≈ 978307200000).
    return value > 100000000000
        ? DateTime.fromMillisecondsSinceEpoch(value, isUtc: true)
        : DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
  }
  if (value is String) return DateTime.tryParse(value);
  if (value is Map) {
    final Object? seconds = value['seconds'] ?? value['_seconds'];
    if (seconds is num) {
      final Object? nanos = value['nanoseconds'] ?? value['_nanoseconds'];
      final int micros =
          seconds.toInt() * 1000000 +
          (nanos is num ? nanos.toInt() ~/ 1000 : 0);
      return DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
    }
  }
  return null;
}

/// Tolerant wallet-row mapper → [SukoonWalletTx] (Wallet Flagship kit).
///
/// Accepts `amount`/`amount_usd`/`value` as num or string, derives
/// [SukoonWalletTx.incoming] from the sign when no `incoming`/
/// `direction` column exists, and falls back to calm Arabic labels.
SukoonWalletTx sukoonWalletTxFromRow(Map<String, dynamic> row) {
  final Object? rawAmount = row['amount_usd'] ?? row['amount'] ?? row['value'];
  final double amount = rawAmount is num
      ? rawAmount.toDouble()
      : double.tryParse(rawAmount?.toString() ?? '') ?? 0;
  final Object? rawIncoming = row['incoming'] ?? row['is_incoming'];
  final String? direction = row['direction']?.toString().toLowerCase();
  final bool incoming = rawIncoming is bool
      ? rawIncoming
      : direction != null
      ? direction == 'in' || direction == 'incoming' || direction == 'credit'
      : amount >= 0;
  final DateTime? when = sukoonParseBackendDate(
    row['created_at'] ?? row['createdAt'] ?? row['date'],
  );
  return SukoonWalletTx(
    title: (row['title'] ?? row['label'] ?? 'عملية').toString(),
    subtitle: (row['subtitle'] ?? row['note'] ?? row['description'] ?? '')
        .toString(),
    amountUsd: amount,
    dayLabel:
        (row['day_label'] ?? row['dayLabel'])?.toString() ??
        (when == null ? 'اليوم' : '${when.day}/${when.month}/${when.year}'),
    incoming: incoming,
  );
}

// ---------------------------------------------------------------------------
// Push payload (FCM / any push source) → Island + notification center
// ---------------------------------------------------------------------------

/// A vendor-free push notification, parsed from FCM `RemoteMessage`
/// (or any map) so the Island/center rendering is pure and testable.
@immutable
class SukoonPushPayload {
  const SukoonPushPayload({
    required this.id,
    required this.title,
    this.body = '',
    this.data = const <String, dynamic>{},
    this.category = 'الإشعارات',
    this.imageUrl,
    this.brand,
  });

  /// Parses title/body from the notification block first, then from
  /// `data` keys (`title`, `body`/`message`), with Arabic fallbacks.
  /// `data['brand']` (e.g. `whatsapp`, `github`) selects a
  /// [SukoonBrand] logo for the Island; `data['category']` groups the
  /// notification in the center.
  factory SukoonPushPayload.fromData({
    String? id,
    String? title,
    String? body,
    Map<String, dynamic> data = const <String, dynamic>{},
  }) {
    String? pick(List<String> keys) {
      for (final String k in keys) {
        final Object? v = data[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return null;
    }

    return SukoonPushPayload(
      id:
          id ??
          pick(<String>['id', 'message_id']) ??
          'push-${DateTime.now().microsecondsSinceEpoch}',
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : pick(<String>['title', 'subject']) ?? 'إشعار جديد',
      body: (body != null && body.trim().isNotEmpty)
          ? body.trim()
          : pick(<String>['body', 'message', 'text']) ?? '',
      data: data,
      category: pick(<String>['category', 'channel']) ?? 'الإشعارات',
      imageUrl: pick(<String>['image', 'image_url', 'imageUrl']),
      brand: sukoonBrandFromName(pick(<String>['brand', 'app', 'source'])),
    );
  }

  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final String category;
  final String? imageUrl;

  /// Brand logo for the Island, when the payload names one.
  final SukoonBrand? brand;

  /// Bridge into the Sukoon notification center.
  SukoonNotification toNotification({VoidCallback? onTap}) =>
      SukoonNotification(
        id: id,
        title: title,
        body: body,
        icon: Icons.notifications_rounded,
        category: category,
        priority: SukoonNotifyPriority.high,
        onTap: onTap,
      );

  @override
  String toString() => 'SukoonPushPayload($id, $title)';
}

/// Resolves a brand name (`whatsapp`, `GitHub`, `firebase`, …) to a
/// [SukoonBrand], or null when Sukoon has no such logo.
SukoonBrand? sukoonBrandFromName(String? name) {
  if (name == null) return null;
  final String key = name.trim().toLowerCase().replaceAll(
    RegExp(r'[\s._-]'),
    '',
  );
  for (final SukoonBrand brand in SukoonBrand.values) {
    if (brand.name.toLowerCase() == key ||
        brand.label.toLowerCase().replaceAll(RegExp(r'[\s._-]'), '') == key) {
      return brand;
    }
  }
  return switch (key) {
    'mail' || 'email' => SukoonBrand.gmail,
    'wa' => SukoonBrand.whatsapp,
    'tg' => SukoonBrand.telegram,
    'fcm' || 'firestore' => SukoonBrand.firebase,
    'supabase' => null, // No Supabase glyph in the Sukoon brand pack yet.
    _ => null,
  };
}

// ---------------------------------------------------------------------------
// Demo seed data (demo-mode streams)
// ---------------------------------------------------------------------------

/// Calm Arabic seed rows served by demo-mode streams, so chat/wallet
/// screens look alive before a real backend exists.
abstract final class SukoonDemoData {
  static List<Map<String, dynamic>> chatRows() => <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'demo-msg-1',
      'text': 'أهلًا بك في سكون 👋 دي رسائل تجريبية لحد ما تربط الباك إند.',
      'role': 'assistant',
      'created_at': '2026-01-01T09:00:00Z',
    },
    <String, dynamic>{
      'id': 'demo-msg-2',
      'text': 'تمام، شغّل Supabase أو Firebase وهتتزامن الرسائل لحظيًا.',
      'role': 'user',
      'created_at': '2026-01-01T09:01:00Z',
    },
    <String, dynamic>{
      'id': 'demo-msg-3',
      'text': 'بالضبط — نفس الواجهة، بيانات حقيقية.',
      'role': 'assistant',
      'created_at': '2026-01-01T09:02:00Z',
    },
  ];

  static List<Map<String, dynamic>> walletRows() => <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'demo-tx-1',
      'title': 'راتب شهري',
      'subtitle': 'تحويل وارد — تجريبي',
      'amount': 2500,
      'incoming': true,
      'day_label': 'اليوم',
    },
    <String, dynamic>{
      'id': 'demo-tx-2',
      'title': 'اشتراك سكون برو',
      'subtitle': 'دفع شهري — تجريبي',
      'amount': -12,
      'incoming': false,
      'day_label': 'اليوم',
    },
    <String, dynamic>{
      'id': 'demo-tx-3',
      'title': 'تحويل من سارة',
      'subtitle': 'وصل بنجاح — تجريبي',
      'amount': 150,
      'incoming': true,
      'day_label': 'أمس',
    },
  ];

  /// Picks seed rows by table/collection name (`messages`, `wallet`…).
  static List<Map<String, dynamic>> rowsFor(String tableOrCollection) {
    final String name = tableOrCollection.toLowerCase();
    if (name.contains('message') ||
        name.contains('chat') ||
        name.contains('conversation')) {
      return chatRows();
    }
    if (name.contains('wallet') ||
        name.contains('transaction') ||
        name.contains('tx') ||
        name.contains('balance')) {
      return walletRows();
    }
    return const <Map<String, dynamic>>[];
  }
}
