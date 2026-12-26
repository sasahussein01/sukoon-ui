// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محرّك المزامنة وعدم الاتصال في سكون (v11) — مكتبة قابلة لإعادة
// الاستخدام: نماذج عناصر مزامنة ومتحكّم قائمة، مدير قائمة مزامنة،
// لوحة حلّ تعارضات حقلًا بحقل مع منطق دمج نقي، مدير تخزين، بطاقة
// نسخ احتياطي، وحبّة حالة مزامنة للجزيرة. البيانات من نماذج
// وكولباكس — لا شاشات تجريبية مدمجة.
// Sukoon Offline & Sync Engine UI (v11): reusable library APIs —
// sync item models + queue controller, a queue manager, field-level
// conflict resolution with pure merge logic, a storage manager, a
// backup card, and an island sync pill. Data flows through models
// and callbacks; nothing here is a demo screen.
//
// ```dart
// final controller = SukoonSyncQueueController(items: [...]);
// SukoonSyncQueueManager(controller: controller,
//     onResolveConflict: (item) => showConflict(item))
// ```

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../progress_indicator.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// حالة عنصر مزامنة واحد.
enum SukoonSyncItemStatus {
  /// في الانتظار.
  queued,

  /// يُزامَن الآن.
  syncing,

  /// اكتمل.
  done,

  /// فشل — يمكن إعادة المحاولة.
  failed,

  /// تعارض مع نسخة الخادم — يحتاج حلًّا.
  conflict,
}

/// تسميات وأيقونات حالات المزامنة.
extension SukoonSyncItemStatusInfo on SukoonSyncItemStatus {
  /// Arabic label.
  String get labelAr => switch (this) {
    SukoonSyncItemStatus.queued => 'في الانتظار',
    SukoonSyncItemStatus.syncing => 'جارٍ المزامنة',
    SukoonSyncItemStatus.done => 'تمّت المزامنة',
    SukoonSyncItemStatus.failed => 'فشلت المزامنة',
    SukoonSyncItemStatus.conflict => 'تعارض',
  };

  /// Icon for the status.
  IconData get icon => switch (this) {
    SukoonSyncItemStatus.queued => Icons.schedule_rounded,
    SukoonSyncItemStatus.syncing => Icons.sync_rounded,
    SukoonSyncItemStatus.done => Icons.cloud_done_rounded,
    SukoonSyncItemStatus.failed => Icons.cloud_off_rounded,
    SukoonSyncItemStatus.conflict => Icons.merge_type_rounded,
  };
}

/// نوع المحتوى المُزامَن.
enum SukoonSyncKind { document, image, video, audio, note, backup, other }

/// تسميات وأيقونات أنواع المحتوى.
extension SukoonSyncKindInfo on SukoonSyncKind {
  /// Arabic label.
  String get labelAr => switch (this) {
    SukoonSyncKind.document => 'مستند',
    SukoonSyncKind.image => 'صورة',
    SukoonSyncKind.video => 'فيديو',
    SukoonSyncKind.audio => 'صوت',
    SukoonSyncKind.note => 'ملاحظة',
    SukoonSyncKind.backup => 'نسخة احتياطية',
    SukoonSyncKind.other => 'ملف',
  };

  /// Icon for the kind.
  IconData get icon => switch (this) {
    SukoonSyncKind.document => Icons.description_rounded,
    SukoonSyncKind.image => Icons.image_rounded,
    SukoonSyncKind.video => Icons.movie_rounded,
    SukoonSyncKind.audio => Icons.audiotrack_rounded,
    SukoonSyncKind.note => Icons.sticky_note_2_rounded,
    SukoonSyncKind.backup => Icons.backup_rounded,
    SukoonSyncKind.other => Icons.folder_rounded,
  };
}

/// عنصر مزامنة واحد — نموذج ثابت غير قابل للتعديل مع انتقالات حالة
/// صريحة ([retry]، [markSyncing]، [markDone]، [markFailed]،
/// [markConflict]).
/// One sync item: immutable model with explicit status transitions.
class SukoonSyncItem {
  const SukoonSyncItem({
    required this.id,
    required this.title,
    this.kind = SukoonSyncKind.other,
    this.status = SukoonSyncItemStatus.queued,
    this.progress = 0,
    required this.updatedAt,
    this.sizeBytes,
    this.errorMessage,
  }) : assert(progress >= 0 && progress <= 1, 'progress بين 0 و1');

  final String id;
  final String title;
  final SukoonSyncKind kind;
  final SukoonSyncItemStatus status;

  /// 0..1 upload/download progress.
  final double progress;

  /// Last change time (shown as Arabic relative time).
  final DateTime updatedAt;

  /// Payload size, if known.
  final int? sizeBytes;

  /// Failure reason when [status] is failed.
  final String? errorMessage;

  bool get isActive =>
      status == SukoonSyncItemStatus.queued ||
      status == SukoonSyncItemStatus.syncing;
  bool get isTerminal => status == SukoonSyncItemStatus.done;
  bool get needsAttention =>
      status == SukoonSyncItemStatus.failed ||
      status == SukoonSyncItemStatus.conflict;

  SukoonSyncItem copyWith({
    String? title,
    SukoonSyncKind? kind,
    SukoonSyncItemStatus? status,
    double? progress,
    DateTime? updatedAt,
    int? sizeBytes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SukoonSyncItem(
      id: id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      updatedAt: updatedAt ?? this.updatedAt,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  /// إعادة المحاولة: عودة للانتظار من الصفر ومسح الخطأ.
  SukoonSyncItem retry({DateTime? now}) => copyWith(
    status: SukoonSyncItemStatus.queued,
    progress: 0,
    clearError: true,
    updatedAt: now ?? DateTime.now(),
  );

  /// بدء المزامنة فعليًا.
  SukoonSyncItem markSyncing({double? progress, DateTime? now}) => copyWith(
    status: SukoonSyncItemStatus.syncing,
    progress: progress ?? this.progress,
    clearError: true,
    updatedAt: now ?? DateTime.now(),
  );

  /// تحديث التقدّم؛ بلوغ 1 يعني الاكتمال.
  SukoonSyncItem withProgress(double value, {DateTime? now}) {
    final double clamped = value.clamp(0.0, 1.0);
    return copyWith(
      status: clamped >= 1
          ? SukoonSyncItemStatus.done
          : SukoonSyncItemStatus.syncing,
      progress: clamped,
      clearError: true,
      updatedAt: now ?? DateTime.now(),
    );
  }

  /// اكتمال المزامنة.
  SukoonSyncItem markDone({DateTime? now}) => copyWith(
    status: SukoonSyncItemStatus.done,
    progress: 1,
    clearError: true,
    updatedAt: now ?? DateTime.now(),
  );

  /// فشل مع سبب يُعرض للمستخدم.
  SukoonSyncItem markFailed(String message, {DateTime? now}) => copyWith(
    status: SukoonSyncItemStatus.failed,
    errorMessage: message,
    updatedAt: now ?? DateTime.now(),
  );

  /// تعارض مع نسخة أخرى.
  SukoonSyncItem markConflict({DateTime? now}) => copyWith(
    status: SukoonSyncItemStatus.conflict,
    updatedAt: now ?? DateTime.now(),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonSyncItem &&
      other.id == id &&
      other.title == title &&
      other.kind == kind &&
      other.status == status &&
      other.progress == progress &&
      other.updatedAt == updatedAt &&
      other.sizeBytes == sizeBytes &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    kind,
    status,
    progress,
    updatedAt,
    sizeBytes,
    errorMessage,
  );

  @override
  String toString() => 'SukoonSyncItem($id, ${status.name}, $progress)';
}

/// تنسيقات نقية للمزامنة والتخزين — قابلة للاختبار مباشرة.
/// Pure formatting helpers for sync/storage UI.
abstract final class SukoonSyncFormat {
  /// حجم بالبايت بصيغة عربية مقروءة: `٥٠٠ بايت`، `١٫٥ ميجابايت`…
  /// الأرقام لاتينية افتراضيًا لتناسب واجهات التخزين.
  /// Human-readable byte size with Arabic units.
  static String bytes(int value, {bool arabicUnits = true}) {
    if (value < 0) {
      return bytes(0, arabicUnits: arabicUnits);
    }
    const List<String> arUnits = <String>[
      'بايت',
      'كيلوبايت',
      'ميجابايت',
      'جيجابايت',
      'تيرابايت',
    ];
    const List<String> enUnits = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    double size = value.toDouble();
    int unit = 0;
    while (size >= 1024 && unit < arUnits.length - 1) {
      size /= 1024;
      unit++;
    }
    final String number = unit == 0
        ? size.toInt().toString()
        : size.toStringAsFixed(size >= 100 ? 0 : 1);
    return '$number ${arabicUnits ? arUnits[unit] : enUnits[unit]}';
  }

  /// وقت نسبي بالعربية: «الآن»، «قبل ٥ دقائق» (أرقام لاتينية)،
  /// «قبل ساعتين»، «أمس»، «قبل ٣ أيام»…
  /// Arabic relative time. Pass [now] in tests for determinism.
  static String relativeTimeArabic(DateTime time, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final Duration diff = reference.difference(time);
    if (diff.isNegative || diff.inSeconds < 45) {
      return 'الآن';
    }
    if (diff.inMinutes < 60) {
      final int m = math.max(1, diff.inMinutes);
      return m == 1
          ? 'قبل دقيقة'
          : m == 2
          ? 'قبل دقيقتين'
          : 'قبل $m دقائق';
    }
    if (diff.inHours < 24) {
      final int h = diff.inHours;
      return h == 1
          ? 'قبل ساعة'
          : h == 2
          ? 'قبل ساعتين'
          : 'قبل $h ساعات';
    }
    if (diff.inDays == 1) {
      return 'أمس';
    }
    if (diff.inDays < 30) {
      return 'قبل ${diff.inDays} يوم';
    }
    if (diff.inDays < 365) {
      final int months = diff.inDays ~/ 30;
      return months == 1 ? 'قبل شهر' : 'قبل $months أشهر';
    }
    final int years = diff.inDays ~/ 365;
    return years == 1 ? 'قبل سنة' : 'قبل $years سنوات';
  }

  /// نسبة مئوية عربية: `٧٥٪` بأرقام لاتينية `75٪`.
  static String percent(double value) =>
      '${(value.clamp(0.0, 1.0) * 100).round()}٪';
}

// ---------------------------------------------------------------------------
// Queue controller
// ---------------------------------------------------------------------------

/// متحكّم قائمة المزامنة: يملك العناصر وحالة الإيقاف المؤقت،
/// ويُخطر المستمعين عند كل انتقال. اربطه بمحرّك المزامنة الحقيقي
/// في تطبيقك (تقدّم، فشل، تعارض) واعرضه بـ [SukoonSyncQueueManager].
/// Sync queue controller: owns items + paused state, notifies on
/// every transition. Wire it to your real sync engine and render it
/// with [SukoonSyncQueueManager].
///
/// ```dart
/// final queue = SukoonSyncQueueController(items: pending);
/// queue.setProgress('doc-1', 0.6);
/// queue.fail('img-2', 'انقطع الاتصال');
/// queue.retry('img-2');
/// ```
class SukoonSyncQueueController extends ChangeNotifier {
  SukoonSyncQueueController({List<SukoonSyncItem> items = const []})
    : _items = List<SukoonSyncItem>.of(items);

  List<SukoonSyncItem> _items;
  bool _paused = false;

  /// Current items (unmodifiable view).
  List<SukoonSyncItem> get items => List<SukoonSyncItem>.unmodifiable(_items);

  /// Whether the whole queue is paused.
  bool get paused => _paused;

  int get totalCount => _items.length;
  int get doneCount => _items.where((SukoonSyncItem i) => i.isTerminal).length;
  int get activeCount => _items.where((SukoonSyncItem i) => i.isActive).length;
  int get attentionCount =>
      _items.where((SukoonSyncItem i) => i.needsAttention).length;

  /// Overall 0..1 progress across all items.
  double get overallProgress {
    if (_items.isEmpty) {
      return 1;
    }
    double sum = 0;
    for (final SukoonSyncItem item in _items) {
      sum += item.isTerminal ? 1 : item.progress;
    }
    return (sum / _items.length).clamp(0.0, 1.0);
  }

  /// Aggregate status for pills/island: conflict > failed > syncing
  /// > queued > done.
  SukoonSyncItemStatus get aggregateStatus {
    if (_items.any(
      (SukoonSyncItem i) => i.status == SukoonSyncItemStatus.conflict,
    )) {
      return SukoonSyncItemStatus.conflict;
    }
    if (_items.any(
      (SukoonSyncItem i) => i.status == SukoonSyncItemStatus.failed,
    )) {
      return SukoonSyncItemStatus.failed;
    }
    if (_items.any(
      (SukoonSyncItem i) => i.status == SukoonSyncItemStatus.syncing,
    )) {
      return SukoonSyncItemStatus.syncing;
    }
    if (_items.any(
      (SukoonSyncItem i) => i.status == SukoonSyncItemStatus.queued,
    )) {
      return SukoonSyncItemStatus.queued;
    }
    return SukoonSyncItemStatus.done;
  }

  SukoonSyncItem? byId(String id) {
    for (final SukoonSyncItem item in _items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  void _replace(SukoonSyncItem updated) {
    final int index = _items.indexWhere(
      (SukoonSyncItem i) => i.id == updated.id,
    );
    if (index < 0) {
      return;
    }
    _items[index] = updated;
    notifyListeners();
  }

  /// Adds (or replaces, by id) an item.
  void add(SukoonSyncItem item) {
    final int index = _items.indexWhere((SukoonSyncItem i) => i.id == item.id);
    if (index >= 0) {
      _items[index] = item;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  /// Replaces the whole list (e.g. after loading from disk).
  void setItems(List<SukoonSyncItem> items) {
    _items = List<SukoonSyncItem>.of(items);
    notifyListeners();
  }

  /// Failed/conflict item back to queued.
  void retry(String id) {
    final SukoonSyncItem? item = byId(id);
    if (item != null) {
      _replace(item.retry());
    }
  }

  /// Removes an item from the queue (cancel).
  void cancel(String id) {
    _items.removeWhere((SukoonSyncItem i) => i.id == id);
    notifyListeners();
  }

  /// Engine reports progress; 1 completes the item.
  void setProgress(String id, double progress) {
    final SukoonSyncItem? item = byId(id);
    if (item != null) {
      _replace(item.withProgress(progress));
    }
  }

  void complete(String id) {
    final SukoonSyncItem? item = byId(id);
    if (item != null) {
      _replace(item.markDone());
    }
  }

  void fail(String id, String message) {
    final SukoonSyncItem? item = byId(id);
    if (item != null) {
      _replace(item.markFailed(message));
    }
  }

  void conflict(String id) {
    final SukoonSyncItem? item = byId(id);
    if (item != null) {
      _replace(item.markConflict());
    }
  }

  /// After a conflict is resolved: back to queued for re-upload.
  void resolveConflict(String id) => retry(id);

  void pauseAll() {
    if (!_paused) {
      _paused = true;
      notifyListeners();
    }
  }

  void resumeAll() {
    if (_paused) {
      _paused = false;
      notifyListeners();
    }
  }

  /// Removes completed items.
  void clearDone() {
    _items.removeWhere((SukoonSyncItem i) => i.isTerminal);
    notifyListeners();
  }
}

// ---------------------------------------------------------------------------
// Queue manager widget
// ---------------------------------------------------------------------------

/// مدير قائمة المزامنة: ترويسة تقدّم شامل مع إيقاف/استئناف الكل،
/// وقائمة عناصر بإجراءات (إعادة محاولة، إلغاء، حلّ تعارض)، وحالة
/// فارغة هادئة. يعمل بمتحكّم [SukoonSyncQueueController] أو بقائمة
/// متحكَّم بها وكولباكس.
/// Sync queue manager: overall-progress header with pause/resume-all,
/// item rows with retry/cancel/resolve actions, calm empty state.
/// Drive it with a [SukoonSyncQueueController] or a controlled
/// [items] list + callbacks.
///
/// ```dart
/// SukoonSyncQueueManager(
///   controller: queue,
///   onResolveConflict: (item) => openConflictSheet(item),
/// )
/// ```
class SukoonSyncQueueManager extends StatelessWidget {
  const SukoonSyncQueueManager({
    super.key,
    this.controller,
    this.items,
    this.paused = false,
    this.onRetry,
    this.onCancel,
    this.onResolveConflict,
    this.onPauseAll,
    this.onResumeAll,
    this.onClearDone,
    this.title = 'المزامنة',
    this.shrinkWrap = true,
  }) : assert(controller != null || items != null, 'مرّر controller أو items');

  /// Queue controller (preferred). When set, actions mutate it and
  /// callbacks still fire for engine wiring.
  final SukoonSyncQueueController? controller;

  /// Controlled items (used when [controller] is null).
  final List<SukoonSyncItem>? items;

  /// Controlled paused state (ignored with [controller]).
  final bool paused;

  final ValueChanged<SukoonSyncItem>? onRetry;
  final ValueChanged<SukoonSyncItem>? onCancel;
  final ValueChanged<SukoonSyncItem>? onResolveConflict;
  final VoidCallback? onPauseAll;
  final VoidCallback? onResumeAll;
  final VoidCallback? onClearDone;

  final String title;

  /// ListView shrink-wrap; set false inside a fixed-height parent.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return ListenableBuilder(
        listenable: controller!,
        builder: (BuildContext context, Widget? child) => _buildContent(
          context,
          controller!.items,
          controller!.paused,
          controller!.overallProgress,
        ),
      );
    }
    final List<SukoonSyncItem> list = items!;
    double overall = 1;
    if (list.isNotEmpty) {
      double sum = 0;
      for (final SukoonSyncItem item in list) {
        sum += item.isTerminal ? 1 : item.progress;
      }
      overall = (sum / list.length).clamp(0.0, 1.0);
    }
    return _buildContent(context, list, paused, overall);
  }

  Widget _buildContent(
    BuildContext context,
    List<SukoonSyncItem> list,
    bool isPaused,
    double overall,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int done = list.where((SukoonSyncItem i) => i.isTerminal).length;
    final int attention = list
        .where((SukoonSyncItem i) => i.needsAttention)
        .length;

    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.cloud_sync_rounded, size: 21, color: scheme.primary),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (list.isNotEmpty)
                _SyncHeaderButton(
                  icon: isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  label: isPaused ? 'استئناف الكل' : 'إيقاف الكل',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    if (isPaused) {
                      controller?.resumeAll();
                      onResumeAll?.call();
                    } else {
                      controller?.pauseAll();
                      onPauseAll?.call();
                    }
                  },
                ),
              if (done > 0) ...<Widget>[
                const SizedBox(width: SukoonSpacing.xs),
                _SyncHeaderButton(
                  icon: Icons.done_all_rounded,
                  label: 'مسح المكتمل',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller?.clearDone();
                    onClearDone?.call();
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (list.isEmpty)
            _SyncEmptyState()
          else ...<Widget>[
            // Overall progress header.
            Semantics(
              label:
                  'تقدّم المزامنة الكلي ${SukoonSyncFormat.percent(overall)}، '
                  '$done من ${list.length} مكتمل'
                  '${attention > 0 ? '، $attention يحتاج انتباهًا' : ''}'
                  '${isPaused ? '، متوقف مؤقتًا' : ''}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    child: LinearProgressIndicator(
                      value: overall,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        attention > 0 ? scheme.tertiary : scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      SukoonSeedDot(size: 6, color: scheme.tertiary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isPaused
                              ? 'متوقف مؤقتًا — $done من ${list.length} مكتمل'
                              : '$done من ${list.length} مكتمل'
                                    '${attention > 0 ? ' · $attention يحتاج انتباهًا' : ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        SukoonSyncFormat.percent(overall),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            ListView.separated(
              shrinkWrap: shrinkWrap,
              physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
              itemCount: list.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: SukoonSpacing.xs),
              itemBuilder: (BuildContext context, int index) {
                final SukoonSyncItem item = list[index];
                return _SyncItemRow(
                  item: item,
                  paused: isPaused,
                  onRetry: () {
                    controller?.retry(item.id);
                    onRetry?.call(item);
                  },
                  onCancel: () {
                    controller?.cancel(item.id);
                    onCancel?.call(item);
                  },
                  onResolveConflict: () => onResolveConflict?.call(item),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SyncEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      label: 'لا عناصر في قائمة المزامنة — كل شيء محدّث',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_done_rounded,
                size: 30,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Text(
              'كل شيء محدّث',
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'لا عناصر بانتظار المزامنة الآن.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncHeaderButton extends StatelessWidget {
  const _SyncHeaderButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 15, color: scheme.onSurface),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _statusColor(ColorScheme scheme, SukoonSyncItemStatus status) =>
    switch (status) {
      SukoonSyncItemStatus.queued => scheme.onSurfaceVariant,
      SukoonSyncItemStatus.syncing => scheme.primary,
      SukoonSyncItemStatus.done => scheme.primary,
      SukoonSyncItemStatus.failed => scheme.error,
      SukoonSyncItemStatus.conflict => scheme.tertiary,
    };

class _SyncItemRow extends StatelessWidget {
  const _SyncItemRow({
    required this.item,
    required this.paused,
    required this.onRetry,
    required this.onCancel,
    required this.onResolveConflict,
  });

  final SukoonSyncItem item;
  final bool paused;
  final VoidCallback onRetry;
  final VoidCallback onCancel;
  final VoidCallback onResolveConflict;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color statusColor = _statusColor(scheme, item.status);
    final String subtitle = <String>[
      item.kind.labelAr,
      if (item.sizeBytes != null) SukoonSyncFormat.bytes(item.sizeBytes!),
      SukoonSyncFormat.relativeTimeArabic(item.updatedAt),
    ].join(' · ');

    return Semantics(
      container: true,
      label:
          '${item.title}، ${item.status.labelAr}'
          '${item.status == SukoonSyncItemStatus.syncing ? ' ${SukoonSyncFormat.percent(item.progress)}' : ''}',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: SukoonRadius.petalSmall.resolve(
            Directionality.of(context),
          ),
          border: Border.all(
            color: item.needsAttention
                ? statusColor.withValues(alpha: 0.55)
                : scheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: SukoonRadius.petalSmall.resolve(
                      Directionality.of(context),
                    ),
                  ),
                  child: Icon(
                    item.kind.icon,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SukoonSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(item.status.icon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        paused && item.isActive ? 'متوقف' : item.status.labelAr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.status == SukoonSyncItemStatus.syncing) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      child: LinearProgressIndicator(
                        value: item.progress,
                        minHeight: 6,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  Text(
                    SukoonSyncFormat.percent(item.progress),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
            if (item.status == SukoonSyncItemStatus.failed &&
                item.errorMessage != null) ...<Widget>[
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.error_outline_rounded,
                    size: 15,
                    color: scheme.error,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      item.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (item.needsAttention || item.isActive) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: SukoonSpacing.xs,
                runSpacing: SukoonSpacing.xs,
                children: <Widget>[
                  if (item.status == SukoonSyncItemStatus.failed)
                    _SyncRowAction(
                      icon: Icons.refresh_rounded,
                      label: 'إعادة المحاولة',
                      primary: true,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onRetry();
                      },
                    ),
                  if (item.status == SukoonSyncItemStatus.conflict)
                    _SyncRowAction(
                      icon: Icons.merge_rounded,
                      label: 'حلّ التعارض',
                      primary: true,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onResolveConflict();
                      },
                    ),
                  if (item.isActive || item.needsAttention)
                    _SyncRowAction(
                      icon: Icons.close_rounded,
                      label: 'إلغاء',
                      primary: false,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onCancel();
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SyncRowAction extends StatelessWidget {
  const _SyncRowAction({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: primary ? scheme.primary : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: primary ? null : Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 15,
                color: primary ? scheme.onPrimary : scheme.onSurface,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: primary ? scheme.onPrimary : scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conflict resolution (pure merge + sheet)
// ---------------------------------------------------------------------------

/// أي نسخة تُختار لحقل متعارض.
enum SukoonConflictChoice {
  /// نسختي (هذا الجهاز).
  mine,

  /// نسختهم (الخادم / جهاز آخر).
  theirs,
}

/// حقل واحد متعارض بقيمتيه.
/// One conflicting field with both values.
class SukoonConflictField {
  const SukoonConflictField({
    required this.key,
    required this.label,
    required this.mineValue,
    required this.theirsValue,
    this.mineUpdatedAt,
    this.theirsUpdatedAt,
  });

  /// Stable field key, e.g. `title`.
  final String key;

  /// Arabic field label.
  final String label;

  final String mineValue;
  final String theirsValue;
  final DateTime? mineUpdatedAt;
  final DateTime? theirsUpdatedAt;

  /// True when both sides already agree (no real conflict).
  bool get isIdentical => mineValue == theirsValue;

  /// Newer side, when both timestamps are known; else null.
  SukoonConflictChoice? get newerSide {
    if (mineUpdatedAt == null || theirsUpdatedAt == null) {
      return null;
    }
    return mineUpdatedAt!.isAfter(theirsUpdatedAt!)
        ? SukoonConflictChoice.mine
        : SukoonConflictChoice.theirs;
  }
}

/// نتيجة حلّ تعارض: القيم المدمجة والاختيارات لكل حقل.
/// Resolved conflict: merged [values] + per-field [choices].
class SukoonConflictResolution {
  const SukoonConflictResolution({
    required this.values,
    required this.choices,
    this.itemId,
  });

  /// field key → chosen value.
  final Map<String, String> values;

  /// field key → chosen side.
  final Map<String, SukoonConflictChoice> choices;

  /// Sync item this resolution belongs to, if known.
  final String? itemId;
}

/// منطق دمج التعارضات النقي — قابل للاختبار دون واجهة.
/// Pure conflict-merge logic.
///
/// ```dart
/// final values = SukoonConflictMerger.merge(fields, {
///   'title': SukoonConflictChoice.mine,
/// });
/// ```
abstract final class SukoonConflictMerger {
  /// Merges [fields] using per-field [choices]; fields without an
  /// explicit choice use [defaultChoice].
  static Map<String, String> merge(
    List<SukoonConflictField> fields,
    Map<String, SukoonConflictChoice> choices, {
    SukoonConflictChoice defaultChoice = SukoonConflictChoice.mine,
  }) {
    return <String, String>{
      for (final SukoonConflictField field in fields)
        field.key:
            (choices[field.key] ?? defaultChoice) == SukoonConflictChoice.mine
            ? field.mineValue
            : field.theirsValue,
    };
  }

  /// Suggested choices: identical fields keep mine; otherwise the
  /// newer side wins when timestamps exist, else [fallback].
  static Map<String, SukoonConflictChoice> suggestChoices(
    List<SukoonConflictField> fields, {
    SukoonConflictChoice fallback = SukoonConflictChoice.mine,
  }) {
    return <String, SukoonConflictChoice>{
      for (final SukoonConflictField field in fields)
        field.key: field.isIdentical
            ? SukoonConflictChoice.mine
            : (field.newerSide ?? fallback),
    };
  }

  /// Full resolution object from fields + choices.
  static SukoonConflictResolution resolve(
    List<SukoonConflictField> fields,
    Map<String, SukoonConflictChoice> choices, {
    SukoonConflictChoice defaultChoice = SukoonConflictChoice.mine,
    String? itemId,
  }) {
    final Map<String, SukoonConflictChoice> complete =
        <String, SukoonConflictChoice>{
          for (final SukoonConflictField field in fields)
            field.key: choices[field.key] ?? defaultChoice,
        };
    return SukoonConflictResolution(
      values: merge(fields, complete),
      choices: Map<String, SukoonConflictChoice>.unmodifiable(complete),
      itemId: itemId,
    );
  }
}

/// لوحة حلّ التعارض: بطاقتا «نسختي / نسختهم»، اختيار لكل حقل،
/// أزرار اختيار الكل، وزر دمج يُرجع [SukoonConflictResolution].
/// Conflict sheet: mine-vs-theirs cards, per-field pick, pick-all
/// shortcuts, merge button returning a [SukoonConflictResolution].
///
/// ```dart
/// SukoonConflictSheet(
///   title: 'تعارض في «خطة الأسبوع»',
///   fields: fields,
///   onResolved: (resolution) => applyMerge(resolution.values),
/// )
/// ```
class SukoonConflictSheet extends StatefulWidget {
  const SukoonConflictSheet({
    super.key,
    required this.fields,
    required this.onResolved,
    this.title = 'حلّ التعارض',
    this.itemId,
    this.mineLabel = 'نسختي',
    this.theirsLabel = 'نسختهم',
    this.mineDeviceLabel,
    this.theirsDeviceLabel,
  });

  final List<SukoonConflictField> fields;
  final ValueChanged<SukoonConflictResolution> onResolved;
  final String title;
  final String? itemId;
  final String mineLabel;
  final String theirsLabel;

  /// e.g. `هذا الجهاز · قبل ٥ دقائق`.
  final String? mineDeviceLabel;

  /// e.g. `الخادم · قبل ساعة`.
  final String? theirsDeviceLabel;

  @override
  State<SukoonConflictSheet> createState() => _SukoonConflictSheetState();
}

class _SukoonConflictSheetState extends State<SukoonConflictSheet> {
  late Map<String, SukoonConflictChoice> _choices =
      SukoonConflictMerger.suggestChoices(widget.fields);

  @override
  void didUpdateWidget(SukoonConflictSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fields != widget.fields) {
      _choices = SukoonConflictMerger.suggestChoices(widget.fields);
    }
  }

  void _pickAll(SukoonConflictChoice choice) {
    HapticFeedback.selectionClick();
    setState(() {
      _choices = <String, SukoonConflictChoice>{
        for (final SukoonConflictField field in widget.fields)
          field.key: choice,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int differing = widget.fields
        .where((SukoonConflictField f) => !f.isIdentical)
        .length;

    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: SukoonRadius.petalLarge.resolve(
          Directionality.of(context),
        ),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  borderRadius: SukoonRadius.petalSmall.resolve(
                    Directionality.of(context),
                  ),
                ),
                child: Icon(
                  Icons.merge_type_rounded,
                  size: 21,
                  color: scheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      differing == 0
                          ? 'لا فروق فعلية بين النسختين.'
                          : '$differing حقل مختلف — اختر ما يبقى من كل حقل.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: _ConflictSideHeader(
                  label: widget.mineLabel,
                  deviceLabel: widget.mineDeviceLabel,
                  icon: Icons.phone_iphone_rounded,
                  highlighted: true,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: _ConflictSideHeader(
                  label: widget.theirsLabel,
                  deviceLabel: widget.theirsDeviceLabel,
                  icon: Icons.cloud_upload_rounded,
                  highlighted: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: _SyncHeaderButton(
                  icon: Icons.done_all_rounded,
                  label: 'الكل: ${widget.mineLabel}',
                  onTap: () => _pickAll(SukoonConflictChoice.mine),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: _SyncHeaderButton(
                  icon: Icons.done_all_rounded,
                  label: 'الكل: ${widget.theirsLabel}',
                  onTap: () => _pickAll(SukoonConflictChoice.theirs),
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          for (final SukoonConflictField field in widget.fields) ...<Widget>[
            _ConflictFieldRow(
              field: field,
              choice: _choices[field.key] ?? SukoonConflictChoice.mine,
              mineLabel: widget.mineLabel,
              theirsLabel: widget.theirsLabel,
              onChoice: (SukoonConflictChoice choice) {
                HapticFeedback.selectionClick();
                setState(() => _choices[field.key] = choice);
              },
            ),
            const SizedBox(height: SukoonSpacing.xs),
          ],
          const SizedBox(height: SukoonSpacing.xs),
          Semantics(
            button: true,
            label: 'دمج النسختين بالاختيارات الحالية',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                widget.onResolved(
                  SukoonConflictMerger.resolve(
                    widget.fields,
                    _choices,
                    itemId: widget.itemId,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.merge_rounded,
                      size: 19,
                      color: scheme.onPrimary,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'دمج وحفظ',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 7),
                    SukoonSeedDot(size: 6, color: scheme.tertiary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConflictSideHeader extends StatelessWidget {
  const _ConflictSideHeader({
    required this.label,
    required this.deviceLabel,
    required this.icon,
    required this.highlighted,
  });

  final String label;
  final String? deviceLabel;
  final IconData icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primaryContainer
            : scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petalSmall.resolve(
          Directionality.of(context),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 18,
            color: highlighted
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: highlighted
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (deviceLabel != null)
                  Text(
                    deviceLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConflictFieldRow extends StatelessWidget {
  const _ConflictFieldRow({
    required this.field,
    required this.choice,
    required this.mineLabel,
    required this.theirsLabel,
    required this.onChoice,
  });

  final SukoonConflictField field;
  final SukoonConflictChoice choice;
  final String mineLabel;
  final String theirsLabel;
  final ValueChanged<SukoonConflictChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              field.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (field.isIdentical) ...<Widget>[
              const SizedBox(width: 6),
              Text(
                'متطابق',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ] else if (field.newerSide != null) ...<Widget>[
              const SizedBox(width: 6),
              SukoonSeedDot(size: 5, color: scheme.tertiary),
              const SizedBox(width: 4),
              Text(
                field.newerSide == SukoonConflictChoice.mine
                    ? '$mineLabel أحدث'
                    : '$theirsLabel أحدث',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _ConflictValueCard(
                value: field.mineValue,
                sideLabel: mineLabel,
                selected: choice == SukoonConflictChoice.mine,
                onTap: () => onChoice(SukoonConflictChoice.mine),
              ),
            ),
            const SizedBox(width: SukoonSpacing.xs),
            Expanded(
              child: _ConflictValueCard(
                value: field.theirsValue,
                sideLabel: theirsLabel,
                selected: choice == SukoonConflictChoice.theirs,
                onTap: () => onChoice(SukoonConflictChoice.theirs),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConflictValueCard extends StatelessWidget {
  const _ConflictValueCard({
    required this.value,
    required this.sideLabel,
    required this.selected,
    required this.onTap,
  });

  final String value;
  final String sideLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$sideLabel: $value${selected ? ' — مختارة' : ''}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            borderRadius: SukoonRadius.petalSmall.resolve(
              Directionality.of(context),
            ),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  value.isEmpty ? '—' : value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    height: 1.5,
                  ),
                ),
              ),
              if (selected) ...<Widget>[
                const SizedBox(width: 6),
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Storage manager
// ---------------------------------------------------------------------------

/// فئة تخزين واحدة (ذاكرة مؤقتة، صور، مستندات…).
/// One storage category.
class SukoonStorageCategory {
  const SukoonStorageCategory({
    required this.id,
    required this.label,
    required this.bytes,
    this.icon = Icons.folder_rounded,
    this.clearable = false,
  }) : assert(bytes >= 0, 'bytes لا يكون سالبًا');

  final String id;

  /// Arabic label.
  final String label;

  final int bytes;
  final IconData icon;

  /// Whether a clear action is offered for this category.
  final bool clearable;

  SukoonStorageCategory copyWith({int? bytes}) => SukoonStorageCategory(
    id: id,
    label: label,
    bytes: bytes ?? this.bytes,
    icon: icon,
    clearable: clearable,
  );
}

/// مدير التخزين: شريط مكدّس بالنسب، صفوف فئات بأحجام منسّقة،
/// وإجراءات مسح بتأكيد داخلي (دون حوارات منبثقة).
/// Storage manager: stacked proportion bar, category rows with
/// formatted sizes, inline-confirm clear actions.
///
/// ```dart
/// SukoonStorageManager(
///   categories: cats,
///   totalCapacityBytes: 64 * 1024 * 1024 * 1024,
///   onClear: (cat) => clearCache(cat.id),
/// )
/// ```
class SukoonStorageManager extends StatefulWidget {
  const SukoonStorageManager({
    super.key,
    required this.categories,
    this.totalCapacityBytes,
    this.onClear,
    this.title = 'التخزين',
  });

  final List<SukoonStorageCategory> categories;

  /// Device/app capacity for the free-space readout. Null hides it.
  final int? totalCapacityBytes;

  /// Called after the user confirms clearing a category.
  final ValueChanged<SukoonStorageCategory>? onClear;

  final String title;

  @override
  State<SukoonStorageManager> createState() => _SukoonStorageManagerState();
}

class _SukoonStorageManagerState extends State<SukoonStorageManager> {
  String? _confirmingId;

  int get _usedBytes => widget.categories.fold(
    0,
    (int sum, SukoonStorageCategory c) => sum + c.bytes,
  );

  List<Color> _segmentColors(ColorScheme scheme) => <Color>[
    scheme.primary,
    scheme.tertiary,
    scheme.secondary,
    Color.lerp(scheme.primary, scheme.tertiary, 0.5)!,
    scheme.outline,
    Color.lerp(scheme.secondary, scheme.tertiary, 0.6)!,
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int used = _usedBytes;
    final int? capacity = widget.totalCapacityBytes;
    final List<Color> colors = _segmentColors(scheme);

    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.storage_rounded, size: 21, color: scheme.primary),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  capacity != null
                      ? '${SukoonSyncFormat.bytes(used)} من ${SukoonSyncFormat.bytes(capacity)}'
                      : SukoonSyncFormat.bytes(used),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          // Stacked proportion bar.
          Semantics(
            label:
                'المستخدم ${SukoonSyncFormat.bytes(used)}'
                '${capacity != null ? ' من ${SukoonSyncFormat.bytes(capacity)}' : ''}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: <Widget>[
                    if (used == 0)
                      Expanded(
                        child: ColoredBox(
                          color: scheme.surfaceContainerHighest,
                        ),
                      )
                    else
                      for (int i = 0; i < widget.categories.length; i++)
                        if (widget.categories[i].bytes > 0)
                          Expanded(
                            flex: widget.categories[i].bytes,
                            child: ColoredBox(color: colors[i % colors.length]),
                          ),
                    if (capacity != null && capacity > used)
                      Expanded(
                        flex: capacity - used,
                        child: ColoredBox(
                          color: scheme.surfaceContainerHighest,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (capacity != null && capacity > used) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'المتاح ${SukoonSyncFormat.bytes(capacity - used)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.sm),
          for (int i = 0; i < widget.categories.length; i++) ...<Widget>[
            _StorageCategoryRow(
              category: widget.categories[i],
              color: colors[i % colors.length],
              fraction: used == 0 ? 0 : widget.categories[i].bytes / used,
              confirming: _confirmingId == widget.categories[i].id,
              onClearTap: widget.onClear == null
                  ? null
                  : () =>
                        setState(() => _confirmingId = widget.categories[i].id),
              onConfirmClear: () {
                HapticFeedback.mediumImpact();
                setState(() => _confirmingId = null);
                widget.onClear?.call(widget.categories[i]);
              },
              onCancelClear: () => setState(() => _confirmingId = null),
            ),
            if (i < widget.categories.length - 1)
              const SizedBox(height: SukoonSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _StorageCategoryRow extends StatelessWidget {
  const _StorageCategoryRow({
    required this.category,
    required this.color,
    required this.fraction,
    required this.confirming,
    required this.onClearTap,
    required this.onConfirmClear,
    required this.onCancelClear,
  });

  final SukoonStorageCategory category;
  final Color color;
  final double fraction;
  final bool confirming;
  final VoidCallback? onClearTap;
  final VoidCallback onConfirmClear;
  final VoidCallback onCancelClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: SukoonRadius.petalSmall.resolve(
          Directionality.of(context),
        ),
        border: Border.all(
          color: confirming
              ? scheme.error.withValues(alpha: 0.55)
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Icon(category.icon, size: 19, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  SukoonSyncFormat.bytes(category.bytes),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                SukoonSyncFormat.percent(fraction),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (category.clearable &&
                  onClearTap != null &&
                  !confirming) ...<Widget>[
                const SizedBox(width: SukoonSpacing.xs),
                Semantics(
                  button: true,
                  label: 'مسح ${category.label}',
                  child: GestureDetector(
                    onTap: onClearTap,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          if (confirming) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'مسح ${category.label} (${SukoonSyncFormat.bytes(category.bytes)})؟ لا يمكن التراجع.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.xs),
                _SyncRowAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'مسح',
                  primary: true,
                  onTap: onConfirmClear,
                ),
                const SizedBox(width: 6),
                _SyncRowAction(
                  icon: Icons.close_rounded,
                  label: 'إلغاء',
                  primary: false,
                  onTap: onCancelClear,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Backup card
// ---------------------------------------------------------------------------

/// نقطة استعادة واحدة.
/// One restore point.
class SukoonRestorePoint {
  const SukoonRestorePoint({
    required this.id,
    required this.label,
    required this.createdAt,
    this.sizeBytes,
  });

  final String id;

  /// Arabic label, e.g. `قبل تحديث التطبيق`.
  final String label;

  final DateTime createdAt;
  final int? sizeBytes;
}

/// بطاقة النسخ الاحتياطي: آخر نسخة، زر نسخ الآن مع تقدّم، قائمة
/// نقاط استعادة بتأكيد داخلي، ومفتاح نسخ تلقائي اختياري.
/// Backup card: last-backup readout, backup-now with progress,
/// restore points with inline confirm, optional auto-backup toggle.
///
/// ```dart
/// SukoonBackupCard(
///   lastBackupAt: last,
///   isBackingUp: busy,
///   progress: 0.4,
///   onBackupNow: startBackup,
///   restorePoints: points,
///   onRestore: (point) => restore(point.id),
/// )
/// ```
class SukoonBackupCard extends StatefulWidget {
  const SukoonBackupCard({
    super.key,
    this.lastBackupAt,
    this.lastBackupSizeBytes,
    this.isBackingUp = false,
    this.progress = 0,
    this.onBackupNow,
    this.restorePoints = const <SukoonRestorePoint>[],
    this.onRestore,
    this.autoBackup,
    this.onAutoBackupChanged,
    this.title = 'النسخ الاحتياطي',
  }) : assert(progress >= 0 && progress <= 1, 'progress بين 0 و1');

  final DateTime? lastBackupAt;
  final int? lastBackupSizeBytes;
  final bool isBackingUp;

  /// 0..1 backup progress while [isBackingUp].
  final double progress;

  final VoidCallback? onBackupNow;
  final List<SukoonRestorePoint> restorePoints;
  final ValueChanged<SukoonRestorePoint>? onRestore;

  /// Null hides the auto-backup toggle.
  final bool? autoBackup;
  final ValueChanged<bool>? onAutoBackupChanged;

  final String title;

  @override
  State<SukoonBackupCard> createState() => _SukoonBackupCardState();
}

class _SukoonBackupCardState extends State<SukoonBackupCard> {
  String? _confirmingRestoreId;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String lastLabel = widget.lastBackupAt == null
        ? 'لا نسخة احتياطية بعد'
        : 'آخر نسخة ${SukoonSyncFormat.relativeTimeArabic(widget.lastBackupAt!)}'
              '${widget.lastBackupSizeBytes != null ? ' · ${SukoonSyncFormat.bytes(widget.lastBackupSizeBytes!)}' : ''}';

    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: SukoonRadius.petalSmall.resolve(
                    Directionality.of(context),
                  ),
                ),
                child: Icon(
                  Icons.backup_rounded,
                  size: 22,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      lastLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SukoonSeedDot(size: 7, color: scheme.tertiary),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (widget.isBackingUp) ...<Widget>[
            Semantics(
              label:
                  'جارٍ النسخ الاحتياطي ${SukoonSyncFormat.percent(widget.progress)}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    child: LinearProgressIndicator(
                      value: widget.progress,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'جارٍ النسخ الاحتياطي…',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        SukoonSyncFormat.percent(widget.progress),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else
            Semantics(
              button: true,
              label: 'نسخ احتياطي الآن',
              child: GestureDetector(
                onTap: widget.onBackupNow == null
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        widget.onBackupNow!.call();
                      },
                child: Opacity(
                  opacity: widget.onBackupNow == null ? 0.45 : 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.cloud_upload_rounded,
                          size: 19,
                          color: scheme.onPrimary,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'نسخ احتياطي الآن',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (widget.autoBackup != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Icon(
                  Icons.schedule_rounded,
                  size: 19,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: SukoonSpacing.xs),
                Expanded(
                  child: Text(
                    'نسخ تلقائي يوميًا',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  toggled: widget.autoBackup,
                  label: 'تبديل النسخ التلقائي',
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onAutoBackupChanged?.call(!widget.autoBackup!);
                    },
                    child: AnimatedContainer(
                      duration: SukoonMotion.quick,
                      width: 52,
                      height: 32,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: widget.autoBackup!
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: AnimatedAlign(
                        duration: SukoonMotion.bloom,
                        curve: SukoonMotion.bloomCurve,
                        alignment: widget.autoBackup!
                            ? (Directionality.of(context) == TextDirection.rtl
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight)
                            : (Directionality.of(context) == TextDirection.rtl
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: widget.autoBackup!
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (widget.restorePoints.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Text(
              'نقاط الاستعادة',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SukoonSpacing.xs),
            for (final SukoonRestorePoint point
                in widget.restorePoints) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(SukoonSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: SukoonRadius.petalSmall.resolve(
                    Directionality.of(context),
                  ),
                  border: Border.all(
                    color: _confirmingRestoreId == point.id
                        ? scheme.tertiary.withValues(alpha: 0.6)
                        : scheme.outlineVariant,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.history_rounded,
                          size: 19,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                point.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${SukoonSyncFormat.relativeTimeArabic(point.createdAt)}'
                                '${point.sizeBytes != null ? ' · ${SukoonSyncFormat.bytes(point.sizeBytes!)}' : ''}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_confirmingRestoreId != point.id)
                          _SyncRowAction(
                            icon: Icons.restore_rounded,
                            label: 'استعادة',
                            primary: false,
                            onTap: widget.onRestore == null
                                ? () {}
                                : () => setState(
                                    () => _confirmingRestoreId = point.id,
                                  ),
                          ),
                      ],
                    ),
                    if (_confirmingRestoreId == point.id) ...<Widget>[
                      const SizedBox(height: SukoonSpacing.xs),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'الاستعادة ستستبدل البيانات الحالية بهذه النقطة.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ),
                          const SizedBox(width: SukoonSpacing.xs),
                          _SyncRowAction(
                            icon: Icons.restore_rounded,
                            label: 'تأكيد',
                            primary: true,
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              setState(() => _confirmingRestoreId = null);
                              widget.onRestore?.call(point);
                            },
                          ),
                          const SizedBox(width: 6),
                          _SyncRowAction(
                            icon: Icons.close_rounded,
                            label: 'إلغاء',
                            primary: false,
                            onTap: () =>
                                setState(() => _confirmingRestoreId = null),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
            ],
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Island sync pill
// ---------------------------------------------------------------------------

/// حالة حبّة المزامنة في الجزيرة (أوسع قليلًا من حالة عنصر واحد).
enum SukoonIslandSyncState {
  /// لا شيء يُزامَن.
  idle,

  /// عناصر بانتظار الاتصال/الدور.
  queued,

  /// مزامنة جارية.
  syncing,

  /// اكتملت للتو.
  done,

  /// فشل يحتاج انتباهًا.
  failed,

  /// تعارض يحتاج حلًّا.
  conflict,

  /// دون اتصال — ستُزامَن لاحقًا.
  offline,
}

/// تسميات وأيقونات حالات حبّة الجزيرة.
extension SukoonIslandSyncStateInfo on SukoonIslandSyncState {
  /// Arabic label.
  String get labelAr => switch (this) {
    SukoonIslandSyncState.idle => 'محدّث',
    SukoonIslandSyncState.queued => 'في الانتظار',
    SukoonIslandSyncState.syncing => 'يُزامِن',
    SukoonIslandSyncState.done => 'تمّت المزامنة',
    SukoonIslandSyncState.failed => 'فشلت المزامنة',
    SukoonIslandSyncState.conflict => 'تعارض',
    SukoonIslandSyncState.offline => 'دون اتصال',
  };

  /// Icon for the state.
  IconData get icon => switch (this) {
    SukoonIslandSyncState.idle => Icons.cloud_done_rounded,
    SukoonIslandSyncState.queued => Icons.schedule_rounded,
    SukoonIslandSyncState.syncing => Icons.sync_rounded,
    SukoonIslandSyncState.done => Icons.check_circle_rounded,
    SukoonIslandSyncState.failed => Icons.cloud_off_rounded,
    SukoonIslandSyncState.conflict => Icons.merge_type_rounded,
    SukoonIslandSyncState.offline => Icons.offline_bolt_rounded,
  };

  /// Maps a queue status to an island state.
  static SukoonIslandSyncState fromItemStatus(SukoonSyncItemStatus status) =>
      switch (status) {
        SukoonSyncItemStatus.queued => SukoonIslandSyncState.queued,
        SukoonSyncItemStatus.syncing => SukoonIslandSyncState.syncing,
        SukoonSyncItemStatus.done => SukoonIslandSyncState.done,
        SukoonSyncItemStatus.failed => SukoonIslandSyncState.failed,
        SukoonSyncItemStatus.conflict => SukoonIslandSyncState.conflict,
      };
}

/// حبّة حالة مزامنة مدمجة للجزيرة: أيقونة تتبدّل بحركة، حلقة تقدّم
/// أثناء المزامنة، وعدّاد عناصر اختياري.
/// Compact island sync pill: morphing icon, progress ring while
/// syncing, optional item count. Derive state from a queue with
/// [SukoonSyncIslandPill.fromController].
///
/// ```dart
/// SukoonSyncIslandPill.fromController(queue, onTap: openSyncCenter)
/// ```
class SukoonSyncIslandPill extends StatefulWidget {
  const SukoonSyncIslandPill({
    super.key,
    required this.state,
    this.progress,
    this.count,
    this.label,
    this.onTap,
    this.dark = true,
  });

  /// Builds a pill from a queue controller (rebuilds on change).
  factory SukoonSyncIslandPill.fromController(
    SukoonSyncQueueController controller, {
    Key? key,
    VoidCallback? onTap,
    bool dark = true,
    bool offline = false,
  }) {
    return SukoonSyncIslandPill(
      key: key,
      state: offline
          ? SukoonIslandSyncState.offline
          : controller.totalCount == 0
          ? SukoonIslandSyncState.idle
          : SukoonIslandSyncStateInfo.fromItemStatus(
              controller.aggregateStatus,
            ),
      progress: controller.overallProgress,
      count: controller.activeCount + controller.attentionCount,
      onTap: onTap,
      dark: dark,
    );
  }

  final SukoonIslandSyncState state;

  /// 0..1 progress ring while syncing; null hides the ring.
  final double? progress;

  /// Pending/attention item count badge; 0/null hides it.
  final int? count;

  /// Overrides the Arabic state label.
  final String? label;

  final VoidCallback? onTap;

  /// Dark island surface (default) vs light surface.
  final bool dark;

  @override
  State<SukoonSyncIslandPill> createState() => _SukoonSyncIslandPillState();
}

class _SukoonSyncIslandPillState extends State<SukoonSyncIslandPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpin();
  }

  @override
  void didUpdateWidget(SukoonSyncIslandPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSpin();
  }

  void _syncSpin() {
    final bool shouldSpin =
        widget.state == SukoonIslandSyncState.syncing &&
        !MediaQuery.disableAnimationsOf(context);
    if (shouldSpin && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!shouldSpin && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color background = widget.dark
        ? scheme.inverseSurface
        : scheme.surfaceContainerLow;
    final Color foreground = widget.dark
        ? scheme.onInverseSurface
        : scheme.onSurface;
    final Color accent = switch (widget.state) {
      SukoonIslandSyncState.failed => scheme.error,
      SukoonIslandSyncState.conflict => scheme.tertiary,
      SukoonIslandSyncState.offline => foreground.withValues(alpha: 0.6),
      _ => scheme.tertiary,
    };
    final String text = widget.label ?? widget.state.labelAr;

    final Widget iconCore = AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Icon(
        widget.state.icon,
        key: ValueKey<SukoonIslandSyncState>(widget.state),
        size: 17,
        color: accent,
      ),
    );

    return Semantics(
      button: widget.onTap != null,
      label:
          'حالة المزامنة: $text'
          '${widget.count != null && widget.count! > 0 ? '، ${widget.count} عنصر' : ''}'
          '${widget.progress != null && widget.state == SukoonIslandSyncState.syncing ? '، ${SukoonSyncFormat.percent(widget.progress!)}' : ''}',
      child: GestureDetector(
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!.call();
              },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: widget.dark
                ? null
                : Border.all(color: scheme.outlineVariant),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 26,
                height: 26,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    if (widget.progress != null &&
                        widget.state == SukoonIslandSyncState.syncing)
                      SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          value: widget.progress!.clamp(0.0, 1.0),
                          strokeWidth: 2.4,
                          backgroundColor: foreground.withValues(alpha: 0.22),
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    if (widget.state == SukoonIslandSyncState.syncing)
                      RotationTransition(turns: _spin, child: iconCore)
                    else
                      iconCore,
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  text,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (widget.count != null && widget.count! > 0) ...<Widget>[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    '${widget.count}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: widget.dark
                          ? scheme.inverseSurface
                          : scheme.onTertiary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 7),
              SukoonSeedDot(size: 6, color: scheme.tertiary),
            ],
          ),
        ),
      ),
    );
  }
}
