// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v35 — local AI / privacy / offline kits as working
/// ledgers: the thirteenth, fourteenth and fifteenth kits.
///
/// v30–v33 built twelve everyday-domain kits and v34 completed
/// their template map. v35 adds the three device-trust domains
/// a calm app still has to answer for, at the same depth: a
/// pure-Dart immutable state class with JSON, a [ChangeNotifier]
/// controller that owns the mutations (refusals are named
/// values, never silent no-ops), and one ledger widget whose
/// taps drive the controller, light and dark.
///
///  * Local AI ([SukoonLocalAiStateV35]): an on-device model
///    manager. Model sizes are whole megabytes, download
///    progress is whole megabytes over that size in exact
///    permille, and every tokens/second figure says what it
///    is — measured on this device, estimated by the host, or
///    unknown with no number invented. Prompt history is a
///    local ledger with token counts and elapsed milliseconds;
///    its measured speed is response tokens over elapsed time,
///    floored. The kit makes no network claim: downloading and
///    inference belong to a host adapter
///    ([SukoonLocalAiHostAdapterV35]) the app supplies, and the
///    bundled no-host adapter says plainly that nothing is
///    wired. State only records outcomes the host reports.
///  * Privacy ([SukoonPrivacyStateV35]): a permissions ledger
///    (granted / denied / not asked / limited, sensitive ones
///    counted separately), a data inventory whose bytes are
///    exact integers per category with largest-remainder
///    basis-point shares summing to exactly 10000, tracking
///    toggles with derived on/off counts, and export/delete
///    requests moving through a named state machine — illegal
///    jumps are refused by name, and a completed delete is a
///    recorded host outcome, not a promise this code keeps.
///  * Offline ([SukoonOfflineStateV35]): a sync queue with
///    exact item counts and bytes per status, conflicts with
///    explicit resolution choices (merge only where the host
///    declares it supported), a storage budget whose declared
///    basis points must sum to exactly 10000 at construction
///    and whose actual shares are derived to the same total,
///    and a retry backoff schedule computed in whole seconds
///    (doubling from a base, capped, never a float).
///
/// Identity unchanged: calm solid surfaces; glass functional
/// only (the black island pill here; dock/sheets/media in the
/// full library); one sage accent with the gold seed as a
/// micro-accent shape; petal corner, Arabic editorial ledger;
/// no glow, blobs, gradient headlines, emoji icons, cards in
/// cards, or identical trios; Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, spacing on
/// the 4px grid. Each state exposes `auditInput` so
/// `SukoonSlopAudit.check` can re-verify the composition.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v33/sukoon_kits_v33.dart';

/// Version stamp for v35 kits.
const String sukoonKitsV35Version = '35.0.0';

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV35(Object input) => sukoonArabicDigitsV33(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV35(int value) => sukoonFormatIntArV33(value);

/// Basis points as a percentage: 1400 → «١٤٪», 6250 → «٦٢٫٥٪».
String sukoonFormatBasisPointsArV35(int basisPoints) =>
    sukoonFormatBasisPointsArV33(basisPoints);

/// Permille as a percentage: 666 → «٦٦٫٦٪», 600 → «٦٠٪».
String sukoonFormatPermilleArV35(int permille) =>
    sukoonFormatPermilleArV33(permille);

/// Exact permille of [part] over [whole]: floor, 0 when [whole]
/// is not positive. 2 of 3 is 666‰, never a flattering 667.
int sukoonPermilleV35(int part, int whole) => sukoonPermilleV33(part, whole);

/// Largest-remainder basis-point shares summing to exactly
/// 10000 whenever the total weight is positive.
List<int> sukoonBasisPointSharesV35(List<int> weights) =>
    sukoonBasisPointSharesV33(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV35(int minutes) =>
    sukoonFormatMinutesArV33(minutes);

/// «منذ ٥ دقائق» style age, from whole minutes.
String sukoonFormatAgeArV35(int minutesAgo) => sukoonFormatAgeArV33(minutesAgo);

/// Ceiling division for non-negative [a] and positive [b].
int sukoonCeilDivV35(int a, int b) => sukoonCeilDivV33(a, b);

/// Exact bytes, grouped, with the unit written out:
/// 5264896 → «٥٬٢٦٤٬٨٩٦ بايت». The ledger never rounds bytes
/// away; a rounded megabyte figure may sit beside this, never
/// instead of it.
String sukoonFormatBytesArV35(int bytes) =>
    '${sukoonFormatIntArV35(bytes)} بايت';

/// Whole megabytes as declared: 2140 → «٢٬١٤٠ ميجابايت».
String sukoonFormatMbArV35(int megabytes) =>
    '${sukoonFormatIntArV35(megabytes)} ميجابايت';

/// The three v35 kits — kits thirteen to fifteen.
enum SukoonKitKindV35 { localAi, privacy, offline }

extension SukoonKitKindV35X on SukoonKitKindV35 {
  String get labelAr => switch (this) {
    SukoonKitKindV35.localAi => 'الذكاء المحلي',
    SukoonKitKindV35.privacy => 'الخصوصية',
    SukoonKitKindV35.offline => 'دون اتصال',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV35.localAi =>
      'نماذج على الجهاز بأحجام كاملة وسرعة معلنة المصدر',
    SukoonKitKindV35.privacy =>
      'أذونات وجرد بيانات ببايتات مضبوطة وطلبات تصدير وحذف',
    SukoonKitKindV35.offline =>
      'طابور مزامنة وتعارضات وميزانية تخزين وانتظار محسوب',
  };

  /// Stable kit id used by the v35 kit map registry.
  String get kitId => switch (this) {
    SukoonKitKindV35.localAi => 'local-ai',
    SukoonKitKindV35.privacy => 'privacy',
    SukoonKitKindV35.offline => 'offline',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v33: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV35(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

bool _mapEq<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length &&
    a.entries.every((MapEntry<K, V> e) => b[e.key] == e.value);

List<Object?> _jsonList<T>(List<T> items, Map<String, Object?> Function(T) f) =>
    <Object?>[for (final T i in items) f(i)];

List<T> _fromJsonList<T>(Object? raw, T Function(Map<String, Object?>) f) =>
    <T>[
      for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
        f((e! as Map<Object?, Object?>).cast<String, Object?>()),
    ];

Map<String, int> _intMap(Object? raw) => <String, int>{
  for (final MapEntry<Object?, Object?> e
      in ((raw as Map<Object?, Object?>?) ?? const <Object?, Object?>{})
          .entries)
    e.key! as String: (e.value! as num).toInt(),
};

Map<String, String> _stringMap(Object? raw) => <String, String>{
  for (final MapEntry<Object?, Object?> e
      in ((raw as Map<Object?, Object?>?) ?? const <Object?, Object?>{})
          .entries)
    e.key! as String: e.value! as String,
};

// ---------------------------------------------------------------------------
// Local AI — on-device model manager, honest speed, local prompt history
// ---------------------------------------------------------------------------

/// Where a model sits in its download life. `ready` means the
/// whole declared size is on the device; anything else is not
/// runnable, and the state refuses to call it so.
enum SukoonModelDownloadStateV35 {
  notDownloaded,
  queued,
  downloading,
  paused,
  ready,
  failed,
}

extension SukoonModelDownloadStateV35X on SukoonModelDownloadStateV35 {
  String get labelAr => switch (this) {
    SukoonModelDownloadStateV35.notDownloaded => 'مش متنزّل',
    SukoonModelDownloadStateV35.queued => 'في طابور التنزيل',
    SukoonModelDownloadStateV35.downloading => 'بيتنزّل دلوقتي',
    SukoonModelDownloadStateV35.paused => 'التنزيل واقف مؤقتًا',
    SukoonModelDownloadStateV35.ready => 'جاهز على الجهاز',
    SukoonModelDownloadStateV35.failed => 'التنزيل وقع',
  };

  /// True while bytes are still owed: queued, downloading,
  /// paused or failed — the remaining-megabytes total counts
  /// exactly these.
  bool get owesBytes => switch (this) {
    SukoonModelDownloadStateV35.queued ||
    SukoonModelDownloadStateV35.downloading ||
    SukoonModelDownloadStateV35.paused ||
    SukoonModelDownloadStateV35.failed => true,
    SukoonModelDownloadStateV35.notDownloaded ||
    SukoonModelDownloadStateV35.ready => false,
  };
}

/// What a declared tokens/second figure actually is. The label
/// travels with the number everywhere it is shown; `unknown`
/// carries no number at all.
enum SukoonModelSpeedBasisV35 { measured, estimated, unknown }

extension SukoonModelSpeedBasisV35X on SukoonModelSpeedBasisV35 {
  String get labelAr => switch (this) {
    SukoonModelSpeedBasisV35.measured => 'مقاسة على الجهاز ده',
    SukoonModelSpeedBasisV35.estimated => 'تقدير من المضيف، مش قياس',
    SukoonModelSpeedBasisV35.unknown => 'مش معروفة — مفيش رقم نخترعه',
  };
}

/// One on-device model as declared by the host catalogue.
/// [sizeMb] is whole megabytes; [parameterBillionsTenths] is
/// billions in exact tenths (32 means ٣٫٢ مليار) so no float
/// ever describes the model. [declaredTokensPerSecond] must
/// agree with [speedBasis]: a positive integer when measured
/// or estimated, null when unknown — enforced by the state.
@immutable
class SukoonLocalModelV35 {
  const SukoonLocalModelV35({
    required this.id,
    required this.nameAr,
    required this.familyAr,
    required this.parameterBillionsTenths,
    required this.sizeMb,
    required this.contextTokens,
    required this.quantizationLabelAr,
    required this.speedBasis,
    this.declaredTokensPerSecond,
    required this.licenseLabelAr,
    required this.languagesAr,
  });

  final String id;
  final String nameAr;
  final String familyAr;

  /// Parameter count in tenths of a billion: 70 → ٧٫٠ مليار.
  final int parameterBillionsTenths;

  /// Declared download size, whole megabytes.
  final int sizeMb;

  /// Context window in whole tokens, as declared.
  final int contextTokens;

  /// Quantization as declared, e.g. «تكميم ٤-بت».
  final String quantizationLabelAr;

  final SukoonModelSpeedBasisV35 speedBasis;

  /// Declared speed; null exactly when [speedBasis] is unknown.
  final int? declaredTokensPerSecond;

  final String licenseLabelAr;
  final String languagesAr;

  /// Exact byte size of the declared megabytes (MiB basis,
  /// stated so the identity can be checked).
  int get sizeBytes => sizeMb * 1024 * 1024;

  String get parameterLabelAr =>
      '${sukoonFormatIntArV35(parameterBillionsTenths ~/ 10)}٫'
      '${sukoonArabicDigitsV35(parameterBillionsTenths % 10)} مليار معامل';

  /// The speed line as shown: number plus its basis, or the
  /// honest absence of a number.
  String get speedLabelAr => declaredTokensPerSecond == null
      ? 'السرعة ${speedBasis.labelAr}'
      : '${sukoonFormatIntArV35(declaredTokensPerSecond!)} رمز/ثانية '
            '(${speedBasis.labelAr})';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'familyAr': familyAr,
    'parameterBillionsTenths': parameterBillionsTenths,
    'sizeMb': sizeMb,
    'contextTokens': contextTokens,
    'quantizationLabelAr': quantizationLabelAr,
    'speedBasis': speedBasis.name,
    'declaredTokensPerSecond': declaredTokensPerSecond,
    'licenseLabelAr': licenseLabelAr,
    'languagesAr': languagesAr,
  };

  factory SukoonLocalModelV35.fromJson(
    Map<String, Object?> json,
  ) => SukoonLocalModelV35(
    id: json['id']! as String,
    nameAr: json['nameAr']! as String,
    familyAr: json['familyAr']! as String,
    parameterBillionsTenths: (json['parameterBillionsTenths']! as num).toInt(),
    sizeMb: (json['sizeMb']! as num).toInt(),
    contextTokens: (json['contextTokens']! as num).toInt(),
    quantizationLabelAr: json['quantizationLabelAr']! as String,
    speedBasis: SukoonModelSpeedBasisV35.values.byName(
      json['speedBasis']! as String,
    ),
    declaredTokensPerSecond: (json['declaredTokensPerSecond'] as num?)?.toInt(),
    licenseLabelAr: json['licenseLabelAr']! as String,
    languagesAr: json['languagesAr']! as String,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonLocalModelV35 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.familyAr == familyAr &&
      other.parameterBillionsTenths == parameterBillionsTenths &&
      other.sizeMb == sizeMb &&
      other.contextTokens == contextTokens &&
      other.quantizationLabelAr == quantizationLabelAr &&
      other.speedBasis == speedBasis &&
      other.declaredTokensPerSecond == declaredTokensPerSecond &&
      other.licenseLabelAr == licenseLabelAr &&
      other.languagesAr == languagesAr;

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    familyAr,
    parameterBillionsTenths,
    sizeMb,
    contextTokens,
    quantizationLabelAr,
    speedBasis,
    declaredTokensPerSecond,
    licenseLabelAr,
    languagesAr,
  );
}

/// One prompt kept in the local history: what was asked, the
/// token counts the host reported, and how long generation
/// took in whole milliseconds. The measured speed is derived
/// here — response tokens over elapsed time, floored — never
/// typed in beside the counts it came from.
@immutable
class SukoonPromptRecordV35 {
  const SukoonPromptRecordV35({
    required this.id,
    required this.modelId,
    required this.promptAr,
    required this.promptTokens,
    required this.responseTokens,
    required this.elapsedMs,
    required this.minutesAgo,
  });

  final String id;
  final String modelId;
  final String promptAr;
  final int promptTokens;
  final int responseTokens;

  /// Generation time in whole milliseconds, host-reported.
  final int elapsedMs;
  final int minutesAgo;

  int get totalTokens => promptTokens + responseTokens;

  /// Measured tokens/second for this one run, floored:
  /// ١٨٠ رمز في ١٢٠٠٠ مللي ثانية = ١٥ رمز/ثانية بالضبط.
  /// Zero when nothing was generated or no time was recorded.
  int get measuredTokensPerSecond =>
      elapsedMs <= 0 ? 0 : responseTokens * 1000 ~/ elapsedMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'modelId': modelId,
    'promptAr': promptAr,
    'promptTokens': promptTokens,
    'responseTokens': responseTokens,
    'elapsedMs': elapsedMs,
    'minutesAgo': minutesAgo,
  };

  factory SukoonPromptRecordV35.fromJson(Map<String, Object?> json) =>
      SukoonPromptRecordV35(
        id: json['id']! as String,
        modelId: json['modelId']! as String,
        promptAr: json['promptAr']! as String,
        promptTokens: (json['promptTokens']! as num).toInt(),
        responseTokens: (json['responseTokens']! as num).toInt(),
        elapsedMs: (json['elapsedMs']! as num).toInt(),
        minutesAgo: (json['minutesAgo']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPromptRecordV35 &&
      other.id == id &&
      other.modelId == modelId &&
      other.promptAr == promptAr &&
      other.promptTokens == promptTokens &&
      other.responseTokens == responseTokens &&
      other.elapsedMs == elapsedMs &&
      other.minutesAgo == minutesAgo;

  @override
  int get hashCode => Object.hash(
    id,
    modelId,
    promptAr,
    promptTokens,
    responseTokens,
    elapsedMs,
    minutesAgo,
  );
}

/// The host side of local AI. Downloading model files and
/// running inference are the app's job — platform runtime,
/// storage, and any network use are the host's to declare and
/// justify. This kit never opens a connection and never
/// claims a model ran; it records the outcomes the host
/// reports into [SukoonLocalAiStateV35]. An adapter that
/// cannot do a step returns false, and the UI says so.
abstract class SukoonLocalAiHostAdapterV35 {
  const SukoonLocalAiHostAdapterV35();

  /// Arabic line naming what this host actually provides.
  String get hostNoteAr;

  /// Whether the host can fetch model files at all.
  bool get hostProvidesDownload;

  /// Whether the host can run inference on this device.
  bool get hostProvidesInference;

  /// Ask the host to start or resume fetching [modelId].
  /// True means the host accepted; progress still arrives as
  /// reported megabytes, never assumed.
  Future<bool> requestDownload(String modelId);

  /// Ask the host to delete the downloaded files of [modelId].
  Future<bool> requestRemove(String modelId);
}

/// The honest default: no host wired. Downloads and inference
/// are not available through this adapter, and it says so
/// instead of simulating either.
class SukoonLocalAiNoHostAdapterV35 extends SukoonLocalAiHostAdapterV35 {
  const SukoonLocalAiNoHostAdapterV35();

  @override
  String get hostNoteAr =>
      'مفيش مضيف مربوط في العينة دي — التنزيل والتشغيل على '
      'الجهاز مش شغالين هنا، والسجل بيوري الحالات بس.';

  @override
  bool get hostProvidesDownload => false;

  @override
  bool get hostProvidesInference => false;

  @override
  Future<bool> requestDownload(String modelId) async => false;

  @override
  Future<bool> requestRemove(String modelId) async => false;
}

/// Why a download action did or did not happen. Named results,
/// so the UI says the exact reason.
enum SukoonDownloadResultV35 {
  queued,
  started,
  advanced,
  completed,
  paused,
  resumed,
  failed,
  removed,
  refusedUnknownModel,
  refusedState,
  refusedStep,
}

extension SukoonDownloadResultV35X on SukoonDownloadResultV35 {
  String get labelAr => switch (this) {
    SukoonDownloadResultV35.queued => 'اتحط في طابور التنزيل',
    SukoonDownloadResultV35.started => 'التنزيل بدأ',
    SukoonDownloadResultV35.advanced => 'التنزيل تقدّم',
    SukoonDownloadResultV35.completed => 'التنزيل خلص والنموذج جاهز',
    SukoonDownloadResultV35.paused => 'التنزيل وقف مؤقتًا',
    SukoonDownloadResultV35.resumed => 'التنزيل كمّل من مكانه',
    SukoonDownloadResultV35.failed => 'اتسجل إن التنزيل وقع',
    SukoonDownloadResultV35.removed => 'اتشال التنزيل من الجهاز',
    SukoonDownloadResultV35.refusedUnknownModel => 'النموذج مش في السجل',
    SukoonDownloadResultV35.refusedState =>
      'حالة النموذج الحالية ما تسمحش بالخطوة دي',
    SukoonDownloadResultV35.refusedStep => 'خطوة التنزيل لازم تبقى موجبة',
  };

  bool get accepted => switch (this) {
    SukoonDownloadResultV35.refusedUnknownModel ||
    SukoonDownloadResultV35.refusedState ||
    SukoonDownloadResultV35.refusedStep => false,
    _ => true,
  };
}

/// Why recording a prompt did or did not happen.
enum SukoonPromptRecordResultV35 {
  recorded,
  unknownModel,
  modelNotReady,
  duplicateId,
  historyFull,
  invalidCounts,
}

extension SukoonPromptRecordResultV35X on SukoonPromptRecordResultV35 {
  String get labelAr => switch (this) {
    SukoonPromptRecordResultV35.recorded => 'اتسجل السؤال في السجل المحلي',
    SukoonPromptRecordResultV35.unknownModel => 'النموذج مش في السجل',
    SukoonPromptRecordResultV35.modelNotReady =>
      'النموذج مش جاهز على الجهاز، فمفيش تشغيل يتسجل',
    SukoonPromptRecordResultV35.duplicateId => 'في سؤال مسجل بنفس المعرف',
    SukoonPromptRecordResultV35.historyFull =>
      'سجل الأسئلة مليان — امسح القديم الأول',
    SukoonPromptRecordResultV35.invalidCounts =>
      'أعداد الرموز أو الوقت مش سليمة',
  };
}

/// Immutable local-AI state: the declared model catalogue,
/// each model's download state and downloaded whole megabytes,
/// the active (ready) model, the local prompt history, and a
/// storage budget in whole megabytes. Every figure shown —
/// counts per state, megabytes owed, budget permille, measured
/// speed — is computed here from those records.
@immutable
class SukoonLocalAiStateV35 {
  SukoonLocalAiStateV35({
    required List<SukoonLocalModelV35> models,
    Map<String, SukoonModelDownloadStateV35> downloadStateById =
        const <String, SukoonModelDownloadStateV35>{},
    Map<String, int> downloadedMbById = const <String, int>{},
    this.activeModelId,
    List<SukoonPromptRecordV35> promptHistory = const <SukoonPromptRecordV35>[],
    required this.storageBudgetMb,
    this.maxPromptHistory = 50,
  }) : models = List<SukoonLocalModelV35>.unmodifiable(models),
       downloadStateById =
           Map<String, SukoonModelDownloadStateV35>.unmodifiable(
             downloadStateById,
           ),
       downloadedMbById = Map<String, int>.unmodifiable(downloadedMbById),
       promptHistory = List<SukoonPromptRecordV35>.unmodifiable(promptHistory) {
    if (storageBudgetMb <= 0) {
      throw ArgumentError.value(storageBudgetMb, 'storageBudgetMb', '≥ 1');
    }
    if (maxPromptHistory <= 0) {
      throw ArgumentError.value(maxPromptHistory, 'maxPromptHistory', '≥ 1');
    }
    final Set<String> ids = <String>{};
    for (final SukoonLocalModelV35 m in models) {
      if (!ids.add(m.id)) throw ArgumentError('duplicate model ${m.id}');
      if (m.sizeMb <= 0 || m.contextTokens <= 0) {
        throw ArgumentError('model ${m.id}: size/context must be positive');
      }
      if (m.parameterBillionsTenths <= 0) {
        throw ArgumentError('model ${m.id}: parameters must be positive');
      }
      final int? speed = m.declaredTokensPerSecond;
      if (m.speedBasis == SukoonModelSpeedBasisV35.unknown && speed != null) {
        throw ArgumentError(
          'model ${m.id}: unknown speed basis cannot carry a number',
        );
      }
      if (m.speedBasis != SukoonModelSpeedBasisV35.unknown &&
          (speed == null || speed <= 0)) {
        throw ArgumentError(
          'model ${m.id}: measured/estimated speed needs a positive number',
        );
      }
    }
    for (final String id in <String>[
      ...downloadStateById.keys,
      ...downloadedMbById.keys,
    ]) {
      if (!ids.contains(id)) {
        throw ArgumentError('download record for unknown model $id');
      }
    }
    for (final SukoonLocalModelV35 m in models) {
      final SukoonModelDownloadStateV35 st = downloadStateOf(m.id);
      final int mb = downloadedMbOf(m.id);
      if (mb < 0 || mb > m.sizeMb) {
        throw ArgumentError(
          'model ${m.id}: downloaded $mb outside 0..${m.sizeMb}',
        );
      }
      if (st == SukoonModelDownloadStateV35.ready && mb != m.sizeMb) {
        throw ArgumentError('model ${m.id}: ready but $mb of ${m.sizeMb} MB');
      }
      if (st == SukoonModelDownloadStateV35.notDownloaded && mb != 0) {
        throw ArgumentError('model ${m.id}: not downloaded but $mb MB kept');
      }
      if (st.owesBytes && mb >= m.sizeMb) {
        throw ArgumentError(
          'model ${m.id}: ${st.name} but the whole size is present',
        );
      }
    }
    if (activeModelId != null) {
      if (!ids.contains(activeModelId)) {
        throw ArgumentError('active model $activeModelId is unknown');
      }
      if (downloadStateOf(activeModelId!) !=
          SukoonModelDownloadStateV35.ready) {
        throw ArgumentError('active model $activeModelId is not ready');
      }
    }
    if (promptHistory.length > maxPromptHistory) {
      throw ArgumentError('prompt history longer than $maxPromptHistory');
    }
    final Set<String> promptIds = <String>{};
    for (final SukoonPromptRecordV35 p in promptHistory) {
      if (!promptIds.add(p.id)) {
        throw ArgumentError('duplicate prompt ${p.id}');
      }
      if (!ids.contains(p.modelId)) {
        throw ArgumentError('prompt ${p.id}: unknown model ${p.modelId}');
      }
      if (p.promptTokens <= 0 || p.responseTokens < 0 || p.minutesAgo < 0) {
        throw ArgumentError('prompt ${p.id}: bad token counts/age');
      }
      if (p.responseTokens > 0 && p.elapsedMs <= 0) {
        throw ArgumentError('prompt ${p.id}: generated with no elapsed time');
      }
      if (p.elapsedMs < 0) {
        throw ArgumentError('prompt ${p.id}: negative elapsed time');
      }
    }
  }

  /// Declared sample data (see [sukoonLocalAiSampleV35]).
  factory SukoonLocalAiStateV35.demo() => sukoonLocalAiSampleV35();

  final List<SukoonLocalModelV35> models;
  final Map<String, SukoonModelDownloadStateV35> downloadStateById;

  /// Downloaded whole megabytes per model id. Absent means ٠.
  final Map<String, int> downloadedMbById;

  /// The model selected to run; always ready, or null.
  final String? activeModelId;

  /// Local prompt history, newest last as recorded.
  final List<SukoonPromptRecordV35> promptHistory;

  /// Storage the user allotted to models, whole megabytes.
  final int storageBudgetMb;
  final int maxPromptHistory;

  SukoonLocalModelV35? modelById(String id) {
    for (final SukoonLocalModelV35 m in models) {
      if (m.id == id) return m;
    }
    return null;
  }

  SukoonModelDownloadStateV35 downloadStateOf(String modelId) =>
      downloadStateById[modelId] ?? SukoonModelDownloadStateV35.notDownloaded;

  int downloadedMbOf(String modelId) => downloadedMbById[modelId] ?? 0;

  bool isReady(String modelId) =>
      downloadStateOf(modelId) == SukoonModelDownloadStateV35.ready;

  /// Download progress in exact permille of the declared size.
  int downloadPermilleOf(String modelId) {
    final SukoonLocalModelV35? m = modelById(modelId);
    if (m == null) return 0;
    return sukoonPermilleV35(downloadedMbOf(modelId), m.sizeMb);
  }

  int remainingMbOf(String modelId) {
    final SukoonLocalModelV35? m = modelById(modelId);
    if (m == null) return 0;
    return m.sizeMb - downloadedMbOf(modelId);
  }

  int countInState(SukoonModelDownloadStateV35 state) => models
      .where((SukoonLocalModelV35 m) => downloadStateOf(m.id) == state)
      .length;

  int get readyCount => countInState(SukoonModelDownloadStateV35.ready);
  int get downloadingCount =>
      countInState(SukoonModelDownloadStateV35.downloading);

  List<SukoonLocalModelV35> get readyModels => <SukoonLocalModelV35>[
    for (final SukoonLocalModelV35 m in models)
      if (isReady(m.id)) m,
  ];

  SukoonLocalModelV35? get activeModel =>
      activeModelId == null ? null : modelById(activeModelId!);

  /// True only when a ready model is selected. This says the
  /// ledger is ready to ask the host; it does not claim the
  /// host can run it — that is the adapter's declaration.
  bool get hasActiveModel => activeModelId != null;

  /// Whole catalogue size if everything were downloaded.
  int get catalogMb =>
      models.fold<int>(0, (int s, SukoonLocalModelV35 m) => s + m.sizeMb);

  /// Megabytes actually on the device, partial downloads
  /// included — storage does not care that a file is unfinished.
  int get downloadedMbTotal => models.fold<int>(
    0,
    (int s, SukoonLocalModelV35 m) => s + downloadedMbOf(m.id),
  );

  /// Size of the ready models alone.
  int get readyMb =>
      readyModels.fold<int>(0, (int s, SukoonLocalModelV35 m) => s + m.sizeMb);

  /// Megabytes still owed by queued/downloading/paused/failed
  /// downloads. Not-downloaded models owe nothing until asked.
  int get remainingDownloadMb => models
      .where((SukoonLocalModelV35 m) => downloadStateOf(m.id).owesBytes)
      .fold<int>(0, (int s, SukoonLocalModelV35 m) => s + remainingMbOf(m.id));

  /// Budget use in exact permille; can pass 1000, and then
  /// [overBudgetMb] says by how much instead of hiding it.
  int get storageUsedPermille =>
      sukoonPermilleV35(downloadedMbTotal, storageBudgetMb);

  int get overBudgetMb => downloadedMbTotal > storageBudgetMb
      ? downloadedMbTotal - storageBudgetMb
      : 0;

  int get budgetHeadroomMb => storageBudgetMb > downloadedMbTotal
      ? storageBudgetMb - downloadedMbTotal
      : 0;

  bool get withinBudget => overBudgetMb == 0;

  /// Models whose declared speed was measured, estimated, or
  /// is unknown — counted, so the honesty split is visible.
  int countBySpeedBasis(SukoonModelSpeedBasisV35 basis) =>
      models.where((SukoonLocalModelV35 m) => m.speedBasis == basis).length;

  /// Smallest ready model by declared size, or null. The calm
  /// default suggestion is the one that costs least storage.
  SukoonLocalModelV35? get smallestReady {
    SukoonLocalModelV35? best;
    for (final SukoonLocalModelV35 m in readyModels) {
      if (best == null || m.sizeMb < best.sizeMb) best = m;
    }
    return best;
  }

  // Prompt history ---------------------------------------------------------
  int get promptCount => promptHistory.length;

  int get totalPromptTokens => promptHistory.fold<int>(
    0,
    (int s, SukoonPromptRecordV35 p) => s + p.promptTokens,
  );

  int get totalResponseTokens => promptHistory.fold<int>(
    0,
    (int s, SukoonPromptRecordV35 p) => s + p.responseTokens,
  );

  int get totalElapsedMs => promptHistory.fold<int>(
    0,
    (int s, SukoonPromptRecordV35 p) => s + p.elapsedMs,
  );

  /// Overall measured speed: all response tokens over all
  /// elapsed time, floored. Weighted by construction — a long
  /// slow run counts more than a short fast one, as it should.
  int get overallMeasuredTokensPerSecond =>
      totalElapsedMs <= 0 ? 0 : totalResponseTokens * 1000 ~/ totalElapsedMs;

  int promptCountFor(String modelId) => promptHistory
      .where((SukoonPromptRecordV35 p) => p.modelId == modelId)
      .length;

  SukoonLocalAiStateV35 copyWith({
    Map<String, SukoonModelDownloadStateV35>? downloadStateById,
    Map<String, int>? downloadedMbById,
    String? activeModelId,
    bool clearActive = false,
    List<SukoonPromptRecordV35>? promptHistory,
  }) => SukoonLocalAiStateV35(
    models: models,
    downloadStateById: downloadStateById ?? this.downloadStateById,
    downloadedMbById: downloadedMbById ?? this.downloadedMbById,
    activeModelId: clearActive ? null : (activeModelId ?? this.activeModelId),
    promptHistory: promptHistory ?? this.promptHistory,
    storageBudgetMb: storageBudgetMb,
    maxPromptHistory: maxPromptHistory,
  );

  List<String> get copyLines => <String>[
    'الذكاء المحلي · ${sukoonFormatIntArV35(models.length)} نماذج '
        'في الكتالوج، جاهز منها ${sukoonFormatIntArV35(readyCount)} '
        'على الجهاز',
    'المتنزّل فعليًا ${sukoonFormatMbArV35(downloadedMbTotal)} من '
        'ميزانية ${sukoonFormatMbArV35(storageBudgetMb)} '
        '(${sukoonFormatPermilleArV35(storageUsedPermille)})، '
        'والكتالوج كله ${sukoonFormatMbArV35(catalogMb)}',
    'لسه مديون بتنزيل ${sukoonFormatMbArV35(remainingDownloadMb)} '
        'من تنزيلات شغالة أو واقفة أو واقعة',
    'سرعة النماذج: مقاسة ${sukoonFormatIntArV35(countBySpeedBasis(SukoonModelSpeedBasisV35.measured))}، '
        'تقديرية ${sukoonFormatIntArV35(countBySpeedBasis(SukoonModelSpeedBasisV35.estimated))}، '
        'ومش معروفة ${sukoonFormatIntArV35(countBySpeedBasis(SukoonModelSpeedBasisV35.unknown))} '
        'من غير رقم مخترع',
    activeModel == null
        ? 'مفيش نموذج نشط مختار للتشغيل دلوقتي'
        : 'النموذج النشط: ${activeModel!.nameAr} '
              '(${activeModel!.speedLabelAr})',
    'سجل الأسئلة المحلي فيه ${sukoonFormatIntArV35(promptCount)} '
        'أسئلة، ردّت بـ${sukoonFormatIntArV35(totalResponseTokens)} '
        'رمز في ${sukoonFormatIntArV35(totalElapsedMs)} مللي ثانية '
        '— مقاسة ${sukoonFormatIntArV35(overallMeasuredTokensPerSecond)} '
        'رمز/ثانية',
    'التنزيل والتشغيل شغل المضيف اللي التطبيق يربطه؛ الكيت '
        'بتسجل اللي المضيف يبلّغه بس، ومش بتدّعي اتصال ولا تشغيل',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'models': _jsonList(models, (SukoonLocalModelV35 m) => m.toJson()),
    'downloadStateById': <String, Object?>{
      for (final String k in downloadStateById.keys.toList()..sort())
        k: downloadStateById[k]!.name,
    },
    'downloadedMbById': <String, Object?>{
      for (final String k in downloadedMbById.keys.toList()..sort())
        k: downloadedMbById[k],
    },
    'activeModelId': activeModelId,
    'promptHistory': _jsonList(
      promptHistory,
      (SukoonPromptRecordV35 p) => p.toJson(),
    ),
    'storageBudgetMb': storageBudgetMb,
    'maxPromptHistory': maxPromptHistory,
  };

  factory SukoonLocalAiStateV35.fromJson(Map<String, Object?> json) =>
      SukoonLocalAiStateV35(
        models: _fromJsonList(json['models'], SukoonLocalModelV35.fromJson),
        downloadStateById: <String, SukoonModelDownloadStateV35>{
          for (final MapEntry<String, String> e in _stringMap(
            json['downloadStateById'],
          ).entries)
            e.key: SukoonModelDownloadStateV35.values.byName(e.value),
        },
        downloadedMbById: _intMap(json['downloadedMbById']),
        activeModelId: json['activeModelId'] as String?,
        promptHistory: _fromJsonList(
          json['promptHistory'],
          SukoonPromptRecordV35.fromJson,
        ),
        storageBudgetMb: (json['storageBudgetMb']! as num).toInt(),
        maxPromptHistory: (json['maxPromptHistory'] as num?)?.toInt() ?? 50,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonLocalAiStateV35 &&
      _listEq(other.models, models) &&
      _mapEq(other.downloadStateById, downloadStateById) &&
      _mapEq(other.downloadedMbById, downloadedMbById) &&
      other.activeModelId == activeModelId &&
      _listEq(other.promptHistory, promptHistory) &&
      other.storageBudgetMb == storageBudgetMb &&
      other.maxPromptHistory == maxPromptHistory;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(models),
    activeModelId,
    Object.hashAll(promptHistory),
    storageBudgetMb,
    maxPromptHistory,
  );
}

/// Deterministic sample: ٥ نماذج — اتنين جاهزين، واحد بيتنزّل
/// عند ٤٠٠ بالألف، واحد واقف عند النص، وواحد لسه ما اتنزّلش
/// وسرعته مش معروفة. Sample data, labelled as such; model
/// names are illustrative and no host is wired.
SukoonLocalAiStateV35 sukoonLocalAiSampleV35() => SukoonLocalAiStateV35(
  models: const <SukoonLocalModelV35>[
    SukoonLocalModelV35(
      id: 'hayy-small',
      nameAr: 'نموذج الحي الصغير',
      familyAr: 'عيلة الحي',
      parameterBillionsTenths: 10,
      sizeMb: 780,
      contextTokens: 8192,
      quantizationLabelAr: 'تكميم ٤-بت',
      speedBasis: SukoonModelSpeedBasisV35.measured,
      declaredTokensPerSecond: 24,
      licenseLabelAr: 'ترخيص مفتوح معلن من المضيف',
      languagesAr: 'عربي وإنجليزي',
    ),
    SukoonLocalModelV35(
      id: 'daftar-medium',
      nameAr: 'نموذج الدفتر المتوسط',
      familyAr: 'عيلة الدفتر',
      parameterBillionsTenths: 32,
      sizeMb: 2140,
      contextTokens: 16384,
      quantizationLabelAr: 'تكميم ٤-بت',
      speedBasis: SukoonModelSpeedBasisV35.measured,
      declaredTokensPerSecond: 14,
      licenseLabelAr: 'ترخيص مفتوح معلن من المضيف',
      languagesAr: 'عربي وإنجليزي',
    ),
    SukoonLocalModelV35(
      id: 'arabic-large',
      nameAr: 'نموذج العربية الكبير',
      familyAr: 'عيلة العربية',
      parameterBillionsTenths: 70,
      sizeMb: 4680,
      contextTokens: 32768,
      quantizationLabelAr: 'تكميم ٤-بت',
      speedBasis: SukoonModelSpeedBasisV35.estimated,
      declaredTokensPerSecond: 8,
      licenseLabelAr: 'ترخيص بحثي معلن من المضيف',
      languagesAr: 'عربي أولًا',
    ),
    SukoonLocalModelV35(
      id: 'tarjama-light',
      nameAr: 'نموذج الترجمة الخفيف',
      familyAr: 'عيلة الترجمة',
      parameterBillionsTenths: 15,
      sizeMb: 1024,
      contextTokens: 4096,
      quantizationLabelAr: 'تكميم ٨-بت',
      speedBasis: SukoonModelSpeedBasisV35.unknown,
      licenseLabelAr: 'ترخيص مفتوح معلن من المضيف',
      languagesAr: 'عربي وإنجليزي وفرنساوي',
    ),
    SukoonLocalModelV35(
      id: 'code-local',
      nameAr: 'نموذج الكود المحلي',
      familyAr: 'عيلة الكود',
      parameterBillionsTenths: 30,
      sizeMb: 1980,
      contextTokens: 16384,
      quantizationLabelAr: 'تكميم ٤-بت',
      speedBasis: SukoonModelSpeedBasisV35.estimated,
      declaredTokensPerSecond: 11,
      licenseLabelAr: 'ترخيص مفتوح معلن من المضيف',
      languagesAr: 'كود وإنجليزي',
    ),
  ],
  downloadStateById: const <String, SukoonModelDownloadStateV35>{
    'hayy-small': SukoonModelDownloadStateV35.ready,
    'daftar-medium': SukoonModelDownloadStateV35.ready,
    'arabic-large': SukoonModelDownloadStateV35.downloading,
    'code-local': SukoonModelDownloadStateV35.paused,
  },
  downloadedMbById: const <String, int>{
    'hayy-small': 780,
    'daftar-medium': 2140,
    'arabic-large': 1872,
    'code-local': 990,
  },
  activeModelId: 'daftar-medium',
  promptHistory: const <SukoonPromptRecordV35>[
    SukoonPromptRecordV35(
      id: 'p1',
      modelId: 'daftar-medium',
      promptAr: 'لخّص محضر اجتماع النهارده في خمس سطور',
      promptTokens: 42,
      responseTokens: 180,
      elapsedMs: 12000,
      minutesAgo: 95,
    ),
    SukoonPromptRecordV35(
      id: 'p2',
      modelId: 'hayy-small',
      promptAr: 'اكتب عنوان قصير لملحوظة المشتريات',
      promptTokens: 18,
      responseTokens: 96,
      elapsedMs: 4000,
      minutesAgo: 60,
    ),
    SukoonPromptRecordV35(
      id: 'p3',
      modelId: 'daftar-medium',
      promptAr: 'رتّب مهام الأسبوع حسب الاستحقاق',
      promptTokens: 65,
      responseTokens: 210,
      elapsedMs: 15000,
      minutesAgo: 30,
    ),
    SukoonPromptRecordV35(
      id: 'p4',
      modelId: 'hayy-small',
      promptAr: 'حوّل القائمة دي لجدول أيام',
      promptTokens: 30,
      responseTokens: 55,
      elapsedMs: 2500,
      minutesAgo: 12,
    ),
  ],
  storageBudgetMb: 8192,
);

/// Owns the local-AI mutations. Download steps are recorded
/// host outcomes in whole megabytes; refusals are named
/// [SukoonDownloadResultV35] / [SukoonPromptRecordResultV35]
/// values, never silent no-ops.
class SukoonLocalAiControllerV35 extends ChangeNotifier {
  SukoonLocalAiControllerV35([
    SukoonLocalAiStateV35? initial,
    this.adapter = const SukoonLocalAiNoHostAdapterV35(),
  ]) : _state = initial ?? sukoonLocalAiSampleV35();

  SukoonLocalAiStateV35 _state;
  SukoonLocalAiStateV35 get state => _state;

  /// The host adapter this controller was given. The default
  /// no-host adapter provides neither download nor inference.
  final SukoonLocalAiHostAdapterV35 adapter;

  void _replace(SukoonLocalAiStateV35 next) {
    _state = next;
    notifyListeners();
  }

  SukoonLocalAiStateV35 _withDownload(
    String modelId,
    SukoonModelDownloadStateV35 state,
    int downloadedMb,
  ) => _state.copyWith(
    downloadStateById: <String, SukoonModelDownloadStateV35>{
      ..._state.downloadStateById,
      modelId: state,
    },
    downloadedMbById: <String, int>{
      ..._state.downloadedMbById,
      modelId: downloadedMb,
    },
    // Removing or un-readying the active model clears the
    // selection in the same step; the state would refuse a
    // non-ready active model anyway.
    clearActive:
        _state.activeModelId == modelId &&
        state != SukoonModelDownloadStateV35.ready,
  );

  /// notDownloaded/failed → queued. A failed download keeps
  /// its partial megabytes; the queue resumes from there.
  SukoonDownloadResultV35 queueDownload(String modelId) {
    if (_state.modelById(modelId) == null) {
      return SukoonDownloadResultV35.refusedUnknownModel;
    }
    final SukoonModelDownloadStateV35 st = _state.downloadStateOf(modelId);
    if (st != SukoonModelDownloadStateV35.notDownloaded &&
        st != SukoonModelDownloadStateV35.failed) {
      return SukoonDownloadResultV35.refusedState;
    }
    _replace(
      _withDownload(
        modelId,
        SukoonModelDownloadStateV35.queued,
        _state.downloadedMbOf(modelId),
      ),
    );
    return SukoonDownloadResultV35.queued;
  }

  /// queued/paused/failed → downloading (resumed when partial
  /// megabytes are already present).
  SukoonDownloadResultV35 startDownload(String modelId) {
    if (_state.modelById(modelId) == null) {
      return SukoonDownloadResultV35.refusedUnknownModel;
    }
    final SukoonModelDownloadStateV35 st = _state.downloadStateOf(modelId);
    if (st != SukoonModelDownloadStateV35.queued &&
        st != SukoonModelDownloadStateV35.paused &&
        st != SukoonModelDownloadStateV35.failed) {
      return SukoonDownloadResultV35.refusedState;
    }
    final bool resumed = _state.downloadedMbOf(modelId) > 0;
    _replace(
      _withDownload(
        modelId,
        SukoonModelDownloadStateV35.downloading,
        _state.downloadedMbOf(modelId),
      ),
    );
    return resumed
        ? SukoonDownloadResultV35.resumed
        : SukoonDownloadResultV35.started;
  }

  /// Records [megabytes] more downloaded, clamped at the
  /// declared size; reaching it flips the model to ready in
  /// the same step. Only a downloading model can advance.
  SukoonDownloadResultV35 advanceDownload(String modelId, int megabytes) {
    final SukoonLocalModelV35? m = _state.modelById(modelId);
    if (m == null) return SukoonDownloadResultV35.refusedUnknownModel;
    if (megabytes <= 0) return SukoonDownloadResultV35.refusedStep;
    if (_state.downloadStateOf(modelId) !=
        SukoonModelDownloadStateV35.downloading) {
      return SukoonDownloadResultV35.refusedState;
    }
    final int next = math.min(
      m.sizeMb,
      _state.downloadedMbOf(modelId) + megabytes,
    );
    final bool done = next >= m.sizeMb;
    _replace(
      _withDownload(
        modelId,
        done
            ? SukoonModelDownloadStateV35.ready
            : SukoonModelDownloadStateV35.downloading,
        next,
      ),
    );
    return done
        ? SukoonDownloadResultV35.completed
        : SukoonDownloadResultV35.advanced;
  }

  SukoonDownloadResultV35 pauseDownload(String modelId) {
    if (_state.modelById(modelId) == null) {
      return SukoonDownloadResultV35.refusedUnknownModel;
    }
    if (_state.downloadStateOf(modelId) !=
        SukoonModelDownloadStateV35.downloading) {
      return SukoonDownloadResultV35.refusedState;
    }
    _replace(
      _withDownload(
        modelId,
        SukoonModelDownloadStateV35.paused,
        _state.downloadedMbOf(modelId),
      ),
    );
    return SukoonDownloadResultV35.paused;
  }

  /// Records a host-reported failure; partial megabytes stay
  /// on the ledger so a retry resumes instead of restarting.
  SukoonDownloadResultV35 failDownload(String modelId) {
    if (_state.modelById(modelId) == null) {
      return SukoonDownloadResultV35.refusedUnknownModel;
    }
    final SukoonModelDownloadStateV35 st = _state.downloadStateOf(modelId);
    if (st != SukoonModelDownloadStateV35.downloading &&
        st != SukoonModelDownloadStateV35.queued) {
      return SukoonDownloadResultV35.refusedState;
    }
    _replace(
      _withDownload(
        modelId,
        SukoonModelDownloadStateV35.failed,
        _state.downloadedMbOf(modelId),
      ),
    );
    return SukoonDownloadResultV35.failed;
  }

  /// Back to not-downloaded with zero megabytes kept. Removing
  /// the active model clears the selection with it.
  SukoonDownloadResultV35 removeDownload(String modelId) {
    if (_state.modelById(modelId) == null) {
      return SukoonDownloadResultV35.refusedUnknownModel;
    }
    if (_state.downloadStateOf(modelId) ==
        SukoonModelDownloadStateV35.notDownloaded) {
      return SukoonDownloadResultV35.refusedState;
    }
    _replace(
      _withDownload(modelId, SukoonModelDownloadStateV35.notDownloaded, 0),
    );
    return SukoonDownloadResultV35.removed;
  }

  /// Selects a ready model to run. Refused for anything not
  /// ready — the ledger will not point at a partial download.
  bool setActiveModel(String modelId) {
    if (!_state.isReady(modelId)) return false;
    if (_state.activeModelId == modelId) return true;
    _replace(_state.copyWith(activeModelId: modelId));
    return true;
  }

  bool clearActiveModel() {
    if (_state.activeModelId == null) return false;
    _replace(_state.copyWith(clearActive: true));
    return true;
  }

  /// Records a host-reported prompt run. The model must be
  /// ready: a run against a partial download is refused, not
  /// written into history as if it happened.
  SukoonPromptRecordResultV35 recordPrompt(SukoonPromptRecordV35 record) {
    if (_state.modelById(record.modelId) == null) {
      return SukoonPromptRecordResultV35.unknownModel;
    }
    if (!_state.isReady(record.modelId)) {
      return SukoonPromptRecordResultV35.modelNotReady;
    }
    if (_state.promptHistory.any(
      (SukoonPromptRecordV35 p) => p.id == record.id,
    )) {
      return SukoonPromptRecordResultV35.duplicateId;
    }
    if (record.promptTokens <= 0 ||
        record.responseTokens < 0 ||
        record.minutesAgo < 0 ||
        record.elapsedMs < 0 ||
        (record.responseTokens > 0 && record.elapsedMs <= 0)) {
      return SukoonPromptRecordResultV35.invalidCounts;
    }
    if (_state.promptHistory.length >= _state.maxPromptHistory) {
      return SukoonPromptRecordResultV35.historyFull;
    }
    _replace(
      _state.copyWith(
        promptHistory: <SukoonPromptRecordV35>[..._state.promptHistory, record],
      ),
    );
    return SukoonPromptRecordResultV35.recorded;
  }

  bool removePrompt(String promptId) {
    if (!_state.promptHistory.any(
      (SukoonPromptRecordV35 p) => p.id == promptId,
    )) {
      return false;
    }
    _replace(
      _state.copyWith(
        promptHistory: <SukoonPromptRecordV35>[
          for (final SukoonPromptRecordV35 p in _state.promptHistory)
            if (p.id != promptId) p,
        ],
      ),
    );
    return true;
  }

  /// Empties the local history. Returns how many records went.
  int clearPromptHistory() {
    final int n = _state.promptHistory.length;
    if (n == 0) return 0;
    _replace(_state.copyWith(promptHistory: const <SukoonPromptRecordV35>[]));
    return n;
  }

  void reset(SukoonLocalAiStateV35 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Privacy — permissions ledger, data inventory, tracking, export/delete
// ---------------------------------------------------------------------------

/// What the system currently allows, as recorded. `limited`
/// is its own state (selected photos, approximate location),
/// never rounded up to granted.
enum SukoonPermissionStatusV35 { granted, denied, notAsked, limited }

extension SukoonPermissionStatusV35X on SukoonPermissionStatusV35 {
  String get labelAr => switch (this) {
    SukoonPermissionStatusV35.granted => 'مسموح',
    SukoonPermissionStatusV35.denied => 'مرفوض',
    SukoonPermissionStatusV35.notAsked => 'لسه ما اتطلبش',
    SukoonPermissionStatusV35.limited => 'مسموح بحدود',
  };
}

/// Whether a permission touches sensitive data. Sensitive
/// permissions are counted separately everywhere, so a calm
/// total never hides a camera grant inside it.
enum SukoonPermissionSensitivityV35 { ordinary, sensitive }

extension SukoonPermissionSensitivityV35X on SukoonPermissionSensitivityV35 {
  String get labelAr => switch (this) {
    SukoonPermissionSensitivityV35.ordinary => 'عادي',
    SukoonPermissionSensitivityV35.sensitive => 'حساس',
  };
}

/// One permission in the ledger: what it is, why the app says
/// it needs it, its recorded status, and when it was last
/// used (null = no recorded use, said as such).
@immutable
class SukoonPermissionRecordV35 {
  const SukoonPermissionRecordV35({
    required this.id,
    required this.labelAr,
    required this.purposeAr,
    required this.status,
    required this.sensitivity,
    this.lastUsedMinutesAgo,
  });

  final String id;
  final String labelAr;

  /// The declared reason, written for the user to judge.
  final String purposeAr;
  final SukoonPermissionStatusV35 status;
  final SukoonPermissionSensitivityV35 sensitivity;

  /// Minutes since last recorded use; null when none recorded.
  final int? lastUsedMinutesAgo;

  bool get isSensitive =>
      sensitivity == SukoonPermissionSensitivityV35.sensitive;

  SukoonPermissionRecordV35 copyWith({SukoonPermissionStatusV35? status}) =>
      SukoonPermissionRecordV35(
        id: id,
        labelAr: labelAr,
        purposeAr: purposeAr,
        status: status ?? this.status,
        sensitivity: sensitivity,
        lastUsedMinutesAgo: lastUsedMinutesAgo,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'purposeAr': purposeAr,
    'status': status.name,
    'sensitivity': sensitivity.name,
    'lastUsedMinutesAgo': lastUsedMinutesAgo,
  };

  factory SukoonPermissionRecordV35.fromJson(Map<String, Object?> json) =>
      SukoonPermissionRecordV35(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        purposeAr: json['purposeAr']! as String,
        status: SukoonPermissionStatusV35.values.byName(
          json['status']! as String,
        ),
        sensitivity: SukoonPermissionSensitivityV35.values.byName(
          json['sensitivity']! as String,
        ),
        lastUsedMinutesAgo: (json['lastUsedMinutesAgo'] as num?)?.toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPermissionRecordV35 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.purposeAr == purposeAr &&
      other.status == status &&
      other.sensitivity == sensitivity &&
      other.lastUsedMinutesAgo == lastUsedMinutesAgo;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    purposeAr,
    status,
    sensitivity,
    lastUsedMinutesAgo,
  );
}

/// Data categories for the inventory and for export/delete
/// requests. A request names categories, so its scope is
/// readable before it is submitted.
enum SukoonDataCategoryV35 {
  profile,
  messages,
  media,
  location,
  usage,
  backups,
  diagnostics,
}

extension SukoonDataCategoryV35X on SukoonDataCategoryV35 {
  String get labelAr => switch (this) {
    SukoonDataCategoryV35.profile => 'الملف الشخصي',
    SukoonDataCategoryV35.messages => 'الرسائل',
    SukoonDataCategoryV35.media => 'الصور والملفات',
    SukoonDataCategoryV35.location => 'الموقع',
    SukoonDataCategoryV35.usage => 'بيانات الاستخدام',
    SukoonDataCategoryV35.backups => 'النسخ الاحتياطية',
    SukoonDataCategoryV35.diagnostics => 'بيانات الأعطال',
  };
}

/// One inventory line: exact bytes and record count for a
/// category slice, how old the oldest record is, whether it
/// is declared shared with a third party, and whether it is
/// declared encrypted at rest. Declarations are labelled as
/// declarations — this ledger records them, it cannot audit
/// a server from the phone.
@immutable
class SukoonDataInventoryItemV35 {
  const SukoonDataInventoryItemV35({
    required this.id,
    required this.category,
    required this.labelAr,
    required this.bytes,
    required this.recordCount,
    required this.oldestDaysAgo,
    required this.sharedWithThirdParty,
    required this.encryptedAtRest,
  });

  final String id;
  final SukoonDataCategoryV35 category;
  final String labelAr;

  /// Exact bytes. Never a rounded megabyte figure.
  final int bytes;
  final int recordCount;

  /// Age of the oldest record, whole days.
  final int oldestDaysAgo;

  /// Declared sharing with a third party.
  final bool sharedWithThirdParty;

  /// Declared encryption at rest.
  final bool encryptedAtRest;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'category': category.name,
    'labelAr': labelAr,
    'bytes': bytes,
    'recordCount': recordCount,
    'oldestDaysAgo': oldestDaysAgo,
    'sharedWithThirdParty': sharedWithThirdParty,
    'encryptedAtRest': encryptedAtRest,
  };

  factory SukoonDataInventoryItemV35.fromJson(Map<String, Object?> json) =>
      SukoonDataInventoryItemV35(
        id: json['id']! as String,
        category: SukoonDataCategoryV35.values.byName(
          json['category']! as String,
        ),
        labelAr: json['labelAr']! as String,
        bytes: (json['bytes']! as num).toInt(),
        recordCount: (json['recordCount']! as num).toInt(),
        oldestDaysAgo: (json['oldestDaysAgo']! as num).toInt(),
        sharedWithThirdParty: json['sharedWithThirdParty']! as bool,
        encryptedAtRest: json['encryptedAtRest']! as bool,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonDataInventoryItemV35 &&
      other.id == id &&
      other.category == category &&
      other.labelAr == labelAr &&
      other.bytes == bytes &&
      other.recordCount == recordCount &&
      other.oldestDaysAgo == oldestDaysAgo &&
      other.sharedWithThirdParty == sharedWithThirdParty &&
      other.encryptedAtRest == encryptedAtRest;

  @override
  int get hashCode => Object.hash(
    id,
    category,
    labelAr,
    bytes,
    recordCount,
    oldestDaysAgo,
    sharedWithThirdParty,
    encryptedAtRest,
  );
}

/// Tracking switches the user can see and flip. Each kind is
/// named for what it collects, not for a benefit.
enum SukoonTrackingKindV35 {
  analytics,
  adsPersonalization,
  crashReports,
  productImprovement,
}

extension SukoonTrackingKindV35X on SukoonTrackingKindV35 {
  String get labelAr => switch (this) {
    SukoonTrackingKindV35.analytics => 'قياس الاستخدام',
    SukoonTrackingKindV35.adsPersonalization => 'إعلانات مخصصة',
    SukoonTrackingKindV35.crashReports => 'تقارير الأعطال',
    SukoonTrackingKindV35.productImprovement => 'تحسين المنتج',
  };
}

/// One tracking toggle as recorded, with the plain note of
/// what leaves the device while it is on.
@immutable
class SukoonTrackingToggleV35 {
  const SukoonTrackingToggleV35({
    required this.kind,
    required this.enabled,
    required this.noteAr,
  });

  final SukoonTrackingKindV35 kind;
  final bool enabled;
  final String noteAr;

  String get labelAr => kind.labelAr;

  SukoonTrackingToggleV35 copyWith({bool? enabled}) => SukoonTrackingToggleV35(
    kind: kind,
    enabled: enabled ?? this.enabled,
    noteAr: noteAr,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'enabled': enabled,
    'noteAr': noteAr,
  };

  factory SukoonTrackingToggleV35.fromJson(Map<String, Object?> json) =>
      SukoonTrackingToggleV35(
        kind: SukoonTrackingKindV35.values.byName(json['kind']! as String),
        enabled: json['enabled']! as bool,
        noteAr: json['noteAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTrackingToggleV35 &&
      other.kind == kind &&
      other.enabled == enabled &&
      other.noteAr == noteAr;

  @override
  int get hashCode => Object.hash(kind, enabled, noteAr);
}

/// Export your data, or delete it. Two kinds, one machine.
enum SukoonPrivacyRequestKindV35 { export, delete }

extension SukoonPrivacyRequestKindV35X on SukoonPrivacyRequestKindV35 {
  String get labelAr => switch (this) {
    SukoonPrivacyRequestKindV35.export => 'تصدير بياناتي',
    SukoonPrivacyRequestKindV35.delete => 'حذف بياناتي',
  };
}

/// Request lifecycle. Terminal states (completed / rejected /
/// cancelled) have no outgoing moves; the machine in
/// [SukoonPrivacyRequestV35.canTransitionTo] is the only road.
enum SukoonPrivacyRequestStatusV35 {
  draft,
  submitted,
  inProgress,
  ready,
  completed,
  rejected,
  cancelled,
}

extension SukoonPrivacyRequestStatusV35X on SukoonPrivacyRequestStatusV35 {
  String get labelAr => switch (this) {
    SukoonPrivacyRequestStatusV35.draft => 'مسودة لسه ما اتبعتتش',
    SukoonPrivacyRequestStatusV35.submitted => 'اتبعت ومستني البدء',
    SukoonPrivacyRequestStatusV35.inProgress => 'شغال عليه',
    SukoonPrivacyRequestStatusV35.ready => 'التصدير جاهز للتنزيل',
    SukoonPrivacyRequestStatusV35.completed => 'خلص',
    SukoonPrivacyRequestStatusV35.rejected => 'اترفض مع سبب',
    SukoonPrivacyRequestStatusV35.cancelled => 'اتلغى',
  };

  bool get isTerminal => switch (this) {
    SukoonPrivacyRequestStatusV35.completed ||
    SukoonPrivacyRequestStatusV35.rejected ||
    SukoonPrivacyRequestStatusV35.cancelled => true,
    _ => false,
  };

  /// Open means the host still owes work: submitted, in
  /// progress, or an export waiting to be downloaded.
  bool get isOpen => switch (this) {
    SukoonPrivacyRequestStatusV35.submitted ||
    SukoonPrivacyRequestStatusV35.inProgress ||
    SukoonPrivacyRequestStatusV35.ready => true,
    _ => false,
  };
}

/// One export/delete request: its scope in categories, its
/// place in the state machine, and — for exports that reached
/// ready/completed — the exact byte size the host reported.
/// A delete request never carries export bytes.
@immutable
class SukoonPrivacyRequestV35 {
  const SukoonPrivacyRequestV35({
    required this.id,
    required this.kind,
    required this.status,
    required this.categories,
    required this.requestedDaysAgo,
    this.exportBytes,
    this.noteAr = '',
  });

  final String id;
  final SukoonPrivacyRequestKindV35 kind;
  final SukoonPrivacyRequestStatusV35 status;

  /// Scope: the categories this request covers. Never empty.
  final List<SukoonDataCategoryV35> categories;

  /// Whole days since the request was created.
  final int requestedDaysAgo;

  /// Host-reported export size in exact bytes; export kind
  /// only, and only once ready or completed.
  final int? exportBytes;

  final String noteAr;

  bool get isOpen => status.isOpen;
  bool get isTerminal => status.isTerminal;

  String get scopeLabelAr =>
      categories.map((SukoonDataCategoryV35 c) => c.labelAr).join('، ');

  /// The state machine, stated once and enforced by the
  /// controller: draft → submitted/cancelled; submitted →
  /// inProgress/rejected/cancelled; inProgress → ready
  /// (export only) / completed (delete only) / rejected;
  /// ready → completed/cancelled. Terminal states move
  /// nowhere, and an export cannot skip its ready step while
  /// a delete cannot pretend to have a download.
  bool canTransitionTo(SukoonPrivacyRequestStatusV35 next) {
    if (status.isTerminal || next == status) return false;
    return switch (status) {
      SukoonPrivacyRequestStatusV35.draft =>
        next == SukoonPrivacyRequestStatusV35.submitted ||
            next == SukoonPrivacyRequestStatusV35.cancelled,
      SukoonPrivacyRequestStatusV35.submitted =>
        next == SukoonPrivacyRequestStatusV35.inProgress ||
            next == SukoonPrivacyRequestStatusV35.rejected ||
            next == SukoonPrivacyRequestStatusV35.cancelled,
      SukoonPrivacyRequestStatusV35.inProgress => switch (next) {
        SukoonPrivacyRequestStatusV35.ready =>
          kind == SukoonPrivacyRequestKindV35.export,
        SukoonPrivacyRequestStatusV35.completed =>
          kind == SukoonPrivacyRequestKindV35.delete,
        SukoonPrivacyRequestStatusV35.rejected => true,
        _ => false,
      },
      SukoonPrivacyRequestStatusV35.ready =>
        next == SukoonPrivacyRequestStatusV35.completed ||
            next == SukoonPrivacyRequestStatusV35.cancelled,
      _ => false,
    };
  }

  /// Legal next states from here, in machine order.
  List<SukoonPrivacyRequestStatusV35> get legalNextStates =>
      <SukoonPrivacyRequestStatusV35>[
        for (final SukoonPrivacyRequestStatusV35 s
            in SukoonPrivacyRequestStatusV35.values)
          if (canTransitionTo(s)) s,
      ];

  SukoonPrivacyRequestV35 copyWith({
    SukoonPrivacyRequestStatusV35? status,
    int? exportBytes,
  }) => SukoonPrivacyRequestV35(
    id: id,
    kind: kind,
    status: status ?? this.status,
    categories: categories,
    requestedDaysAgo: requestedDaysAgo,
    exportBytes: exportBytes ?? this.exportBytes,
    noteAr: noteAr,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'status': status.name,
    'categories': <String>[
      for (final SukoonDataCategoryV35 c in categories) c.name,
    ],
    'requestedDaysAgo': requestedDaysAgo,
    'exportBytes': exportBytes,
    'noteAr': noteAr,
  };

  factory SukoonPrivacyRequestV35.fromJson(Map<String, Object?> json) =>
      SukoonPrivacyRequestV35(
        id: json['id']! as String,
        kind: SukoonPrivacyRequestKindV35.values.byName(
          json['kind']! as String,
        ),
        status: SukoonPrivacyRequestStatusV35.values.byName(
          json['status']! as String,
        ),
        categories: <SukoonDataCategoryV35>[
          for (final Object? e
              in (json['categories'] as List<Object?>?) ?? const <Object?>[])
            SukoonDataCategoryV35.values.byName(e! as String),
        ],
        requestedDaysAgo: (json['requestedDaysAgo']! as num).toInt(),
        exportBytes: (json['exportBytes'] as num?)?.toInt(),
        noteAr: (json['noteAr'] as String?) ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPrivacyRequestV35 &&
      other.id == id &&
      other.kind == kind &&
      other.status == status &&
      _listEq(other.categories, categories) &&
      other.requestedDaysAgo == requestedDaysAgo &&
      other.exportBytes == exportBytes &&
      other.noteAr == noteAr;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    status,
    Object.hashAll(categories),
    requestedDaysAgo,
    exportBytes,
    noteAr,
  );
}

/// Why a privacy-request move did or did not happen.
enum SukoonPrivacyRequestResultV35 {
  moved,
  created,
  unknownRequest,
  illegalTransition,
  terminalRequest,
  duplicateId,
  emptyScope,
}

extension SukoonPrivacyRequestResultV35X on SukoonPrivacyRequestResultV35 {
  String get labelAr => switch (this) {
    SukoonPrivacyRequestResultV35.moved => 'الطلب اتحرك لخطوته الجاية',
    SukoonPrivacyRequestResultV35.created => 'اتعمل طلب جديد كمسودة',
    SukoonPrivacyRequestResultV35.unknownRequest => 'الطلب مش في السجل',
    SukoonPrivacyRequestResultV35.illegalTransition =>
      'الخطوة دي مش مسموحة من حالة الطلب الحالية',
    SukoonPrivacyRequestResultV35.terminalRequest =>
      'الطلب ده خلص أو اترفض أو اتلغى — مفيش خطوة بعده',
    SukoonPrivacyRequestResultV35.duplicateId => 'في طلب مسجل بنفس المعرف',
    SukoonPrivacyRequestResultV35.emptyScope =>
      'الطلب لازم يسمي فئة بيانات واحدة على الأقل',
  };

  bool get accepted =>
      this == SukoonPrivacyRequestResultV35.moved ||
      this == SukoonPrivacyRequestResultV35.created;
}

/// Immutable privacy state: permissions, data inventory,
/// tracking toggles, export/delete requests, and how many
/// days a ready export is kept. Counts, byte totals and
/// basis-point shares are all derived here.
@immutable
class SukoonPrivacyStateV35 {
  SukoonPrivacyStateV35({
    required List<SukoonPermissionRecordV35> permissions,
    required List<SukoonDataInventoryItemV35> inventory,
    required List<SukoonTrackingToggleV35> tracking,
    List<SukoonPrivacyRequestV35> requests = const <SukoonPrivacyRequestV35>[],
    this.exportRetentionDays = 30,
  }) : permissions = List<SukoonPermissionRecordV35>.unmodifiable(permissions),
       inventory = List<SukoonDataInventoryItemV35>.unmodifiable(inventory),
       tracking = List<SukoonTrackingToggleV35>.unmodifiable(tracking),
       requests = List<SukoonPrivacyRequestV35>.unmodifiable(requests) {
    if (exportRetentionDays <= 0) {
      throw ArgumentError.value(
        exportRetentionDays,
        'exportRetentionDays',
        '≥ 1',
      );
    }
    final Set<String> permissionIds = <String>{};
    for (final SukoonPermissionRecordV35 p in permissions) {
      if (!permissionIds.add(p.id)) {
        throw ArgumentError('duplicate permission ${p.id}');
      }
      if (p.lastUsedMinutesAgo != null && p.lastUsedMinutesAgo! < 0) {
        throw ArgumentError('permission ${p.id}: negative last use');
      }
    }
    final Set<String> itemIds = <String>{};
    for (final SukoonDataInventoryItemV35 i in inventory) {
      if (!itemIds.add(i.id)) {
        throw ArgumentError('duplicate inventory item ${i.id}');
      }
      if (i.bytes < 0 || i.recordCount < 0 || i.oldestDaysAgo < 0) {
        throw ArgumentError('inventory ${i.id}: negative bytes/records/age');
      }
    }
    final Set<SukoonTrackingKindV35> kinds = <SukoonTrackingKindV35>{};
    for (final SukoonTrackingToggleV35 t in tracking) {
      if (!kinds.add(t.kind)) {
        throw ArgumentError('duplicate tracking toggle ${t.kind.name}');
      }
    }
    final Set<String> requestIds = <String>{};
    for (final SukoonPrivacyRequestV35 r in requests) {
      if (!requestIds.add(r.id)) {
        throw ArgumentError('duplicate request ${r.id}');
      }
      if (r.categories.isEmpty) {
        throw ArgumentError('request ${r.id}: empty category scope');
      }
      if (r.categories.toSet().length != r.categories.length) {
        throw ArgumentError('request ${r.id}: repeated category in scope');
      }
      if (r.requestedDaysAgo < 0) {
        throw ArgumentError('request ${r.id}: negative age');
      }
      if (r.kind == SukoonPrivacyRequestKindV35.delete &&
          r.exportBytes != null) {
        throw ArgumentError('request ${r.id}: delete carries export bytes');
      }
      if (r.exportBytes != null && r.exportBytes! < 0) {
        throw ArgumentError('request ${r.id}: negative export bytes');
      }
      if (r.exportBytes != null &&
          r.status != SukoonPrivacyRequestStatusV35.ready &&
          r.status != SukoonPrivacyRequestStatusV35.completed) {
        throw ArgumentError(
          'request ${r.id}: export bytes before the export is ready',
        );
      }
    }
  }

  /// Declared sample data (see [sukoonPrivacySampleV35]).
  factory SukoonPrivacyStateV35.demo() => sukoonPrivacySampleV35();

  final List<SukoonPermissionRecordV35> permissions;
  final List<SukoonDataInventoryItemV35> inventory;
  final List<SukoonTrackingToggleV35> tracking;
  final List<SukoonPrivacyRequestV35> requests;

  /// Days a ready export stays downloadable, as declared.
  final int exportRetentionDays;

  SukoonPermissionRecordV35? permissionById(String id) {
    for (final SukoonPermissionRecordV35 p in permissions) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonPrivacyRequestV35? requestById(String id) {
    for (final SukoonPrivacyRequestV35 r in requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  // Permissions --------------------------------------------------------------
  int countPermissions(SukoonPermissionStatusV35 status) => permissions
      .where((SukoonPermissionRecordV35 p) => p.status == status)
      .length;

  int get grantedCount => countPermissions(SukoonPermissionStatusV35.granted);
  int get deniedCount => countPermissions(SukoonPermissionStatusV35.denied);
  int get notAskedCount => countPermissions(SukoonPermissionStatusV35.notAsked);
  int get limitedCount => countPermissions(SukoonPermissionStatusV35.limited);

  int get sensitiveCount =>
      permissions.where((SukoonPermissionRecordV35 p) => p.isSensitive).length;

  /// Sensitive permissions fully granted — the number a calm
  /// total must never bury.
  int get grantedSensitiveCount => permissions
      .where(
        (SukoonPermissionRecordV35 p) =>
            p.isSensitive && p.status == SukoonPermissionStatusV35.granted,
      )
      .length;

  int get limitedSensitiveCount => permissions
      .where(
        (SukoonPermissionRecordV35 p) =>
            p.isSensitive && p.status == SukoonPermissionStatusV35.limited,
      )
      .length;

  // Inventory ----------------------------------------------------------------
  int get totalBytes => inventory.fold<int>(
    0,
    (int s, SukoonDataInventoryItemV35 i) => s + i.bytes,
  );

  int get totalRecords => inventory.fold<int>(
    0,
    (int s, SukoonDataInventoryItemV35 i) => s + i.recordCount,
  );

  int bytesInCategory(SukoonDataCategoryV35 category) => inventory
      .where((SukoonDataInventoryItemV35 i) => i.category == category)
      .fold<int>(0, (int s, SukoonDataInventoryItemV35 i) => s + i.bytes);

  int recordsInCategory(SukoonDataCategoryV35 category) => inventory
      .where((SukoonDataInventoryItemV35 i) => i.category == category)
      .fold<int>(0, (int s, SukoonDataInventoryItemV35 i) => s + i.recordCount);

  /// Category shares in enum order, largest-remainder basis
  /// points summing to exactly 10000 whenever any bytes exist
  /// (empty categories share ٠ and stay in the list).
  List<int> get categoryShareBasisPoints => sukoonBasisPointSharesV35(<int>[
    for (final SukoonDataCategoryV35 c in SukoonDataCategoryV35.values)
      bytesInCategory(c),
  ]);

  int shareBasisPointsOf(SukoonDataCategoryV35 category) =>
      categoryShareBasisPoints[category.index];

  /// Largest category by bytes, or null on an empty inventory.
  SukoonDataCategoryV35? get largestCategory {
    SukoonDataCategoryV35? best;
    int bestBytes = 0;
    for (final SukoonDataCategoryV35 c in SukoonDataCategoryV35.values) {
      final int b = bytesInCategory(c);
      if (b > bestBytes) {
        best = c;
        bestBytes = b;
      }
    }
    return best;
  }

  /// Bytes declared shared with a third party, and their exact
  /// permille of the whole inventory.
  int get sharedBytes => inventory
      .where((SukoonDataInventoryItemV35 i) => i.sharedWithThirdParty)
      .fold<int>(0, (int s, SukoonDataInventoryItemV35 i) => s + i.bytes);

  int get sharedPermille => sukoonPermilleV35(sharedBytes, totalBytes);

  /// Bytes not declared encrypted at rest, named plainly.
  int get unencryptedBytes => inventory
      .where((SukoonDataInventoryItemV35 i) => !i.encryptedAtRest)
      .fold<int>(0, (int s, SukoonDataInventoryItemV35 i) => s + i.bytes);

  int get unencryptedPermille =>
      sukoonPermilleV35(unencryptedBytes, totalBytes);

  // Tracking -----------------------------------------------------------------
  int get trackingEnabledCount =>
      tracking.where((SukoonTrackingToggleV35 t) => t.enabled).length;

  int get trackingDisabledCount => tracking.length - trackingEnabledCount;

  /// Share of toggles that are off, exact permille.
  int get trackingOffPermille =>
      sukoonPermilleV35(trackingDisabledCount, tracking.length);

  bool? trackingEnabled(SukoonTrackingKindV35 kind) {
    for (final SukoonTrackingToggleV35 t in tracking) {
      if (t.kind == kind) return t.enabled;
    }
    return null;
  }

  // Requests -----------------------------------------------------------------
  int countRequests(SukoonPrivacyRequestStatusV35 status) =>
      requests.where((SukoonPrivacyRequestV35 r) => r.status == status).length;

  int countRequestsOfKind(SukoonPrivacyRequestKindV35 kind) =>
      requests.where((SukoonPrivacyRequestV35 r) => r.kind == kind).length;

  List<SukoonPrivacyRequestV35> get openRequests => <SukoonPrivacyRequestV35>[
    for (final SukoonPrivacyRequestV35 r in requests)
      if (r.isOpen) r,
  ];

  int get openRequestCount => openRequests.length;

  /// Oldest open request by whole days, or null when none open.
  SukoonPrivacyRequestV35? get oldestOpenRequest {
    SukoonPrivacyRequestV35? best;
    for (final SukoonPrivacyRequestV35 r in openRequests) {
      if (best == null || r.requestedDaysAgo > best.requestedDaysAgo) {
        best = r;
      }
    }
    return best;
  }

  /// Exact bytes of exports that reached ready/completed.
  int get reportedExportBytes => requests.fold<int>(
    0,
    (int s, SukoonPrivacyRequestV35 r) => s + (r.exportBytes ?? 0),
  );

  /// Days left to download a ready export before the declared
  /// retention runs out; null when the request is not a ready
  /// export. Floored at zero — an expired export says ٠.
  int? exportDaysLeft(SukoonPrivacyRequestV35 request) {
    if (request.kind != SukoonPrivacyRequestKindV35.export ||
        request.status != SukoonPrivacyRequestStatusV35.ready) {
      return null;
    }
    return math.max(0, exportRetentionDays - request.requestedDaysAgo);
  }

  SukoonPrivacyStateV35 copyWith({
    List<SukoonPermissionRecordV35>? permissions,
    List<SukoonDataInventoryItemV35>? inventory,
    List<SukoonTrackingToggleV35>? tracking,
    List<SukoonPrivacyRequestV35>? requests,
  }) => SukoonPrivacyStateV35(
    permissions: permissions ?? this.permissions,
    inventory: inventory ?? this.inventory,
    tracking: tracking ?? this.tracking,
    requests: requests ?? this.requests,
    exportRetentionDays: exportRetentionDays,
  );

  List<String> get copyLines => <String>[
    'الخصوصية · ${sukoonFormatIntArV35(permissions.length)} أذونات: '
        'مسموح ${sukoonFormatIntArV35(grantedCount)}، بحدود '
        '${sukoonFormatIntArV35(limitedCount)}، مرفوض '
        '${sukoonFormatIntArV35(deniedCount)}، ولسه ما اتطلبش '
        '${sukoonFormatIntArV35(notAskedCount)}',
    'أذونات حساسة مسموحة بالكامل: '
        '${sukoonFormatIntArV35(grantedSensitiveCount)} من '
        '${sukoonFormatIntArV35(sensitiveCount)} حساسة، وبحدود '
        '${sukoonFormatIntArV35(limitedSensitiveCount)}',
    'جرد البيانات ${sukoonFormatBytesArV35(totalBytes)} في '
        '${sukoonFormatIntArV35(totalRecords)} سجل، وأكبر فئة '
        '${largestCategory?.labelAr ?? 'مفيش'} بحصة '
        '${largestCategory == null ? '٠٪' : sukoonFormatBasisPointsArV35(shareBasisPointsOf(largestCategory!))} '
        '— الحصص مجموعها مية في المية بالضبط',
    'معلن إنه بيروح لطرف تالت: ${sukoonFormatBytesArV35(sharedBytes)} '
        '(${sukoonFormatPermilleArV35(sharedPermille)})، ومش معلن '
        'تشفيره وقت الحفظ: ${sukoonFormatBytesArV35(unencryptedBytes)} '
        '(${sukoonFormatPermilleArV35(unencryptedPermille)})',
    'مفاتيح التتبع: شغال ${sukoonFormatIntArV35(trackingEnabledCount)} '
        'من ${sukoonFormatIntArV35(tracking.length)}، والمقفول '
        '${sukoonFormatPermilleArV35(trackingOffPermille)}',
    'طلبات التصدير والحذف: مفتوح '
        '${sukoonFormatIntArV35(openRequestCount)}، مسودة '
        '${sukoonFormatIntArV35(countRequests(SukoonPrivacyRequestStatusV35.draft))}، '
        'وخلص ${sukoonFormatIntArV35(countRequests(SukoonPrivacyRequestStatusV35.completed))} '
        '— كل طلب ماشي على خطوات مسماة ومفيش قفز',
    'التصدير الجاهز بيقعد ${sukoonFormatIntArV35(exportRetentionDays)} '
        'يوم للتنزيل، وحجمه المعلن بالبايت المضبوط مش تقريب',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'permissions': _jsonList(
      permissions,
      (SukoonPermissionRecordV35 p) => p.toJson(),
    ),
    'inventory': _jsonList(
      inventory,
      (SukoonDataInventoryItemV35 i) => i.toJson(),
    ),
    'tracking': _jsonList(tracking, (SukoonTrackingToggleV35 t) => t.toJson()),
    'requests': _jsonList(requests, (SukoonPrivacyRequestV35 r) => r.toJson()),
    'exportRetentionDays': exportRetentionDays,
  };

  factory SukoonPrivacyStateV35.fromJson(
    Map<String, Object?> json,
  ) => SukoonPrivacyStateV35(
    permissions: _fromJsonList(
      json['permissions'],
      SukoonPermissionRecordV35.fromJson,
    ),
    inventory: _fromJsonList(
      json['inventory'],
      SukoonDataInventoryItemV35.fromJson,
    ),
    tracking: _fromJsonList(json['tracking'], SukoonTrackingToggleV35.fromJson),
    requests: _fromJsonList(json['requests'], SukoonPrivacyRequestV35.fromJson),
    exportRetentionDays: (json['exportRetentionDays'] as num?)?.toInt() ?? 30,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonPrivacyStateV35 &&
      _listEq(other.permissions, permissions) &&
      _listEq(other.inventory, inventory) &&
      _listEq(other.tracking, tracking) &&
      _listEq(other.requests, requests) &&
      other.exportRetentionDays == exportRetentionDays;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(permissions),
    Object.hashAll(inventory),
    Object.hashAll(tracking),
    Object.hashAll(requests),
    exportRetentionDays,
  );
}

/// Deterministic sample: ٦ أذونات (حساس مسموح واحد بس)، جرد
/// ٤٠٧٬٩١٠٬١٤٤ بايت أكبره الصور والملفات، مفاتيح تتبع نصها
/// مقفول، وأربعة طلبات في أربع حالات مختلفة. Sample data,
/// labelled as such; declarations are illustrative.
SukoonPrivacyStateV35 sukoonPrivacySampleV35() => SukoonPrivacyStateV35(
  permissions: const <SukoonPermissionRecordV35>[
    SukoonPermissionRecordV35(
      id: 'camera',
      labelAr: 'الكاميرا',
      purposeAr: 'تصوير الإيصالات والمستندات لما تطلب بنفسك',
      status: SukoonPermissionStatusV35.granted,
      sensitivity: SukoonPermissionSensitivityV35.sensitive,
      lastUsedMinutesAgo: 120,
    ),
    SukoonPermissionRecordV35(
      id: 'microphone',
      labelAr: 'الميكروفون',
      purposeAr: 'ملحوظات صوتية داخل التطبيق',
      status: SukoonPermissionStatusV35.denied,
      sensitivity: SukoonPermissionSensitivityV35.sensitive,
    ),
    SukoonPermissionRecordV35(
      id: 'location',
      labelAr: 'الموقع التقريبي',
      purposeAr: 'ترتيب الفروع القريبة من حيّك، مش عنوانك بالضبط',
      status: SukoonPermissionStatusV35.limited,
      sensitivity: SukoonPermissionSensitivityV35.sensitive,
      lastUsedMinutesAgo: 45,
    ),
    SukoonPermissionRecordV35(
      id: 'notifications',
      labelAr: 'الإشعارات',
      purposeAr: 'تنبيه الاستحقاق واكتمال المزامنة',
      status: SukoonPermissionStatusV35.granted,
      sensitivity: SukoonPermissionSensitivityV35.ordinary,
      lastUsedMinutesAgo: 15,
    ),
    SukoonPermissionRecordV35(
      id: 'contacts',
      labelAr: 'جهات الاتصال',
      purposeAr: 'اختيار مستلم تحويل من دفترك',
      status: SukoonPermissionStatusV35.notAsked,
      sensitivity: SukoonPermissionSensitivityV35.sensitive,
    ),
    SukoonPermissionRecordV35(
      id: 'photos',
      labelAr: 'صور مختارة',
      purposeAr: 'الصور اللي تختارها بنفسك للإرفاق، مش المكتبة كلها',
      status: SukoonPermissionStatusV35.limited,
      sensitivity: SukoonPermissionSensitivityV35.sensitive,
      lastUsedMinutesAgo: 1440,
    ),
  ],
  inventory: const <SukoonDataInventoryItemV35>[
    SukoonDataInventoryItemV35(
      id: 'inv-profile',
      category: SukoonDataCategoryV35.profile,
      labelAr: 'بيانات الحساب والملف',
      bytes: 18432,
      recordCount: 12,
      oldestDaysAgo: 720,
      sharedWithThirdParty: false,
      encryptedAtRest: true,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-messages',
      category: SukoonDataCategoryV35.messages,
      labelAr: 'رسائل الدعم والمحادثات',
      bytes: 4812544,
      recordCount: 1284,
      oldestDaysAgo: 365,
      sharedWithThirdParty: false,
      encryptedAtRest: true,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-media',
      category: SukoonDataCategoryV35.media,
      labelAr: 'صور الإيصالات والمرفقات',
      bytes: 268435456,
      recordCount: 342,
      oldestDaysAgo: 540,
      sharedWithThirdParty: false,
      encryptedAtRest: false,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-location',
      category: SukoonDataCategoryV35.location,
      labelAr: 'سجل المواقع التقريبية',
      bytes: 98304,
      recordCount: 96,
      oldestDaysAgo: 30,
      sharedWithThirdParty: true,
      encryptedAtRest: true,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-usage',
      category: SukoonDataCategoryV35.usage,
      labelAr: 'أحداث الاستخدام المجمعة',
      bytes: 262144,
      recordCount: 2048,
      oldestDaysAgo: 90,
      sharedWithThirdParty: true,
      encryptedAtRest: true,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-backups',
      category: SukoonDataCategoryV35.backups,
      labelAr: 'نسخ احتياطية مشفرة',
      bytes: 134217728,
      recordCount: 4,
      oldestDaysAgo: 14,
      sharedWithThirdParty: false,
      encryptedAtRest: true,
    ),
    SukoonDataInventoryItemV35(
      id: 'inv-diagnostics',
      category: SukoonDataCategoryV35.diagnostics,
      labelAr: 'تقارير أعطال مرسلة',
      bytes: 65536,
      recordCount: 128,
      oldestDaysAgo: 7,
      sharedWithThirdParty: true,
      encryptedAtRest: false,
    ),
  ],
  tracking: const <SukoonTrackingToggleV35>[
    SukoonTrackingToggleV35(
      kind: SukoonTrackingKindV35.analytics,
      enabled: false,
      noteAr: 'وهو شغال: أحداث شاشات مجمعة بتطلع من الجهاز',
    ),
    SukoonTrackingToggleV35(
      kind: SukoonTrackingKindV35.adsPersonalization,
      enabled: false,
      noteAr: 'وهو شغال: اهتماماتك بتتستخدم في اختيار الإعلانات',
    ),
    SukoonTrackingToggleV35(
      kind: SukoonTrackingKindV35.crashReports,
      enabled: true,
      noteAr: 'وهو شغال: تقرير العطل وطراز الجهاز بيتبعتوا وقت الوقوع',
    ),
    SukoonTrackingToggleV35(
      kind: SukoonTrackingKindV35.productImprovement,
      enabled: true,
      noteAr: 'وهو شغال: أزرار بتتضغط كتير بتتحسب من غير نصوصك',
    ),
  ],
  requests: const <SukoonPrivacyRequestV35>[
    SukoonPrivacyRequestV35(
      id: 'req-export-done',
      kind: SukoonPrivacyRequestKindV35.export,
      status: SukoonPrivacyRequestStatusV35.completed,
      categories: <SukoonDataCategoryV35>[
        SukoonDataCategoryV35.profile,
        SukoonDataCategoryV35.messages,
        SukoonDataCategoryV35.media,
      ],
      requestedDaysAgo: 12,
      exportBytes: 273000000,
      noteAr: 'اتنزّل واتأكد من فتحه',
    ),
    SukoonPrivacyRequestV35(
      id: 'req-delete-location',
      kind: SukoonPrivacyRequestKindV35.delete,
      status: SukoonPrivacyRequestStatusV35.inProgress,
      categories: <SukoonDataCategoryV35>[
        SukoonDataCategoryV35.location,
        SukoonDataCategoryV35.diagnostics,
      ],
      requestedDaysAgo: 2,
      noteAr: 'المضيف بلّغ إنه بدأ الحذف',
    ),
    SukoonPrivacyRequestV35(
      id: 'req-export-ready',
      kind: SukoonPrivacyRequestKindV35.export,
      status: SukoonPrivacyRequestStatusV35.ready,
      categories: <SukoonDataCategoryV35>[
        SukoonDataCategoryV35.messages,
        SukoonDataCategoryV35.usage,
      ],
      requestedDaysAgo: 1,
      exportBytes: 5100000,
      noteAr: 'جاهز للتنزيل من امبارح',
    ),
    SukoonPrivacyRequestV35(
      id: 'req-delete-backups',
      kind: SukoonPrivacyRequestKindV35.delete,
      status: SukoonPrivacyRequestStatusV35.draft,
      categories: <SukoonDataCategoryV35>[SukoonDataCategoryV35.backups],
      requestedDaysAgo: 0,
      noteAr: 'مسودة لسه بتتراجع قبل البعت',
    ),
  ],
  exportRetentionDays: 30,
);

/// Owns the privacy mutations: permission statuses, tracking
/// toggles, and request moves along the state machine.
/// Illegal moves are refused by name; a completed delete is
/// recorded when the host reports it, never assumed here.
class SukoonPrivacyControllerV35 extends ChangeNotifier {
  SukoonPrivacyControllerV35([SukoonPrivacyStateV35? initial])
    : _state = initial ?? sukoonPrivacySampleV35();

  SukoonPrivacyStateV35 _state;
  SukoonPrivacyStateV35 get state => _state;

  void _replace(SukoonPrivacyStateV35 next) {
    _state = next;
    notifyListeners();
  }

  /// Records a permission status change (the system prompt is
  /// the host's; this ledger keeps the outcome).
  bool setPermissionStatus(String id, SukoonPermissionStatusV35 status) {
    final SukoonPermissionRecordV35? p = _state.permissionById(id);
    if (p == null || p.status == status) return false;
    _replace(
      _state.copyWith(
        permissions: <SukoonPermissionRecordV35>[
          for (final SukoonPermissionRecordV35 x in _state.permissions)
            if (x.id == id) x.copyWith(status: status) else x,
        ],
      ),
    );
    return true;
  }

  bool setTracking(SukoonTrackingKindV35 kind, bool enabled) {
    if (_state.trackingEnabled(kind) == null) return false;
    if (_state.trackingEnabled(kind) == enabled) return false;
    _replace(
      _state.copyWith(
        tracking: <SukoonTrackingToggleV35>[
          for (final SukoonTrackingToggleV35 t in _state.tracking)
            if (t.kind == kind) t.copyWith(enabled: enabled) else t,
        ],
      ),
    );
    return true;
  }

  bool toggleTracking(SukoonTrackingKindV35 kind) {
    final bool? current = _state.trackingEnabled(kind);
    if (current == null) return false;
    return setTracking(kind, !current);
  }

  /// Creates a draft request. Nothing is submitted until
  /// [moveRequest] takes it to submitted — the scope stays
  /// reviewable while it is a draft.
  SukoonPrivacyRequestResultV35 createRequest({
    required String id,
    required SukoonPrivacyRequestKindV35 kind,
    required List<SukoonDataCategoryV35> categories,
    String noteAr = '',
  }) {
    if (_state.requestById(id) != null) {
      return SukoonPrivacyRequestResultV35.duplicateId;
    }
    if (categories.isEmpty || categories.toSet().length != categories.length) {
      return SukoonPrivacyRequestResultV35.emptyScope;
    }
    _replace(
      _state.copyWith(
        requests: <SukoonPrivacyRequestV35>[
          ..._state.requests,
          SukoonPrivacyRequestV35(
            id: id,
            kind: kind,
            status: SukoonPrivacyRequestStatusV35.draft,
            categories: List<SukoonDataCategoryV35>.unmodifiable(categories),
            requestedDaysAgo: 0,
            noteAr: noteAr,
          ),
        ],
      ),
    );
    return SukoonPrivacyRequestResultV35.created;
  }

  /// Moves a request along the machine. Moving an export to
  /// ready may carry the host-reported [exportBytes]; the
  /// state refuses bytes anywhere else.
  SukoonPrivacyRequestResultV35 moveRequest(
    String id,
    SukoonPrivacyRequestStatusV35 next, {
    int? exportBytes,
  }) {
    final SukoonPrivacyRequestV35? r = _state.requestById(id);
    if (r == null) return SukoonPrivacyRequestResultV35.unknownRequest;
    if (r.isTerminal) return SukoonPrivacyRequestResultV35.terminalRequest;
    if (!r.canTransitionTo(next)) {
      return SukoonPrivacyRequestResultV35.illegalTransition;
    }
    _replace(
      _state.copyWith(
        requests: <SukoonPrivacyRequestV35>[
          for (final SukoonPrivacyRequestV35 x in _state.requests)
            if (x.id == id)
              x.copyWith(status: next, exportBytes: exportBytes)
            else
              x,
        ],
      ),
    );
    return SukoonPrivacyRequestResultV35.moved;
  }

  SukoonPrivacyRequestResultV35 submitRequest(String id) =>
      moveRequest(id, SukoonPrivacyRequestStatusV35.submitted);

  SukoonPrivacyRequestResultV35 cancelRequest(String id) =>
      moveRequest(id, SukoonPrivacyRequestStatusV35.cancelled);

  /// Records host-reported inventory bytes for one line (the
  /// host measures; the ledger keeps the exact figure).
  bool updateInventoryBytes(String id, int bytes, {int? recordCount}) {
    if (bytes < 0 || (recordCount != null && recordCount < 0)) return false;
    bool found = false;
    final List<SukoonDataInventoryItemV35> next = <SukoonDataInventoryItemV35>[
      for (final SukoonDataInventoryItemV35 i in _state.inventory)
        if (i.id == id)
          () {
            found = true;
            return SukoonDataInventoryItemV35(
              id: i.id,
              category: i.category,
              labelAr: i.labelAr,
              bytes: bytes,
              recordCount: recordCount ?? i.recordCount,
              oldestDaysAgo: i.oldestDaysAgo,
              sharedWithThirdParty: i.sharedWithThirdParty,
              encryptedAtRest: i.encryptedAtRest,
            );
          }()
        else
          i,
    ];
    if (!found) return false;
    _replace(_state.copyWith(inventory: next));
    return true;
  }

  void reset(SukoonPrivacyStateV35 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Offline — sync queue, conflicts, storage budget, retry backoff
// ---------------------------------------------------------------------------

/// What a queued change does when it reaches the server.
enum SukoonSyncItemKindV35 { create, update, delete, upload }

extension SukoonSyncItemKindV35X on SukoonSyncItemKindV35 {
  String get labelAr => switch (this) {
    SukoonSyncItemKindV35.create => 'إنشاء',
    SukoonSyncItemKindV35.update => 'تعديل',
    SukoonSyncItemKindV35.delete => 'حذف',
    SukoonSyncItemKindV35.upload => 'رفع ملف',
  };
}

/// Where a sync item sits. Everything except `done` is still
/// owed to the server and counted in the pending totals.
enum SukoonSyncItemStatusV35 { queued, sending, failed, conflict, done }

extension SukoonSyncItemStatusV35X on SukoonSyncItemStatusV35 {
  String get labelAr => switch (this) {
    SukoonSyncItemStatusV35.queued => 'مستني دوره',
    SukoonSyncItemStatusV35.sending => 'بيتبعت دلوقتي',
    SukoonSyncItemStatusV35.failed => 'وقع ومستني إعادة',
    SukoonSyncItemStatusV35.conflict => 'متعارض ومستني قرارك',
    SukoonSyncItemStatusV35.done => 'وصل واتأكد',
  };

  bool get isPending => this != SukoonSyncItemStatusV35.done;
}

/// One queued change: exact payload bytes, attempts so far,
/// and how long it has been waiting. `done` items stay in the
/// ledger as the receipt; pending figures exclude them.
@immutable
class SukoonSyncItemV35 {
  const SukoonSyncItemV35({
    required this.id,
    required this.labelAr,
    required this.kind,
    required this.status,
    required this.bytes,
    required this.attempts,
    required this.queuedMinutesAgo,
    required this.entityLabelAr,
  });

  final String id;
  final String labelAr;
  final SukoonSyncItemKindV35 kind;
  final SukoonSyncItemStatusV35 status;

  /// Exact payload bytes that will go over the wire.
  final int bytes;

  /// Send attempts already made. A failed item at the cap is
  /// exhausted and named so, not retried forever.
  final int attempts;

  /// Whole minutes since the change was queued.
  final int queuedMinutesAgo;

  /// What the change touches, e.g. «ملحوظة الاجتماع».
  final String entityLabelAr;

  bool get isPending => status.isPending;

  SukoonSyncItemV35 copyWith({
    SukoonSyncItemStatusV35? status,
    int? attempts,
  }) => SukoonSyncItemV35(
    id: id,
    labelAr: labelAr,
    kind: kind,
    status: status ?? this.status,
    bytes: bytes,
    attempts: attempts ?? this.attempts,
    queuedMinutesAgo: queuedMinutesAgo,
    entityLabelAr: entityLabelAr,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'kind': kind.name,
    'status': status.name,
    'bytes': bytes,
    'attempts': attempts,
    'queuedMinutesAgo': queuedMinutesAgo,
    'entityLabelAr': entityLabelAr,
  };

  factory SukoonSyncItemV35.fromJson(Map<String, Object?> json) =>
      SukoonSyncItemV35(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        kind: SukoonSyncItemKindV35.values.byName(json['kind']! as String),
        status: SukoonSyncItemStatusV35.values.byName(
          json['status']! as String,
        ),
        bytes: (json['bytes']! as num).toInt(),
        attempts: (json['attempts']! as num).toInt(),
        queuedMinutesAgo: (json['queuedMinutesAgo']! as num).toInt(),
        entityLabelAr: json['entityLabelAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSyncItemV35 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.kind == kind &&
      other.status == status &&
      other.bytes == bytes &&
      other.attempts == attempts &&
      other.queuedMinutesAgo == queuedMinutesAgo &&
      other.entityLabelAr == entityLabelAr;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    kind,
    status,
    bytes,
    attempts,
    queuedMinutesAgo,
    entityLabelAr,
  );
}

/// How a conflict can be settled. `mergeBoth` exists only
/// where the host declares merging supported for that record;
/// `decideLater` is recorded as a choice but counts as still
/// undecided, because it is.
enum SukoonConflictChoiceV35 { keepLocal, keepRemote, mergeBoth, decideLater }

extension SukoonConflictChoiceV35X on SukoonConflictChoiceV35 {
  String get labelAr => switch (this) {
    SukoonConflictChoiceV35.keepLocal => 'خلي نسخة الجهاز',
    SukoonConflictChoiceV35.keepRemote => 'خلي نسخة الخادم',
    SukoonConflictChoiceV35.mergeBoth => 'ادمج النسختين',
    SukoonConflictChoiceV35.decideLater => 'قرر بعدين',
  };

  String get noteAr => switch (this) {
    SukoonConflictChoiceV35.keepLocal =>
      'نسخة الجهاز بتكتب فوق الخادم في المزامنة الجاية',
    SukoonConflictChoiceV35.keepRemote =>
      'تعديل الجهاز بيترمي ونسخة الخادم بتفضل',
    SukoonConflictChoiceV35.mergeBoth =>
      'المضيف بيجمع النسختين — متاح بس لما يعلن إنه يقدر',
    SukoonConflictChoiceV35.decideLater =>
      'التعارض بيفضل مفتوح ومحسوب ضمن اللي لسه ما اتقررش',
  };

  bool get isDecision => this != SukoonConflictChoiceV35.decideLater;
}

/// One conflict: the local and remote versions with exact
/// bytes and ages, whether merging is declared supported, and
/// the choice recorded so far (null = nobody chose yet). A
/// decided conflict still sits on its queue item until the
/// host applies the choice and reports the item done.
@immutable
class SukoonSyncConflictV35 {
  const SukoonSyncConflictV35({
    required this.id,
    required this.itemId,
    required this.labelAr,
    required this.localBytes,
    required this.remoteBytes,
    required this.localMinutesAgo,
    required this.remoteMinutesAgo,
    required this.mergeSupported,
    this.choice,
  });

  final String id;

  /// The queue item this conflict blocks (status conflict).
  final String itemId;
  final String labelAr;
  final int localBytes;
  final int remoteBytes;

  /// Age of each version in whole minutes.
  final int localMinutesAgo;
  final int remoteMinutesAgo;

  /// Host-declared: can these two versions be merged at all?
  final bool mergeSupported;

  final SukoonConflictChoiceV35? choice;

  bool get isDecided => choice != null && choice!.isDecision;
  bool get isUndecided => !isDecided;

  /// Byte difference, local minus remote, signed and exact.
  int get byteDelta => localBytes - remoteBytes;

  SukoonSyncConflictV35 copyWith({SukoonConflictChoiceV35? choice}) =>
      SukoonSyncConflictV35(
        id: id,
        itemId: itemId,
        labelAr: labelAr,
        localBytes: localBytes,
        remoteBytes: remoteBytes,
        localMinutesAgo: localMinutesAgo,
        remoteMinutesAgo: remoteMinutesAgo,
        mergeSupported: mergeSupported,
        choice: choice ?? this.choice,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'itemId': itemId,
    'labelAr': labelAr,
    'localBytes': localBytes,
    'remoteBytes': remoteBytes,
    'localMinutesAgo': localMinutesAgo,
    'remoteMinutesAgo': remoteMinutesAgo,
    'mergeSupported': mergeSupported,
    'choice': choice?.name,
  };

  factory SukoonSyncConflictV35.fromJson(Map<String, Object?> json) =>
      SukoonSyncConflictV35(
        id: json['id']! as String,
        itemId: json['itemId']! as String,
        labelAr: json['labelAr']! as String,
        localBytes: (json['localBytes']! as num).toInt(),
        remoteBytes: (json['remoteBytes']! as num).toInt(),
        localMinutesAgo: (json['localMinutesAgo']! as num).toInt(),
        remoteMinutesAgo: (json['remoteMinutesAgo']! as num).toInt(),
        mergeSupported: json['mergeSupported']! as bool,
        choice: json['choice'] == null
            ? null
            : SukoonConflictChoiceV35.values.byName(json['choice']! as String),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSyncConflictV35 &&
      other.id == id &&
      other.itemId == itemId &&
      other.labelAr == labelAr &&
      other.localBytes == localBytes &&
      other.remoteBytes == remoteBytes &&
      other.localMinutesAgo == localMinutesAgo &&
      other.remoteMinutesAgo == remoteMinutesAgo &&
      other.mergeSupported == mergeSupported &&
      other.choice == choice;

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    labelAr,
    localBytes,
    remoteBytes,
    localMinutesAgo,
    remoteMinutesAgo,
    mergeSupported,
    choice,
  );
}

/// One storage bucket: exact bytes in use and its declared
/// share of the budget in basis points. The declared shares
/// across buckets must sum to exactly 10000 — the state
/// refuses a budget that adds to 99.9%.
@immutable
class SukoonStorageBucketV35 {
  const SukoonStorageBucketV35({
    required this.id,
    required this.labelAr,
    required this.bytes,
    required this.budgetBasisPoints,
  });

  final String id;
  final String labelAr;

  /// Exact bytes currently stored in this bucket.
  final int bytes;

  /// Declared budget share, basis points of the total budget.
  final int budgetBasisPoints;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'bytes': bytes,
    'budgetBasisPoints': budgetBasisPoints,
  };

  factory SukoonStorageBucketV35.fromJson(Map<String, Object?> json) =>
      SukoonStorageBucketV35(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        bytes: (json['bytes']! as num).toInt(),
        budgetBasisPoints: (json['budgetBasisPoints']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonStorageBucketV35 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.bytes == bytes &&
      other.budgetBasisPoints == budgetBasisPoints;

  @override
  int get hashCode => Object.hash(id, labelAr, bytes, budgetBasisPoints);
}

/// Why a sync-queue action did or did not happen.
enum SukoonSyncResultV35 {
  enqueued,
  sending,
  done,
  failedRecorded,
  requeued,
  conflictResolved,
  clearedDone,
  refusedUnknownItem,
  refusedState,
  refusedDuplicate,
  refusedQueueFull,
  refusedExhausted,
  refusedMergeUnsupported,
  refusedUnknownConflict,
}

extension SukoonSyncResultV35X on SukoonSyncResultV35 {
  String get labelAr => switch (this) {
    SukoonSyncResultV35.enqueued => 'اتضاف لطابور المزامنة',
    SukoonSyncResultV35.sending => 'بيتبعت دلوقتي',
    SukoonSyncResultV35.done => 'وصل واتأكد من الخادم',
    SukoonSyncResultV35.failedRecorded => 'اتسجل إن الإرسال وقع',
    SukoonSyncResultV35.requeued => 'رجع للطابور لمحاولة جديدة',
    SukoonSyncResultV35.conflictResolved => 'اتسجل قرار التعارض',
    SukoonSyncResultV35.clearedDone => 'اتشالت العناصر اللي وصلت من السجل',
    SukoonSyncResultV35.refusedUnknownItem => 'العنصر مش في الطابور',
    SukoonSyncResultV35.refusedState =>
      'حالة العنصر الحالية ما تسمحش بالخطوة دي',
    SukoonSyncResultV35.refusedDuplicate => 'في عنصر مسجل بنفس المعرف',
    SukoonSyncResultV35.refusedQueueFull =>
      'الطابور مليان — خلّص اللي فيه الأول',
    SukoonSyncResultV35.refusedExhausted =>
      'المحاولات خلصت — العنصر ده محتاج قرار مش إعادة تلقائية',
    SukoonSyncResultV35.refusedMergeUnsupported =>
      'المضيف ما أعلنش دمج للسجل ده، فالدمج مش اختيار حقيقي',
    SukoonSyncResultV35.refusedUnknownConflict => 'التعارض مش في السجل',
  };

  bool get accepted => switch (this) {
    SukoonSyncResultV35.refusedUnknownItem ||
    SukoonSyncResultV35.refusedState ||
    SukoonSyncResultV35.refusedDuplicate ||
    SukoonSyncResultV35.refusedQueueFull ||
    SukoonSyncResultV35.refusedExhausted ||
    SukoonSyncResultV35.refusedMergeUnsupported ||
    SukoonSyncResultV35.refusedUnknownConflict => false,
    _ => true,
  };
}

/// Immutable offline state: the sync queue, its conflicts, the
/// storage buckets against a total budget, and the retry
/// backoff parameters. Counts and bytes per status, actual
/// storage shares, budget variance and the backoff schedule
/// are all derived in exact integers.
@immutable
class SukoonOfflineStateV35 {
  SukoonOfflineStateV35({
    required List<SukoonSyncItemV35> items,
    List<SukoonSyncConflictV35> conflicts = const <SukoonSyncConflictV35>[],
    required List<SukoonStorageBucketV35> buckets,
    required this.totalBudgetBytes,
    this.backoffBaseSeconds = 30,
    this.backoffCapSeconds = 900,
    this.maxAttempts = 5,
    this.maxQueueSize = 50,
  }) : items = List<SukoonSyncItemV35>.unmodifiable(items),
       conflicts = List<SukoonSyncConflictV35>.unmodifiable(conflicts),
       buckets = List<SukoonStorageBucketV35>.unmodifiable(buckets) {
    if (totalBudgetBytes <= 0) {
      throw ArgumentError.value(totalBudgetBytes, 'totalBudgetBytes', '≥ 1');
    }
    if (backoffBaseSeconds <= 0) {
      throw ArgumentError.value(
        backoffBaseSeconds,
        'backoffBaseSeconds',
        '≥ 1',
      );
    }
    if (backoffCapSeconds < backoffBaseSeconds) {
      throw ArgumentError('backoff cap below its base');
    }
    if (maxAttempts < 1 || maxAttempts > 10) {
      throw ArgumentError.value(maxAttempts, 'maxAttempts', '1..10');
    }
    if (maxQueueSize <= 0) {
      throw ArgumentError.value(maxQueueSize, 'maxQueueSize', '≥ 1');
    }
    final Set<String> itemIds = <String>{};
    for (final SukoonSyncItemV35 i in items) {
      if (!itemIds.add(i.id)) {
        throw ArgumentError('duplicate sync item ${i.id}');
      }
      if (i.bytes < 0 || i.attempts < 0 || i.queuedMinutesAgo < 0) {
        throw ArgumentError('sync item ${i.id}: negative bytes/attempts/age');
      }
    }
    if (items.where((SukoonSyncItemV35 i) => i.isPending).length >
        maxQueueSize) {
      throw ArgumentError('pending queue longer than $maxQueueSize');
    }
    final Set<String> conflictIds = <String>{};
    for (final SukoonSyncConflictV35 c in conflicts) {
      if (!conflictIds.add(c.id)) {
        throw ArgumentError('duplicate conflict ${c.id}');
      }
      final SukoonSyncItemV35? item = itemById(c.itemId);
      if (item == null) {
        throw ArgumentError('conflict ${c.id}: unknown item ${c.itemId}');
      }
      if (item.status != SukoonSyncItemStatusV35.conflict) {
        throw ArgumentError(
          'conflict ${c.id}: item ${c.itemId} is ${item.status.name}, '
          'not conflict',
        );
      }
      if (c.localBytes < 0 ||
          c.remoteBytes < 0 ||
          c.localMinutesAgo < 0 ||
          c.remoteMinutesAgo < 0) {
        throw ArgumentError('conflict ${c.id}: negative bytes/ages');
      }
      if (c.choice == SukoonConflictChoiceV35.mergeBoth && !c.mergeSupported) {
        throw ArgumentError(
          'conflict ${c.id}: merge chosen where merging is unsupported',
        );
      }
    }
    final Set<String> bucketIds = <String>{};
    int declaredShareTotal = 0;
    for (final SukoonStorageBucketV35 b in buckets) {
      if (!bucketIds.add(b.id)) {
        throw ArgumentError('duplicate storage bucket ${b.id}');
      }
      if (b.bytes < 0 || b.budgetBasisPoints < 0) {
        throw ArgumentError('bucket ${b.id}: negative bytes/share');
      }
      declaredShareTotal += b.budgetBasisPoints;
    }
    if (buckets.isNotEmpty && declaredShareTotal != 10000) {
      throw ArgumentError(
        'declared budget shares sum to $declaredShareTotal basis '
        'points, not exactly 10000',
      );
    }
  }

  /// Declared sample data (see [sukoonOfflineSampleV35]).
  factory SukoonOfflineStateV35.demo() => sukoonOfflineSampleV35();

  final List<SukoonSyncItemV35> items;
  final List<SukoonSyncConflictV35> conflicts;
  final List<SukoonStorageBucketV35> buckets;

  /// Total storage budget in exact bytes.
  final int totalBudgetBytes;

  /// Retry backoff: first wait, doubling cap, attempt ceiling.
  final int backoffBaseSeconds;
  final int backoffCapSeconds;
  final int maxAttempts;
  final int maxQueueSize;

  SukoonSyncItemV35? itemById(String id) {
    for (final SukoonSyncItemV35 i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  SukoonSyncConflictV35? conflictById(String id) {
    for (final SukoonSyncConflictV35 c in conflicts) {
      if (c.id == id) return c;
    }
    return null;
  }

  // Queue --------------------------------------------------------------------
  int countInStatus(SukoonSyncItemStatusV35 status) =>
      items.where((SukoonSyncItemV35 i) => i.status == status).length;

  int bytesInStatus(SukoonSyncItemStatusV35 status) => items
      .where((SukoonSyncItemV35 i) => i.status == status)
      .fold<int>(0, (int s, SukoonSyncItemV35 i) => s + i.bytes);

  List<SukoonSyncItemV35> get pendingItems => <SukoonSyncItemV35>[
    for (final SukoonSyncItemV35 i in items)
      if (i.isPending) i,
  ];

  int get pendingCount => pendingItems.length;

  /// Exact bytes still owed to the server.
  int get pendingBytes =>
      pendingItems.fold<int>(0, (int s, SukoonSyncItemV35 i) => s + i.bytes);

  int get doneCount => countInStatus(SukoonSyncItemStatusV35.done);
  int get doneBytes => bytesInStatus(SukoonSyncItemStatusV35.done);
  int get queuedCount => countInStatus(SukoonSyncItemStatusV35.queued);
  int get queuedBytes => bytesInStatus(SukoonSyncItemStatusV35.queued);
  int get failedCount => countInStatus(SukoonSyncItemStatusV35.failed);
  int get failedBytes => bytesInStatus(SukoonSyncItemStatusV35.failed);

  /// Share of the whole ledger already confirmed, permille.
  int get donePermille => sukoonPermilleV35(doneCount, items.length);

  /// Next item to send: the oldest queued one. Sending,
  /// failed and conflicted items are not "next" — each waits
  /// for its own road back.
  SukoonSyncItemV35? get nextQueued {
    SukoonSyncItemV35? best;
    for (final SukoonSyncItemV35 i in items) {
      if (i.status != SukoonSyncItemStatusV35.queued) continue;
      if (best == null || i.queuedMinutesAgo > best.queuedMinutesAgo) {
        best = i;
      }
    }
    return best;
  }

  /// Longest wait among pending items, whole minutes.
  int get oldestPendingMinutesAgo => pendingItems.fold<int>(
    0,
    (int s, SukoonSyncItemV35 i) => math.max(s, i.queuedMinutesAgo),
  );

  /// Failed items that may retry automatically.
  int get retryableCount => items
      .where(
        (SukoonSyncItemV35 i) =>
            i.status == SukoonSyncItemStatusV35.failed &&
            i.attempts < maxAttempts,
      )
      .length;

  /// Failed items out of attempts — named, not silently dropped.
  int get exhaustedCount => items
      .where(
        (SukoonSyncItemV35 i) =>
            i.status == SukoonSyncItemStatusV35.failed &&
            i.attempts >= maxAttempts,
      )
      .length;

  // Conflicts ------------------------------------------------------------------
  int get undecidedConflictCount =>
      conflicts.where((SukoonSyncConflictV35 c) => c.isUndecided).length;

  int get decidedConflictCount =>
      conflicts.where((SukoonSyncConflictV35 c) => c.isDecided).length;

  int countChoice(SukoonConflictChoiceV35 choice) =>
      conflicts.where((SukoonSyncConflictV35 c) => c.choice == choice).length;

  // Storage --------------------------------------------------------------------
  int get storageUsedBytes =>
      buckets.fold<int>(0, (int s, SukoonStorageBucketV35 b) => s + b.bytes);

  /// Actual bucket shares, largest-remainder basis points
  /// summing to exactly 10000 whenever any bytes are stored.
  List<int> get actualShareBasisPoints => sukoonBasisPointSharesV35(<int>[
    for (final SukoonStorageBucketV35 b in buckets) b.bytes,
  ]);

  int actualShareBasisPointsOf(String bucketId) {
    for (int i = 0; i < buckets.length; i++) {
      if (buckets[i].id == bucketId) return actualShareBasisPoints[i];
    }
    return 0;
  }

  /// Declared shares as recorded; they sum to 10000 by
  /// construction (checked), this exposes the same list shape
  /// as [actualShareBasisPoints] for side-by-side reading.
  List<int> get declaredShareBasisPoints => <int>[
    for (final SukoonStorageBucketV35 b in buckets) b.budgetBasisPoints,
  ];

  /// Budget bytes allotted to a bucket: total × share ÷ 10000,
  /// floored. The floors can leave a few bytes unallotted;
  /// [unallottedBudgetBytes] states that remainder exactly
  /// instead of rounding a bucket up.
  int budgetBytesFor(SukoonStorageBucketV35 bucket) =>
      totalBudgetBytes * bucket.budgetBasisPoints ~/ 10000;

  int get unallottedBudgetBytes =>
      totalBudgetBytes -
      buckets.fold<int>(
        0,
        (int s, SukoonStorageBucketV35 b) => s + budgetBytesFor(b),
      );

  /// Actual minus allotted for a bucket, signed and exact.
  int varianceBytesFor(SukoonStorageBucketV35 bucket) =>
      bucket.bytes - budgetBytesFor(bucket);

  /// Budget use in exact permille; passes 1000 when over, and
  /// [overBudgetBytes] names the excess.
  int get storageUsedPermille =>
      sukoonPermilleV35(storageUsedBytes, totalBudgetBytes);

  int get overBudgetBytes => storageUsedBytes > totalBudgetBytes
      ? storageUsedBytes - totalBudgetBytes
      : 0;

  int get budgetHeadroomBytes => totalBudgetBytes > storageUsedBytes
      ? totalBudgetBytes - storageUsedBytes
      : 0;

  // Backoff --------------------------------------------------------------------
  /// Wait before retry number [attempt] (1-based): base
  /// doubling each time, capped. Whole seconds, integer math:
  /// base ٣٠ وسقف ٩٠٠ يعني ٣٠، ٦٠، ١٢٠، ٢٤٠، ٤٨٠ ثم السقف.
  int backoffDelaySecondsForAttempt(int attempt) {
    if (attempt < 1) {
      throw ArgumentError.value(attempt, 'attempt', 'must be ≥ 1');
    }
    final int shift = math.min(attempt - 1, 20);
    final int doubled = backoffBaseSeconds << shift;
    return math.min(backoffCapSeconds, doubled);
  }

  /// The full schedule for attempts 1..[maxAttempts].
  List<int> get backoffScheduleSeconds => <int>[
    for (int a = 1; a <= maxAttempts; a++) backoffDelaySecondsForAttempt(a),
  ];

  /// Total waiting if every retry is used, whole seconds.
  int get totalBackoffSeconds =>
      backoffScheduleSeconds.fold<int>(0, (int s, int v) => s + v);

  /// Wait before a failed item's next attempt, or null when it
  /// is not failed or its attempts are exhausted.
  int? nextRetryDelaySeconds(SukoonSyncItemV35 item) {
    if (item.status != SukoonSyncItemStatusV35.failed) return null;
    if (item.attempts >= maxAttempts) return null;
    return backoffDelaySecondsForAttempt(item.attempts + 1);
  }

  SukoonOfflineStateV35 copyWith({
    List<SukoonSyncItemV35>? items,
    List<SukoonSyncConflictV35>? conflicts,
    List<SukoonStorageBucketV35>? buckets,
  }) => SukoonOfflineStateV35(
    items: items ?? this.items,
    conflicts: conflicts ?? this.conflicts,
    buckets: buckets ?? this.buckets,
    totalBudgetBytes: totalBudgetBytes,
    backoffBaseSeconds: backoffBaseSeconds,
    backoffCapSeconds: backoffCapSeconds,
    maxAttempts: maxAttempts,
    maxQueueSize: maxQueueSize,
  );

  List<String> get copyLines => <String>[
    'دون اتصال · طابور المزامنة فيه '
        '${sukoonFormatIntArV35(pendingCount)} عناصر لسه ما وصلتش، '
        'حجمها ${sukoonFormatBytesArV35(pendingBytes)} بالضبط',
    'مستني دوره ${sukoonFormatIntArV35(queuedCount)} '
        '(${sukoonFormatBytesArV35(queuedBytes)})، بيتبعت '
        '${sukoonFormatIntArV35(countInStatus(SukoonSyncItemStatusV35.sending))}، '
        'وقع ${sukoonFormatIntArV35(failedCount)}، ومتعارض '
        '${sukoonFormatIntArV35(countInStatus(SukoonSyncItemStatusV35.conflict))}، '
        'ووصل واتأكد ${sukoonFormatIntArV35(doneCount)} '
        '(${sukoonFormatPermilleArV35(donePermille)} من السجل)',
    'أقدم عنصر مستني من '
        '${sukoonFormatMinutesArV35(oldestPendingMinutesAgo)}، '
        'واللي وقع ولسه له محاولات '
        '${sukoonFormatIntArV35(retryableCount)}، واللي خلصت '
        'محاولاته ${sukoonFormatIntArV35(exhaustedCount)} ومحتاج قرار',
    'تعارضات لسه ما اتقررتش '
        '${sukoonFormatIntArV35(undecidedConflictCount)} من '
        '${sukoonFormatIntArV35(conflicts.length)} — الدمج اختيار '
        'بس لما المضيف يعلن إنه يقدر عليه',
    'التخزين ${sukoonFormatBytesArV35(storageUsedBytes)} من ميزانية '
        '${sukoonFormatBytesArV35(totalBudgetBytes)} '
        '(${sukoonFormatPermilleArV35(storageUsedPermille)})'
        '${overBudgetBytes > 0 ? '، وزايد عن الميزانية بـ${sukoonFormatBytesArV35(overBudgetBytes)} معلنة مش مستخبية' : ''}',
    'حصص الميزانية المعلنة مجموعها مية في المية بالضبط، وحصص '
        'الاستخدام الفعلي محسوبة بأكبر باقي لنفس المجموع',
    'انتظار إعادة المحاولة بالثواني: '
        '${backoffScheduleSeconds.map(sukoonFormatIntArV35).join('، ')} '
        '— مجموعها ${sukoonFormatIntArV35(totalBackoffSeconds)} ثانية '
        'لو كل المحاولات اتستخدمت',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'items': _jsonList(items, (SukoonSyncItemV35 i) => i.toJson()),
    'conflicts': _jsonList(conflicts, (SukoonSyncConflictV35 c) => c.toJson()),
    'buckets': _jsonList(buckets, (SukoonStorageBucketV35 b) => b.toJson()),
    'totalBudgetBytes': totalBudgetBytes,
    'backoffBaseSeconds': backoffBaseSeconds,
    'backoffCapSeconds': backoffCapSeconds,
    'maxAttempts': maxAttempts,
    'maxQueueSize': maxQueueSize,
  };

  factory SukoonOfflineStateV35.fromJson(
    Map<String, Object?> json,
  ) => SukoonOfflineStateV35(
    items: _fromJsonList(json['items'], SukoonSyncItemV35.fromJson),
    conflicts: _fromJsonList(json['conflicts'], SukoonSyncConflictV35.fromJson),
    buckets: _fromJsonList(json['buckets'], SukoonStorageBucketV35.fromJson),
    totalBudgetBytes: (json['totalBudgetBytes']! as num).toInt(),
    backoffBaseSeconds: (json['backoffBaseSeconds'] as num?)?.toInt() ?? 30,
    backoffCapSeconds: (json['backoffCapSeconds'] as num?)?.toInt() ?? 900,
    maxAttempts: (json['maxAttempts'] as num?)?.toInt() ?? 5,
    maxQueueSize: (json['maxQueueSize'] as num?)?.toInt() ?? 50,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonOfflineStateV35 &&
      _listEq(other.items, items) &&
      _listEq(other.conflicts, conflicts) &&
      _listEq(other.buckets, buckets) &&
      other.totalBudgetBytes == totalBudgetBytes &&
      other.backoffBaseSeconds == backoffBaseSeconds &&
      other.backoffCapSeconds == backoffCapSeconds &&
      other.maxAttempts == maxAttempts &&
      other.maxQueueSize == maxQueueSize;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(items),
    Object.hashAll(conflicts),
    Object.hashAll(buckets),
    totalBudgetBytes,
    backoffBaseSeconds,
    backoffCapSeconds,
    maxAttempts,
    maxQueueSize,
  );
}

/// Deterministic sample: ١٠ عناصر — ٨ لسه ما وصلوش
/// (٥٬٢٦٤٬٨٩٦ بايت)، تعارضان واحد ما اتقررش وواحد اتقرر،
/// وتخزين زايد عن ميزانيته ومعلن بزيادته. Sample data,
/// labelled as such.
SukoonOfflineStateV35 sukoonOfflineSampleV35() => SukoonOfflineStateV35(
  items: const <SukoonSyncItemV35>[
    SukoonSyncItemV35(
      id: 's1',
      labelAr: 'ملحوظة اجتماع جديدة',
      kind: SukoonSyncItemKindV35.create,
      status: SukoonSyncItemStatusV35.queued,
      bytes: 2048,
      attempts: 0,
      queuedMinutesAgo: 42,
      entityLabelAr: 'ملحوظة الاجتماع',
    ),
    SukoonSyncItemV35(
      id: 's2',
      labelAr: 'تعديل عنوان التسليم',
      kind: SukoonSyncItemKindV35.update,
      status: SukoonSyncItemStatusV35.queued,
      bytes: 1536,
      attempts: 0,
      queuedMinutesAgo: 38,
      entityLabelAr: 'عنوان التسليم',
    ),
    SukoonSyncItemV35(
      id: 's3',
      labelAr: 'صورة إيصال الكهرباء',
      kind: SukoonSyncItemKindV35.upload,
      status: SukoonSyncItemStatusV35.queued,
      bytes: 5242880,
      attempts: 0,
      queuedMinutesAgo: 25,
      entityLabelAr: 'إيصال الكهرباء',
    ),
    SukoonSyncItemV35(
      id: 's4',
      labelAr: 'تعديل رقم الهاتف',
      kind: SukoonSyncItemKindV35.update,
      status: SukoonSyncItemStatusV35.sending,
      bytes: 4096,
      attempts: 1,
      queuedMinutesAgo: 12,
      entityLabelAr: 'بيانات الحساب',
    ),
    SukoonSyncItemV35(
      id: 's5',
      labelAr: 'قائمة مشتريات الأسبوع',
      kind: SukoonSyncItemKindV35.create,
      status: SukoonSyncItemStatusV35.failed,
      bytes: 3072,
      attempts: 2,
      queuedMinutesAgo: 90,
      entityLabelAr: 'قائمة المشتريات',
    ),
    SukoonSyncItemV35(
      id: 's6',
      labelAr: 'حذف مسودة قديمة',
      kind: SukoonSyncItemKindV35.delete,
      status: SukoonSyncItemStatusV35.failed,
      bytes: 512,
      attempts: 5,
      queuedMinutesAgo: 180,
      entityLabelAr: 'مسودة الرسالة',
    ),
    SukoonSyncItemV35(
      id: 's7',
      labelAr: 'تعديل ميزانية الشهر',
      kind: SukoonSyncItemKindV35.update,
      status: SukoonSyncItemStatusV35.conflict,
      bytes: 8192,
      attempts: 1,
      queuedMinutesAgo: 65,
      entityLabelAr: 'ميزانية الشهر',
    ),
    SukoonSyncItemV35(
      id: 's8',
      labelAr: 'ملحوظة قصيرة وصلت',
      kind: SukoonSyncItemKindV35.create,
      status: SukoonSyncItemStatusV35.done,
      bytes: 1024,
      attempts: 1,
      queuedMinutesAgo: 200,
      entityLabelAr: 'ملحوظة سريعة',
    ),
    SukoonSyncItemV35(
      id: 's9',
      labelAr: 'صورة عقد وصلت',
      kind: SukoonSyncItemKindV35.upload,
      status: SukoonSyncItemStatusV35.done,
      bytes: 1048576,
      attempts: 1,
      queuedMinutesAgo: 300,
      entityLabelAr: 'صورة العقد',
    ),
    SukoonSyncItemV35(
      id: 's10',
      labelAr: 'تعديل موعد التسليم',
      kind: SukoonSyncItemKindV35.update,
      status: SukoonSyncItemStatusV35.conflict,
      bytes: 2560,
      attempts: 0,
      queuedMinutesAgo: 55,
      entityLabelAr: 'موعد التسليم',
    ),
  ],
  conflicts: const <SukoonSyncConflictV35>[
    SukoonSyncConflictV35(
      id: 'c1',
      itemId: 's7',
      labelAr: 'ميزانية الشهر اتعدلت هنا وهناك',
      localBytes: 8192,
      remoteBytes: 6144,
      localMinutesAgo: 65,
      remoteMinutesAgo: 40,
      mergeSupported: true,
    ),
    SukoonSyncConflictV35(
      id: 'c2',
      itemId: 's10',
      labelAr: 'موعد التسليم اتغير على جهاز تاني',
      localBytes: 2560,
      remoteBytes: 2560,
      localMinutesAgo: 55,
      remoteMinutesAgo: 20,
      mergeSupported: false,
      choice: SukoonConflictChoiceV35.keepRemote,
    ),
  ],
  buckets: const <SukoonStorageBucketV35>[
    SukoonStorageBucketV35(
      id: 'documents',
      labelAr: 'المستندات والملحوظات',
      bytes: 73400320,
      budgetBasisPoints: 4000,
    ),
    SukoonStorageBucketV35(
      id: 'media',
      labelAr: 'الصور والمرفقات',
      bytes: 157286400,
      budgetBasisPoints: 3500,
    ),
    SukoonStorageBucketV35(
      id: 'cache',
      labelAr: 'ذاكرة مؤقتة',
      bytes: 31457280,
      budgetBasisPoints: 1500,
    ),
    SukoonStorageBucketV35(
      id: 'database',
      labelAr: 'قاعدة البيانات المحلية',
      bytes: 20971520,
      budgetBasisPoints: 1000,
    ),
  ],
  totalBudgetBytes: 268435456,
  backoffBaseSeconds: 30,
  backoffCapSeconds: 900,
  maxAttempts: 5,
);

/// Owns the offline mutations. Sending itself is the host's
/// network work; this controller records the queue's life —
/// enqueued, sending, confirmed, failed with its attempt
/// counted, requeued while attempts remain, conflicts decided
/// by explicit choice. Refusals are named values.
class SukoonOfflineControllerV35 extends ChangeNotifier {
  SukoonOfflineControllerV35([SukoonOfflineStateV35? initial])
    : _state = initial ?? sukoonOfflineSampleV35();

  SukoonOfflineStateV35 _state;
  SukoonOfflineStateV35 get state => _state;

  void _replace(SukoonOfflineStateV35 next) {
    _state = next;
    notifyListeners();
  }

  List<SukoonSyncItemV35> _mapItem(
    String id,
    SukoonSyncItemV35 Function(SukoonSyncItemV35) f,
  ) => <SukoonSyncItemV35>[
    for (final SukoonSyncItemV35 i in _state.items)
      if (i.id == id) f(i) else i,
  ];

  SukoonSyncResultV35 enqueue(SukoonSyncItemV35 item) {
    if (_state.itemById(item.id) != null) {
      return SukoonSyncResultV35.refusedDuplicate;
    }
    if (item.status != SukoonSyncItemStatusV35.queued ||
        item.bytes < 0 ||
        item.attempts < 0 ||
        item.queuedMinutesAgo < 0) {
      return SukoonSyncResultV35.refusedState;
    }
    if (_state.pendingCount >= _state.maxQueueSize) {
      return SukoonSyncResultV35.refusedQueueFull;
    }
    _replace(
      _state.copyWith(items: <SukoonSyncItemV35>[..._state.items, item]),
    );
    return SukoonSyncResultV35.enqueued;
  }

  /// queued → sending, counting the attempt as it starts.
  SukoonSyncResultV35 markSending(String itemId) {
    final SukoonSyncItemV35? item = _state.itemById(itemId);
    if (item == null) return SukoonSyncResultV35.refusedUnknownItem;
    if (item.status != SukoonSyncItemStatusV35.queued) {
      return SukoonSyncResultV35.refusedState;
    }
    _replace(
      _state.copyWith(
        items: _mapItem(
          itemId,
          (SukoonSyncItemV35 i) => i.copyWith(
            status: SukoonSyncItemStatusV35.sending,
            attempts: i.attempts + 1,
          ),
        ),
      ),
    );
    return SukoonSyncResultV35.sending;
  }

  /// sending → done: the host confirmed receipt. A conflicted
  /// item whose choice was decided may also be confirmed done
  /// once the host applied it — its conflict record goes with
  /// it, so the ledger never shows a conflict without its item.
  SukoonSyncResultV35 markDone(String itemId) {
    final SukoonSyncItemV35? item = _state.itemById(itemId);
    if (item == null) return SukoonSyncResultV35.refusedUnknownItem;
    final bool decidedConflict =
        item.status == SukoonSyncItemStatusV35.conflict &&
        _state.conflicts
            .where((SukoonSyncConflictV35 c) => c.itemId == itemId)
            .every((SukoonSyncConflictV35 c) => c.isDecided);
    if (item.status != SukoonSyncItemStatusV35.sending && !decidedConflict) {
      return SukoonSyncResultV35.refusedState;
    }
    _replace(
      _state.copyWith(
        items: _mapItem(
          itemId,
          (SukoonSyncItemV35 i) =>
              i.copyWith(status: SukoonSyncItemStatusV35.done),
        ),
        conflicts: <SukoonSyncConflictV35>[
          for (final SukoonSyncConflictV35 c in _state.conflicts)
            if (c.itemId != itemId) c,
        ],
      ),
    );
    return SukoonSyncResultV35.done;
  }

  /// sending → failed. The attempt was counted at send time,
  /// so failure does not count it twice.
  SukoonSyncResultV35 markFailed(String itemId) {
    final SukoonSyncItemV35? item = _state.itemById(itemId);
    if (item == null) return SukoonSyncResultV35.refusedUnknownItem;
    if (item.status != SukoonSyncItemStatusV35.sending) {
      return SukoonSyncResultV35.refusedState;
    }
    _replace(
      _state.copyWith(
        items: _mapItem(
          itemId,
          (SukoonSyncItemV35 i) =>
              i.copyWith(status: SukoonSyncItemStatusV35.failed),
        ),
      ),
    );
    return SukoonSyncResultV35.failedRecorded;
  }

  /// failed → queued while attempts remain. An exhausted item
  /// is refused by name: it needs a person's decision.
  SukoonSyncResultV35 requeue(String itemId) {
    final SukoonSyncItemV35? item = _state.itemById(itemId);
    if (item == null) return SukoonSyncResultV35.refusedUnknownItem;
    if (item.status != SukoonSyncItemStatusV35.failed) {
      return SukoonSyncResultV35.refusedState;
    }
    if (item.attempts >= _state.maxAttempts) {
      return SukoonSyncResultV35.refusedExhausted;
    }
    _replace(
      _state.copyWith(
        items: _mapItem(
          itemId,
          (SukoonSyncItemV35 i) =>
              i.copyWith(status: SukoonSyncItemStatusV35.queued),
        ),
      ),
    );
    return SukoonSyncResultV35.requeued;
  }

  /// Requeues every retryable failure; returns how many went
  /// back. Exhausted items stay failed and named.
  int requeueAllRetryable() {
    final List<String> ids = <String>[
      for (final SukoonSyncItemV35 i in _state.items)
        if (i.status == SukoonSyncItemStatusV35.failed &&
            i.attempts < _state.maxAttempts)
          i.id,
    ];
    if (ids.isEmpty) return 0;
    final Set<String> idSet = ids.toSet();
    _replace(
      _state.copyWith(
        items: <SukoonSyncItemV35>[
          for (final SukoonSyncItemV35 i in _state.items)
            if (idSet.contains(i.id))
              i.copyWith(status: SukoonSyncItemStatusV35.queued)
            else
              i,
        ],
      ),
    );
    return ids.length;
  }

  /// Records an explicit conflict choice. Merge is refused
  /// where the host did not declare it supported.
  SukoonSyncResultV35 resolveConflict(
    String conflictId,
    SukoonConflictChoiceV35 choice,
  ) {
    final SukoonSyncConflictV35? conflict = _state.conflictById(conflictId);
    if (conflict == null) {
      return SukoonSyncResultV35.refusedUnknownConflict;
    }
    if (choice == SukoonConflictChoiceV35.mergeBoth &&
        !conflict.mergeSupported) {
      return SukoonSyncResultV35.refusedMergeUnsupported;
    }
    _replace(
      _state.copyWith(
        conflicts: <SukoonSyncConflictV35>[
          for (final SukoonSyncConflictV35 c in _state.conflicts)
            if (c.id == conflictId) c.copyWith(choice: choice) else c,
        ],
      ),
    );
    return SukoonSyncResultV35.conflictResolved;
  }

  /// Drops confirmed items from the ledger; returns the count.
  int clearDone() {
    final int n = _state.doneCount;
    if (n == 0) return 0;
    _replace(
      _state.copyWith(
        items: <SukoonSyncItemV35>[
          for (final SukoonSyncItemV35 i in _state.items)
            if (i.status != SukoonSyncItemStatusV35.done) i,
        ],
      ),
    );
    return n;
  }

  void reset(SukoonOfflineStateV35 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV35(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV35 extends StatelessWidget {
  const _SectionRuleV35({
    required this.titleAr,
    required this.trailingAr,
    required this.palette,
  });

  final String titleAr;
  final String trailingAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: palette.hairline)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            trailingAr,
            textAlign: TextAlign.end,
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

/// Computed progress bar: solid track, sage fill, petal corner,
/// 86% measure for the ledger asymmetry. [fraction] is capped
/// for drawing only; labels keep the honest figure.
class _ProgressBarV35 extends StatelessWidget {
  const _ProgressBarV35({required this.fraction, required this.palette});

  final double fraction;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.86,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _petalV35(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV35(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV35 extends StatelessWidget {
  const _TapChipV35({
    super.key,
    required this.labelAr,
    required this.palette,
    required this.onTap,
    this.filled = false,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV35(20),
            border: Border.all(
              color: filled ? palette.buttonBackground : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labelAr,
                  style: SukoonTypeScaleV26.title(
                    filled ? palette.buttonForeground : palette.ink,
                  ).copyWith(fontSize: 15, height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A ledger row: title, note, trailing value, optional tap and
/// an optional chip row under it.
class _LedgerRowV35 extends StatelessWidget {
  const _LedgerRowV35({
    super.key,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.palette,
    this.chips = const <Widget>[],
    this.showHairline = true,
    this.valueAccent = false,
  });

  final String labelAr;
  final String noteAr;
  final String valueAr;
  final SukoonV28Palette palette;
  final List<Widget> chips;
  final bool showHairline;
  final bool valueAccent;

  @override
  Widget build(BuildContext context) {
    final Widget row = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(bottom: BorderSide(color: palette.hairline))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16, height: 1.8),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueAr,
                  textAlign: TextAlign.end,
                  style: SukoonTypeScaleV26.ledgerValue(
                    valueAccent ? palette.accent : palette.ink,
                  ).copyWith(fontSize: 16, height: 1.8),
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
        ],
      ),
    );
    return row;
  }
}

/// Shared kit scaffold: solid ground, island pill with the one
/// live fact, editorial header, then the kit's ledger blocks.
class _KitScaffoldV35 extends StatelessWidget {
  const _KitScaffoldV35({
    required this.palette,
    required this.islandAr,
    required this.eyebrowAr,
    required this.titleAr,
    required this.ledeAr,
    required this.numeral,
    required this.children,
  });

  final SukoonV28Palette palette;
  final String islandAr;
  final String eyebrowAr;
  final String titleAr;
  final String ledeAr;
  final String numeral;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(textAr: islandAr, palette: palette),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: eyebrowAr,
              title: titleAr,
              lede: ledeAr,
              numeral: numeral,
              palette: palette,
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Base state plumbing shared by the three kits: own or borrow
/// the controller, rebuild on notify, dispose only if owned.
abstract class _KitStateV35<W extends StatefulWidget, C extends ChangeNotifier>
    extends State<W> {
  late final C controller;
  late final bool _owns;

  C createController();
  C? get providedController;

  @override
  void initState() {
    super.initState();
    _owns = providedController == null;
    controller = providedController ?? createController();
    controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onChanged);
    if (_owns) controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }
}

/// The local-AI kit as an interactive ledger: storage hero,
/// model rows with size/speed-basis and download chips that
/// move whole megabytes, the local prompt history with its
/// measured speed, and the host adapter's own declaration —
/// with the default no-host adapter the screen says downloads
/// and inference are not wired, because they are not.
///
/// Pass [controller] to own the state; omit it and the kit
/// runs on the declared sample internally. [onEventAr]
/// receives one Arabic line per meaningful action.
class SukoonLocalAiKitV35 extends StatefulWidget {
  const SukoonLocalAiKitV35({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonLocalAiControllerV35? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonLocalAiKitV35> createState() => _SukoonLocalAiKitV35State();
}

class _SukoonLocalAiKitV35State
    extends _KitStateV35<SukoonLocalAiKitV35, SukoonLocalAiControllerV35> {
  @override
  SukoonLocalAiControllerV35 createController() => SukoonLocalAiControllerV35();

  @override
  SukoonLocalAiControllerV35? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  List<Widget> _modelChips(
    SukoonV28Palette palette,
    SukoonLocalAiStateV35 s,
    SukoonLocalModelV35 m,
  ) {
    final SukoonModelDownloadStateV35 st = s.downloadStateOf(m.id);
    final int quarterMb = sukoonCeilDivV35(m.sizeMb, 4);
    return <Widget>[
      if (st == SukoonModelDownloadStateV35.notDownloaded ||
          st == SukoonModelDownloadStateV35.failed)
        _TapChipV35(
          key: ValueKey<String>('v35-ai-queue-${m.id}'),
          labelAr: 'حطّه في طابور التنزيل',
          palette: palette,
          onTap: () => _event(controller.queueDownload(m.id).labelAr),
        ),
      if (st == SukoonModelDownloadStateV35.queued ||
          st == SukoonModelDownloadStateV35.paused ||
          st == SukoonModelDownloadStateV35.failed)
        _TapChipV35(
          key: ValueKey<String>('v35-ai-start-${m.id}'),
          labelAr: s.downloadedMbOf(m.id) > 0
              ? 'كمّل التنزيل من مكانه'
              : 'ابدأ التنزيل',
          palette: palette,
          onTap: () => _event(controller.startDownload(m.id).labelAr),
        ),
      if (st == SukoonModelDownloadStateV35.downloading) ...<Widget>[
        _TapChipV35(
          key: ValueKey<String>('v35-ai-advance-${m.id}'),
          labelAr: 'سجّل ربع الحجم متنزّل',
          palette: palette,
          onTap: () {
            final SukoonDownloadResultV35 r = controller.advanceDownload(
              m.id,
              quarterMb,
            );
            _event(
              '${r.labelAr} — بقى '
              '${sukoonFormatPermilleArV35(controller.state.downloadPermilleOf(m.id))}',
            );
          },
        ),
        _TapChipV35(
          key: ValueKey<String>('v35-ai-pause-${m.id}'),
          labelAr: 'وقّف مؤقتًا',
          palette: palette,
          onTap: () => _event(controller.pauseDownload(m.id).labelAr),
        ),
        _TapChipV35(
          key: ValueKey<String>('v35-ai-fail-${m.id}'),
          labelAr: 'سجّل وقوع التنزيل',
          palette: palette,
          onTap: () => _event(controller.failDownload(m.id).labelAr),
        ),
      ],
      if (st == SukoonModelDownloadStateV35.ready)
        _TapChipV35(
          key: ValueKey<String>('v35-ai-activate-${m.id}'),
          labelAr: s.activeModelId == m.id ? 'ده النشط دلوقتي' : 'خلّيه النشط',
          palette: palette,
          filled: s.activeModelId == m.id,
          onTap: () {
            final bool ok = controller.setActiveModel(m.id);
            _event(
              ok
                  ? 'النموذج النشط بقى ${m.nameAr}'
                  : 'النموذج مش جاهز فما اتفعّلش',
            );
          },
        ),
      if (st != SukoonModelDownloadStateV35.notDownloaded)
        _TapChipV35(
          key: ValueKey<String>('v35-ai-remove-${m.id}'),
          labelAr: 'شيله من الجهاز',
          palette: palette,
          onTap: () => _event(controller.removeDownload(m.id).labelAr),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonLocalAiStateV35 s = controller.state;
    return _KitScaffoldV35(
      palette: palette,
      islandAr:
          'جاهز ${sukoonFormatIntArV35(s.readyCount)} من '
          '${sukoonFormatIntArV35(s.models.length)} · متنزّل '
          '${sukoonFormatMbArV35(s.downloadedMbTotal)}',
      eyebrowAr: 'سكون · الإصدار ٣٥ · الذكاء المحلي',
      titleAr: '${sukoonFormatIntArV35(s.readyCount)} نماذج جاهزة على الجهاز',
      ledeAr:
          'الأحجام بميجابايت كاملة وتقدم التنزيل بالألف المضبوط، '
          'وكل سرعة مكتوب جنبها مصدرها: مقاسة أو تقدير أو مش '
          'معروفة. التنزيل والتشغيل شغل مضيف التطبيق؛ السجل ده '
          'بيسجل اللي المضيف يبلّغه بس. بيانات تجريبية، والأزرار '
          'بتغيّر السجل فعلًا.',
      numeral: '35',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'المتنزّل فعليًا من ميزانية '
              '${sukoonFormatMbArV35(s.storageBudgetMb)}',
          value:
              '${sukoonFormatMbArV35(s.downloadedMbTotal)} '
              '(${sukoonFormatPermilleArV35(s.storageUsedPermille)})',
          caption: s.withinBudget
              ? 'فاضل في الميزانية ${sukoonFormatMbArV35(s.budgetHeadroomMb)} · '
                    'لسه مديون بتنزيل ${sukoonFormatMbArV35(s.remainingDownloadMb)}'
              : 'زايد عن الميزانية بـ${sukoonFormatMbArV35(s.overBudgetMb)} '
                    'ومعلنة بزيادتها',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV35(
          fraction: s.storageUsedPermille / 1000,
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'النماذج',
          trailingAr:
              'الكتالوج كله ${sukoonFormatMbArV35(s.catalogMb)} لو اتنزّل كله',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.models.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-model-${s.models[i].id}'),
            labelAr: s.models[i].nameAr,
            noteAr:
                '${s.models[i].parameterLabelAr} · سياق '
                '${sukoonFormatIntArV35(s.models[i].contextTokens)} رمز · '
                '${s.models[i].quantizationLabelAr} · '
                '${s.models[i].languagesAr} · '
                '${s.models[i].licenseLabelAr}. '
                '${s.models[i].speedLabelAr}',
            valueAr:
                '${s.downloadStateOf(s.models[i].id).labelAr} · '
                '${sukoonFormatMbArV35(s.downloadedMbOf(s.models[i].id))} من '
                '${sukoonFormatMbArV35(s.models[i].sizeMb)} '
                '(${sukoonFormatPermilleArV35(s.downloadPermilleOf(s.models[i].id))})',
            palette: palette,
            valueAccent: s.isReady(s.models[i].id),
            showHairline: i < s.models.length - 1,
            chips: _modelChips(palette, s, s.models[i]),
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'سجل الأسئلة المحلي',
          trailingAr:
              '${sukoonFormatIntArV35(s.promptCount)} أسئلة · مقاسة '
              '${sukoonFormatIntArV35(s.overallMeasuredTokensPerSecond)} رمز/ثانية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.promptHistory.isEmpty)
          Text(
            'السجل فاضي — مفيش أسئلة مسجلة على الجهاز ده.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.promptHistory.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-prompt-${s.promptHistory[i].id}'),
            labelAr: s.promptHistory[i].promptAr,
            noteAr:
                '${s.modelById(s.promptHistory[i].modelId)?.nameAr ?? ''} · '
                '${sukoonFormatAgeArV35(s.promptHistory[i].minutesAgo)} · '
                'سؤال ${sukoonFormatIntArV35(s.promptHistory[i].promptTokens)} رمز',
            valueAr:
                'رد ${sukoonFormatIntArV35(s.promptHistory[i].responseTokens)} رمز · '
                'مقاسة ${sukoonFormatIntArV35(s.promptHistory[i].measuredTokensPerSecond)} رمز/ثانية',
            palette: palette,
            showHairline: i < s.promptHistory.length - 1,
            chips: <Widget>[
              _TapChipV35(
                key: ValueKey<String>(
                  'v35-prompt-remove-${s.promptHistory[i].id}',
                ),
                labelAr: 'امسح السؤال ده',
                palette: palette,
                onTap: () {
                  final bool ok = controller.removePrompt(
                    s.promptHistory[i].id,
                  );
                  _event(
                    ok ? 'اتمسح السؤال من السجل المحلي' : 'السؤال مش موجود',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'المضيف',
          trailingAr: controller.adapter.hostProvidesInference
              ? 'المضيف معلن إنه يقدر يشغّل'
              : 'مفيش تشغيل معلن من مضيف',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _LedgerRowV35(
          labelAr: 'إعلان المضيف',
          noteAr: controller.adapter.hostNoteAr,
          valueAr: controller.adapter.hostProvidesDownload
              ? 'التنزيل من المضيف'
              : 'التنزيل مش مربوط',
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.activeModel == null
              ? 'مفيش نموذج نشط — فعّل جاهز الأول'
              : 'سجّل سؤالًا تجريبيًا على ${s.activeModel!.nameAr}',
          palette: palette,
          onTap: () {
            final SukoonLocalModelV35? active = s.activeModel;
            if (active == null) {
              _event('مفيش نموذج نشط يتسجل عليه سؤال');
              return;
            }
            int n = s.promptCount + 1;
            while (s.promptHistory.any(
              (SukoonPromptRecordV35 p) => p.id == 'ui-$n',
            )) {
              n++;
            }
            final SukoonPromptRecordResultV35 r = controller.recordPrompt(
              SukoonPromptRecordV35(
                id: 'ui-$n',
                modelId: active.id,
                promptAr: 'سؤال تجريبي من الواجهة',
                promptTokens: 12,
                responseTokens: 60,
                elapsedMs: 4000,
                minutesAgo: 0,
              ),
            );
            _event('${r.labelAr} — أعداد تجريبية معلنة، مش تشغيل حقيقي');
          },
        ),
      ],
    );
  }
}

/// The privacy kit as an interactive ledger: permission rows
/// with grant/deny chips, the data inventory with exact bytes
/// and basis-point shares, tracking toggles with derived
/// counts, and export/delete requests advancing along their
/// state machine one named step at a time.
class SukoonPrivacyKitV35 extends StatefulWidget {
  const SukoonPrivacyKitV35({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonPrivacyControllerV35? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonPrivacyKitV35> createState() => _SukoonPrivacyKitV35State();
}

class _SukoonPrivacyKitV35State
    extends _KitStateV35<SukoonPrivacyKitV35, SukoonPrivacyControllerV35> {
  @override
  SukoonPrivacyControllerV35 createController() => SukoonPrivacyControllerV35();

  @override
  SukoonPrivacyControllerV35? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonPrivacyStateV35 s = controller.state;
    return _KitScaffoldV35(
      palette: palette,
      islandAr:
          'حساس مسموح ${sukoonFormatIntArV35(s.grantedSensitiveCount)} · '
          'طلبات مفتوحة ${sukoonFormatIntArV35(s.openRequestCount)}',
      eyebrowAr: 'سكون · الإصدار ٣٥ · الخصوصية',
      titleAr:
          'بياناتك ${sukoonFormatBytesArV35(s.totalBytes)}، مرسومة بفئاتها',
      ledeAr:
          'الأذونات بحالتها وسببها، والجرد ببايتات مضبوطة وحصص '
          'مجموعها مية في المية بالضبط، والمشاركة والتشفير '
          'معلنين كإعلان مش كفحص. طلبات التصدير والحذف ماشية '
          'على خطوات مسماة ومفيش قفز. بيانات تجريبية.',
      numeral: '35',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'أذونات حساسة مسموحة بالكامل من '
              '${sukoonFormatIntArV35(s.sensitiveCount)} حساسة',
          value: sukoonFormatIntArV35(s.grantedSensitiveCount),
          caption:
              'مسموح ${sukoonFormatIntArV35(s.grantedCount)} · بحدود '
              '${sukoonFormatIntArV35(s.limitedCount)} · مرفوض '
              '${sukoonFormatIntArV35(s.deniedCount)} · لسه ما اتطلبش '
              '${sukoonFormatIntArV35(s.notAskedCount)}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'الأذونات',
          trailingAr: 'الحساس مكتوب حساس، وسببه جنبه',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.permissions.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-permission-${s.permissions[i].id}'),
            labelAr:
                '${s.permissions[i].labelAr}'
                '${s.permissions[i].isSensitive ? ' · حساس' : ''}',
            noteAr:
                '${s.permissions[i].purposeAr} · آخر استخدام: '
                '${s.permissions[i].lastUsedMinutesAgo == null ? 'مفيش مسجل' : sukoonFormatAgeArV35(s.permissions[i].lastUsedMinutesAgo!)}',
            valueAr: s.permissions[i].status.labelAr,
            palette: palette,
            valueAccent:
                s.permissions[i].status == SukoonPermissionStatusV35.granted,
            showHairline: i < s.permissions.length - 1,
            chips: <Widget>[
              if (s.permissions[i].status != SukoonPermissionStatusV35.granted)
                _TapChipV35(
                  key: ValueKey<String>('v35-grant-${s.permissions[i].id}'),
                  labelAr: 'سجّل إنه مسموح',
                  palette: palette,
                  onTap: () {
                    controller.setPermissionStatus(
                      s.permissions[i].id,
                      SukoonPermissionStatusV35.granted,
                    );
                    _event(
                      '${s.permissions[i].labelAr} بقى مسموح في السجل — '
                      'طلب النظام نفسه شغل المضيف',
                    );
                  },
                ),
              if (s.permissions[i].status != SukoonPermissionStatusV35.denied)
                _TapChipV35(
                  key: ValueKey<String>('v35-deny-${s.permissions[i].id}'),
                  labelAr: 'سجّل إنه مرفوض',
                  palette: palette,
                  onTap: () {
                    controller.setPermissionStatus(
                      s.permissions[i].id,
                      SukoonPermissionStatusV35.denied,
                    );
                    _event('${s.permissions[i].labelAr} بقى مرفوض في السجل');
                  },
                ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'جرد البيانات',
          trailingAr:
              '${sukoonFormatIntArV35(s.totalRecords)} سجل · الحصص '
              'مجموعها مية في المية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (final SukoonDataCategoryV35 c in SukoonDataCategoryV35.values)
          if (s.bytesInCategory(c) > 0 || s.recordsInCategory(c) > 0)
            _LedgerRowV35(
              key: ValueKey<String>('v35-inventory-${c.name}'),
              labelAr: c.labelAr,
              noteAr:
                  '${sukoonFormatIntArV35(s.recordsInCategory(c))} سجل · '
                  'حصة ${sukoonFormatBasisPointsArV35(s.shareBasisPointsOf(c))}',
              valueAr: sukoonFormatBytesArV35(s.bytesInCategory(c)),
              palette: palette,
            ),
        _LedgerRowV35(
          labelAr: 'معلن إنه بيروح لطرف تالت',
          noteAr:
              'ومش معلن تشفيره وقت الحفظ: '
              '${sukoonFormatBytesArV35(s.unencryptedBytes)} '
              '(${sukoonFormatPermilleArV35(s.unencryptedPermille)}) — '
              'دي إعلانات المضيف، السجل بيوريها مش بيفتش وراها',
          valueAr:
              '${sukoonFormatBytesArV35(s.sharedBytes)} '
              '(${sukoonFormatPermilleArV35(s.sharedPermille)})',
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'مفاتيح التتبع',
          trailingAr:
              'شغال ${sukoonFormatIntArV35(s.trackingEnabledCount)} من '
              '${sukoonFormatIntArV35(s.tracking.length)} · المقفول '
              '${sukoonFormatPermilleArV35(s.trackingOffPermille)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.tracking.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-tracking-${s.tracking[i].kind.name}'),
            labelAr: s.tracking[i].labelAr,
            noteAr: s.tracking[i].noteAr,
            valueAr: s.tracking[i].enabled ? 'شغال' : 'مقفول',
            palette: palette,
            valueAccent: !s.tracking[i].enabled,
            showHairline: i < s.tracking.length - 1,
            chips: <Widget>[
              _TapChipV35(
                key: ValueKey<String>(
                  'v35-tracking-toggle-${s.tracking[i].kind.name}',
                ),
                labelAr: s.tracking[i].enabled ? 'اقفله' : 'شغّله',
                palette: palette,
                filled: s.tracking[i].enabled,
                onTap: () {
                  controller.toggleTracking(s.tracking[i].kind);
                  _event(
                    '${s.tracking[i].labelAr} بقى '
                    '${controller.state.trackingEnabled(s.tracking[i].kind)! ? 'شغال' : 'مقفول'}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'طلبات التصدير والحذف',
          trailingAr:
              'مفتوح ${sukoonFormatIntArV35(s.openRequestCount)} · '
              'التصدير الجاهز بيقعد '
              '${sukoonFormatIntArV35(s.exportRetentionDays)} يوم',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.requests.isEmpty)
          Text(
            'مفيش طلبات مسجلة.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.requests.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-request-${s.requests[i].id}'),
            labelAr:
                '${s.requests[i].kind.labelAr} — ${s.requests[i].scopeLabelAr}',
            noteAr:
                'من ${sukoonFormatIntArV35(s.requests[i].requestedDaysAgo)} يوم'
                '${s.requests[i].noteAr.isEmpty ? '' : ' · ${s.requests[i].noteAr}'}'
                '${s.exportDaysLeft(s.requests[i]) == null ? '' : ' · فاضل للتنزيل ${sukoonFormatIntArV35(s.exportDaysLeft(s.requests[i])!)} يوم'}'
                '${s.requests[i].exportBytes == null ? '' : ' · حجمه المعلن ${sukoonFormatBytesArV35(s.requests[i].exportBytes!)}'}',
            valueAr: s.requests[i].status.labelAr,
            palette: palette,
            valueAccent: s.requests[i].isOpen,
            showHairline: i < s.requests.length - 1,
            chips: <Widget>[
              for (final SukoonPrivacyRequestStatusV35 next
                  in s.requests[i].legalNextStates)
                _TapChipV35(
                  key: ValueKey<String>(
                    'v35-request-${s.requests[i].id}-${next.name}',
                  ),
                  labelAr: 'انقله: ${next.labelAr}',
                  palette: palette,
                  onTap: () {
                    final SukoonPrivacyRequestResultV35 r = controller
                        .moveRequest(s.requests[i].id, next);
                    _event(r.labelAr);
                  },
                ),
            ],
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'اعمل مسودة طلب تصدير جديد',
          palette: palette,
          onTap: () {
            int n = s.requests.length + 1;
            while (s.requestById('ui-export-$n') != null) {
              n++;
            }
            final SukoonPrivacyRequestResultV35 r = controller.createRequest(
              id: 'ui-export-$n',
              kind: SukoonPrivacyRequestKindV35.export,
              categories: const <SukoonDataCategoryV35>[
                SukoonDataCategoryV35.profile,
                SukoonDataCategoryV35.messages,
              ],
              noteAr: 'مسودة من الواجهة، لسه ما اتبعتتش',
            );
            _event(r.labelAr);
          },
        ),
      ],
    );
  }
}

/// The offline kit as an interactive ledger: pending hero with
/// exact bytes, queue rows with send/confirm/fail/requeue
/// chips, conflicts with explicit choice chips (merge only
/// where declared supported), storage buckets against their
/// declared budget shares, and the retry backoff schedule.
class SukoonOfflineKitV35 extends StatefulWidget {
  const SukoonOfflineKitV35({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonOfflineControllerV35? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonOfflineKitV35> createState() => _SukoonOfflineKitV35State();
}

class _SukoonOfflineKitV35State
    extends _KitStateV35<SukoonOfflineKitV35, SukoonOfflineControllerV35> {
  @override
  SukoonOfflineControllerV35 createController() => SukoonOfflineControllerV35();

  @override
  SukoonOfflineControllerV35? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  List<Widget> _itemChips(
    SukoonV28Palette palette,
    SukoonOfflineStateV35 s,
    SukoonSyncItemV35 item,
  ) {
    return <Widget>[
      if (item.status == SukoonSyncItemStatusV35.queued)
        _TapChipV35(
          key: ValueKey<String>('v35-sync-send-${item.id}'),
          labelAr: 'سجّل بدء الإرسال',
          palette: palette,
          onTap: () => _event(controller.markSending(item.id).labelAr),
        ),
      if (item.status == SukoonSyncItemStatusV35.sending) ...<Widget>[
        _TapChipV35(
          key: ValueKey<String>('v35-sync-done-${item.id}'),
          labelAr: 'سجّل وصوله وتأكيده',
          palette: palette,
          onTap: () => _event(controller.markDone(item.id).labelAr),
        ),
        _TapChipV35(
          key: ValueKey<String>('v35-sync-fail-${item.id}'),
          labelAr: 'سجّل وقوعه',
          palette: palette,
          onTap: () => _event(controller.markFailed(item.id).labelAr),
        ),
      ],
      if (item.status == SukoonSyncItemStatusV35.failed)
        _TapChipV35(
          key: ValueKey<String>('v35-sync-requeue-${item.id}'),
          labelAr: item.attempts >= s.maxAttempts
              ? 'محاولاته خلصت'
              : 'رجّعه للطابور',
          palette: palette,
          onTap: () => _event(controller.requeue(item.id).labelAr),
        ),
      if (item.status == SukoonSyncItemStatusV35.conflict &&
          s.conflicts
              .where((SukoonSyncConflictV35 c) => c.itemId == item.id)
              .every((SukoonSyncConflictV35 c) => c.isDecided))
        _TapChipV35(
          key: ValueKey<String>('v35-sync-apply-${item.id}'),
          labelAr: 'سجّل تطبيق القرار ووصوله',
          palette: palette,
          onTap: () => _event(controller.markDone(item.id).labelAr),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonOfflineStateV35 s = controller.state;
    return _KitScaffoldV35(
      palette: palette,
      islandAr:
          'مستني ${sukoonFormatIntArV35(s.pendingCount)} · '
          '${sukoonFormatBytesArV35(s.pendingBytes)}',
      eyebrowAr: 'سكون · الإصدار ٣٥ · دون اتصال',
      titleAr: '${sukoonFormatIntArV35(s.pendingCount)} عناصر لسه ما وصلتش',
      ledeAr:
          'الطابور بعدده وبايتاته المضبوطة لكل حالة، والتعارض '
          'بقرار صريح منك، والتخزين بحصص ميزانية مجموعها مية '
          'في المية بالضبط وزيادته معلنة لو زاد. الإرسال نفسه '
          'شغل المضيف؛ السجل بيسجل اللي يبلّغه. بيانات تجريبية.',
      numeral: '35',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'لسه مديون للخادم من أقدم عنصر مستني '
              '${sukoonFormatMinutesArV35(s.oldestPendingMinutesAgo)}',
          value: sukoonFormatBytesArV35(s.pendingBytes),
          caption:
              'وصل واتأكد ${sukoonFormatIntArV35(s.doneCount)} '
              '(${sukoonFormatPermilleArV35(s.donePermille)} من السجل) · '
              'وقع ولسه له محاولات ${sukoonFormatIntArV35(s.retryableCount)} · '
              'خلصت محاولاته ${sukoonFormatIntArV35(s.exhaustedCount)}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'طابور المزامنة',
          trailingAr: s.nextQueued == null
              ? 'مفيش عنصر جاهز للإرسال دلوقتي'
              : 'الجاي: ${s.nextQueued!.labelAr}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.items.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-sync-${s.items[i].id}'),
            labelAr: s.items[i].labelAr,
            noteAr:
                '${s.items[i].kind.labelAr} · ${s.items[i].entityLabelAr} · '
                'مستني من ${sukoonFormatMinutesArV35(s.items[i].queuedMinutesAgo)} · '
                'محاولات ${sukoonFormatIntArV35(s.items[i].attempts)} من '
                '${sukoonFormatIntArV35(s.maxAttempts)}'
                '${s.nextRetryDelaySeconds(s.items[i]) == null ? '' : ' · الانتظار قبل المحاولة الجاية ${sukoonFormatIntArV35(s.nextRetryDelaySeconds(s.items[i])!)} ثانية'}',
            valueAr:
                '${s.items[i].status.labelAr} · '
                '${sukoonFormatBytesArV35(s.items[i].bytes)}',
            palette: palette,
            valueAccent: s.items[i].status == SukoonSyncItemStatusV35.done,
            showHairline: i < s.items.length - 1,
            chips: _itemChips(palette, s, s.items[i]),
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'التعارضات',
          trailingAr:
              'لسه ما اتقررش '
              '${sukoonFormatIntArV35(s.undecidedConflictCount)} من '
              '${sukoonFormatIntArV35(s.conflicts.length)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.conflicts.isEmpty)
          Text(
            'مفيش تعارضات مفتوحة.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.conflicts.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-conflict-${s.conflicts[i].id}'),
            labelAr: s.conflicts[i].labelAr,
            noteAr:
                'نسخة الجهاز ${sukoonFormatBytesArV35(s.conflicts[i].localBytes)} '
                'من ${sukoonFormatMinutesArV35(s.conflicts[i].localMinutesAgo)}، '
                'ونسخة الخادم ${sukoonFormatBytesArV35(s.conflicts[i].remoteBytes)} '
                'من ${sukoonFormatMinutesArV35(s.conflicts[i].remoteMinutesAgo)} · '
                '${s.conflicts[i].mergeSupported ? 'الدمج معلن إنه ممكن' : 'الدمج مش معلن للسجل ده'}',
            valueAr: s.conflicts[i].choice == null
                ? 'لسه ما اتقررش'
                : 'القرار: ${s.conflicts[i].choice!.labelAr}',
            palette: palette,
            valueAccent: s.conflicts[i].isDecided,
            showHairline: i < s.conflicts.length - 1,
            chips: <Widget>[
              for (final SukoonConflictChoiceV35 choice
                  in SukoonConflictChoiceV35.values)
                if (choice != SukoonConflictChoiceV35.mergeBoth ||
                    s.conflicts[i].mergeSupported)
                  _TapChipV35(
                    key: ValueKey<String>(
                      'v35-conflict-${s.conflicts[i].id}-${choice.name}',
                    ),
                    labelAr: choice.labelAr,
                    palette: palette,
                    filled: s.conflicts[i].choice == choice,
                    onTap: () {
                      final SukoonSyncResultV35 r = controller.resolveConflict(
                        s.conflicts[i].id,
                        choice,
                      );
                      _event('${r.labelAr}: ${choice.noteAr}');
                    },
                  ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'ميزانية التخزين',
          trailingAr:
              '${sukoonFormatBytesArV35(s.storageUsedBytes)} من '
              '${sukoonFormatBytesArV35(s.totalBudgetBytes)} '
              '(${sukoonFormatPermilleArV35(s.storageUsedPermille)})',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV35(
          fraction: s.storageUsedPermille / 1000,
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.buckets.length; i++)
          _LedgerRowV35(
            key: ValueKey<String>('v35-bucket-${s.buckets[i].id}'),
            labelAr: s.buckets[i].labelAr,
            noteAr:
                'حصته المعلنة '
                '${sukoonFormatBasisPointsArV35(s.buckets[i].budgetBasisPoints)} '
                '(${sukoonFormatBytesArV35(s.budgetBytesFor(s.buckets[i]))}) · '
                'فعليًا ${sukoonFormatBasisPointsArV35(s.actualShareBasisPointsOf(s.buckets[i].id))} · '
                'الفرق ${sukoonFormatBytesArV35(s.varianceBytesFor(s.buckets[i]))}',
            valueAr: sukoonFormatBytesArV35(s.buckets[i].bytes),
            palette: palette,
            showHairline: i < s.buckets.length - 1,
          ),
        _LedgerRowV35(
          labelAr: s.overBudgetBytes > 0
              ? 'زايد عن الميزانية ومعلن'
              : 'جوه الميزانية',
          noteAr:
              'بايتات الميزانية اللي ما اتوزعتش على فئة بسبب '
              'القسمة الصحيحة: '
              '${sukoonFormatBytesArV35(s.unallottedBudgetBytes)} — '
              'مكتوبة بدل ما تتقرّب لفئة',
          valueAr: s.overBudgetBytes > 0
              ? 'زيادة ${sukoonFormatBytesArV35(s.overBudgetBytes)}'
              : 'فاضل ${sukoonFormatBytesArV35(s.budgetHeadroomBytes)}',
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 28),
        _SectionRuleV35(
          titleAr: 'انتظار إعادة المحاولة',
          trailingAr:
              'مجموعه ${sukoonFormatIntArV35(s.totalBackoffSeconds)} ثانية '
              'لو كل المحاولات اتستخدمت',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _LedgerRowV35(
          labelAr: 'الجدول بالثواني الكاملة',
          noteAr:
              'بيبدأ ${sukoonFormatIntArV35(s.backoffBaseSeconds)} ثانية '
              'وبيضاعف لحد سقف '
              '${sukoonFormatIntArV35(s.backoffCapSeconds)} ثانية، '
              'وأقصى محاولات ${sukoonFormatIntArV35(s.maxAttempts)}',
          valueAr: s.backoffScheduleSeconds
              .map(sukoonFormatIntArV35)
              .join('، '),
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.retryableCount == 0
              ? 'مفيش فاشل له محاولات يرجع'
              : 'رجّع اللي وقع ولسه له محاولات للطابور',
          palette: palette,
          onTap: () {
            final int n = controller.requeueAllRetryable();
            _event(
              n == 0
                  ? 'مفيش عنصر فاشل له محاولات باقية'
                  : 'رجع للطابور ${sukoonFormatIntArV35(n)} عناصر',
            );
          },
        ),
      ],
    );
  }
}
