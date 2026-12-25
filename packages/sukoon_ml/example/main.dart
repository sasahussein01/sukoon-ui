// مثال sukoon_ml — يعمل بالوضع التجريبي افتراضياً ليعرض الواجهة على أي
// منصة؛ بدّل mode إلى live على جهاز أندرويد/آيفون لتشغيل النماذج.
// Example: mock mode by default so it runs anywhere; switch to live
// on an Android/iOS device for real ML Kit models.

import 'dart:typed_data';

import 'package:sukoon_ml/sukoon_ml.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MlExample());

class MlExample extends StatelessWidget {
  const MlExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonApp(home: _Home());
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  // بدّل إلى SukoonMlMode.live على جهاز حقيقي مع مسار صورة فعلي.
  static const SukoonMlMode _mode = SukoonMlMode.mock;

  String _output = 'اختر أداة للتجربة';
  SukoonPhotoPalette? _palette;
  String? _hash;

  Future<void> _run(String label, Future<String> Function() task) async {
    setState(() => _output = 'جارٍ التحليل…');
    final String result = await task();
    if (mounted) setState(() => _output = '$label\n$result');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ذكاء سكون على الجهاز')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              FilledButton.tonal(
                onPressed: () => _run('النصوص', () async {
                  final recognizer = SukoonTextRecognizer(mode: _mode);
                  final result = await recognizer.processFile('receipt.jpg');
                  await recognizer.close();
                  return result.valueOrNull?.text ??
                      result.errorOrNull ??
                      SukoonMlMessages.genericFailure;
                }),
                child: const Text('تعرّف النصوص'),
              ),
              FilledButton.tonal(
                onPressed: () => _run('الوجوه', () async {
                  final detector = SukoonFaceDetector(mode: _mode);
                  final result = await detector.processFile('photo.jpg');
                  await detector.close();
                  final faces = result.valueOrNull;
                  if (faces == null) return result.errorOrNull ?? '';
                  return 'عدد الوجوه: ${faces.count}'
                      '${faces.count > 0 ? ' — ${faces.faces.first.arabicMood}' : ''}';
                }),
                child: const Text('كشف الوجوه'),
              ),
              FilledButton.tonal(
                onPressed: () => _run('الباركود', () async {
                  final scanner = SukoonBarcodeScanner(mode: _mode);
                  final result = await scanner.processFile('code.jpg');
                  await scanner.close();
                  final codes = result.valueOrNull;
                  if (codes == null || codes.barcodes.isEmpty) {
                    return result.errorOrNull ??
                        SukoonMlMessages.nothingFound;
                  }
                  final first = codes.barcodes.first;
                  return '${first.arabicTypeLabel}: ${first.rawValue}';
                }),
                child: const Text('مسح باركود'),
              ),
              FilledButton.tonal(
                onPressed: () => _run('التصنيف', () async {
                  final labeler = SukoonImageLabeler(mode: _mode);
                  final result = await labeler.processFile('photo.jpg');
                  await labeler.close();
                  final labels = result.valueOrNull;
                  if (labels == null) return result.errorOrNull ?? '';
                  return labels.labels
                      .map((l) => '${l.label} ${l.confidencePercent}')
                      .join('\n');
                }),
                child: const Text('تصنيف الصورة'),
              ),
              FilledButton.tonal(
                onPressed: () {
                  // لوحة من ألوان صورة افتراضية + BlurHash مولّد محلياً.
                  final palette = SukoonPaletteFromPhoto.fromColors(
                    const <Color>[
                      Color(0xFF0B6552),
                      Color(0xFFC98A2E),
                      Color(0xFFF6F3EC),
                      Color(0xFF7FD1B9),
                    ],
                  );
                  final Uint8List pixels = Uint8List.fromList(
                    List<int>.generate(16 * 16 * 4, (int i) {
                      return switch (i % 4) {
                        0 => 11,
                        1 => 101,
                        2 => 82,
                        _ => 255,
                      };
                    }),
                  );
                  final hash = SukoonBlurHash.encodeRgba(
                    pixels,
                    width: 16,
                    height: 16,
                  );
                  setState(() {
                    _palette = palette;
                    _hash = hash.valueOrNull;
                    _output = 'أقرب إعداد سكون: '
                        '${palette.nearestPreset.arabicLabel}';
                  });
                },
                child: const Text('سمة من صورة'),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: Text(_output),
            ),
          ),
          if (_palette != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            SukoonPaletteSwatches(palette: _palette!),
          ],
          if (_hash != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            SizedBox(
              height: 140,
              child: SukoonBlurHashPlaceholder(hash: _hash!),
            ),
            const SizedBox(height: SukoonSpacing.xs),
            Text('BlurHash: $_hash'),
          ],
          const SizedBox(height: SukoonSpacing.lg),
          const SukoonMlErrorSeed(
            message: 'مثال على حالة الفشل الهادئة بالعربية',
          ),
        ],
      ),
    );
  }
}
