// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قلب سكون باك إند بلس: حالة موحّدة (حي/تجريبي/فشل)، مستخدم ومستند
// موحّدان، أخطاء عربية، وبيانات تجريبية عربية — كلها بدون أي بائع.
// Sukoon Backend Plus core: one state model, one user/doc model, Arabic
// errors and Arabic demo seeds. Vendor-free and unit-testable offline.

import 'package:sukoon_ui/sukoon_ui.dart';

/// Which service an adapter talks to.
enum SukoonPlusService {
  appwrite('Appwrite', 'أبرايت'),
  pocketbase('PocketBase', 'بوكيت بيس'),
  graphql('GraphQL', 'جراف كيو إل'),
  socketIo('Socket.IO', 'سوكيت آي أو'),
  mqtt('MQTT', 'إم كيو تي تي'),
  search('Search', 'بحث');

  const SukoonPlusService(this.label, this.arabicLabel);
  final String label;
  final String arabicLabel;
}

/// live = really configured; demo = in-memory mock (no config, by
/// design); failed = configured but init/connection failed. Adapters
/// never throw from init — they land in demo/failed and say so.
enum SukoonPlusMode { live, demo, failed }

@immutable
class SukoonPlusState {
  const SukoonPlusState({
    required this.service,
    required this.mode,
    this.messageAr = '',
    this.errorCode,
  });

  const SukoonPlusState.live(SukoonPlusService service)
    : this(service: service, mode: SukoonPlusMode.live);

  const SukoonPlusState.demo(
    SukoonPlusService service, {
    String messageAr = 'وضع تجريبي: الخدمة غير مُعدّة، البيانات محلية فقط.',
  }) : this(service: service, mode: SukoonPlusMode.demo, messageAr: messageAr);

  const SukoonPlusState.failed(
    SukoonPlusService service, {
    required String messageAr,
    String? errorCode,
  }) : this(
         service: service,
         mode: SukoonPlusMode.failed,
         messageAr: messageAr,
         errorCode: errorCode,
       );

  final SukoonPlusService service;
  final SukoonPlusMode mode;
  final String messageAr;
  final String? errorCode;

  bool get isLive => mode == SukoonPlusMode.live;
  bool get isDemo => mode == SukoonPlusMode.demo;
  bool get isFailed => mode == SukoonPlusMode.failed;

  @override
  bool operator ==(Object other) =>
      other is SukoonPlusState &&
      other.service == service &&
      other.mode == mode &&
      other.messageAr == messageAr &&
      other.errorCode == errorCode;

  @override
  int get hashCode => Object.hash(service, mode, messageAr, errorCode);

  @override
  String toString() => 'SukoonPlusState(${service.name}, ${mode.name})';
}

/// The one exception type adapters throw. [messageAr] is user-safe.
class SukoonPlusException implements Exception {
  const SukoonPlusException({
    required this.messageAr,
    this.code,
    this.service,
    this.cause,
  });

  final String messageAr;
  final String? code;
  final SukoonPlusService? service;
  final Object? cause;

  @override
  String toString() => 'SukoonPlusException($code): $messageAr';
}

/// Unified signed-in user across Appwrite / PocketBase (and demo).
@immutable
class SukoonPlusUser {
  const SukoonPlusUser({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
    this.isAnonymous = false,
    this.raw = const <String, dynamic>{},
  });

  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
  final bool isAnonymous;
  final Map<String, dynamic> raw;

  String get label {
    final String n = (name ?? '').trim();
    if (n.isNotEmpty) return n;
    final String e = (email ?? '').trim();
    if (e.isNotEmpty) return e.split('@').first;
    return isAnonymous ? 'زائر سكون' : 'مستخدم سكون';
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonPlusUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// Unified document/record row across Appwrite / PocketBase / demo.
@immutable
class SukoonPlusDoc {
  const SukoonPlusDoc({
    required this.id,
    required this.data,
    this.collection,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final Map<String, dynamic> data;
  final String? collection;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String stringOf(String key, [String fallback = '']) {
    final Object? v = data[key];
    return v == null ? fallback : '$v';
  }

  double doubleOf(String key, [double fallback = 0]) {
    final Object? v = data[key];
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? fallback;
  }

  bool boolOf(String key, [bool fallback = false]) {
    final Object? v = data[key];
    if (v is bool) return v;
    if (v is num) return v != 0;
    return fallback;
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonPlusDoc &&
      other.id == id &&
      other.collection == collection;

  @override
  int get hashCode => Object.hash(id, collection);
}

/// Map a vendor error (code and/or message) to a calm Arabic sentence.
/// Pure function — the demo/test surface for every adapter.
String sukoonPlusArabicError({String? code, String? message}) {
  final String c = (code ?? '').toLowerCase();
  final String m = (message ?? '').toLowerCase();
  bool has(List<String> needles) =>
      needles.any((String n) => c.contains(n) || m.contains(n));

  if (has(<String>[
    'invalid_credentials',
    'invalid-credential',
    'user_invalid_credentials',
    'failed to authenticate',
    'invalid login',
  ])) {
    return 'البريد أو كلمة السر غير صحيحة، جرّب تاني بهدوء.';
  }
  if (has(<String>[
    'user_already_exists',
    'already exists',
    'already in use',
    'email-already',
  ])) {
    return 'الحساب ده موجود بالفعل، سجّل دخول بدل إنشاء حساب جديد.';
  }
  if (has(<String>['weak', 'password_too_short', 'at least 8'])) {
    return 'كلمة السر ضعيفة، خلّيها أطول شوية.';
  }
  if (has(<String>['rate', 'too-many', 'too many', '429'])) {
    return 'محاولات كتير في وقت قصير، استنّى لحظة وجرّب تاني.';
  }
  if (has(<String>[
    'unauthorized',
    '401',
    'permission',
    'forbidden',
    '403',
    'not authorized',
  ])) {
    return 'ما عندكش صلاحية للعملية دي دلوقتي.';
  }
  if (has(<String>[
    'not_found',
    'not found',
    '404',
    'collection_not_found',
    'bucket_not_found',
  ])) {
    return 'العنصر المطلوب مش موجود، يمكن اتحذف أو الإعداد ناقص.';
  }
  if (has(<String>['413', 'too large', 'file_too_large'])) {
    return 'الملف كبير زيادة، جرّب ملف أصغر.';
  }
  if (has(<String>[
    'socket',
    'host lookup',
    'network',
    'connection',
    'timeout',
    'timed out',
    'unavailable',
    '503',
    '502',
  ])) {
    return 'الاتصال بالإنترنت مش مستقر، اتأكد من الشبكة وجرّب تاني.';
  }
  if (has(<String>['invalid', 'validation', '400'])) {
    return 'في بيانات ناقصة أو غير صحيحة، راجعها وجرّب تاني.';
  }
  return 'حصلت مشكلة غير متوقعة، جرّب تاني بعد لحظة.';
}

/// True when a config value counts as "not configured" (empty or a
/// leftover placeholder), which is what triggers demo mode.
bool sukoonPlusIsBlankConfig(String? value) {
  final String v = (value ?? '').trim();
  return v.isEmpty || v.contains('YOUR_') || v.contains('your-');
}

/// Arabic demo rows shared by the demo adapters (chat/wallet-ish).
List<SukoonPlusDoc> sukoonPlusDemoDocs(String collection) {
  final DateTime now = DateTime.now();
  return <SukoonPlusDoc>[
    SukoonPlusDoc(
      id: 'demo-1',
      collection: collection,
      createdAt: now.subtract(const Duration(hours: 2)),
      data: const <String, dynamic>{
        'title': 'أهلًا بيك في سكون',
        'body': 'دي بيانات تجريبية محلية — وصّل الخدمة الحقيقية من الإعدادات.',
        'amount': 250.0,
        'incoming': true,
      },
    ),
    SukoonPlusDoc(
      id: 'demo-2',
      collection: collection,
      createdAt: now.subtract(const Duration(hours: 5)),
      data: const <String, dynamic>{
        'title': 'قهوة الصبح',
        'body': 'عملية تجريبية من المحفظة.',
        'amount': 85.0,
        'incoming': false,
      },
    ),
    SukoonPlusDoc(
      id: 'demo-3',
      collection: collection,
      createdAt: now.subtract(const Duration(days: 1)),
      data: const <String, dynamic>{
        'title': 'تحويل من صديق',
        'body': 'وصل بهدوء.',
        'amount': 500.0,
        'incoming': true,
      },
    ),
  ];
}

/// شريط حالة هادئ — honest demo/failed banner; renders nothing live.
class SukoonPlusModeBanner extends StatelessWidget {
  const SukoonPlusModeBanner({super.key, required this.state});

  final SukoonPlusState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLive) return const SizedBox.shrink();
    final ColorScheme colors = context.colors;
    final bool failed = state.isFailed;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.sm,
      ),
      color: failed ? colors.errorContainer : colors.secondaryContainer,
      child: Row(
        children: <Widget>[
          Icon(
            failed ? Icons.cloud_off_rounded : Icons.spa_rounded,
            size: 18,
            color: failed
                ? colors.onErrorContainer
                : colors.onSecondaryContainer,
          ),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: Text(
              '${state.service.arabicLabel}: ${state.messageAr}',
              style: context.textTheme.bodySmall?.copyWith(
                color: failed
                    ? colors.onErrorContainer
                    : colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
