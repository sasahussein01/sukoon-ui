// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جسور ML Kit المحروسة — guarded bridges over Google ML Kit:
// text recognition, face detection, barcode scanning, image labeling.
// Every call is try/catch-wrapped, platform-checked and returns a
// [SukoonMlResult] with Arabic errors; mock mode gives deterministic
// Arabic sample data for previews/tests and never touches native code.
//
// ملاحظة مهمة: تعرّف النصوص في ML Kit لا يدعم العربية (الخطوط
// المدعومة: لاتيني/صيني/ديفاناغري/ياباني/كوري) — الواجهة عربية لكن
// النص المستخرج يكون بلغة الصورة.

import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_ml_common.dart';

/// أساس مشترك للجسور: وضع التشغيل + حقن معالج للاختبارات.
abstract class _SukoonMlBridge<T> {
  _SukoonMlBridge({required this.mode, this.processor});

  /// وضع التشغيل (حقيقي/تجريبي).
  final SukoonMlMode mode;

  /// معالج محقون للاختبارات — يتجاوز النموذج الأصلي تماماً.
  final Future<T> Function(InputImage image)? processor;

  /// البيانات التجريبية العربية.
  T get mockValue;

  /// النداء الأصلي للنموذج.
  Future<T> runNative(InputImage image);

  /// إغلاق النموذج الأصلي إن أُنشئ.
  Future<void> closeNative();

  bool _closed = false;

  /// يعالج صورة بأمان — لا يرمي أبداً.
  Future<SukoonMlResult<T>> process(InputImage image) async {
    if (_closed) {
      return const SukoonMlFailure(SukoonMlMessages.genericFailure);
    }
    if (mode == SukoonMlMode.mock) {
      return SukoonMlSuccess<T>(mockValue, isMock: true);
    }
    if (processor == null && !SukoonMlAvailability.isSupported) {
      return const SukoonMlFailure(SukoonMlMessages.unsupportedPlatform);
    }
    try {
      final T value =
          processor != null ? await processor!(image) : await runNative(image);
      return SukoonMlSuccess<T>(value);
    } on Object catch (error) {
      return SukoonMlFailure<T>(sukoonMlArabicError(error), cause: error);
    }
  }

  /// يعالج ملف صورة من مساره بأمان.
  Future<SukoonMlResult<T>> processFile(String path) {
    if (path.trim().isEmpty) {
      return Future<SukoonMlResult<T>>.value(
        const SukoonMlFailure(SukoonMlMessages.invalidImage),
      );
    }
    return process(InputImage.fromFilePath(path));
  }

  /// يحرّر النموذج الأصلي؛ آمن للاستدعاء المتكرر وفي وضع mock.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await closeNative();
    } on Object {
      // إغلاق صامت: لا معنى لإزعاج المستخدم عند التحرير.
    }
  }
}

// ---------------------------------------------------------------------------
// تعرّف النصوص
// ---------------------------------------------------------------------------

/// نتيجة تعرّف النصوص.
class SukoonTextResult {
  const SukoonTextResult({
    required this.text,
    required this.blockCount,
    required this.lines,
  });

  /// النص الكامل المستخرج.
  final String text;

  /// عدد كتل النص.
  final int blockCount;

  /// الأسطر المستخرجة بالترتيب.
  final List<String> lines;

  /// هل وُجد نص؟
  bool get hasText => text.trim().isNotEmpty;
}

/// جسر تعرّف النصوص — ML Kit OCR. Arabic script is NOT supported by
/// ML Kit; use [TextRecognitionScript.latin] for Latin/digits (receipts,
/// cards) and tell users Arabic handwriting/print won't be read.
class SukoonTextRecognizer extends _SukoonMlBridge<SukoonTextResult> {
  SukoonTextRecognizer({
    super.mode = SukoonMlMode.live,
    super.processor,
    this.script = TextRecognitionScript.latin,
  });

  /// خط النص المتوقع في الصورة.
  final TextRecognitionScript script;

  TextRecognizer? _native;

  @override
  SukoonTextResult get mockValue => const SukoonTextResult(
        text: 'SUKOON CAFE\nTotal 42.00',
        blockCount: 1,
        lines: <String>['SUKOON CAFE', 'Total 42.00'],
      );

  @override
  Future<SukoonTextResult> runNative(InputImage image) async {
    _native ??= TextRecognizer(script: script);
    final RecognizedText result = await _native!.processImage(image);
    return SukoonTextResult(
      text: result.text,
      blockCount: result.blocks.length,
      lines: <String>[
        for (final TextBlock block in result.blocks)
          for (final TextLine line in block.lines) line.text,
      ],
    );
  }

  @override
  Future<void> closeNative() async {
    await _native?.close();
    _native = null;
  }
}

// ---------------------------------------------------------------------------
// كشف الوجوه
// ---------------------------------------------------------------------------

/// ملخص وجه مكتشف واحد.
class SukoonFaceSummary {
  const SukoonFaceSummary({
    required this.boundingBox,
    this.smilingProbability,
    this.leftEyeOpenProbability,
    this.rightEyeOpenProbability,
    this.trackingId,
  });

  /// مستطيل الوجه بإحداثيات الصورة.
  final Rect boundingBox;

  /// احتمال الابتسام 0..1 (عند تفعيل التصنيف).
  final double? smilingProbability;

  /// احتمال فتح العين اليسرى.
  final double? leftEyeOpenProbability;

  /// احتمال فتح العين اليمنى.
  final double? rightEyeOpenProbability;

  /// معرّف التتبع (عند تفعيله).
  final int? trackingId;

  /// وصف عربي قصير: «يبتسم غالباً» / «ملامح هادئة».
  String get arabicMood {
    final double? smile = smilingProbability;
    if (smile == null) return 'وجه مكتشف';
    if (smile >= 0.7) return 'يبتسم غالباً';
    if (smile >= 0.35) return 'ابتسامة خفيفة';
    return 'ملامح هادئة';
  }
}

/// نتيجة كشف الوجوه.
class SukoonFaceResult {
  const SukoonFaceResult({required this.faces});

  /// الوجوه المكتشفة.
  final List<SukoonFaceSummary> faces;

  /// عدد الوجوه.
  int get count => faces.length;
}

/// جسر كشف الوجوه — ML Kit face detection with classification on by
/// default so [SukoonFaceSummary.arabicMood] has data.
class SukoonFaceDetector extends _SukoonMlBridge<SukoonFaceResult> {
  SukoonFaceDetector({
    super.mode = SukoonMlMode.live,
    super.processor,
    this.accurate = false,
    this.enableTracking = false,
  });

  /// الوضع الدقيق (أبطأ، زوايا رأس أدق).
  final bool accurate;

  /// تتبع الوجوه عبر الإطارات.
  final bool enableTracking;

  FaceDetector? _native;

  @override
  SukoonFaceResult get mockValue => const SukoonFaceResult(
        faces: <SukoonFaceSummary>[
          SukoonFaceSummary(
            boundingBox: Rect.fromLTWH(120, 80, 200, 240),
            smilingProbability: 0.86,
            leftEyeOpenProbability: 0.97,
            rightEyeOpenProbability: 0.95,
          ),
        ],
      );

  @override
  Future<SukoonFaceResult> runNative(InputImage image) async {
    _native ??= FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: enableTracking,
        performanceMode:
            accurate ? FaceDetectorMode.accurate : FaceDetectorMode.fast,
      ),
    );
    final List<Face> faces = await _native!.processImage(image);
    return SukoonFaceResult(
      faces: <SukoonFaceSummary>[
        for (final Face face in faces)
          SukoonFaceSummary(
            boundingBox: face.boundingBox,
            smilingProbability: face.smilingProbability,
            leftEyeOpenProbability: face.leftEyeOpenProbability,
            rightEyeOpenProbability: face.rightEyeOpenProbability,
            trackingId: face.trackingId,
          ),
      ],
    );
  }

  @override
  Future<void> closeNative() async {
    await _native?.close();
    _native = null;
  }
}

// ---------------------------------------------------------------------------
// مسح الباركود
// ---------------------------------------------------------------------------

/// باركود واحد مكتشف.
class SukoonBarcodeValue {
  const SukoonBarcodeValue({
    required this.rawValue,
    required this.displayValue,
    required this.format,
    required this.type,
  });

  /// القيمة الخام كما رُمّزت.
  final String? rawValue;

  /// قيمة للعرض.
  final String? displayValue;

  /// صيغة الباركود (QR/EAN/…).
  final BarcodeFormat format;

  /// نوع المحتوى (رابط/واي فاي/نص…).
  final BarcodeType type;

  /// وصف عربي للنوع.
  String get arabicTypeLabel => switch (type) {
        BarcodeType.url => 'رابط',
        BarcodeType.wifi => 'شبكة واي فاي',
        BarcodeType.email => 'بريد إلكتروني',
        BarcodeType.phone => 'رقم هاتف',
        BarcodeType.sms => 'رسالة نصية',
        BarcodeType.contactInfo => 'جهة اتصال',
        BarcodeType.calendarEvent => 'حدث تقويم',
        BarcodeType.geoCoordinates => 'موقع جغرافي',
        BarcodeType.product => 'منتج',
        BarcodeType.isbn => 'كتاب ISBN',
        BarcodeType.driverLicense => 'رخصة قيادة',
        BarcodeType.text => 'نص',
        BarcodeType.unknown => 'غير معروف',
      };
}

/// نتيجة مسح الباركود.
class SukoonBarcodeResult {
  const SukoonBarcodeResult({required this.barcodes});

  /// الباركودات المكتشفة.
  final List<SukoonBarcodeValue> barcodes;

  /// أول قيمة خام إن وجدت.
  String? get firstValue =>
      barcodes.isEmpty ? null : barcodes.first.rawValue;
}

/// جسر مسح الباركود من صورة ثابتة — for live camera scanning the
/// sukoon_media `SukoonScannerScreen` (mobile_scanner) is the better
/// tool; this bridge analyzes a still image/photo.
class SukoonBarcodeScanner extends _SukoonMlBridge<SukoonBarcodeResult> {
  SukoonBarcodeScanner({
    super.mode = SukoonMlMode.live,
    super.processor,
    this.formats = const <BarcodeFormat>[BarcodeFormat.all],
  });

  /// الصيغ المطلوب البحث عنها.
  final List<BarcodeFormat> formats;

  BarcodeScanner? _native;

  @override
  SukoonBarcodeResult get mockValue => const SukoonBarcodeResult(
        barcodes: <SukoonBarcodeValue>[
          SukoonBarcodeValue(
            rawValue: 'https://github.com/sasahussein01/sukoon-ui',
            displayValue: 'github.com/sasahussein01/sukoon-ui',
            format: BarcodeFormat.qrCode,
            type: BarcodeType.url,
          ),
        ],
      );

  @override
  Future<SukoonBarcodeResult> runNative(InputImage image) async {
    _native ??= BarcodeScanner(formats: formats);
    final List<Barcode> codes = await _native!.processImage(image);
    return SukoonBarcodeResult(
      barcodes: <SukoonBarcodeValue>[
        for (final Barcode code in codes)
          SukoonBarcodeValue(
            rawValue: code.rawValue,
            displayValue: code.displayValue,
            format: code.format,
            type: code.type,
          ),
      ],
    );
  }

  @override
  Future<void> closeNative() async {
    await _native?.close();
    _native = null;
  }
}

// ---------------------------------------------------------------------------
// تصنيف الصور
// ---------------------------------------------------------------------------

/// تصنيف واحد للصورة.
class SukoonImageLabel {
  const SukoonImageLabel({
    required this.label,
    required this.confidence,
    required this.index,
  });

  /// اسم التصنيف (إنجليزي من نموذج ML Kit).
  final String label;

  /// الثقة 0..1.
  final double confidence;

  /// فهرس التصنيف في خريطة ML Kit.
  final int index;

  /// الثقة كنسبة عربية للعرض مثل «٩٢٪» بأرقام لاتينية: 92%.
  String get confidencePercent => '${(confidence * 100).round()}%';
}

/// نتيجة تصنيف الصورة.
class SukoonLabelResult {
  const SukoonLabelResult({required this.labels});

  /// التصنيفات مرتبة تنازلياً بالثقة.
  final List<SukoonImageLabel> labels;

  /// أعلى تصنيف إن وجد.
  SukoonImageLabel? get top => labels.isEmpty ? null : labels.first;
}

/// جسر تصنيف الصور — ML Kit base image labeling. Labels come back in
/// English from the model; map the ones you care about to Arabic in
/// your app (see README).
class SukoonImageLabeler extends _SukoonMlBridge<SukoonLabelResult> {
  SukoonImageLabeler({
    super.mode = SukoonMlMode.live,
    super.processor,
    this.confidenceThreshold = 0.5,
  });

  /// حد الثقة الأدنى 0..1.
  final double confidenceThreshold;

  ImageLabeler? _native;

  @override
  SukoonLabelResult get mockValue => const SukoonLabelResult(
        labels: <SukoonImageLabel>[
          SukoonImageLabel(label: 'Coffee', confidence: 0.92, index: 0),
          SukoonImageLabel(label: 'Cup', confidence: 0.87, index: 1),
          SukoonImageLabel(label: 'Table', confidence: 0.64, index: 2),
        ],
      );

  @override
  Future<SukoonLabelResult> runNative(InputImage image) async {
    _native ??= ImageLabeler(
      options: ImageLabelerOptions(
        confidenceThreshold: confidenceThreshold.clamp(0.0, 1.0),
      ),
    );
    final List<ImageLabel> labels = await _native!.processImage(image);
    final List<SukoonImageLabel> mapped = <SukoonImageLabel>[
      for (final ImageLabel label in labels)
        SukoonImageLabel(
          label: label.label,
          confidence: label.confidence,
          index: label.index,
        ),
    ]..sort((a, b) => b.confidence.compareTo(a.confidence));
    return SukoonLabelResult(labels: mapped);
  }

  @override
  Future<void> closeNative() async {
    await _native?.close();
    _native = null;
  }
}
