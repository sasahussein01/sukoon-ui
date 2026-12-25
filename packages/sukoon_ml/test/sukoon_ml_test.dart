// اختبارات sukoon_ml — مسارات mock/fallback فقط، بلا أي نداء أصلي.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:sukoon_ml/sukoon_ml.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  );
}

Uint8List _solidRgba(int r, int g, int b, {int size = 16}) {
  final Uint8List pixels = Uint8List(size * size * 4);
  for (int i = 0; i < pixels.length; i += 4) {
    pixels[i] = r;
    pixels[i + 1] = g;
    pixels[i + 2] = b;
    pixels[i + 3] = 255;
  }
  return pixels;
}

void main() {
  tearDown(() => SukoonMlAvailability.override = null);

  group('guarded bridges (mock mode)', () {
    test('text recognizer mock returns Arabic-safe sample', () async {
      final recognizer = SukoonTextRecognizer(mode: SukoonMlMode.mock);
      final result = await recognizer.processFile('receipt.jpg');
      expect(result.isSuccess, isTrue);
      expect(result.isMock, isTrue);
      expect(result.valueOrNull!.hasText, isTrue);
      expect(result.valueOrNull!.lines, isNotEmpty);
      await recognizer.close();
      // بعد الإغلاق: فشل هادئ لا انهيار.
      final after = await recognizer.processFile('receipt.jpg');
      expect(after.isSuccess, isFalse);
      expect(after.errorOrNull, isNotEmpty);
    });

    test('face detector mock has Arabic mood', () async {
      final detector = SukoonFaceDetector(mode: SukoonMlMode.mock);
      final result = await detector.processFile('photo.jpg');
      expect(result.valueOrNull!.count, 1);
      expect(result.valueOrNull!.faces.first.arabicMood, 'يبتسم غالباً');
      await detector.close();
    });

    test('barcode mock is a URL with Arabic type label', () async {
      final scanner = SukoonBarcodeScanner(mode: SukoonMlMode.mock);
      final result = await scanner.processFile('code.jpg');
      final barcode = result.valueOrNull!.barcodes.first;
      expect(barcode.arabicTypeLabel, 'رابط');
      expect(result.valueOrNull!.firstValue, contains('sukoon-ui'));
      await scanner.close();
    });

    test('labeler mock sorts by confidence with percent', () async {
      final labeler = SukoonImageLabeler(mode: SukoonMlMode.mock);
      final result = await labeler.processFile('photo.jpg');
      expect(result.valueOrNull!.top!.label, 'Coffee');
      expect(result.valueOrNull!.top!.confidencePercent, '92%');
      await labeler.close();
    });

    test('empty path is an Arabic failure, never a throw', () async {
      final recognizer = SukoonTextRecognizer(mode: SukoonMlMode.mock);
      final result = await recognizer.processFile('  ');
      expect(result.isSuccess, isFalse);
      expect(result.errorOrNull, SukoonMlMessages.invalidImage);
      await recognizer.close();
    });

    test('unsupported platform fails calmly in live mode', () async {
      SukoonMlAvailability.override = false;
      final detector = SukoonFaceDetector();
      final result = await detector.processFile('photo.jpg');
      expect(result.isSuccess, isFalse);
      expect(result.errorOrNull, SukoonMlMessages.unsupportedPlatform);
      await detector.close();
    });

    test('injected processor errors become Arabic failures', () async {
      final labeler = SukoonImageLabeler(
        processor: (_) async => throw StateError('model download failed'),
      );
      final result = await labeler.processFile('photo.jpg');
      expect(result.isSuccess, isFalse);
      expect(result.errorOrNull, SukoonMlMessages.modelNotReady);
      expect(result, isA<SukoonMlFailure<SukoonLabelResult>>());
      await labeler.close();
    });

    test('injected processor success passes through', () async {
      final scanner = SukoonBarcodeScanner(
        processor: (_) async => const SukoonBarcodeResult(
          barcodes: <SukoonBarcodeValue>[],
        ),
      );
      final result = await scanner.processFile('code.jpg');
      expect(result.isSuccess, isTrue);
      expect(result.isMock, isFalse);
      expect(result.valueOrNull!.firstValue, isNull);
      await scanner.close();
    });

    test('result map preserves failure and mock flag', () async {
      final recognizer = SukoonTextRecognizer(mode: SukoonMlMode.mock);
      final result = await recognizer.processFile('x.jpg');
      final mapped = result.map((SukoonTextResult t) => t.lines.length);
      expect(mapped.valueOrNull, 2);
      expect(mapped.isMock, isTrue);
      await recognizer.close();
    });
  });

  group('palette from photo (pure mapping)', () {
    test('fromColors picks vibrant seed and distinct accent', () {
      final palette = SukoonPaletteFromPhoto.fromColors(
        const <Color>[
          Color(0xFFF6F3EC),
          Color(0xFF0B6552),
          Color(0xFFC98A2E),
          Color(0xFF55665C),
        ],
      );
      expect(palette.seed, isNot(const Color(0xFFF6F3EC)));
      expect(palette.accent, isNot(palette.seed));
      expect(palette.colors, hasLength(4));
      final ColorScheme scheme = palette.colorScheme(Brightness.light);
      expect(scheme.brightness, Brightness.light);
      expect(palette.nearestPreset, isA<SukoonPreset>());
    });

    test('empty colors fall back to Sukoon flagship', () {
      final palette = SukoonPaletteFromPhoto.fromColors(const <Color>[]);
      expect(palette.seed, SukoonColors.lightPrimary);
      expect(palette.accent, SukoonColors.lightSeed);
    });

    test('fromGenerator maps palette_generator output', () {
      final generator = PaletteGenerator.fromColors(
        <PaletteColor>[
          PaletteColor(const Color(0xFF0B6552), 500),
          PaletteColor(const Color(0xFFC98A2E), 200),
          PaletteColor(const Color(0xFFF6F3EC), 900),
        ],
      );
      final palette = SukoonPaletteFromPhoto.fromGenerator(generator);
      expect(palette.colors, hasLength(3));
      expect(palette.dominant, const Color(0xFFF6F3EC));
    });

    testWidgets('swatches render and report taps',
        (WidgetTester tester) async {
      Color? tapped;
      final palette = SukoonPaletteFromPhoto.fromColors(
        const <Color>[Color(0xFF0B6552), Color(0xFFC98A2E)],
      );
      await tester.pumpWidget(
        _host(
          SukoonPaletteSwatches(
            palette: palette,
            onColorTap: (Color c) => tapped = c,
          ),
        ),
      );
      expect(find.byType(GestureDetector), findsNWidgets(2));
      await tester.tap(find.byType(GestureDetector).first);
      expect(tapped, isNotNull);
    });
  });

  group('blurhash encode/decode', () {
    test('solid color encodes to a valid hash and round-trips', () async {
      final encoded = SukoonBlurHash.encodeRgba(
        _solidRgba(11, 101, 82),
        width: 16,
        height: 16,
      );
      expect(encoded.isSuccess, isTrue);
      final String hash = encoded.valueOrNull!;
      expect(SukoonBlurHash.isValid(hash), isTrue);
      // 4x3 components => 1 + 1 + 4 + 11*2 = 28 chars.
      expect(hash.length, 28);

      final decoded = await SukoonBlurHash.decodeRgba(
        hash,
        width: 8,
        height: 8,
      );
      expect(decoded.isSuccess, isTrue);
      final Uint8List pixels = decoded.valueOrNull!;
      // المركز يقترب من اللون الأصلي (تسامح بسبب التكميم).
      final int center = (4 * 8 + 4) * 4;
      expect(pixels[center], closeTo(11, 24));
      expect(pixels[center + 1], closeTo(101, 24));
      expect(pixels[center + 2], closeTo(82, 24));
    });

    test('invalid inputs fail calmly in Arabic', () async {
      final bad = SukoonBlurHash.encodeRgba(
        Uint8List(4),
        width: 16,
        height: 16,
      );
      expect(bad.isSuccess, isFalse);
      expect(bad.errorOrNull, SukoonMlMessages.invalidImage);
      expect(SukoonBlurHash.isValid('!!not-a-hash!!'), isFalse);
      final badDecode = await SukoonBlurHash.decodeRgba('nope');
      expect(badDecode.isSuccess, isFalse);
    });

    testWidgets('placeholder renders valid and invalid hashes calmly',
        (WidgetTester tester) async {
      final String hash = SukoonBlurHash.encodeRgba(
        _solidRgba(201, 138, 46),
        width: 16,
        height: 16,
      ).valueOrNull!;
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              SizedBox(
                height: 80,
                child: SukoonBlurHashPlaceholder(hash: hash),
              ),
              const SizedBox(
                height: 80,
                child: SukoonBlurHashPlaceholder(hash: 'invalid'),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });

  group('error seed widget', () {
    testWidgets('shows Arabic message and retry', (WidgetTester tester) async {
      bool retried = false;
      await tester.pumpWidget(
        _host(
          SukoonMlErrorSeed(
            message: SukoonMlMessages.modelNotReady,
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.text(SukoonMlMessages.modelNotReady), findsOneWidget);
      await tester.tap(find.text('حاول مرة أخرى'));
      expect(retried, isTrue);
    });
  });
}
