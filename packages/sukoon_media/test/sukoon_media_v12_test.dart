// v12 additions: gallery, calendar, fl_chart bridge, OTP, country
// picker, skeletonize, guarded cropper. Pure logic + widget smoke.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_media/sukoon_media.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

// 1x1 transparent PNG.
final Uint8List _png = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

Widget _host(Widget child) => MaterialApp(
  theme: SukoonTheme.light(),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  group('pure helpers', () {
    test('gallery counter Arabic + clamped', () {
      expect(sukoonGalleryCounter(1, 5), '٢ / ٥');
      expect(sukoonGalleryCounter(99, 5), '٥ / ٥');
      expect(sukoonGalleryCounter(0, 0), '');
      expect(sukoonGalleryCounter(0, 3, arabicDigits: false), '1 / 3');
    });

    test('calendar day helpers + marker cap', () {
      expect(
        sukoonIsSameDay(DateTime(2026, 1, 1, 23), DateTime(2026, 1, 1)),
        isTrue,
      );
      expect(
        sukoonIsSameDay(DateTime(2026, 1, 1), DateTime(2026, 1, 2)),
        isFalse,
      );
      expect(sukoonCalendarMarkerCount(9), 3);
      expect(sukoonCalendarMarkerCount(-1), 0);
    });

    test('chart max / nice interval / labels', () {
      expect(sukoonChartMaxY(<double>[]), 1);
      expect(sukoonChartMaxY(<double>[10, 50]), 60);
      expect(sukoonNiceInterval(60), 20);
      expect(sukoonNiceInterval(9), 2);
      expect(sukoonNiceInterval(0), 1);
      expect(sukoonChartLabel(500), '500');
      expect(sukoonChartLabel(1500), '1.5ألف');
      expect(sukoonChartLabel(2000000), '2م');
    });

    test('otp normalize + validate (Arabic digits)', () {
      expect(sukoonNormalizeOtp('١٢٣٤٥٦'), '123456');
      expect(sukoonNormalizeOtp('12-34'), '1234');
      expect(sukoonIsValidOtp('١٢٣٤٥٦'), isTrue);
      expect(sukoonIsValidOtp('12345'), isFalse);
    });

    test('countries: Arab first, search, flag, fallback', () {
      expect(SukoonCountries.all.first.code, 'EG');
      expect(SukoonCountries.all.length, greaterThanOrEqualTo(50));
      expect(SukoonCountries.search('مصر').first.code, 'EG');
      expect(SukoonCountries.search('saudi').first.code, 'SA');
      expect(SukoonCountries.search('+966').first.code, 'SA');
      expect(SukoonCountries.byCode('ae').dialCode, '+971');
      expect(SukoonCountries.byCode('XX').code, 'EG');
      expect(SukoonCountries.egypt.flag, '🇪🇬');
      // No duplicate ISO codes.
      final Set<String> codes = SukoonCountries.all
          .map((SukoonCountry c) => c.code)
          .toSet();
      expect(codes.length, SukoonCountries.all.length);
    });

    test('cropper settings builder + guarded empty path', () async {
      final List<Object> settings = SukoonImageCropper.buildUiSettings(
        toolbarColor: const Color(0xFF000000),
        toolbarWidgetColor: const Color(0xFFFFFFFF),
        activeControlsColor: const Color(0xFF00AA00),
        aspect: SukoonCropAspect.square,
      );
      expect(settings.length, 2); // Android + iOS (no web)
      final SukoonCropResult result = await SukoonImageCropper().crop('  ');
      expect(result.isSuccess, isFalse);
      expect(result.error, isNotNull);
    });
  });

  group('widgets', () {
    testWidgets('gallery viewer: counter, caption, swipe callback', (
      WidgetTester tester,
    ) async {
      int? page;
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 400,
            child: SukoonPhotoGalleryViewer(
              items: <SukoonGalleryItem>[
                SukoonGalleryItem(
                  imageProvider: MemoryImage(_png),
                  caption: 'الأولى',
                ),
                SukoonGalleryItem(
                  imageProvider: MemoryImage(_png),
                  caption: 'الثانية',
                ),
              ],
              onPageChanged: (int i) => page = i,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('١ / ٢'), findsOneWidget);
      expect(find.text('الأولى'), findsOneWidget);
      await tester.fling(
        find.byType(SukoonPhotoGalleryViewer),
        const Offset(300, 0),
        800,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(page, 1);
      expect(find.text('٢ / ٢'), findsOneWidget);
    });

    testWidgets('gallery empty → calm seed', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            height: 300,
            child: SukoonPhotoGalleryViewer(items: <SukoonGalleryItem>[]),
          ),
        ),
      );
      expect(find.text('لا صور لعرضها بعد'), findsOneWidget);
    });

    testWidgets('calendar renders Arabic + seed markers, tap selects', (
      WidgetTester tester,
    ) async {
      await SukoonCalendar.ensureLocale();
      DateTime? selected;
      List<String>? selectedEvents;
      final DateTime day = DateTime(2026, 12, 15);
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 420,
            child: SukoonCalendar(
              focusedDay: day,
              events: <DateTime, List<String>>{
                day: <String>['اجتماع', 'تسليم', 'مراجعة', 'إضافي'],
              },
              onDaySelected: (DateTime d, List<String> e) {
                selected = d;
                selectedEvents = e;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SukoonSeedDot), findsNWidgets(3)); // capped
      await tester.tap(find.text('15').first);
      await tester.pump();
      expect(selected?.day, 15);
      expect(selectedEvents?.length, 4);
    });

    testWidgets('fl line/bar render + empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: <Widget>[
              SukoonFlLine(
                values: <double>[10, 40, 25, 80],
                labels: <String>['سبت', 'أحد', 'اثنين', 'ثلاثاء'],
              ),
              SukoonFlBar(values: <double>[5, 15, 9]),
              SukoonFlLine(values: <double>[]),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(SukoonFlLine), findsNWidgets(2));
      expect(find.byType(SukoonFlBar), findsOneWidget);
      expect(find.text('لا بيانات للرسم بعد'), findsOneWidget);
    });

    testWidgets('otp field completes with normalized code', (
      WidgetTester tester,
    ) async {
      String? completed;
      await tester.pumpWidget(
        _host(
          SukoonOtpField(
            length: 4,
            onCompleted: (String code) => completed = code,
          ),
        ),
      );
      // pinput's field is material_ui's TextField; EditableText is shared.
      await tester.enterText(find.byType(EditableText).first, '1234');
      await tester.pump();
      expect(completed, '1234');
    });

    testWidgets('country field opens picker and selects', (
      WidgetTester tester,
    ) async {
      SukoonCountry current = SukoonCountries.egypt;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonCountryPickerField(
                country: current,
                onChanged: (SukoonCountry c) => setState(() => current = c),
              );
            },
          ),
        ),
      );
      expect(find.text('+20'), findsOneWidget);
      await tester.tap(find.byType(SukoonCountryPickerField));
      await tester.pumpAndSettle();
      expect(find.text('اختر الدولة'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'السعودية');
      await tester.pumpAndSettle();
      await tester.tap(find.text('السعودية').last);
      await tester.pumpAndSettle();
      expect(current.code, 'SA');
      expect(find.text('+966'), findsOneWidget);
    });

    testWidgets('skeletonize swaps bones ↔ content', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const SukoonSkeletonize(loading: true, child: Text('المحتوى'))),
      );
      expect(find.byType(SukoonSkeletonCard), findsOneWidget);
      expect(find.text('المحتوى'), findsNothing);
      await tester.pumpWidget(
        _host(const SukoonSkeletonize(loading: false, child: Text('المحتوى'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('المحتوى'), findsOneWidget);
    });
  });
}
