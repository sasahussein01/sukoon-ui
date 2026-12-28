// Sukoon UI v6 (part C) tests: radar/compass/level, shortcuts builder,
// screen-time/battery/focus/app-library dashboards, memories/notes/
// reminders/mail/files/translate/dialer/contacts/maps kits, and the
// Island v3 presets + widget row + standby clock.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
// Island activity handle; barrel hides it in favour of the v18 queue
// model SukoonLiveActivity, so qualify it explicitly here.
import 'package:sukoon_ui/src/sukoon/island/sukoon_island.dart' as island;

Widget _wrap(Widget child, {bool scroll = true}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(
      child: Scaffold(
        body: scroll
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              )
            : Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  group('sukoonCompassCardinal', () {
    test('eight winds + wrap', () {
      expect(sukoonCompassCardinal(0), 'شمال');
      expect(sukoonCompassCardinal(45), 'شمال شرقي');
      expect(sukoonCompassCardinal(90), 'شرق');
      expect(sukoonCompassCardinal(180), 'جنوب');
      expect(sukoonCompassCardinal(270), 'غرب');
      expect(sukoonCompassCardinal(359), 'شمال');
      expect(sukoonCompassCardinal(-90), 'غرب');
      expect(sukoonCompassCardinal(450), 'شرق');
    });
  });

  testWidgets('compass shows heading + cardinal, buttons rotate', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    final List<double> headings = <double>[];
    await tester.pumpWidget(
      _wrap(
        SukoonCompassKit(initialHeading: 90, onHeadingChanged: headings.add),
      ),
    );
    expect(find.text('90°'), findsOneWidget);
    expect(find.text('شرق'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('تدوير مع الاتجاه'));
    await tester.pump();
    expect(find.text('105°'), findsOneWidget);
    expect(headings.last, 105);
    // Drag rotates too.
    await tester.drag(find.text('105°'), const Offset(50, 0));
    await tester.pump();
    expect(headings.last, greaterThan(105));
  });

  testWidgets('radar renders pins + list, tap selects', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    SukoonRadarDevice? picked;
    await tester.pumpWidget(
      _wrap(
        SukoonRadarKit(
          onDeviceSelected: (SukoonRadarDevice d) {
            picked = d;
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('الأجهزة القريبة'), findsOneWidget);
    expect(find.text('سماعات سكون'), findsOneWidget);
    expect(find.text('3.2 م'), findsOneWidget);
    await tester.tap(find.text('ساعتي'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(picked?.name, 'ساعتي');
    expect(tester.takeException(), isNull);
  });

  testWidgets('level resets to مستوٍ', (WidgetTester tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonLevelKit()));
    expect(find.text('مائل'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('تصفير الميزان'));
    await tester.pump();
    expect(find.text('مستوٍ'), findsOneWidget);
    expect(find.text('0.0°'), findsWidgets);
  });

  testWidgets('shortcuts: add, remove, run to completion', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    List<SukoonShortcutBlock> latest = <SukoonShortcutBlock>[];
    bool ran = false;
    await tester.pumpWidget(
      _wrap(
        SukoonShortcutsBuilder(
          onChanged: (List<SukoonShortcutBlock> b) => latest = b,
          onRunComplete: () => ran = true,
        ),
      ),
    );
    expect(find.text('عند إيقاف المنبّه'), findsOneWidget);
    expect(find.textContaining('افتح الستائر'), findsOneWidget);

    await tester.tap(find.text('مؤقّت ١٠ دقائق'));
    await tester.pump();
    expect(latest.length, 4);
    expect(latest.last.kind, SukoonShortcutKind.timer);

    await tester.tap(find.bySemanticsLabel('حذف خطوة افتح الستائر'));
    await tester.pump();
    expect(latest.length, 3);
    expect(
      latest.any((SukoonShortcutBlock b) => b.label == 'افتح الستائر'),
      isFalse,
    );

    await tester.tap(find.bySemanticsLabel('تشغيل الاختصار'));
    await tester.pump();
    // 3 steps x 520ms highlight walk.
    for (int i = 0; i < 6 && !ran; i++) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
    }
    expect(ran, isTrue);
  });

  testWidgets('shortcuts: drag handle reorders blocks', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    List<SukoonShortcutBlock> latest = <SukoonShortcutBlock>[];
    await tester.pumpWidget(
      _wrap(
        SukoonShortcutsBuilder(
          onChanged: (List<SukoonShortcutBlock> b) => latest = b,
        ),
        scroll: false,
      ),
    );
    await tester.pump();
    final Finder handle = find.byIcon(Icons.drag_handle_rounded).first;
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(handle),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(latest, isNotEmpty);
    expect(latest.first.label, isNot('افتح الستائر'));
  });

  testWidgets('dashboards render: screen time, battery, focus', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    SukoonFocusMode? toggledMode;
    bool? toggledOn;
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            const SukoonScreenTimeDashboard(),
            const SizedBox(height: 16),
            const SukoonBatteryHealthDashboard(),
            const SizedBox(height: 16),
            SukoonFocusModesPicker(
              onModeChanged: (SukoonFocusMode mode, bool on) {
                toggledMode = mode;
                toggledOn = on;
              },
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('6 س 6 د'), findsOneWidget); // 366 minutes total
    expect(find.text('92٪'), findsOneWidget);
    expect(find.text('386 دورة شحن'), findsOneWidget);
    expect(find.text('العمل'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.bySemanticsLabel('تفعيل وضع العمل'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('تفعيل وضع العمل'));
    await tester.pump();
    expect(toggledMode?.id, 'work');
    expect(toggledOn, isTrue);
    expect(find.textContaining('مفعّل الآن'), findsOneWidget);
  });

  testWidgets('app library: folders unfold, search filters', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    SukoonLibraryApp? picked;
    await tester.pumpWidget(
      _wrap(
        SukoonAppLibrary(onAppSelected: (SukoonLibraryApp app) => picked = app),
      ),
    );
    expect(find.text('إنتاجية'), findsOneWidget);
    expect(find.text('مكتبة التطبيقات'), findsOneWidget);

    await tester.tap(find.text('ترفيه'));
    await tester.pump();
    expect(find.text('الموسيقى'), findsOneWidget);
    await tester.tap(find.text('الموسيقى'));
    await tester.pump();
    expect(picked?.name, 'الموسيقى');

    await tester.enterText(find.byType(TextField), 'البريد');
    await tester.pump();
    expect(find.text('البريد'), findsWidgets);
    expect(find.text('إنتاجية'), findsNothing);
    expect(find.text('ترفيه'), findsNothing);

    await tester.enterText(find.byType(TextField), 'غير موجود');
    await tester.pump();
    expect(find.textContaining('لا نتائج'), findsOneWidget);
  });

  testWidgets('memories carousel pages with dots', (WidgetTester tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonMemoriesCarousel()));
    await tester.pump();
    expect(find.text('غروب على النيل'), findsOneWidget);
    await tester.fling(find.text('غروب على النيل'), const Offset(300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('رحلة البحر الأحمر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notes: folder filter + checklist toggle', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonNotesKit()));
    expect(find.text('أفكار مشروع سكون'), findsOneWidget);
    expect(find.text('قهوة'), findsOneWidget);
    await tester.tap(find.text('قهوة'));
    await tester.pump();
    await tester.tap(find.text('عمل').first);
    await tester.pump();
    expect(find.text('قائمة التسوق'), findsNothing);
    expect(find.text('ملخص اجتماع الاثنين'), findsOneWidget);
  });

  testWidgets('reminders: complete + flag update smart counts', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    bool? lastDone;
    await tester.pumpWidget(
      _wrap(
        SukoonRemindersKit(
          onReminderToggled: (SukoonReminder r, bool done) => lastDone = done,
        ),
      ),
    );
    expect(find.text('4 تذكيرات مفتوحة'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('إكمال اتصل بأمي'));
    await tester.pump();
    expect(lastDone, isTrue);
    expect(find.text('3 تذكيرات مفتوحة'), findsOneWidget);
  });

  testWidgets('mail: swipe archives one way, deletes the other', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    final List<SukoonMailAction> actions = <SukoonMailAction>[];
    await tester.pumpWidget(
      _wrap(
        SukoonMailKit(
          onMailAction: (SukoonMailMessage m, SukoonMailAction a) =>
              actions.add(a),
        ),
      ),
    );
    expect(find.text('سارة أحمد'), findsOneWidget);
    expect(find.text('مهم'), findsOneWidget); // VIP badge
    expect(find.textContaining('2 رسائل غير مقروءة'), findsOneWidget);

    // RTL: start-to-end swipe travels leftwards -> archive.
    await tester.drag(find.text('سارة أحمد'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(actions, <SukoonMailAction>[SukoonMailAction.archive]);
    expect(find.text('سارة أحمد'), findsNothing);

    await tester.drag(find.text('فريق سكون'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(actions.last, SukoonMailAction.delete);
    expect(find.text('فريق سكون'), findsNothing);
  });

  testWidgets('files: grid/list toggle', (WidgetTester tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonFilesKit()));
    expect(find.text('عرض المشروع.pdf'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('عرض قائمة'));
    await tester.pump();
    expect(find.textContaining('٢٫٤ م.ب • اليوم'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('عرض شبكي'));
    await tester.pump();
    expect(find.text('٢٫٤ م.ب'), findsOneWidget);
  });

  testWidgets('translate: dictionary, swap, mic pulse toggle', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonTranslateKit()));
    expect(find.text('Good morning'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('تبديل اللغتين'));
    await tester.pump();
    // Source is now "Good morning", result back to Arabic.
    expect(find.text('صباح الخير'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('ترجمة صوتية'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('جارٍ الاستماع…'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('إيقاف الاستماع'));
    await tester.pump();
    expect(find.text('اضغط وتحدّث'), findsOneWidget);
  });

  testWidgets('dialer: type, backspace, call', (WidgetTester tester) async {
    _phoneSize(tester);
    String? called;
    await tester.pumpWidget(
      _wrap(SukoonDialerKit(onCall: (String n) => called = n)),
    );
    await tester.tap(find.bySemanticsLabel('رقم 5'));
    await tester.tap(find.bySemanticsLabel('رقم 5'));
    await tester.tap(find.bySemanticsLabel('رقم 0'));
    await tester.pump();
    expect(find.text('550'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('حذف آخر رقم'));
    await tester.pump();
    expect(find.text('55'), findsOneWidget);
    await tester.ensureVisible(find.bySemanticsLabel('اتصال'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('اتصال'));
    await tester.pump();
    expect(called, '55');
  });

  testWidgets('contacts: grouped + search', (WidgetTester tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_wrap(const SukoonContactsKit()));
    expect(find.text('أحمد سامي'), findsOneWidget);
    expect(find.text('سارة أحمد'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'مريم');
    await tester.pump();
    expect(find.text('مريم حسن'), findsOneWidget);
    expect(find.text('أحمد سامي'), findsNothing);
  });

  testWidgets('maps sheet: pins, place card, steps', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    SukoonMapPlace? directionsTo;
    await tester.pumpWidget(
      _wrap(
        SukoonMapsSheetKit(
          onDirections: (SukoonMapPlace p) => directionsTo = p,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('مقهى سكون'), findsWidgets);
    expect(find.textContaining('اتجه شمالًا'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('حديقة النيل'));
    await tester.pump();
    expect(find.textContaining('الاتجاهات إلى حديقة النيل'), findsOneWidget);
    await tester.ensureVisible(find.text('انطلق'));
    await tester.pump();
    await tester.tap(find.text('انطلق'));
    await tester.pump();
    expect(directionsTo?.name, 'حديقة النيل');
    expect(tester.takeException(), isNull);
  });

  testWidgets('all kits smoke-render at 390dp without overflow', (
    WidgetTester tester,
  ) async {
    _phoneSize(tester);
    final List<Widget> kits = <Widget>[
      const SukoonRadarKit(),
      const SukoonCompassKit(),
      const SukoonLevelKit(),
      const SukoonShortcutsBuilder(),
      const SukoonScreenTimeDashboard(),
      const SukoonBatteryHealthDashboard(),
      const SukoonFocusModesPicker(),
      const SukoonAppLibrary(),
      const SukoonMemoriesCarousel(),
      const SukoonNotesKit(),
      const SukoonRemindersKit(),
      const SukoonMailKit(),
      const SukoonFilesKit(),
      const SukoonTranslateKit(),
      const SukoonDialerKit(),
      const SukoonContactsKit(),
      const SukoonMapsSheetKit(),
    ];
    for (final Widget kit in kits) {
      await tester.pumpWidget(_wrap(kit));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.takeException(),
        isNull,
        reason: '${kit.runtimeType} overflowed or threw',
      );
    }
  });

  group('Island v3', () {
    testWidgets('share-receive preset shows and accept fires', (
      WidgetTester tester,
    ) async {
      _phoneSize(tester);
      bool accepted = false;
      bool declined = false;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext context) => GestureDetector(
              onTap: () => SukoonIslandV3.showShareReceive(
                context,
                from: 'سارة',
                item: '٣ صور من الرحلة',
                onAccept: () => accepted = true,
                onDecline: () => declined = true,
              ),
              child: const Text('افتح الطلب'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افتح الطلب'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('قبول'), findsOneWidget);
      expect(find.text('رفض'), findsOneWidget);
      expect(find.textContaining('سارة يريد مشاركة'), findsOneWidget);
      await tester.tap(find.text('قبول'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(accepted, isTrue);
      expect(declined, isFalse);
    });

    testWidgets('cast picker lists devices and selects', (
      WidgetTester tester,
    ) async {
      _phoneSize(tester);
      SukoonCastDevice? picked;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext context) => GestureDetector(
              onTap: () => SukoonIslandV3.showCastPicker(
                context,
                onSelect: (SukoonCastDevice d) => picked = d,
              ),
              child: const Text('ابث'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ابث'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('تلفاز الصالون'), findsOneWidget);
      await tester.tap(find.text('مكبر المطبخ'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(picked?.id, 'speaker');
      SukoonIsland.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
    });

    testWidgets('live presets: hotspot, vpn, car, workout', (
      WidgetTester tester,
    ) async {
      _phoneSize(tester);
      late BuildContext ctx;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext context) {
              ctx = context;
              return const Text('جاهز');
            },
          ),
        ),
      );

      final island.SukoonLiveActivity hotspot = SukoonIslandV3.showHotspot(
        ctx,
        connectedDevices: 2,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.textContaining('نقطة الاتصال'), findsOneWidget);
      hotspot.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final island.SukoonLiveActivity vpn = SukoonIslandV3.showVpn(
        ctx,
        server: 'القاهرة',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('اتصال آمن'), findsOneWidget);
      vpn.update(
        SukoonIslandV3.vpnContent(server: 'القاهرة', connected: false),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('جارٍ الاتصال…'), findsOneWidget);
      vpn.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final island.SukoonLiveActivity car = SukoonIslandV3.showCarNowPlaying(
        ctx,
        title: 'ليلة هادئة',
        artist: 'فرقة سكون',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('ليلة هادئة'), findsOneWidget);
      car.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final island.SukoonLiveActivity workout = SukoonIslandV3.showWorkoutRings(
        ctx,
        move: 0.7,
        exercise: 0.45,
        stand: 0.8,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('جري صباحي'), findsOneWidget);
      workout.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
    });

    testWidgets('widget row + standby clock render and tap', (
      WidgetTester tester,
    ) async {
      _phoneSize(tester);
      bool tapped = false;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonIslandClock(
                initialTime: DateTime(2026, 12, 24, 21, 41),
                batteryPercent: 82,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                color: const Color(0xFF0C1712),
                child: SukoonIslandWidgetRow(
                  items: <SukoonIslandWidgetItem>[
                    SukoonIslandWidgetItem(
                      icon: Icons.flashlight_on_rounded,
                      label: 'المصباح',
                      active: true,
                      onTap: () => tapped = true,
                    ),
                    const SukoonIslandWidgetItem(
                      icon: Icons.photo_camera_rounded,
                      label: 'الكاميرا',
                      badge: '3',
                    ),
                    const SukoonIslandWidgetItem(
                      icon: Icons.timer_rounded,
                      label: 'المؤقّت',
                    ),
                    const SukoonIslandWidgetItem(
                      icon: Icons.note_alt_rounded,
                      label: 'ملاحظة',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('9:41'), findsOneWidget);
      expect(find.textContaining('الخميس 24 ديسمبر'), findsOneWidget);
      expect(find.text('82٪'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('المصباح'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
