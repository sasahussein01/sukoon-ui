// Sukoon UI v11 — premium emoji system tests.
// Imports the new library directly (coordinator wires the exports).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    darkTheme: SukoonLuxury.agentDark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: reduceMotion
          ? MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: child,
            )
          : child,
    ),
  );
}

void main() {
  group('registry integrity', () {
    test('bundles 300+ emoji across all categories', () {
      expect(SukoonEmojiRegistry.all.length, greaterThanOrEqualTo(300));
      for (final SukoonPremiumEmojiCategory category
          in SukoonEmojiRegistry.categories) {
        expect(
          SukoonEmojiRegistry.byCategory(category),
          isNotEmpty,
          reason: category.name,
        );
        expect(
          SukoonEmojiRegistry.bySlug(category.representativeSlug),
          isNotNull,
          reason: 'representative of ${category.name}',
        );
      }
      final Set<String> slugs = SukoonEmojiRegistry.all
          .map((SukoonEmoji e) => e.slug)
          .toSet();
      expect(slugs.length, SukoonEmojiRegistry.all.length);
    });

    test('every asset path exists on disk', () {
      for (final SukoonEmoji emoji in SukoonEmojiRegistry.all) {
        expect(
          File(emoji.assetPath).existsSync(),
          isTrue,
          reason: emoji.assetPath,
        );
        if (emoji.animatedAssetPath != null) {
          expect(
            File(emoji.animatedAssetPath!).existsSync(),
            isTrue,
            reason: emoji.animatedAssetPath,
          );
        }
        for (final String path in emoji.skinToneAssets.values) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
        expect(emoji.arabicName, isNotEmpty, reason: emoji.slug);
        expect(emoji.unicode, isNotEmpty, reason: emoji.slug);
      }
      expect(File('assets/emoji/LICENSE-FluentEmoji.txt').existsSync(), isTrue);
    });

    test('hero emoji have animations and hands have skin tones', () {
      expect(SukoonEmojiRegistry.animated.length, greaterThanOrEqualTo(20));
      expect(SukoonEmojiRegistry.bySlug('fire')!.hasAnimation, isTrue);
      expect(SukoonEmojiRegistry.bySlug('red_heart')!.hasAnimation, isTrue);
      final SukoonEmoji hand = SukoonEmojiRegistry.bySlug('waving_hand')!;
      expect(hand.supportsSkinTone, isTrue);
      expect(hand.assetFor(SukoonSkinTone.dark), contains('waving_hand_dark'));
      expect(hand.assetFor(SukoonSkinTone.standard), hand.assetPath);
    });
  });

  group('search & lookup', () {
    test('Arabic search finds fire and hearts', () {
      expect(
        SukoonEmojiRegistry.search('نار').map((SukoonEmoji e) => e.slug),
        contains('fire'),
      );
      expect(
        SukoonEmojiRegistry.search('قلب').map((SukoonEmoji e) => e.slug),
        contains('red_heart'),
      );
      // Diacritics / ة-ه / hamza normalization.
      expect(
        SukoonEmojiRegistry.search('قَلْبٌ').map((SukoonEmoji e) => e.slug),
        contains('red_heart'),
      );
      expect(
        SukoonEmojiRegistry.search('ضحك').map((SukoonEmoji e) => e.slug),
        contains('face_with_tears_of_joy'),
      );
    });

    test('English search and unicode lookup', () {
      expect(SukoonEmojiRegistry.search('fire').first.slug, 'fire');
      expect(SukoonEmojiRegistry.byUnicode('🔥')!.slug, 'fire');
      expect(SukoonEmojiRegistry.byUnicode('❤️')!.slug, 'red_heart');
      expect(SukoonEmojiRegistry.byUnicode('❤')!.slug, 'red_heart');
      expect(SukoonEmojiRegistry.byUnicode('👋🏽')!.slug, 'waving_hand');
      expect(SukoonEmojiRegistry.search('🔥').first.slug, 'fire');
      expect(SukoonEmojiRegistry.search(''), SukoonEmojiRegistry.all);
    });
  });

  group('emoji text parsing', () {
    test('segments split text and emoji, honoring skin tones', () {
      final List<({String text, SukoonEmoji? emoji, SukoonSkinTone tone})>
      segments = SukoonEmojiText.segments('أهلًا 🔥❤️ و👋🏽!');
      final List<SukoonEmoji> found = segments
          .map((s) => s.emoji)
          .whereType<SukoonEmoji>()
          .toList();
      expect(found.map((SukoonEmoji e) => e.slug), <String>[
        'fire',
        'red_heart',
        'waving_hand',
      ]);
      expect(
        segments.lastWhere((s) => s.emoji?.slug == 'waving_hand').tone,
        SukoonSkinTone.medium,
      );
      expect(segments.first.text, 'أهلًا ');
    });

    testWidgets('renders inline images', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SukoonEmojiText('جاهز 🔥❤️؟')));
      await tester.pump();
      expect(find.byType(Image), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('picker', () {
    testWidgets('renders tabs/search/grid and tap picks', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SukoonEmoji? picked;
      List<SukoonEmoji>? recents;
      await tester.pumpWidget(
        _wrap(
          SukoonEmojiPicker(
            onPick: (SukoonEmoji e) => picked = e,
            onRecentChanged: (List<SukoonEmoji> r) => recents = r,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('الرموز التعبيرية'), findsOneWidget);
      expect(find.text('الملصقات'), findsOneWidget);
      expect(find.text('صور متحركة'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'نار');
      await tester.pump();
      expect(find.bySemanticsLabel(RegExp('نار')), findsWidgets);
      await tester.tap(
        find
            .descendant(of: find.byType(GridView), matching: find.byType(Image))
            .first,
      );
      await tester.pump();
      expect(picked?.slug, 'fire');
      expect(recents?.first.slug, 'fire');
      expect(tester.takeException(), isNull);
    });

    testWidgets('sticker tab shows bundled packs and picks', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SukoonSticker? picked;
      await tester.pumpWidget(
        _wrap(
          SukoonEmojiPicker(
            onPick: (_) {},
            onStickerPick: (SukoonSticker s) => picked = s,
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('الملصقات'));
      await tester.pump();
      expect(find.text('سكون الذهبية'), findsOneWidget);
      await tester.tap(
        find
            .descendant(of: find.byType(GridView), matching: find.byType(Image))
            .first,
      );
      await tester.pump();
      expect(picked?.emojiUnicode, '🔥');
      expect(tester.takeException(), isNull);
    });

    testWidgets('animated tab shows APNG emoji', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(SukoonEmojiPicker(onPick: (_) {})));
      await tester.pump();
      await tester.tap(find.text('صور متحركة'));
      await tester.pump();
      expect(find.byType(Image), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('chat pieces', () {
    testWidgets('big bubble, reaction bar and burst render', (
      WidgetTester tester,
    ) async {
      bool burstDone = false;
      SukoonReaction? tapped;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonBigEmojiBubble(
                emoji: SukoonEmojiRegistry.bySlug('fire')!,
                timeLabel: '5:09 م',
              ),
              SukoonEmojiReactionBar(
                reactions: <SukoonReaction>[
                  SukoonReaction(
                    emoji: SukoonEmojiRegistry.bySlug('red_heart')!,
                    count: 12,
                    selected: true,
                  ),
                  SukoonReaction(
                    emoji: SukoonEmojiRegistry.bySlug('fire')!,
                    count: 3,
                  ),
                ],
                onTap: (SukoonReaction r) => tapped = r,
              ),
              Expanded(
                child: SukoonReactionBurst(
                  emoji: SukoonEmojiRegistry.bySlug('sparkles')!,
                  count: 8,
                  duration: const Duration(milliseconds: 300),
                  onDone: () => burstDone = true,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('5:09 م'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pump();
      expect(tapped?.emoji.slug, 'fire');
      await tester.pump(const Duration(milliseconds: 400));
      expect(burstDone, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion uses static art', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SukoonEmojiImage(
            emoji: SukoonEmojiRegistry.bySlug('fire')!,
            size: 64,
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      final Image image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, 'assets/emoji/fire.png');
    });

    testWidgets('emoji button opens picker sheet', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SukoonEmoji? picked;
      await tester.pumpWidget(
        _wrap(SukoonEmojiButton(onPick: (SukoonEmoji e) => picked = e)),
      );
      await tester.pump();
      await tester.tap(find.byType(SukoonEmojiButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SukoonEmojiPicker), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'قلب أحمر');
      await tester.pump();
      await tester.tap(
        find
            .descendant(of: find.byType(GridView), matching: find.byType(Image))
            .first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(picked?.slug, 'red_heart');
      expect(tester.takeException(), isNull);
    });
  });

  group('sticker packs', () {
    test('import factories build packs from assets and URLs', () {
      final SukoonStickerPack fromAssets = SukoonStickerPack.fromAssets(
        id: 'mine',
        name: 'Mine',
        arabicName: 'حزمتي',
        assetPaths: const <String>['assets/stickers/1.webp'],
        emojiUnicodes: const <String>['🔥'],
      );
      expect(fromAssets.stickers.single.assetPath, 'assets/stickers/1.webp');
      expect(fromAssets.effectiveCover?.emojiUnicode, '🔥');
      final SukoonStickerPack fromUrls = SukoonStickerPack.fromUrls(
        id: 'web',
        name: 'Web',
        arabicName: 'ويب',
        urls: const <String>['https://example.com/a.png'],
      );
      expect(fromUrls.stickers.single.networkUrl, isNotNull);
      expect(SukoonStickerPacks.bundled.length, 2);
      for (final SukoonStickerPack pack in SukoonStickerPacks.bundled) {
        expect(pack.stickers, isNotEmpty);
        for (final SukoonSticker sticker in pack.stickers) {
          expect(File(sticker.assetPath!).existsSync(), isTrue);
        }
      }
    });
  });
}
