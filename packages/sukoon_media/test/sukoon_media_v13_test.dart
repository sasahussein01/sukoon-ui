// Guarded/mock tests for the v13 media additions: waveform math,
// amplitude mapping, compress presets/results, gallery guard rails,
// video cache key/LRU/memory cache, and pure widgets. No mic, no
// gallery, no platform channels exercised.

import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_media/sukoon_media.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: SukoonTheme.light(),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  group('waveform math', () {
    test('normalize scales to bars in 0..1', () {
      final List<double> bars = sukoonNormalizeWaveform(<double>[
        0,
        10,
        5,
        20,
        0,
        15,
      ], bars: 6);
      expect(bars.length, 6);
      expect(bars.every((double b) => b >= 0 && b <= 1), isTrue);
      expect(bars[3], closeTo(1, 0.001)); // peak
    });

    test('empty/silent input is a calm flat line', () {
      expect(sukoonNormalizeWaveform(const <double>[]).length, 36);
      expect(
        sukoonNormalizeWaveform(<double>[0, 0, 0]).every((double b) => b < 0.2),
        isTrue,
      );
    });

    test('demo waveform is deterministic', () {
      expect(sukoonDemoWaveform(seed: 3), sukoonDemoWaveform(seed: 3));
      expect(sukoonDemoWaveform(seed: 3), isNot(sukoonDemoWaveform(seed: 4)));
    });

    test('amplitude dBFS maps to level', () {
      expect(sukoonAmplitudeToLevel(0), 1);
      expect(sukoonAmplitudeToLevel(-60), 0);
      expect(sukoonAmplitudeToLevel(-30), closeTo(0.5, 0.001));
      expect(sukoonAmplitudeToLevel(double.nan), 0);
    });
  });

  group('voice recorder config', () {
    test('extension matches encoder, config maps through', () {
      const SukoonVoiceRecordConfig config = SukoonVoiceRecordConfig();
      expect(config.extension, 'm4a');
      expect(config.toRecordConfig().bitRate, config.bitRate);
      expect(config.toRecordConfig().numChannels, 1);
    });

    test('recorder starts idle with Arabic label', () {
      final SukoonVoiceRecorder recorder = SukoonVoiceRecorder();
      expect(recorder.state, SukoonVoiceRecorderState.idle);
      expect(recorder.state.arabicLabel, 'جاهز');
      expect(recorder.isRecording, isFalse);
      recorder.dispose();
    });
  });

  group('image compress', () {
    test('presets + extension + copyWith clamps quality', () {
      expect(SukoonCompressPreset.avatar.maxWidth, 512);
      expect(SukoonCompressPreset.chat.extension, 'jpg');
      expect(SukoonCompressPreset.chat.copyWith(quality: 500).quality, 100);
    });

    test('presetFor adapts to source size', () {
      expect(
        SukoonImageCompressor.presetFor(originalBytes: 10 * 1024 * 1024)
            .quality,
        78,
      );
      expect(
        SukoonImageCompressor.presetFor(originalBytes: 100 * 1024).quality,
        92,
      );
    });

    test('result summary + saved fraction', () {
      final SukoonCompressResult result = SukoonCompressResult.success(
        bytes: Uint8List(250),
        originalBytes: 1000,
        compressedBytes: 250,
      );
      expect(result.isSuccess, isTrue);
      expect(result.savedFraction, closeTo(0.75, 0.001));
      expect(result.summaryAr, contains('75٪'));
    });

    test('empty bytes fail calmly without plugin', () async {
      final SukoonCompressResult result =
          await SukoonImageCompressor.compressBytes(Uint8List(0));
      expect(result.isSuccess, isFalse);
      expect(result.errorAr, contains('فاضية'));
    });

    test('same-path compressToFile is rejected calmly', () async {
      final SukoonCompressResult result =
          await SukoonImageCompressor.compressToFile(
            '/tmp/a.jpg',
            '/tmp/a.jpg',
          );
      expect(result.isSuccess, isFalse);
    });
  });

  group('gallery saver guard rails', () {
    test('empty inputs fail in Arabic without platform channel', () async {
      expect(
        (await SukoonGallerySaver.saveImageBytes(Uint8List(0))).saved,
        isFalse,
      );
      expect((await SukoonGallerySaver.saveImageFile('')).saved, isFalse);
      expect((await SukoonGallerySaver.saveVideoFile(' ')).saved, isFalse);
    });

    test('result messages', () {
      expect(SukoonGallerySaveResult.success().messageAr, contains('المعرض'));
      expect(SukoonGallerySaveResult.failure('سبب').messageAr, 'سبب');
    });
  });

  group('video cache', () {
    test('cache key is stable, extension-aware, sanitized', () {
      final Uri a = Uri.parse('https://cdn.example.com/v/intro.mp4?x=1');
      final Uri b = Uri.parse('https://cdn.example.com/v/intro.mp4?x=1');
      final Uri c = Uri.parse('https://cdn.example.com/v/other.webm');
      expect(sukoonVideoCacheKey(a), sukoonVideoCacheKey(b));
      expect(sukoonVideoCacheKey(a), endsWith('.mp4'));
      expect(sukoonVideoCacheKey(c), endsWith('.webm'));
      expect(
        sukoonVideoCacheKey(Uri.parse('https://x.example.com/stream')),
        endsWith('.mp4'),
      );
    });

    test('eviction plan drops oldest until under budget', () {
      final LinkedHashMap<String, int> entries =
          LinkedHashMap<String, int>.from(<String, int>{
            'a': 100,
            'b': 100,
            'c': 100,
          });
      expect(sukoonCacheEvictionPlan(entries, 250), <String>['a']);
      expect(sukoonCacheEvictionPlan(entries, 300), isEmpty);
      expect(sukoonCacheEvictionPlan(entries, 0), <String>['a', 'b', 'c']);
    });

    test('memory cache stores, hits, evicts LRU', () async {
      final SukoonMemoryVideoCache cache = SukoonMemoryVideoCache(
        maxBytes: 250,
      );
      final Uri a = Uri.parse('https://x/a.mp4');
      final Uri b = Uri.parse('https://x/b.mp4');
      final Uri c = Uri.parse('https://x/c.mp4');
      cache.put(a, Uint8List(100));
      cache.put(b, Uint8List(100));
      expect(cache.contains(a), isTrue);
      final SukoonResolvedVideo hit = await cache.resolve(a);
      expect(hit.fromCache, isTrue);
      cache.put(c, Uint8List(100)); // evicts b (oldest after a refresh)
      expect(cache.contains(b), isFalse);
      expect(cache.contains(a), isTrue);
      expect(cache.entryCount, 2);
      await cache.clear();
      expect(cache.entryCount, 0);
    });

    test('memory cache without downloader streams (no throw)', () async {
      final SukoonMemoryVideoCache cache = SukoonMemoryVideoCache();
      final SukoonResolvedVideo resolved = await cache.resolve(
        Uri.parse('https://x/v.mp4'),
      );
      expect(resolved.fromCache, isFalse);
      expect(resolved.filePath, isNull);
    });

    test('downloader failure falls back to streaming', () async {
      final SukoonMemoryVideoCache cache = SukoonMemoryVideoCache(
        downloader: (Uri url, Map<String, String> headers) async =>
            throw StateError('offline'),
      );
      final SukoonResolvedVideo resolved = await cache.resolve(
        Uri.parse('https://x/v.mp4'),
      );
      expect(resolved.fromCache, isFalse);
    });
  });

  group('widgets (pure/mock)', () {
    testWidgets('waveform bars render + seek callback', (
      WidgetTester tester,
    ) async {
      double? seeked;
      await tester.pumpWidget(
        _host(
          SukoonWaveformBars(
            bars: sukoonDemoWaveform(),
            progress: 0.4,
            onSeek: (double f) => seeked = f,
          ),
        ),
      );
      expect(find.byType(SukoonWaveformBars), findsOneWidget);
      await tester.tap(find.byType(SukoonWaveformBars));
      expect(seeked, isNotNull);
      expect(seeked, inInclusiveRange(0, 1));
    });

    testWidgets('voice note bar renders idle state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SukoonVoiceNoteBar(
            pathProvider: () async => '/tmp/note.m4a',
            onRecorded: (_) {},
          ),
        ),
      );
      expect(find.text('رسالة صوتية'), findsOneWidget);
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    });

    testWidgets('save-to-gallery button reports via Island', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        SukoonApp(
          island: true,
          home: Scaffold(
            body: SukoonSaveToGalleryButton(
              onSave: () async => SukoonGallerySaveResult.success(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('احفظ في المعرض'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('اتحفظت في المعرض'), findsWidgets);
      // Drain the Island auto-dismiss timer.
      await tester.pump(const Duration(seconds: 8));
    });
  });
}
