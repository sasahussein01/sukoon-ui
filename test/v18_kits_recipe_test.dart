// Sukoon UI v18 (part C) tests: kits v3 render + interact, recipe
// block model, community recipe JSON round-trip + validation, and
// the visual recipe studio (palette/canvas/editor/preview/undo).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_kits_v18.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_recipe_studio_v18.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  );
}

void _phone(WidgetTester tester, {double height = 1700}) {
  tester.view.physicalSize = Size(430, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('community recipe JSON', () {
    test('built-in recipes round-trip exactly', () {
      expect(SukoonCommunityRecipes.builtIn.length, 3);
      for (final SukoonCommunityRecipe recipe
          in SukoonCommunityRecipes.builtIn) {
        final String file = recipe.encode();
        final SukoonCommunityRecipe back = SukoonCommunityRecipe.decode(file);
        expect(back, recipe);
        expect(back.name, recipe.name);
        expect(back.author, isNotEmpty);
        expect(back.tags, isNotEmpty);
        expect(back.version, matches(RegExp(r'^\d+\.\d+\.\d+$')));
        expect(back.blocks.length, recipe.blocks.length);
        // The file is a readable JSON document with the v18 marker.
        final Map<String, Object?> json = (jsonDecode(file) as Map)
            .cast<String, Object?>();
        expect(json['sukoonCommunityRecipe'], 18);
      }
    });

    test('custom recipe with every block type round-trips', () {
      final SukoonCommunityRecipe recipe = SukoonCommunityRecipe(
        name: 'كل الكتل',
        author: 'مختبر',
        tags: const <String>['اختبار'],
        version: '0.1.0',
        blocks: <SukoonRecipeBlock>[
          for (final SukoonRecipeBlockType t in SukoonRecipeBlockType.values)
            SukoonRecipeBlock.fresh(t, id: 'b-${t.name}'),
        ],
      );
      expect(SukoonCommunityRecipe.decode(recipe.encode()), recipe);
    });

    test('validation rejects malformed files with reasons', () {
      Map<String, Object?> base() =>
          (jsonDecode(SukoonCommunityRecipes.builtIn.first.encode()) as Map)
              .cast<String, Object?>();

      String encode(Map<String, Object?> json) => jsonEncode(json);

      // Not JSON at all / wrong marker.
      expect(
        () => SukoonCommunityRecipe.decode('مش json'),
        throwsFormatException,
      );
      expect(SukoonCommunityRecipe.tryDecode('[]'), isNull);
      final Map<String, Object?> wrongMarker = base()
        ..['sukoonCommunityRecipe'] = 17;
      expect(
        () => SukoonCommunityRecipe.decode(encode(wrongMarker)),
        throwsFormatException,
      );

      // Bad version, empty name/author, too many tags.
      expect(
        () => SukoonCommunityRecipe.decode(encode(base()..['version'] = 'v1')),
        throwsFormatException,
      );
      expect(
        () => SukoonCommunityRecipe.decode(encode(base()..['name'] = '  ')),
        throwsFormatException,
      );
      expect(
        () => SukoonCommunityRecipe.decode(
          encode(base()..['tags'] = List<String>.filled(9, 'وسم')),
        ),
        throwsFormatException,
      );

      // Unknown block type, duplicate ids, empty blocks.
      final Map<String, Object?> unknown = base();
      ((unknown['blocks'] as List).first as Map)['type'] = 'hologram';
      expect(
        () => SukoonCommunityRecipe.decode(encode(unknown)),
        throwsFormatException,
      );

      final Map<String, Object?> dup = base();
      final List<dynamic> dupBlocks = dup['blocks'] as List;
      (dupBlocks[1] as Map)['id'] = (dupBlocks[0] as Map)['id'];
      expect(
        () => SukoonCommunityRecipe.decode(encode(dup)),
        throwsFormatException,
      );

      expect(
        () => SukoonCommunityRecipe.decode(
          encode(base()..['blocks'] = <Object?>[]),
        ),
        throwsFormatException,
      );

      // Out-of-range props and unknown variant.
      final Map<String, Object?> badRadius = base();
      (((badRadius['blocks'] as List).first as Map)['props'] as Map)['radius'] =
          99;
      expect(
        () => SukoonCommunityRecipe.decode(encode(badRadius)),
        throwsFormatException,
      );

      final Map<String, Object?> badTint = base();
      (((badTint['blocks'] as List).first as Map)['props'] as Map)['tint'] =
          1.5;
      expect(
        () => SukoonCommunityRecipe.decode(encode(badTint)),
        throwsFormatException,
      );

      final Map<String, Object?> badVariant = base();
      (((badVariant['blocks'] as List).first as Map)['props']
              as Map)['variant'] =
          'neon-glow';
      expect(
        () => SukoonCommunityRecipe.decode(encode(badVariant)),
        throwsFormatException,
      );

      // Nested (non-scalar) prop values are refused.
      final Map<String, Object?> nested = base();
      (((nested['blocks'] as List).first as Map)['props'] as Map)['label'] =
          <String, Object?>{'x': 1};
      expect(
        () => SukoonCommunityRecipe.decode(encode(nested)),
        throwsFormatException,
      );

      // validateJson reports errors without throwing.
      expect(SukoonCommunityRecipe.validateJson(base()), isEmpty);
      expect(SukoonCommunityRecipe.validateJson(wrongMarker), isNotEmpty);
    });

    test('block props: defaults, clamping, immutability', () {
      final SukoonRecipeBlock bare = SukoonRecipeBlock(
        id: 'x',
        type: SukoonRecipeBlockType.button,
      );
      expect(bare.label, SukoonRecipeBlockType.button.defaultLabel);
      expect(bare.variant, 'filled');
      expect(bare.radius, 24);

      final SukoonRecipeBlock wild = bare.withProps(<String, Object?>{
        'radius': 500,
        'tint': -2,
        'value': 7,
      });
      expect(wild.radius, 48);
      expect(wild.tint, 0);
      expect(wild.value, 1);
      // Original untouched; props map is unmodifiable.
      expect(bare.radius, 24);
      expect(() => bare.props['label'] = 'x', throwsUnsupportedError);
    });
  });

  group('kits v3', () {
    testWidgets('travel kit: header, flight island, timeline, audio', (
      tester,
    ) async {
      _phone(tester);
      bool? audio;
      final List<String> actions = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonTravelKitV18(
            onAction: actions.add,
            onAudioGuideChanged: (bool v) => audio = v,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('رحلة MS'), findsOneWidget);
      expect(find.text('رحلتك إلى الإسكندرية'), findsOneWidget);
      expect(find.text('مكتبة الإسكندرية'), findsWidgets);
      expect(find.byType(SukoonProceduralPhotoV18), findsWidgets);

      await tester.tap(find.text('اليوم الثاني'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('حدائق المنتزه'), findsWidgets);
      expect(actions, contains('day:2'));

      await tester.tap(find.text('الدليل الصوتي'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(audio, isTrue);
      await tester.tap(find.text('الدليل الصوتي'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(audio, isFalse);
    });

    testWidgets('food kit: dishes, live strip, cart dock checkout', (
      tester,
    ) async {
      _phone(tester);
      int? total;
      await tester.pumpWidget(
        _wrap(SukoonFoodKitV18(onCheckout: (int v) => total = v)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('كشري سكون الذهبي'), findsOneWidget);
      expect(find.textContaining('طلبك رقم ٤٢'), findsOneWidget);

      // Advance the live-activity strip.
      await tester.tap(find.textContaining('طلبك رقم ٤٢'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('خرج للتوصيل'), findsOneWidget);

      // Add a second koshary, then check out from the dock.
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('170 ج.م'), findsOneWidget);
      await tester.tap(find.text('170 ج.م'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(total, 170);
    });

    testWidgets('camera kit: shutter captures, video island records', (
      tester,
    ) async {
      _phone(tester, height: 1900);
      int captures = 0;
      bool? recording;
      await tester.pumpWidget(
        _wrap(
          SukoonCameraKitV18(
            onCapture: (int v) => captures = v,
            onRecordingChanged: (bool v) => recording = v,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('شريط الفيلم'), findsOneWidget);
      expect(find.text('لسه ما صوّرتش'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('التقاط صورة'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(captures, 1);
      expect(find.text('اتصوّر 1'), findsOneWidget);

      await tester.tap(find.text('فيديو'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('بدء التسجيل'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(recording, isTrue);
      expect(find.text('بيتسجّل الآن'), findsOneWidget);
    });

    testWidgets('maps kit: procedural map, pins, ETA, place sheet', (
      tester,
    ) async {
      _phone(tester, height: 1900);
      final List<String> actions = <String>[];
      await tester.pumpWidget(_wrap(SukoonMapsKitV18(onAction: actions.add)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('إلى مكتبة الإسكندرية'), findsOneWidget);
      expect(find.text('ابدأ المشوار'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('قلعة قايتباي'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('إلى قلعة قايتباي'), findsOneWidget);
      expect(actions, contains('place:قلعة قايتباي'));

      await tester.tap(find.textContaining('عربية'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('٨ دقائق'), findsWidgets);
      expect(actions, contains('transport:عربية'));
    });

    testWidgets('procedural photo + audio mini render standalone', (
      tester,
    ) async {
      _phone(tester, height: 800);
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonProceduralPhotoV18(
                scene: SukoonProceduralSceneV18.dish,
                height: 180,
              ),
              SukoonAudioIslandMiniV18(title: 'اختبار الصوت'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('اختبار الصوت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('recipe studio', () {
    testWidgets('renders palette, canvas, editor and phone preview', (
      tester,
    ) async {
      _phone(tester, height: 3600);
      await tester.pumpWidget(_wrap(const SukoonRecipeStudio()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('استوديو الوصفات'), findsOneWidget);
      expect(find.textContaining('لوحة الكتل'), findsOneWidget);
      expect(find.text('لوحة الرسم — اسحب لإعادة الترتيب'), findsOneWidget);
      expect(find.text('معاينة حية'), findsOneWidget);
      expect(find.text('وصفات المجتمع الجاهزة'), findsOneWidget);
      expect(find.byType(SukoonRecipeBlockPreview), findsWidgets);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(Slider), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('add from palette, reorder, edit label, undo', (tester) async {
      _phone(tester, height: 2600);
      SukoonCommunityRecipe? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonRecipeStudio(
            onChanged: (SukoonCommunityRecipe r) => latest = r,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final int before = SukoonCommunityRecipes.builtIn.first.blocks.length;

      // Tap a palette tile to append a toggle block.
      await tester.tap(find.bySemanticsLabel('إضافة كتلة مفتاح'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(latest, isNotNull);
      expect(latest!.blocks.length, before + 1);
      expect(latest!.blocks.last.type, SukoonRecipeBlockType.toggle);

      // Reorder: move the first canvas block down.
      final String firstId = latest!.blocks.first.id;
      await tester.tap(find.bySemanticsLabel('نقل لأسفل').first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(latest!.blocks[1].id, firstId);

      // Edit the selected block label through the editor field.
      await tester.enterText(find.byType(TextField), 'عنوان جديد هادئ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        latest!.blocks.any(
          (SukoonRecipeBlock b) => b.label == 'عنوان جديد هادئ',
        ),
        isTrue,
      );

      // Undo walks back the label edit, then the reorder, then the add.
      await tester.tap(find.bySemanticsLabel('تراجع'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        latest!.blocks.any(
          (SukoonRecipeBlock b) => b.label == 'عنوان جديد هادئ',
        ),
        isFalse,
      );
      await tester.tap(find.bySemanticsLabel('تراجع'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(latest!.blocks.first.id, firstId);
      await tester.tap(find.bySemanticsLabel('تراجع'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(latest!.blocks.length, before);
    });

    testWidgets('drag palette block onto canvas drop zone', (tester) async {
      _phone(tester, height: 2600);
      SukoonCommunityRecipe? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonRecipeStudio(
            onChanged: (SukoonCommunityRecipe r) => latest = r,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final int before = SukoonCommunityRecipes.builtIn.first.blocks.length;

      final Offset from = tester.getCenter(
        find.bySemanticsLabel('إضافة كتلة زر'),
      );
      final Offset to = tester.getCenter(
        find.text('أفلت هنا للإضافة في الآخر'),
      );
      final TestGesture gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 120));
      await gesture.moveTo(Offset.lerp(from, to, 0.5)!);
      await tester.pump(const Duration(milliseconds: 120));
      await gesture.moveTo(to);
      await tester.pump(const Duration(milliseconds: 120));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 400));

      expect(latest, isNotNull);
      expect(latest!.blocks.length, before + 1);
      expect(latest!.blocks.last.type, SukoonRecipeBlockType.button);
    });

    testWidgets('export copies JSON; import validates clipboard', (
      tester,
    ) async {
      _phone(tester, height: 2400);
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          if (call.method == 'Clipboard.getData') {
            return <String, Object?>{'text': clipboard};
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      SukoonCommunityRecipe? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonRecipeStudio(
            onChanged: (SukoonCommunityRecipe r) => latest = r,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.bySemanticsLabel('تصدير JSON'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(clipboard, isNotNull);
      expect(SukoonCommunityRecipe.tryDecode(clipboard!), isNotNull);
      expect(find.textContaining('اتنسخ ملف الوصفة'), findsOneWidget);

      // Importing the same file back succeeds.
      await tester.tap(find.bySemanticsLabel('استيراد من الحافظة'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('استوردنا وصفة'), findsOneWidget);
      expect(latest, isNotNull);

      // A hostile/invalid file is refused with a notice, no crash.
      clipboard = '{"sukoonCommunityRecipe":18,"name":"x"}';
      await tester.tap(find.bySemanticsLabel('استيراد من الحافظة'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('ما قدرناش نستورد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('built-in recipe rows load into the studio', (tester) async {
      _phone(tester, height: 2600);
      SukoonCommunityRecipe? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonRecipeStudio(
            onChanged: (SukoonCommunityRecipe r) => latest = r,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('ليلة التركيز'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(latest?.name, 'ليلة التركيز');
      expect(
        find.textContaining('استوديو الوصفات • ليلة التركيز'),
        findsOneWidget,
      );
    });
  });
}
