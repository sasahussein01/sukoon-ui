// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// أدوات مطوّر سكون (v11) — طبقة فحص داخل التطبيق كمكتبة: أداء
// الإطارات ورسمها، عدّاد إعادة البناء، تدقيق تصميم (تباين/لمس/فيض)،
// سجل شبكة، فاحص حالة، وبطاقة جهاز. تُلفّ حول التطبيق بسطر واحد
// وتختفي من نسخة الإصدار افتراضيًا.
// Sukoon DevTools (v11): an embeddable in-app inspection overlay —
// frame performance graph, rebuild counter, design audit
// (contrast / touch target / overflow), network log, state inspector
// and device card. One line to wrap an app; debug-only by default:
//
// ```dart
// SukoonDevToolsOverlay(child: MyApp())
// // or drive it from code:
// final dev = SukoonDevToolsController();
// SukoonDevToolsOverlay(controller: dev, child: MyApp())
// dev.toggle();
// dev.logNetwork(SukoonNetworkLogEntry(method: 'GET', url: '/items'));
// ```

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../foundation/sukoon_guard.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Models (pure, testable)
// ---------------------------------------------------------------------------

/// إحصاءات إطارات محسوبة من مدد إطارات خام — منطق نقي.
/// Frame statistics computed from raw frame durations; pure logic.
///
/// ```dart
/// final stats = SukoonFrameStats.fromDurations(samples);
/// print('${stats.fps} fps · ${stats.jankCount} jank');
/// ```
class SukoonFrameStats {
  const SukoonFrameStats({
    required this.sampleCount,
    required this.averageMs,
    required this.worstMs,
    required this.p95Ms,
    required this.jankCount,
    required this.severeJankCount,
  });

  /// Builds stats from frame [durations] (empty = zeros).
  factory SukoonFrameStats.fromDurations(List<Duration> durations) {
    if (durations.isEmpty) {
      return const SukoonFrameStats(
        sampleCount: 0,
        averageMs: 0,
        worstMs: 0,
        p95Ms: 0,
        jankCount: 0,
        severeJankCount: 0,
      );
    }
    final List<double> ms = <double>[
      for (final Duration d in durations) d.inMicroseconds / 1000,
    ]..sort();
    final double total = ms.fold(0, (double a, double b) => a + b);
    final int p95Index = ((ms.length - 1) * 0.95).round();
    return SukoonFrameStats(
      sampleCount: ms.length,
      averageMs: total / ms.length,
      worstMs: ms.last,
      p95Ms: ms[p95Index],
      jankCount: ms.where((double v) => v > budgetMs).length,
      severeJankCount: ms.where((double v) => v > budgetMs * 2).length,
    );
  }

  /// 60fps frame budget in milliseconds.
  static const double budgetMs = 16.7;

  /// Number of frames sampled.
  final int sampleCount;

  /// Mean frame time.
  final double averageMs;

  /// Slowest frame time.
  final double worstMs;

  /// 95th-percentile frame time.
  final double p95Ms;

  /// Frames over the 16.7ms budget.
  final int jankCount;

  /// Frames over twice the budget.
  final int severeJankCount;

  /// Estimated frames per second from the mean frame time.
  double get fps => averageMs <= 0 ? 0 : math.min(240, 1000 / averageMs);

  /// نسبة الإطارات المتعثرة 0..1.
  /// Share of janky frames, 0..1.
  double get jankRatio => sampleCount == 0 ? 0 : jankCount / sampleCount;
}

/// قيد سجل شبكة واحد يعرضه عارض الشبكة في الأدوات.
/// One network log entry shown by the DevTools network viewer.
///
/// ```dart
/// dev.logNetwork(SukoonNetworkLogEntry(
///   method: 'GET', url: 'https://api.example.com/items',
///   statusCode: 200, duration: Duration(milliseconds: 84),
/// ));
/// ```
class SukoonNetworkLogEntry {
  const SukoonNetworkLogEntry({
    required this.method,
    required this.url,
    this.statusCode,
    this.duration = Duration.zero,
    this.startedAt,
    this.requestBytes,
    this.responseBytes,
    this.error,
  });

  /// HTTP method, e.g. `GET`.
  final String method;

  /// Request URL or path.
  final String url;

  /// HTTP status code; null while pending / failed before response.
  final int? statusCode;

  /// Round-trip duration.
  final Duration duration;

  /// When the request started.
  final DateTime? startedAt;

  /// Request body size in bytes.
  final int? requestBytes;

  /// Response body size in bytes.
  final int? responseBytes;

  /// Error description when the request failed.
  final String? error;

  /// True for 2xx responses.
  bool get isSuccess =>
      statusCode != null && statusCode! >= 200 && statusCode! < 300;

  /// True for 4xx/5xx responses or a recorded error.
  bool get isError =>
      error != null || (statusCode != null && statusCode! >= 400);

  /// True when slower than 800ms — worth a second look.
  bool get isSlow => duration.inMilliseconds > 800;

  /// وصف عربي قصير للحالة.
  /// Short Arabic status label.
  String get statusLabel {
    if (error != null) {
      return 'خطأ';
    }
    final int? code = statusCode;
    if (code == null) {
      return 'قيد التنفيذ';
    }
    if (code < 300) {
      return 'ناجح';
    }
    if (code < 400) {
      return 'إعادة توجيه';
    }
    if (code < 500) {
      return 'خطأ عميل';
    }
    return 'خطأ خادم';
  }
}

/// خطورة نتيجة تدقيق تصميم.
/// Severity of a design-audit finding.
enum SukoonAuditSeverity {
  /// معلومة.
  info('معلومة'),

  /// تحذير.
  warning('تحذير'),

  /// خطأ.
  error('خطأ');

  const SukoonAuditSeverity(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;
}

/// نتيجة تدقيق تصميم واحدة.
/// One design-audit finding.
class SukoonAuditEntry {
  const SukoonAuditEntry({
    required this.title,
    required this.detail,
    this.severity = SukoonAuditSeverity.warning,
    this.category = 'عام',
  });

  /// Short finding title.
  final String title;

  /// Actionable detail.
  final String detail;

  /// Severity.
  final SukoonAuditSeverity severity;

  /// Category: تباين / لمس / فيض / نص…
  final String category;
}

/// فحوص تدقيق التصميم النقية — تباين ولمس وحجم نص وثيم كامل،
/// مبنية على [SukoonGuard] وقابلة للاختبار دون ويدجت.
/// Pure design-audit checks — contrast, touch target, text scale and
/// whole-theme — built on [SukoonGuard], testable without widgets.
///
/// ```dart
/// final findings = SukoonDesignAudit.auditTheme(scheme);
/// assert(findings.where((f) => f.severity == SukoonAuditSeverity.error).isEmpty);
/// ```
abstract final class SukoonDesignAudit {
  /// الحد الأدنى لهدف اللمس (dp).
  /// Minimum touch target in dp.
  static const double minTouchTarget = SukoonSpacing.touch;

  /// فحص تباين زوج ألوان واحد؛ يعيد null عند النجاح.
  /// Checks one color pair; null when it passes WCAG AA.
  static SukoonAuditEntry? checkContrast({
    required Color foreground,
    required Color background,
    required String label,
    double minimum = SukoonGuard.minimumContrast,
  }) {
    final double ratio = SukoonGuard.contrastRatio(foreground, background);
    if (ratio >= minimum) {
      return null;
    }
    return SukoonAuditEntry(
      title: 'تباين ضعيف: $label',
      detail:
          'النسبة ${ratio.toStringAsFixed(2)}:1 والمطلوب '
          '${minimum.toStringAsFixed(1)}:1 على الأقل.',
      severity: ratio < 3
          ? SukoonAuditSeverity.error
          : SukoonAuditSeverity.warning,
      category: 'تباين',
    );
  }

  /// فحص حجم هدف لمس؛ يعيد null عند النجاح.
  /// Checks a touch target size; null when it passes.
  static SukoonAuditEntry? checkTouchTarget({
    required Size size,
    required String label,
    double minimum = minTouchTarget,
  }) {
    if (size.width >= minimum && size.height >= minimum) {
      return null;
    }
    return SukoonAuditEntry(
      title: 'هدف لمس صغير: $label',
      detail:
          'الحجم ${size.width.round()}×${size.height.round()}dp '
          'والمطلوب ${minimum.round()}dp على الأقل في كل اتجاه.',
      category: 'لمس',
    );
  }

  /// فحص فيض متوقع: نص طويل في عرض ضيّق.
  /// Heuristic overflow check: long text in a narrow width.
  static SukoonAuditEntry? checkOverflowRisk({
    required String text,
    required double availableWidth,
    required double fontSize,
    String label = 'نص',
  }) {
    // Rough Arabic/Latin average glyph advance ≈ 0.52em.
    final double estimated = text.length * fontSize * 0.52;
    if (estimated <= availableWidth) {
      return null;
    }
    return SukoonAuditEntry(
      title: 'خطر فيض: $label',
      detail:
          'العرض المقدّر ${estimated.round()}dp أكبر من المتاح '
          '${availableWidth.round()}dp — فعّل الالتفاف أو القصّ.',
      category: 'فيض',
    );
  }

  /// تدقيق ثيم كامل: أزواج سكون الأساسية + حجم خط النظام.
  /// Whole-theme audit: Sukoon's core pairs plus text scale.
  static List<SukoonAuditEntry> auditTheme(
    ColorScheme scheme, {
    double textScale = 1,
  }) {
    final List<SukoonAuditEntry> findings = <SukoonAuditEntry>[];
    final List<(Color, Color, String)> pairs = <(Color, Color, String)>[
      (scheme.onSurface, scheme.surface, 'نص أساسي على سطح'),
      (scheme.onPrimary, scheme.primary, 'نص زر أساسي'),
      (scheme.onSurfaceVariant, scheme.surface, 'نص ثانوي على سطح'),
      (scheme.onPrimaryContainer, scheme.primaryContainer, 'نص حاوية أساسية'),
      (scheme.onError, scheme.error, 'نص خطأ'),
    ];
    for (final (Color fg, Color bg, String label) in pairs) {
      final SukoonAuditEntry? entry = checkContrast(
        foreground: fg,
        background: bg,
        label: label,
      );
      if (entry != null) {
        findings.add(entry);
      }
    }
    for (final String warning in SukoonGuard.checkTextScale(textScale)) {
      findings.add(
        SukoonAuditEntry(
          title: 'حجم خط النظام',
          detail: warning,
          severity: SukoonAuditSeverity.info,
          category: 'نص',
        ),
      );
    }
    return findings;
  }
}

// ---------------------------------------------------------------------------
// Controller + rebuild tracking
// ---------------------------------------------------------------------------

/// متحكّم أدوات المطوّر: إظهار/إخفاء اللوحة، سجل الشبكة، وحالة
/// قابلة للفحص — واجهة برمجية لقيادة الأدوات من كود التطبيق.
/// DevTools controller: panel visibility, network log and inspectable
/// state — the programmatic API other developers drive from app code.
///
/// ```dart
/// final dev = SukoonDevToolsController();
/// dev.setStateValue('المستخدم', 'سارة');
/// dev.toggle();
/// ```
class SukoonDevToolsController extends ChangeNotifier {
  SukoonDevToolsController({bool initiallyVisible = false})
    : _visible = initiallyVisible;

  bool _visible;
  final List<SukoonNetworkLogEntry> _networkLog = <SukoonNetworkLogEntry>[];
  final Map<String, Object?> _stateValues = <String, Object?>{};
  final List<SukoonAuditEntry> _auditEntries = <SukoonAuditEntry>[];

  /// Whether the panel is showing.
  bool get visible => _visible;

  /// Recorded network entries, oldest first.
  List<SukoonNetworkLogEntry> get networkLog =>
      List<SukoonNetworkLogEntry>.unmodifiable(_networkLog);

  /// Inspectable state values.
  Map<String, Object?> get stateValues =>
      Map<String, Object?>.unmodifiable(_stateValues);

  /// Developer-supplied audit findings.
  List<SukoonAuditEntry> get auditEntries =>
      List<SukoonAuditEntry>.unmodifiable(_auditEntries);

  /// إظهار اللوحة.
  /// Shows the panel.
  void show() {
    if (!_visible) {
      _visible = true;
      notifyListeners();
    }
  }

  /// إخفاء اللوحة.
  /// Hides the panel.
  void hide() {
    if (_visible) {
      _visible = false;
      notifyListeners();
    }
  }

  /// تبديل إظهار اللوحة.
  /// Toggles the panel.
  void toggle() => _visible ? hide() : show();

  /// تسجيل طلب شبكة في العارض.
  /// Records a network request in the viewer.
  void logNetwork(SukoonNetworkLogEntry entry) {
    _networkLog.add(entry);
    if (_networkLog.length > 200) {
      _networkLog.removeRange(0, _networkLog.length - 200);
    }
    notifyListeners();
  }

  /// مسح سجل الشبكة.
  /// Clears the network log.
  void clearNetwork() {
    _networkLog.clear();
    notifyListeners();
  }

  /// وضع قيمة حالة لفحصها في تبويب الحالة.
  /// Publishes a value to the state inspector.
  void setStateValue(String key, Object? value) {
    _stateValues[key] = value;
    notifyListeners();
  }

  /// إضافة نتيجة تدقيق من كود التطبيق.
  /// Adds an audit finding from app code.
  void reportAudit(SukoonAuditEntry entry) {
    _auditEntries.add(entry);
    notifyListeners();
  }
}

/// سجلّ إعادة البناء العام الذي تغذّيه [SukoonRebuildCounter].
/// Global rebuild registry fed by [SukoonRebuildCounter].
class SukoonRebuildRegistry extends ChangeNotifier {
  SukoonRebuildRegistry._();

  /// Shared instance.
  static final SukoonRebuildRegistry instance = SukoonRebuildRegistry._();

  final Map<String, int> _counts = <String, int>{};
  bool _notifyScheduled = false;

  /// Build counts by label.
  Map<String, int> get counts => Map<String, int>.unmodifiable(_counts);

  /// عدد مرات بناء وسم معيّن.
  /// Build count for one label.
  int countFor(String label) => _counts[label] ?? 0;

  /// تسجيل بناء واحد؛ الإشعار مؤجّل حتى لا يحدث أثناء البناء.
  /// Records one build; notification is deferred out of build phase.
  void record(String label) {
    _counts[label] = (_counts[label] ?? 0) + 1;
    if (!_notifyScheduled) {
      _notifyScheduled = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _notifyScheduled = false;
        notifyListeners();
      });
    }
  }

  /// تصفير كل العدّادات.
  /// Resets every counter.
  void reset() {
    _counts.clear();
    notifyListeners();
  }
}

/// عدّاد إعادة بناء: لفّه حول أي ويدجت لعدّ مرات بنائها في تبويب
/// «إعادة البناء». اختياريًا يعرض شارة صغيرة بالعدد.
/// Rebuild counter: wrap any widget to count its builds in the
/// Rebuilds tab; optionally shows a small count badge.
///
/// ```dart
/// SukoonRebuildCounter(label: 'بطاقة المنتج', child: ProductCard())
/// ```
class SukoonRebuildCounter extends StatelessWidget {
  const SukoonRebuildCounter({
    super.key,
    required this.label,
    required this.child,
    this.showBadge = false,
    this.enabled = kDebugMode,
  });

  /// Name shown in the Rebuilds tab.
  final String label;

  /// Counted subtree.
  final Widget child;

  /// Overlay a small badge with the live count.
  final bool showBadge;

  /// Counting active (debug by default).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }
    SukoonRebuildRegistry.instance.record(label);
    if (!showBadge) {
      return child;
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        PositionedDirectional(
          top: -6,
          end: -6,
          child: ListenableBuilder(
            listenable: SukoonRebuildRegistry.instance,
            builder: (BuildContext context, Widget? _) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Text(
                  '${SukoonRebuildRegistry.instance.countFor(label)}',
                  style: TextStyle(
                    color: scheme.onTertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// رسّام رسم زمن الإطارات: أعمدة لكل إطار وخط ميزانية 16.7ms.
/// Frame-time graph painter: one bar per frame plus the 16.7ms
/// budget line. Reusable outside the overlay.
class SukoonFrameGraphPainter extends CustomPainter {
  const SukoonFrameGraphPainter({
    required this.samplesMs,
    required this.barColor,
    required this.jankColor,
    required this.budgetColor,
    this.maxMs = 50,
  });

  /// Frame durations in milliseconds, oldest first.
  final List<double> samplesMs;

  /// Color of in-budget bars.
  final Color barColor;

  /// Color of over-budget bars.
  final Color jankColor;

  /// Color of the budget line.
  final Color budgetColor;

  /// Vertical scale ceiling in milliseconds.
  final double maxMs;

  @override
  void paint(Canvas canvas, Size size) {
    if (samplesMs.isEmpty) {
      return;
    }
    final double barWidth = size.width / samplesMs.length;
    for (int i = 0; i < samplesMs.length; i++) {
      final double ms = samplesMs[i].clamp(0, maxMs);
      final double height = (ms / maxMs) * size.height;
      final Paint paint = Paint()
        ..color = samplesMs[i] > SukoonFrameStats.budgetMs
            ? jankColor
            : barColor;
      canvas.drawRect(
        Rect.fromLTWH(
          i * barWidth,
          size.height - height,
          math.max(1, barWidth - 1),
          height,
        ),
        paint,
      );
    }
    final double budgetY =
        size.height - (SukoonFrameStats.budgetMs / maxMs) * size.height;
    final Paint budgetPaint = Paint()
      ..color = budgetColor
      ..strokeWidth = 1.2;
    // Dashed budget line.
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, budgetY),
        Offset(math.min(x + 6, size.width), budgetY),
        budgetPaint,
      );
    }
  }

  @override
  bool shouldRepaint(SukoonFrameGraphPainter oldDelegate) =>
      oldDelegate.samplesMs != samplesMs ||
      oldDelegate.barColor != barColor ||
      oldDelegate.jankColor != jankColor ||
      oldDelegate.budgetColor != budgetColor ||
      oldDelegate.maxMs != maxMs;
}

// ---------------------------------------------------------------------------
// Overlay shell
// ---------------------------------------------------------------------------

/// تبويبات لوحة أدوات المطوّر.
/// Tabs of the DevTools panel.
enum SukoonDevToolsTab {
  /// الأداء.
  performance('Performance', 'الأداء'),

  /// إعادة البناء.
  rebuilds('Rebuilds', 'إعادة البناء'),

  /// تدقيق التصميم.
  audit('Audit', 'التدقيق'),

  /// الشبكة.
  network('Network', 'الشبكة'),

  /// الحالة.
  state('State', 'الحالة'),

  /// الجهاز.
  device('Device', 'الجهاز');

  const SukoonDevToolsTab(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// طبقة أدوات مطوّر سكون: لفّها حول تطبيقك، واضغط مطوّلًا على نقطة
/// البذرة في الركن — أو قُدها بـ [SukoonDevToolsController].
/// Sukoon DevTools overlay: wrap your app, long-press the seed dot in
/// the corner — or drive it with a [SukoonDevToolsController].
/// Debug-only by default ([enabled] defaults to [kDebugMode]), so it
/// disappears from release builds untouched.
///
/// ```dart
/// SukoonDevToolsOverlay(child: MyApp())
/// ```
class SukoonDevToolsOverlay extends StatefulWidget {
  const SukoonDevToolsOverlay({
    super.key,
    required this.child,
    this.controller,
    this.enabled = kDebugMode,
    this.initialTab = SukoonDevToolsTab.performance,
    this.networkEntries = const <SukoonNetworkLogEntry>[],
    this.stateEntries = const <String, Object?>{},
    this.auditEntries = const <SukoonAuditEntry>[],
    this.initialFrameSamples = const <Duration>[],
  });

  /// App under the overlay.
  final Widget child;

  /// External controller; one is created internally when omitted.
  final SukoonDevToolsController? controller;

  /// Master switch; false renders [child] untouched.
  final bool enabled;

  /// Tab shown when the panel first opens.
  final SukoonDevToolsTab initialTab;

  /// Static network entries merged with the controller's log.
  final List<SukoonNetworkLogEntry> networkEntries;

  /// Static state entries merged with the controller's values.
  final Map<String, Object?> stateEntries;

  /// Extra audit findings merged with the automatic theme audit.
  final List<SukoonAuditEntry> auditEntries;

  /// Seed frame samples (tests / demos); live timings append after.
  final List<Duration> initialFrameSamples;

  @override
  State<SukoonDevToolsOverlay> createState() => _SukoonDevToolsOverlayState();
}

class _SukoonDevToolsOverlayState extends State<SukoonDevToolsOverlay> {
  late SukoonDevToolsController _controller;
  bool _ownsController = false;
  late SukoonDevToolsTab _tab;
  final List<Duration> _frameSamples = <Duration>[];

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _frameSamples.addAll(widget.initialFrameSamples);
    _attachController(widget.controller);
    if (widget.enabled) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    }
  }

  void _attachController(SukoonDevToolsController? external) {
    _ownsController = external == null;
    _controller = external ?? SukoonDevToolsController();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(SukoonDevToolsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onControllerChanged);
      if (_ownsController) {
        _controller.dispose();
      }
      _attachController(widget.controller);
    }
  }

  @override
  void dispose() {
    if (widget.enabled) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final FrameTiming timing in timings) {
      _frameSamples.add(timing.totalSpan);
    }
    if (_frameSamples.length > 120) {
      _frameSamples.removeRange(0, _frameSamples.length - 120);
    }
    // Repaint only while the panel is open — collecting silently
    // otherwise avoids rebuild loops with the app under inspection.
    if (mounted && _controller.visible) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Size screen = MediaQuery.sizeOf(context);
    final double panelHeight = math.min(540, screen.height * 0.62);
    return Stack(
      children: <Widget>[
        widget.child,
        // Corner hotspot: long-press the seed dot to toggle.
        PositionedDirectional(
          end: SukoonSpacing.xs,
          bottom: SukoonSpacing.xs,
          child: Semantics(
            button: true,
            label: 'أدوات مطوّر سكون — اضغط مطوّلًا للتبديل',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: _controller.toggle,
              child: SizedBox(
                width: SukoonSpacing.touch,
                height: SukoonSpacing.touch,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                    ),
                    child: const SukoonSeedDot(size: 9),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_controller.visible)
          PositionedDirectional(
            start: SukoonSpacing.sm,
            end: SukoonSpacing.sm,
            bottom: SukoonSpacing.sm,
            child: Semantics(
              label: 'لوحة أدوات مطوّر سكون',
              child: Container(
                height: panelHeight,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: SukoonRadius.petal,
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.22),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _panelHeader(context),
                    _tabBar(context),
                    Expanded(child: _tabBody(context)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _panelHeader(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.md,
        SukoonSpacing.sm,
        SukoonSpacing.xs,
        0,
      ),
      child: Row(
        children: <Widget>[
          const SukoonSeedDot(size: 9),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: Text(
              'أدوات مطوّر سكون',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'إغلاق أدوات المطوّر',
            child: GestureDetector(
              onTap: _controller.hide,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(SukoonSpacing.xs),
                child: Icon(
                  Icons.close,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.xs,
        ),
        child: Row(
          children: <Widget>[
            for (final SukoonDevToolsTab tab in SukoonDevToolsTab.values)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: SukoonSpacing.xs,
                ),
                child: Semantics(
                  button: true,
                  selected: _tab == tab,
                  label: tab.arabicLabel,
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = tab),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: _tab == tab
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerLow,
                        borderRadius: SukoonRadius.petalSmall,
                        border: Border.all(
                          color: _tab == tab
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        tab.arabicLabel,
                        style: TextStyle(
                          color: _tab == tab
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                          fontSize: 13,
                          fontWeight: _tab == tab
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabBody(BuildContext context) {
    return switch (_tab) {
      SukoonDevToolsTab.performance => _PerformanceTab(samples: _frameSamples),
      SukoonDevToolsTab.rebuilds => const _RebuildsTab(),
      SukoonDevToolsTab.audit => _AuditTab(
        extraEntries: <SukoonAuditEntry>[
          ...widget.auditEntries,
          ..._controller.auditEntries,
        ],
      ),
      SukoonDevToolsTab.network => _NetworkTab(
        entries: <SukoonNetworkLogEntry>[
          ...widget.networkEntries,
          ..._controller.networkLog,
        ],
        onClear: _controller.clearNetwork,
      ),
      SukoonDevToolsTab.state => _StateTab(
        entries: <String, Object?>{
          ...widget.stateEntries,
          ..._controller.stateValues,
        },
      ),
      SukoonDevToolsTab.device => const _DeviceTab(),
    };
  }
}

// ---------------------------------------------------------------------------
// Panel tabs
// ---------------------------------------------------------------------------

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, this.accent});

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalSmall,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              value,
              style: TextStyle(
                color: accent ?? scheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerformanceTab extends StatelessWidget {
  const _PerformanceTab({required this.samples});

  final List<Duration> samples;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonFrameStats stats = SukoonFrameStats.fromDurations(samples);
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      children: <Widget>[
        Row(
          children: <Widget>[
            _StatTile(
              label: 'إطار/ثانية',
              value: stats.sampleCount == 0
                  ? '—'
                  : stats.fps.toStringAsFixed(0),
              accent: scheme.primary,
            ),
            const SizedBox(width: SukoonSpacing.xs),
            _StatTile(
              label: 'متوسط الإطار',
              value: '${stats.averageMs.toStringAsFixed(1)}ms',
            ),
            const SizedBox(width: SukoonSpacing.xs),
            _StatTile(
              label: 'p95',
              value: '${stats.p95Ms.toStringAsFixed(1)}ms',
            ),
            const SizedBox(width: SukoonSpacing.xs),
            _StatTile(
              label: 'إطارات متعثرة',
              value: '${stats.jankCount}',
              accent: stats.jankCount > 0 ? scheme.error : scheme.primary,
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        Semantics(
          label:
              'رسم زمن الإطارات: ${stats.sampleCount} إطارًا، '
              '${stats.jankCount} متعثرًا فوق 16.7 مللي ثانية',
          child: Container(
            height: 140,
            padding: const EdgeInsets.all(SukoonSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: SukoonRadius.petalSmall,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: samples.isEmpty
                ? Center(
                    child: Text(
                      'بانتظار إطارات… حرّك التطبيق قليلًا',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : CustomPaint(
                    painter: SukoonFrameGraphPainter(
                      samplesMs: <double>[
                        for (final Duration d in samples)
                          d.inMicroseconds / 1000,
                      ],
                      barColor: scheme.primary,
                      jankColor: scheme.error,
                      budgetColor: scheme.tertiary,
                    ),
                    child: const SizedBox.expand(),
                  ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        Text(
          'الخط المتقطع = ميزانية 16.7ms (60 إطارًا/ثانية) · '
          'الأسوأ ${stats.worstMs.toStringAsFixed(1)}ms · '
          'تعثّر شديد ${stats.severeJankCount}',
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }
}

class _RebuildsTab extends StatelessWidget {
  const _RebuildsTab();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: SukoonRebuildRegistry.instance,
      builder: (BuildContext context, Widget? _) {
        final Map<String, int> counts = SukoonRebuildRegistry.instance.counts;
        final List<MapEntry<String, int>> sorted = counts.entries.toList()
          ..sort(
            (MapEntry<String, int> a, MapEntry<String, int> b) =>
                b.value.compareTo(a.value),
          );
        return ListView(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'لفّ أي ويدجت بـ SukoonRebuildCounter لعدّ بنائها',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'تصفير عدّادات إعادة البناء',
                  child: GestureDetector(
                    onTap: SukoonRebuildRegistry.instance.reset,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(SukoonSpacing.xs),
                      child: Text(
                        'تصفير',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            if (sorted.isEmpty)
              Text(
                'لا عدّادات بعد',
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              for (final MapEntry<String, int> entry in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: SukoonRadius.petalSmall,
                    ),
                    child: Row(
                      children: <Widget>[
                        const SukoonSeedDot(size: 7),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: Text(
                            entry.key,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value} بناء',
                          style: TextStyle(
                            color: entry.value > 60
                                ? scheme.error
                                : scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _AuditTab extends StatelessWidget {
  const _AuditTab({required this.extraEntries});

  final List<SukoonAuditEntry> extraEntries;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final List<SukoonAuditEntry> findings = <SukoonAuditEntry>[
      ...SukoonDesignAudit.auditTheme(scheme, textScale: textScale),
      ...extraEntries,
    ];
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      children: <Widget>[
        if (findings.isEmpty)
          Container(
            padding: const EdgeInsets.all(SukoonSpacing.md),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: SukoonRadius.petal,
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.check_circle, color: scheme.onPrimaryContainer),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Text(
                    'التصميم سليم: التباين يجتاز WCAG AA ولا تنبيهات',
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final SukoonAuditEntry entry in findings)
            Padding(
              padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
              child: Container(
                padding: const EdgeInsets.all(SukoonSpacing.md),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: SukoonRadius.petalSmall,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      switch (entry.severity) {
                        SukoonAuditSeverity.error => Icons.error,
                        SukoonAuditSeverity.warning => Icons.warning_amber,
                        SukoonAuditSeverity.info => Icons.info_outline,
                      },
                      size: 20,
                      color: switch (entry.severity) {
                        SukoonAuditSeverity.error => scheme.error,
                        SukoonAuditSeverity.warning => scheme.tertiary,
                        SukoonAuditSeverity.info => scheme.primary,
                      },
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${entry.title} · ${entry.category}',
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            entry.detail,
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _NetworkTab extends StatelessWidget {
  const _NetworkTab({required this.entries, required this.onClear});

  final List<SukoonNetworkLogEntry> entries;
  final VoidCallback onClear;

  Color _statusColor(BuildContext context, SukoonNetworkLogEntry entry) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (entry.isError) {
      return scheme.error;
    }
    if (entry.isSuccess) {
      return scheme.primary;
    }
    if (entry.statusCode != null) {
      return scheme.tertiary;
    }
    return scheme.onSurfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<SukoonNetworkLogEntry> reversed = entries.reversed.toList();
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${entries.length} طلبًا مسجلًا',
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 12.5,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: 'مسح سجل الشبكة',
              child: GestureDetector(
                onTap: onClear,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(SukoonSpacing.xs),
                  child: Text(
                    'مسح',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        if (reversed.isEmpty)
          Text(
            'لا طلبات بعد — سجّل عبر controller.logNetwork',
            style: TextStyle(color: scheme.onSurfaceVariant),
          )
        else
          for (final SukoonNetworkLogEntry entry in reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                  vertical: SukoonSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: SukoonRadius.petalSmall,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.xs,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        entry.method,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            entry.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            entry.error ?? entry.statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          entry.statusCode?.toString() ?? '…',
                          style: TextStyle(
                            color: _statusColor(context, entry),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${entry.duration.inMilliseconds}ms'
                          '${entry.isSlow ? ' · بطيء' : ''}',
                          style: TextStyle(
                            color: entry.isSlow
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _StateTab extends StatelessWidget {
  const _StateTab({required this.entries});

  final Map<String, Object?> entries;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        child: Text(
          'لا حالة منشورة — استخدم controller.setStateValue',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      children: <Widget>[
        for (final MapEntry<String, Object?> entry in entries.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SukoonSpacing.md,
                vertical: SukoonSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: SukoonRadius.petalSmall,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: Text(
                      entry.key,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${entry.value}',
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          entry.value.runtimeType.toString(),
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DeviceTab extends StatelessWidget {
  const _DeviceTab();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final MediaQueryData media = MediaQuery.of(context);
    final List<(String, String)> rows = <(String, String)>[
      (
        'حجم الشاشة',
        '${media.size.width.round()}×${media.size.height.round()}dp',
      ),
      ('كثافة البكسل', media.devicePixelRatio.toStringAsFixed(2)),
      ('الاتجاه', media.orientation == Orientation.portrait ? 'عمودي' : 'أفقي'),
      (
        'السطوع',
        media.platformBrightness == Brightness.dark ? 'ليلي' : 'نهاري',
      ),
      (
        'مقياس النص',
        '×${(media.textScaler.scale(14) / 14).toStringAsFixed(2)}',
      ),
      ('تقليل الحركة', media.disableAnimations ? 'مفعّل' : 'غير مفعّل'),
      (
        'الهوامش الآمنة',
        'أعلى ${media.padding.top.round()} · أسفل ${media.padding.bottom.round()}',
      ),
      ('المنصة', defaultTargetPlatform.name),
      (
        'اتجاه النص',
        Directionality.of(context) == TextDirection.rtl ? 'RTL' : 'LTR',
      ),
      ('وضع التطوير', kDebugMode ? 'debug' : 'release'),
    ];
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: SukoonRadius.petal,
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < rows.length; i++) ...<Widget>[
                Row(
                  children: <Widget>[
                    const SukoonSeedDot(size: 6),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Text(
                        rows[i].$1,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Text(
                      rows[i].$2,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (i < rows.length - 1)
                  const SizedBox(height: SukoonSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
