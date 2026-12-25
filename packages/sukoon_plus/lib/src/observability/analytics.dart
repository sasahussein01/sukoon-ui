// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// التحليلات — تجريد أحداث وقمع (funnel) واحد فوق مصارف متعددة:
// ذاكرة (للاختبار/العرض)، كونسول، وFirebase Analytics الحقيقي عند
// التهيئة. Mixpanel وغيره يُوصَل كمصرف مخصّص (انظر README).
// Analytics — one event/funnel abstraction over multiple sinks:
// in-memory (tests/debug UI), console, and real Firebase Analytics
// once Firebase is initialized. Mixpanel etc. plug in as a custom
// sink (README shows the wiring); no extra dependency is forced.

import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// حدث تحليلي واحد.
class SukoonAnalyticsEvent {
  SukoonAnalyticsEvent({
    required String name,
    this.parameters = const <String, Object>{},
    DateTime? at,
  }) : name = sukoonSanitizeEventName(name),
       at = at ?? DateTime.now();

  /// اسم منظّف وفق قواعد Firebase (حروف/أرقام/شرطة سفلية، ≤٤٠).
  final String name;
  final Map<String, Object> parameters;
  final DateTime at;
}

/// تنظيف اسم الحدث: مسافات وشرطات تصبح `_`، ويُقتطع عند ٤٠ حرفًا،
/// ويبدأ بحرف. نقي وقابل للاختبار.
/// Sanitizes an event name to Firebase rules. Pure and testable.
String sukoonSanitizeEventName(String raw) {
  String name = raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_');
  name = name.replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  if (name.isEmpty || RegExp(r'^[0-9]').hasMatch(name)) {
    name = 'event_$name';
  }
  if (name.length > 40) name = name.substring(0, 40);
  return name;
}

/// مصرف أحداث: أي وجهة (Firebase/Mixpanel/خادمك) تنفّذ هذه الواجهة.
/// An event sink: any destination implements this interface.
abstract interface class SukoonAnalyticsSink {
  String get nameAr;
  Future<void> log(SukoonAnalyticsEvent event);
  Future<void> setUserId(String? userId);
  Future<void> setUserProperty(String name, String? value);
}

/// مصرف ذاكرة: يحتفظ بالأحداث لعرضها/اختبارها، بحدّ أقصى دائري.
/// In-memory sink with a capped ring buffer, for debug UI and tests.
class SukoonMemoryAnalyticsSink implements SukoonAnalyticsSink {
  SukoonMemoryAnalyticsSink({this.capacity = 200});

  final int capacity;
  final List<SukoonAnalyticsEvent> events = <SukoonAnalyticsEvent>[];
  String? userId;
  final Map<String, String?> userProperties = <String, String?>{};

  @override
  String get nameAr => 'ذاكرة (تجريبي)';

  @override
  Future<void> log(SukoonAnalyticsEvent event) async {
    events.add(event);
    if (events.length > capacity) {
      events.removeRange(0, events.length - capacity);
    }
  }

  @override
  Future<void> setUserId(String? userId) async => this.userId = userId;

  @override
  Future<void> setUserProperty(String name, String? value) async {
    userProperties[name] = value;
  }

  int countOf(String eventName) => events
      .where(
        (SukoonAnalyticsEvent e) =>
            e.name == sukoonSanitizeEventName(eventName),
      )
      .length;
}

/// مصرف كونسول للتطوير (debugPrint فقط).
class SukoonConsoleAnalyticsSink implements SukoonAnalyticsSink {
  const SukoonConsoleAnalyticsSink();

  @override
  String get nameAr => 'كونسول';

  @override
  Future<void> log(SukoonAnalyticsEvent event) async {
    debugPrint('[SukoonAnalytics] ${event.name} ${event.parameters}');
  }

  @override
  Future<void> setUserId(String? userId) async {}

  @override
  Future<void> setUserProperty(String name, String? value) async {}
}

/// مصرف Firebase Analytics الحقيقي — محمي بالكامل: إن لم تُهيّأ
/// Firebase (أو غاب الإعداد) يصمت بدل أن ينهار.
/// Real Firebase Analytics sink, fully guarded: if Firebase was never
/// initialized it silently no-ops instead of crashing.
class SukoonFirebaseAnalyticsSink implements SukoonAnalyticsSink {
  SukoonFirebaseAnalyticsSink({this._analytics});

  final FirebaseAnalytics? _analytics;
  bool _failed = false;

  @override
  String get nameAr => 'Firebase Analytics';

  FirebaseAnalytics? get _instance {
    if (_failed) return null;
    try {
      return _analytics ?? FirebaseAnalytics.instance;
    } catch (_) {
      _failed = true;
      return null;
    }
  }

  @override
  Future<void> log(SukoonAnalyticsEvent event) async {
    try {
      await _instance?.logEvent(
        name: event.name,
        parameters: event.parameters.isEmpty ? null : event.parameters,
      );
    } catch (_) {
      _failed = true;
    }
  }

  @override
  Future<void> setUserId(String? userId) async {
    try {
      await _instance?.setUserId(id: userId);
    } catch (_) {
      _failed = true;
    }
  }

  @override
  Future<void> setUserProperty(String name, String? value) async {
    try {
      await _instance?.setUserProperty(name: name, value: value);
    } catch (_) {
      _failed = true;
    }
  }
}

/// خطوة في قمع تحويلي مع وقتها.
class SukoonFunnelStep {
  const SukoonFunnelStep({
    required this.funnel,
    required this.step,
    required this.at,
  });

  final String funnel;
  final String step;
  final DateTime at;
}

/// واجهة التحليلات الموحّدة: أحداث، شاشات، قمع، خصائص مستخدم.
/// Unified analytics facade: events, screens, funnels, user props.
/// Default sinks: memory only (safe demo). Add Firebase/console/custom
/// sinks when ready; a failing sink never breaks the others.
class SukoonAnalytics {
  SukoonAnalytics({
    List<SukoonAnalyticsSink>? sinks,
    DateTime Function()? clock,
  }) : sinks = sinks ?? <SukoonAnalyticsSink>[SukoonMemoryAnalyticsSink()],
       _clock = clock ?? DateTime.now;

  final List<SukoonAnalyticsSink> sinks;
  final DateTime Function() _clock;
  final List<SukoonFunnelStep> _funnelSteps = <SukoonFunnelStep>[];

  List<SukoonFunnelStep> get funnelSteps =>
      List<SukoonFunnelStep>.unmodifiable(_funnelSteps);

  /// مصرف الذاكرة إن وُجد (للعرض التجريبي).
  SukoonMemoryAnalyticsSink? get memorySink {
    for (final SukoonAnalyticsSink sink in sinks) {
      if (sink is SukoonMemoryAnalyticsSink) return sink;
    }
    return null;
  }

  Future<void> logEvent(
    String name, [
    Map<String, Object> parameters = const <String, Object>{},
  ]) async {
    final SukoonAnalyticsEvent event = SukoonAnalyticsEvent(
      name: name,
      parameters: parameters,
      at: _clock(),
    );
    for (final SukoonAnalyticsSink sink in sinks) {
      try {
        await sink.log(event);
      } catch (_) {
        // مصرف فاشل لا يعطّل الباقي.
      }
    }
  }

  Future<void> logScreen(String screenAr) =>
      logEvent('screen_view', <String, Object>{'screen': screenAr});

  Future<void> logTap(String targetAr) =>
      logEvent('tap', <String, Object>{'target': targetAr});

  Future<void> logPurchase({
    required String productId,
    required double value,
    String currency = 'EGP',
  }) => logEvent('purchase', <String, Object>{
    'product_id': productId,
    'value': value,
    'currency': currency,
  });

  /// تسجيل خطوة قمع + حدث `funnel_step` تلقائيًا.
  Future<void> funnelStep(String funnel, String step) async {
    _funnelSteps.add(
      SukoonFunnelStep(funnel: funnel, step: step, at: _clock()),
    );
    await logEvent('funnel_step', <String, Object>{
      'funnel': funnel,
      'step': step,
    });
  }

  /// نسبة إتمام قمع: من بدأ الخطوة الأولى إلى من وصل الأخيرة.
  /// Funnel completion ratio (first step → last recorded step).
  double funnelCompletion(String funnel, List<String> orderedSteps) {
    if (orderedSteps.isEmpty) return 0;
    int reached(String step) => _funnelSteps
        .where((SukoonFunnelStep s) => s.funnel == funnel && s.step == step)
        .length;
    final int started = reached(orderedSteps.first);
    if (started == 0) return 0;
    return reached(orderedSteps.last) / started;
  }

  Future<void> setUserId(String? userId) async {
    for (final SukoonAnalyticsSink sink in sinks) {
      try {
        await sink.setUserId(userId);
      } catch (_) {}
    }
  }

  Future<void> setUserProperty(String name, String? value) async {
    for (final SukoonAnalyticsSink sink in sinks) {
      try {
        await sink.setUserProperty(name, value);
      } catch (_) {}
    }
  }
}

/// بطاقة عرض أحداث التحليلات التجريبية (للمطوّر داخل التطبيق).
/// Debug card showing recent in-memory analytics events.
class SukoonAnalyticsDebugCard extends StatelessWidget {
  const SukoonAnalyticsDebugCard({super.key, required this.analytics});

  final SukoonAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final SukoonMemoryAnalyticsSink? memory = analytics.memorySink;
    final List<SukoonAnalyticsEvent> recent =
        memory?.events.reversed.take(6).toList() ??
        const <SukoonAnalyticsEvent>[];
    return SukoonPlusCard(
      titleAr: 'التحليلات',
      subtitleAr:
          'المصارف: ${analytics.sinks.map((SukoonAnalyticsSink s) => s.nameAr).join('، ')}',
      icon: Icons.insights_rounded,
      status: memory == null
          ? SukoonPlusStatus.ready
          : SukoonPlusStatus.mockReady,
      child: recent.isEmpty
          ? const Text('لا أحداث بعد — تفاعل مع التطبيق وستظهر هنا')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final SukoonAnalyticsEvent event in recent)
                  SukoonPlusInfoRow(
                    labelAr: event.name,
                    value:
                        '${sukoonPlusArabicDigits(event.at.hour.toString().padLeft(2, '0'))}:'
                        '${sukoonPlusArabicDigits(event.at.minute.toString().padLeft(2, '0'))}',
                    icon: Icons.bolt_rounded,
                  ),
              ],
            ),
    );
  }
}
