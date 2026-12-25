// Sukoon UI v20 tests: photo icon pack, synced lock/home wallpapers,
// whole-pack JSON manifest, Arabic clock format, preview widgets.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_photo_theme_v18.dart';
import 'package:sukoon_ui/src/sukoon/v20/sukoon_photo_pack_v20.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  final SukoonPhotoThemePreset olive =
      SukoonPhotoThemeSamples.oliveCoast.preset;
  final SukoonPhotoThemePreset desert =
      SukoonPhotoThemeSamples.desertDusk.preset;

  group('SukoonPhotoIconPack', () {
    test('generates every app role, in order, with Arabic labels', () {
      final SukoonPhotoIconPack pack = SukoonPhotoIconPack.fromPreset(olive);
      expect(pack.icons.length, SukoonAppIconRole.values.length);
      expect(pack.icons.length, greaterThanOrEqualTo(14));
      for (int i = 0; i < SukoonAppIconRole.values.length; i++) {
        expect(pack.icons[i].role, SukoonAppIconRole.values[i]);
        expect(pack.icons[i].labelAr, isNotEmpty);
        expect(pack.icons[i].glyphName, isNotEmpty);
      }
      expect(pack.iconFor(SukoonAppIconRole.phone).labelAr, 'الهاتف');
      expect(pack.iconFor(SukoonAppIconRole.wallet).labelAr, 'المحفظة');
      expect(pack.presetName, olive.name);
    });

    test('glyph colours pass WCAG AA on their tiles, light and dark', () {
      for (final bool dark in <bool>[false, true]) {
        final SukoonPhotoIconPack pack = SukoonPhotoIconPack.fromPreset(
          olive,
          dark: dark,
        );
        expect(pack.passesWcagAA, isTrue, reason: 'dark=$dark');
        expect(pack.minContrast, greaterThanOrEqualTo(4.5));
        for (final SukoonPhotoAppIconSpec icon in pack.icons) {
          expect(icon.dark, dark);
          expect(icon.tile.radius, greaterThan(0));
        }
      }
    });

    test('deterministic, and colours follow the preset', () {
      final SukoonPhotoIconPack a = SukoonPhotoIconPack.fromPreset(olive);
      final SukoonPhotoIconPack b = SukoonPhotoIconPack.fromPreset(olive);
      final SukoonPhotoIconPack other = SukoonPhotoIconPack.fromPreset(desert);
      for (int i = 0; i < a.icons.length; i++) {
        expect(a.icons[i].foreground, b.icons[i].foreground);
        expect(a.icons[i].background, b.icons[i].background);
      }
      // A different photo must move the pack's colours.
      final int moved = <int>[
        for (int i = 0; i < a.icons.length; i++)
          if (a.icons[i].background != other.icons[i].background ||
              a.icons[i].foreground != other.icons[i].foreground)
            i,
      ].length;
      expect(moved, greaterThan(a.icons.length ~/ 2));
      expect(a.surface, olive.surfaceLight);
      expect(
        SukoonPhotoIconPack.fromPreset(olive, dark: true).surface,
        olive.surfaceDark,
      );
    });

    test('petal tile mirrors the seed corner for RTL', () {
      const SukoonPetalTileSpec tile = SukoonPetalTileSpec();
      final BorderRadius rtl = tile.borderRadius(60, TextDirection.rtl);
      final BorderRadius ltr = tile.borderRadius(60, TextDirection.ltr);
      expect(rtl.bottomRight.x, lessThan(rtl.topLeft.x));
      expect(ltr.bottomLeft.x, lessThan(ltr.topLeft.x));
    });
  });

  group('SukoonLockWallpaperSpec', () {
    test('all four synced variants derive from the preset wash', () {
      final List<SukoonLockWallpaperSpec> all =
          SukoonLockWallpaperSpec.allVariants(olive);
      expect(all.length, 4);
      expect(all[0].kind, SukoonWallpaperKind.lock);
      expect(all[0].dark, isFalse);
      expect(all[1].dark, isTrue);
      expect(all[2].kind, SukoonWallpaperKind.home);
      expect(all[3].kind, SukoonWallpaperKind.home);
      expect(all[3].dark, isTrue);
      for (final SukoonLockWallpaperSpec spec in all) {
        expect(spec.gradientStops.length, 3);
        expect(spec.seed, olive.seed);
        expect(spec.presetName, olive.name);
        expect(spec.passesWcagAA, isTrue);
        expect(spec.inkContrast, greaterThanOrEqualTo(4.5));
      }
      // Light and dark washes genuinely differ; home is quieter than lock.
      expect(all[0].middle, isNot(all[1].middle));
      expect(all[0].middle, isNot(all[2].middle));
    });

    test('wallpaper colours change with the preset', () {
      final SukoonLockWallpaperSpec a = SukoonLockWallpaperSpec.derive(olive);
      final SukoonLockWallpaperSpec b = SukoonLockWallpaperSpec.derive(desert);
      expect(a.gradientStops, isNot(b.gradientStops));
      expect(a.seed, isNot(b.seed));
    });
  });

  group('SukoonPhotoPackManifest', () {
    test('JSON carries preset, icons and wallpapers with hex colours', () {
      final SukoonPhotoPackManifest manifest =
          SukoonPhotoPackManifest.fromPreset(olive);
      final Map<String, Object?> json =
          jsonDecode(manifest.toJsonString()) as Map<String, Object?>;
      expect(json['version'], SukoonPhotoPackManifest.version);
      expect(json['presetName'], olive.name);
      expect(json['seed'], startsWith('#'));
      expect(json['platformNote'], contains('platform'));
      final List<Object?> icons = json['icons']! as List<Object?>;
      final List<Object?> wallpapers = json['wallpapers']! as List<Object?>;
      expect(icons.length, SukoonAppIconRole.values.length);
      expect(wallpapers.length, 4);
      final Map<String, Object?> first = (icons.first! as Map)
          .cast<String, Object?>();
      for (final String key in <String>[
        'role',
        'labelAr',
        'glyph',
        'iconRole',
        'foreground',
        'background',
        'backgroundAlt',
        'seedDot',
        'tile',
      ]) {
        expect(first.containsKey(key), isTrue, reason: 'missing $key');
      }
      expect(first['role'], 'phone');
      expect(first['foreground'], startsWith('#'));
    });

    test('manifest JSON round-trips through fromJson', () {
      final SukoonPhotoPackManifest manifest =
          SukoonPhotoPackManifest.fromPreset(desert, dark: true);
      final SukoonPhotoPackManifest restored = SukoonPhotoPackManifest.fromJson(
        (jsonDecode(manifest.toJsonString(indent: false))! as Map)
            .cast<String, Object?>(),
      );
      expect(restored.presetName, manifest.presetName);
      expect(restored.seed, manifest.seed);
      expect(restored.dark, isTrue);
      expect(restored.icons.length, manifest.icons.length);
      expect(restored.wallpapers.length, manifest.wallpapers.length);
      for (int i = 0; i < manifest.icons.length; i++) {
        expect(restored.icons[i].role, manifest.icons[i].role);
        expect(restored.icons[i].foreground, manifest.icons[i].foreground);
        expect(restored.icons[i].background, manifest.icons[i].background);
        expect(restored.icons[i].tile.radius, manifest.icons[i].tile.radius);
      }
      final SukoonLockWallpaperSpec lockDark = restored.wallpaperFor(
        SukoonWallpaperKind.lock,
        dark: true,
      );
      // Hex is 8-bit per channel, so compare quantized ARGB values.
      expect(
        lockDark.gradientStops.map((Color c) => c.toARGB32()).toList(),
        manifest.wallpapers[1].gradientStops
            .map((Color c) => c.toARGB32())
            .toList(),
      );
      expect(lockDark.ink.toARGB32(), manifest.wallpapers[1].ink.toARGB32());
    });

    test('preset extension sugar builds pack, wallpaper, manifest', () {
      expect(
        olive.photoIconPack().icons.length,
        SukoonAppIconRole.values.length,
      );
      expect(olive.photoWallpaper(dark: true).dark, isTrue);
      expect(
        olive.photoWallpaper(kind: SukoonWallpaperKind.home).kind,
        SukoonWallpaperKind.home,
      );
      expect(olive.photoPackManifest().presetName, olive.name);
    });
  });

  group('SukoonPhotoPackFormat', () {
    test('Arabic clock and date', () {
      final DateTime time = DateTime(2026, 12, 25, 9, 41);
      expect(SukoonPhotoPackFormat.clockAr(time), '٩:٤١ ص');
      expect(
        SukoonPhotoPackFormat.clockAr(DateTime(2026, 12, 25, 21, 5)),
        '٩:٠٥ م',
      );
      expect(SukoonPhotoPackFormat.dateAr(time), contains('٢٥ ديسمبر'));
      expect(SukoonPhotoPackFormat.arabicDigits(123), '١٢٣');
    });
  });

  group('widgets', () {
    testWidgets('icon pack preview shows the home-screen grid RTL', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: SukoonPhotoIconPackPreview(
              pack: SukoonPhotoIconPack.fromPreset(olive),
            ),
          ),
        ),
      );
      expect(find.text(olive.name), findsOneWidget);
      expect(find.text('الهاتف'), findsOneWidget);
      expect(find.text('الملفات'), findsOneWidget);
      expect(find.byType(SukoonPhotoAppIcon), findsNWidgets(15));
      expect(tester.takeException(), isNull);
    });

    testWidgets('single app icon tile renders with label', (
      WidgetTester tester,
    ) async {
      final SukoonPhotoIconPack pack = SukoonPhotoIconPack.fromPreset(
        olive,
        dark: true,
      );
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonPhotoAppIcon(
              spec: pack.iconFor(SukoonAppIconRole.camera),
              showLabel: true,
            ),
          ),
        ),
      );
      expect(find.text('الكاميرا'), findsOneWidget);
      expect(find.byIcon(Icons.photo_camera_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('lock wallpaper preview shows island, clock, buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Center(
              child: SukoonLockWallpaperPreview(
                spec: SukoonLockWallpaperSpec.derive(olive, dark: true),
                now: DateTime(2026, 12, 25, 9, 41),
              ),
            ),
          ),
        ),
      );
      expect(find.text('٩:٤١ ص'), findsOneWidget);
      expect(find.textContaining('٢٥ ديسمبر'), findsOneWidget);
      expect(find.byIcon(Icons.flashlight_on_rounded), findsOneWidget);
      expect(find.byIcon(Icons.photo_camera_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home wallpaper preview renders the glass dock', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Center(
              child: SukoonLockWallpaperPreview(
                spec: SukoonLockWallpaperSpec.derive(
                  olive,
                  kind: SukoonWallpaperKind.home,
                ),
                now: DateTime(2026, 12, 25, 9, 41),
                height: 460,
              ),
            ),
          ),
        ),
      );
      expect(find.text('٩:٤١ ص'), findsOneWidget);
      expect(find.byIcon(Icons.call_rounded), findsOneWidget);
      expect(find.byIcon(Icons.flashlight_on_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
