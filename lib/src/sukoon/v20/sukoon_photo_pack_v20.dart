// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — photo theme FULL app icon pack + synced wallpapers.
///
/// v18 turned one photo into a calm preset ([SukoonPhotoThemePreset])
/// and v19 derived icon duotones / widget glass from it. v20 grows the
/// same preset into the whole home screen:
///
///  * **Icon pack** ([SukoonPhotoIconPack]) — a deterministic spec for
///    every core app role (phone, messages, camera, … files). Each
///    tile's duotone pair starts from the v19 [SukoonPhotoIconTheme]
///    pair for its semantic [SukoonIconRole], then takes a small,
///    fixed per-role hue/lightness step so siblings are distinguishable
///    without leaving the photo's family. Every glyph colour is walked
///    back through [SukoonContrastGuard] to WCAG AA on its own tile —
///    a photo can tint the pack, it can never make it unreadable.
///  * **Synced wallpapers** ([SukoonLockWallpaperSpec]) — lock and
///    home variants, light and dark, whose gradient wash is the
///    preset's backdrop wash leaned toward its seed and gold accent,
///    so icons, widgets and wallpaper read as one quiet object.
///  * **Manifest** ([SukoonPhotoPackManifest]) — the whole pack as
///    JSON (hex colours, glyph names, petal tile geometry) for
///    platform tooling to rasterize or translate.
///
/// Honest platform note: this file produces *specs and previews only*.
/// Applying icons to a real launcher needs an Android icon-pack /
/// adaptive-icon pipeline (or iOS Shortcuts / configuration profiles),
/// and setting a real lock/home wallpaper needs platform APIs
/// (Android `WallpaperManager`, iOS Photos/Shortcuts — there is no
/// public iOS wallpaper-setting API). The manifest is the hand-off
/// format for that tooling; nothing here pretends to apply itself.
///
/// Calm frosted glass, petal corners, a gold seed dot — no glow:
/// matte gradient fills and hairline edges only. Arabic-first RTL.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import '../v19/sukoon_photo_theme_ext_v19.dart';

// ---------------------------------------------------------------------------
// Shared colour helpers (pure, deterministic)
// ---------------------------------------------------------------------------

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

Color _parseHex(String hex) {
  final String digits = hex.replaceFirst('#', '');
  final int value = int.parse(digits, radix: 16);
  return Color(digits.length <= 6 ? 0xFF000000 | value : value);
}

Color _hsl(double hue, double saturation, double lightness) =>
    HSLColor.fromAHSL(
      1,
      hue % 360,
      saturation.clamp(0, 1),
      lightness.clamp(0, 1),
    ).toColor();

/// Shift [color]'s hue by [hueDegrees] and lightness by [lightness],
/// saturation capped so pack siblings stay calm.
Color _stepped(Color color, double hueDegrees, double lightness) {
  final HSLColor hsl = HSLColor.fromColor(color);
  return _hsl(
    hsl.hue + hueDegrees,
    math.min(hsl.saturation, 0.42),
    hsl.lightness + lightness,
  );
}

// ---------------------------------------------------------------------------
// 1) App icon roles + petal tile spec
// ---------------------------------------------------------------------------

/// Core app roles the photo pack covers, in home-screen order.
enum SukoonAppIconRole {
  phone('الهاتف', 'Phone', 'call_rounded', Icons.call_rounded),
  messages(
    'الرسائل',
    'Messages',
    'chat_bubble_rounded',
    Icons.chat_bubble_rounded,
  ),
  camera(
    'الكاميرا',
    'Camera',
    'photo_camera_rounded',
    Icons.photo_camera_rounded,
  ),
  photos(
    'الصور',
    'Photos',
    'photo_library_rounded',
    Icons.photo_library_rounded,
  ),
  music('الموسيقى', 'Music', 'music_note_rounded', Icons.music_note_rounded),
  maps('الخرائط', 'Maps', 'map_rounded', Icons.map_rounded),
  wallet(
    'المحفظة',
    'Wallet',
    'account_balance_wallet_rounded',
    Icons.account_balance_wallet_rounded,
  ),
  health('الصحة', 'Health', 'favorite_rounded', Icons.favorite_rounded),
  settings('الإعدادات', 'Settings', 'settings_rounded', Icons.settings_rounded),
  clock('الساعة', 'Clock', 'schedule_rounded', Icons.schedule_rounded),
  notes(
    'الملاحظات',
    'Notes',
    'sticky_note_2_rounded',
    Icons.sticky_note_2_rounded,
  ),
  weather('الطقس', 'Weather', 'wb_sunny_rounded', Icons.wb_sunny_rounded),
  mail('البريد', 'Mail', 'mail_rounded', Icons.mail_rounded),
  browser('المتصفح', 'Browser', 'public_rounded', Icons.public_rounded),
  files('الملفات', 'Files', 'folder_rounded', Icons.folder_rounded);

  const SukoonAppIconRole(
    this.labelAr,
    this.labelEn,
    this.glyphName,
    this.glyph,
  );

  /// Arabic label shown under the tile (Arabic-first).
  final String labelAr;

  /// English label for tooling / accessibility fallbacks.
  final String labelEn;

  /// Material glyph name exported in the manifest, so platform
  /// tooling can map it to its own icon font / asset set.
  final String glyphName;

  /// Glyph drawn by [SukoonPhotoAppIcon]. A placeholder shape for the
  /// role — real launcher packs substitute their own artwork using
  /// [glyphName] + the exported colours.
  final IconData glyph;

  /// Semantic v19 icon role this app borrows its duotone pair from.
  SukoonIconRole get iconRole => switch (this) {
    SukoonAppIconRole.phone ||
    SukoonAppIconRole.clock ||
    SukoonAppIconRole.mail => SukoonIconRole.primary,
    SukoonAppIconRole.messages ||
    SukoonAppIconRole.maps ||
    SukoonAppIconRole.weather => SukoonIconRole.secondary,
    SukoonAppIconRole.photos ||
    SukoonAppIconRole.health ||
    SukoonAppIconRole.browser => SukoonIconRole.tertiary,
    SukoonAppIconRole.music ||
    SukoonAppIconRole.wallet ||
    SukoonAppIconRole.notes => SukoonIconRole.accent,
    SukoonAppIconRole.camera ||
    SukoonAppIconRole.settings ||
    SukoonAppIconRole.files => SukoonIconRole.neutral,
  };
}

/// Petal tile geometry shared by every icon in the pack: three
/// generous corners, one small seed corner at bottom-start.
@immutable
class SukoonPetalTileSpec {
  const SukoonPetalTileSpec({
    this.radius = 17,
    this.seedCornerRatio = 0.38,
    this.seedDotSize = 5,
    this.borderWidth = 1,
  });

  /// Corner radius at the reference tile size (60dp); previews scale it.
  final double radius;

  /// Seed corner radius as a fraction of [radius].
  final double seedCornerRatio;

  /// Gold seed dot size at the reference tile size.
  final double seedDotSize;

  /// Hairline edge width. A drawn line, never a glow.
  final double borderWidth;

  /// Border radius for a tile of [size] in [direction] (RTL mirrors
  /// the seed corner to bottom-right, the Arabic start side).
  BorderRadius borderRadius(double size, TextDirection direction) {
    final double r = radius * size / 60;
    final double seed = r * seedCornerRatio;
    return direction == TextDirection.rtl
        ? BorderRadius.only(
            topLeft: Radius.circular(r),
            topRight: Radius.circular(r),
            bottomLeft: Radius.circular(r),
            bottomRight: Radius.circular(seed),
          )
        : BorderRadius.only(
            topLeft: Radius.circular(r),
            topRight: Radius.circular(r),
            bottomRight: Radius.circular(r),
            bottomLeft: Radius.circular(seed),
          );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'shape': 'petal',
    'radius': radius,
    'seedCornerRatio': seedCornerRatio,
    'seedDotSize': seedDotSize,
    'borderWidth': borderWidth,
  };

  factory SukoonPetalTileSpec.fromJson(Map<String, Object?> json) =>
      SukoonPetalTileSpec(
        radius: (json['radius']! as num).toDouble(),
        seedCornerRatio: (json['seedCornerRatio']! as num).toDouble(),
        seedDotSize: (json['seedDotSize']! as num).toDouble(),
        borderWidth: (json['borderWidth']! as num).toDouble(),
      );
}

// ---------------------------------------------------------------------------
// 2) One app icon spec + the full pack
// ---------------------------------------------------------------------------

/// One app-icon tile spec: role, glyph, guarded duotone colours,
/// seed dot, hairline edge and petal geometry.
@immutable
class SukoonPhotoAppIconSpec {
  const SukoonPhotoAppIconSpec({
    required this.role,
    required this.dark,
    required this.foreground,
    required this.background,
    required this.backgroundAlt,
    required this.seedDot,
    required this.edge,
    this.tile = const SukoonPetalTileSpec(),
  });

  final SukoonAppIconRole role;

  /// Whether this tile targets dark home screens.
  final bool dark;

  /// Glyph colour — WCAG AA on [background] by construction.
  final Color foreground;

  /// Matte tile ground (gradient start).
  final Color background;

  /// Matte tile ground (gradient end), a quiet step from [background].
  final Color backgroundAlt;

  /// Gold seed dot colour (preset accent, guarded for the tile).
  final Color seedDot;

  /// Hairline edge colour (alpha included; paint as-is).
  final Color edge;

  final SukoonPetalTileSpec tile;

  String get labelAr => role.labelAr;
  String get labelEn => role.labelEn;
  String get glyphName => role.glyphName;
  IconData get glyph => role.glyph;
  SukoonIconRole get iconRole => role.iconRole;

  /// WCAG contrast of the glyph on the tile ground (1–21).
  double get contrastRatio => SukoonContrastGuard.ratio(foreground, background);

  /// Whether the glyph meets WCAG AA (4.5:1) on both gradient ends.
  bool get passesWcagAA =>
      contrastRatio >= 4.5 &&
      SukoonContrastGuard.ratio(foreground, backgroundAlt) >= 4.5;

  Map<String, Object?> toJson() => <String, Object?>{
    'role': role.name,
    'labelAr': labelAr,
    'labelEn': labelEn,
    'glyph': glyphName,
    'iconRole': iconRole.name,
    'dark': dark,
    'foreground': _hex(foreground),
    'background': _hex(background),
    'backgroundAlt': _hex(backgroundAlt),
    'seedDot': _hex(seedDot),
    'edge': _hex(edge),
    'tile': tile.toJson(),
    'contrastRatio': contrastRatio,
  };

  factory SukoonPhotoAppIconSpec.fromJson(Map<String, Object?> json) =>
      SukoonPhotoAppIconSpec(
        role: SukoonAppIconRole.values.byName(json['role']! as String),
        dark: json['dark']! as bool,
        foreground: _parseHex(json['foreground']! as String),
        background: _parseHex(json['background']! as String),
        backgroundAlt: _parseHex(json['backgroundAlt']! as String),
        seedDot: _parseHex(json['seedDot']! as String),
        edge: _parseHex(json['edge']! as String),
        tile: SukoonPetalTileSpec.fromJson(
          (json['tile']! as Map).cast<String, Object?>(),
        ),
      );
}

/// A full app-icon pack derived from one photo preset. Deterministic:
/// the same preset always yields the same pack, tile for tile.
@immutable
class SukoonPhotoIconPack {
  const SukoonPhotoIconPack({
    required this.preset,
    required this.dark,
    required this.icons,
  });

  final SukoonPhotoThemePreset preset;
  final bool dark;

  /// One spec per [SukoonAppIconRole], in role order.
  final List<SukoonPhotoAppIconSpec> icons;

  String get presetName => preset.name;

  /// Surface the pack was tuned against.
  Color get surface => dark ? preset.surfaceDark : preset.surfaceLight;

  /// Backdrop wash behind the pack preview (synced wallpaper wash).
  List<Color> get washStops =>
      (dark ? preset.backdropWashDark : preset.backdropWashLight).stops;

  SukoonPhotoAppIconSpec iconFor(SukoonAppIconRole role) =>
      icons.firstWhere((SukoonPhotoAppIconSpec i) => i.role == role);

  /// Weakest glyph contrast in the pack.
  double get minContrast =>
      icons.map((SukoonPhotoAppIconSpec i) => i.contrastRatio).reduce(math.min);

  bool get passesWcagAA =>
      icons.every((SukoonPhotoAppIconSpec i) => i.passesWcagAA);

  /// Generate the pack for [preset] (light tiles, or [dark] tiles for
  /// dark home screens). Extends the v19 duotones rather than
  /// re-deriving colours from scratch.
  factory SukoonPhotoIconPack.fromPreset(
    SukoonPhotoThemePreset preset, {
    bool dark = false,
  }) {
    final SukoonPhotoIconTheme theme = SukoonPhotoIconThemeEngine.derive(
      preset,
      dark: dark,
    );
    final Color accent = dark ? preset.accentDark : preset.accent;
    final Color ink = dark ? preset.inkDark : preset.inkLight;

    // Fixed per-role steps (hue°, lightness) so siblings sharing one
    // duotone pair stay distinguishable yet inside the photo family.
    const List<(double, double)> steps = <(double, double)>[
      (0, 0),
      (-10, 0.015),
      (8, -0.01),
      (-6, 0.02),
      (12, 0),
      (-12, -0.015),
      (6, 0.01),
      (-8, 0),
      (10, -0.02),
      (-4, 0.015),
      (14, -0.01),
      (-14, 0.02),
      (4, -0.015),
      (-10, 0.01),
      (8, 0.02),
    ];

    final List<SukoonPhotoAppIconSpec> icons = <SukoonPhotoAppIconSpec>[
      for (int i = 0; i < SukoonAppIconRole.values.length; i++)
        _specFor(
          SukoonAppIconRole.values[i],
          theme.pairFor(SukoonAppIconRole.values[i].iconRole),
          steps[i % steps.length],
          dark: dark,
          accent: accent,
          ink: ink,
        ),
    ];
    return SukoonPhotoIconPack(
      preset: preset,
      dark: dark,
      icons: List<SukoonPhotoAppIconSpec>.unmodifiable(icons),
    );
  }

  static SukoonPhotoAppIconSpec _specFor(
    SukoonAppIconRole role,
    SukoonDuotonePair pair,
    (double, double) step, {
    required bool dark,
    required Color accent,
    required Color ink,
  }) {
    final Color background = _stepped(pair.background, step.$1, step.$2);
    // Gradient end: one quiet step deeper (light) / lighter (dark),
    // leaned a touch toward the gold accent.
    final Color backgroundAlt = Color.lerp(
      _stepped(background, 0, dark ? 0.045 : -0.045),
      accent,
      0.08,
    )!;
    // Glyph starts from the stepped duotone foreground and is walked
    // to AA on both gradient ends — checked, never assumed.
    Color foreground = SukoonContrastGuard.ensureContrast(
      _stepped(pair.foreground, step.$1, 0),
      background,
    );
    foreground = SukoonContrastGuard.ensureContrast(foreground, backgroundAlt);
    foreground = SukoonContrastGuard.ensureContrast(foreground, background);
    return SukoonPhotoAppIconSpec(
      role: role,
      dark: dark,
      foreground: foreground,
      background: background,
      backgroundAlt: backgroundAlt,
      seedDot: SukoonContrastGuard.ensureContrast(
        accent,
        background,
        minRatio: 3.2,
      ),
      edge: ink.withValues(alpha: dark ? 0.18 : 0.12),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'presetName': presetName,
    'dark': dark,
    'icons': <Map<String, Object?>>[
      for (final SukoonPhotoAppIconSpec i in icons) i.toJson(),
    ],
  };
}

// ---------------------------------------------------------------------------
// 3) Synced lock / home wallpaper specs
// ---------------------------------------------------------------------------

/// Which wallpaper a spec describes.
enum SukoonWallpaperKind {
  lock('شاشة القفل'),
  home('الشاشة الرئيسية');

  const SukoonWallpaperKind(this.labelAr);

  final String labelAr;
}

/// A wallpaper synced to a photo preset: calm gradient wash from the
/// preset's backdrop wash leaned toward its seed (middle) and gold
/// accent (bottom), guarded clock ink, black island, glass buttons.
///
/// This is a *spec* — colours as hex in [toJson] for platform
/// tooling. Setting it on a real device needs platform APIs
/// (Android `WallpaperManager`; iOS has no public wallpaper API, so
/// Shortcuts/Photos hand-off), which this library deliberately does
/// not fake.
@immutable
class SukoonLockWallpaperSpec {
  const SukoonLockWallpaperSpec({
    required this.kind,
    required this.dark,
    required this.presetName,
    required this.gradientStops,
    required this.seed,
    required this.accent,
    required this.ink,
    required this.mutedInk,
    required this.glassTint,
    required this.glassOpacity,
    required this.island,
    required this.islandSeed,
    required this.buttonTint,
    required this.buttonIcon,
    required this.edge,
  });

  final SukoonWallpaperKind kind;
  final bool dark;
  final String presetName;

  /// Gradient stops top → middle → bottom (matte wash, no glow).
  final List<Color> gradientStops;

  /// Preset seed the wash grew from.
  final Color seed;

  /// Gold accent (seed dot, clock accent marks).
  final Color accent;

  /// Clock ink — guarded to ≥ 7:1 on the middle stop where the wash
  /// allows, never below AA.
  final Color ink;

  /// Date / secondary ink — guarded to AA on the middle stop.
  final Color mutedInk;

  /// Frost tint for glass buttons / dock.
  final Color glassTint;
  final double glassOpacity;

  /// Black island fill + its gold seed.
  final Color island;
  final Color islandSeed;

  /// Flashlight/camera glass button tint + guarded icon colour.
  final Color buttonTint;
  final Color buttonIcon;

  /// Hairline edge for glass elements.
  final Color edge;

  Color get top => gradientStops[0];
  Color get middle => gradientStops[1];
  Color get bottom => gradientStops[2];

  double get inkContrast => SukoonContrastGuard.ratio(ink, middle);
  double get mutedInkContrast => SukoonContrastGuard.ratio(mutedInk, middle);

  bool get passesWcagAA => inkContrast >= 4.5 && mutedInkContrast >= 4.5;

  /// Derive one wallpaper for [preset]. Home variants are quieter
  /// (leaned toward the surface) so icon labels stay readable over
  /// them; lock variants let the photo wash breathe.
  factory SukoonLockWallpaperSpec.derive(
    SukoonPhotoThemePreset preset, {
    SukoonWallpaperKind kind = SukoonWallpaperKind.lock,
    bool dark = false,
  }) {
    final wash = dark ? preset.backdropWashDark : preset.backdropWashLight;
    final Color surface = dark ? preset.surfaceDark : preset.surfaceLight;
    final Color accent = dark ? preset.accentDark : preset.accent;
    final bool home = kind == SukoonWallpaperKind.home;
    final double quiet = home ? 0.35 : 0.12;

    final List<Color> stops = <Color>[
      Color.lerp(wash.top, surface, quiet)!,
      Color.lerp(
        Color.lerp(wash.middle, preset.seed, dark ? 0.18 : 0.12)!,
        surface,
        home ? 0.22 : 0,
      )!,
      Color.lerp(wash.bottom, accent, 0.10)!,
    ];
    final Color middle = stops[1];
    final Color ink = SukoonContrastGuard.ensureContrast(
      dark ? preset.inkDark : preset.inkLight,
      middle,
      minRatio: 7,
    );
    final Color mutedInk = SukoonContrastGuard.ensureContrast(
      Color.lerp(ink, middle, 0.34)!,
      middle,
    );
    final Color glassTint = dark ? preset.glassTintDark : preset.glassTintLight;
    final double glassOpacity = home ? (dark ? 0.30 : 0.46) : 0.34;
    // Button icon guarded on the composited glass ground it sits on.
    final Color buttonGround = Color.alphaBlend(
      glassTint.withValues(alpha: 0.38),
      stops[2],
    );
    return SukoonLockWallpaperSpec(
      kind: kind,
      dark: dark,
      presetName: preset.name,
      gradientStops: List<Color>.unmodifiable(stops),
      seed: preset.seed,
      accent: SukoonContrastGuard.ensureContrast(accent, middle, minRatio: 3.2),
      ink: ink,
      mutedInk: mutedInk,
      glassTint: glassTint,
      glassOpacity: glassOpacity,
      island: SukoonGlassColors.island,
      islandSeed: accent,
      buttonTint: glassTint,
      buttonIcon: SukoonContrastGuard.ensureContrast(ink, buttonGround),
      edge: (dark ? SukoonGlassColors.inkDark : SukoonGlassColors.ink)
          .withValues(alpha: dark ? 0.24 : 0.14),
    );
  }

  /// All four synced variants: lock/home × light/dark, lock first.
  static List<SukoonLockWallpaperSpec> allVariants(
    SukoonPhotoThemePreset preset,
  ) => <SukoonLockWallpaperSpec>[
    SukoonLockWallpaperSpec.derive(preset),
    SukoonLockWallpaperSpec.derive(preset, dark: true),
    SukoonLockWallpaperSpec.derive(preset, kind: SukoonWallpaperKind.home),
    SukoonLockWallpaperSpec.derive(
      preset,
      kind: SukoonWallpaperKind.home,
      dark: true,
    ),
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'labelAr': kind.labelAr,
    'dark': dark,
    'presetName': presetName,
    'gradientStops': <String>[for (final Color c in gradientStops) _hex(c)],
    'seed': _hex(seed),
    'accent': _hex(accent),
    'ink': _hex(ink),
    'mutedInk': _hex(mutedInk),
    'glassTint': _hex(glassTint),
    'glassOpacity': glassOpacity,
    'island': _hex(island),
    'islandSeed': _hex(islandSeed),
    'buttonTint': _hex(buttonTint),
    'buttonIcon': _hex(buttonIcon),
    'edge': _hex(edge),
    'inkContrast': inkContrast,
    'mutedInkContrast': mutedInkContrast,
  };

  factory SukoonLockWallpaperSpec.fromJson(Map<String, Object?> json) =>
      SukoonLockWallpaperSpec(
        kind: SukoonWallpaperKind.values.byName(json['kind']! as String),
        dark: json['dark']! as bool,
        presetName: json['presetName']! as String,
        gradientStops: List<Color>.unmodifiable(<Color>[
          for (final Object? hex in json['gradientStops']! as List<Object?>)
            _parseHex(hex! as String),
        ]),
        seed: _parseHex(json['seed']! as String),
        accent: _parseHex(json['accent']! as String),
        ink: _parseHex(json['ink']! as String),
        mutedInk: _parseHex(json['mutedInk']! as String),
        glassTint: _parseHex(json['glassTint']! as String),
        glassOpacity: (json['glassOpacity']! as num).toDouble(),
        island: _parseHex(json['island']! as String),
        islandSeed: _parseHex(json['islandSeed']! as String),
        buttonTint: _parseHex(json['buttonTint']! as String),
        buttonIcon: _parseHex(json['buttonIcon']! as String),
        edge: _parseHex(json['edge']! as String),
      );
}

// ---------------------------------------------------------------------------
// 4) Whole-pack manifest (JSON hand-off for platform tooling)
// ---------------------------------------------------------------------------

/// The whole photo pack as one manifest: preset identity, every icon
/// entry and every wallpaper entry, colours as hex.
///
/// Hand-off format only — a launcher icon pack, adaptive-icon set or
/// wallpaper still has to be built/applied with platform APIs
/// (Android launcher/WallpaperManager, iOS Shortcuts/profiles) from
/// this data. [fromJson] round-trips [toJson] exactly for the spec
/// fields tooling consumes.
@immutable
class SukoonPhotoPackManifest {
  const SukoonPhotoPackManifest({
    required this.presetName,
    required this.seed,
    required this.accent,
    required this.dark,
    required this.icons,
    required this.wallpapers,
  });

  /// Manifest format version (matches the Sukoon release that
  /// introduced the pack).
  static const int version = 20;

  final String presetName;
  final Color seed;
  final Color accent;

  /// Whether the icon entries target dark home screens. Wallpaper
  /// entries always cover light + dark regardless.
  final bool dark;

  final List<SukoonPhotoAppIconSpec> icons;
  final List<SukoonLockWallpaperSpec> wallpapers;

  /// Build the manifest for [preset]: icon pack + all four synced
  /// wallpaper variants.
  factory SukoonPhotoPackManifest.fromPreset(
    SukoonPhotoThemePreset preset, {
    bool dark = false,
  }) {
    final SukoonPhotoIconPack pack = SukoonPhotoIconPack.fromPreset(
      preset,
      dark: dark,
    );
    return SukoonPhotoPackManifest(
      presetName: preset.name,
      seed: preset.seed,
      accent: dark ? preset.accentDark : preset.accent,
      dark: dark,
      icons: pack.icons,
      wallpapers: List<SukoonLockWallpaperSpec>.unmodifiable(
        SukoonLockWallpaperSpec.allVariants(preset),
      ),
    );
  }

  SukoonLockWallpaperSpec wallpaperFor(
    SukoonWallpaperKind kind, {
    bool dark = false,
  }) => wallpapers.firstWhere(
    (SukoonLockWallpaperSpec w) => w.kind == kind && w.dark == dark,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'version': version,
    'presetName': presetName,
    'seed': _hex(seed),
    'accent': _hex(accent),
    'dark': dark,
    'icons': <Map<String, Object?>>[
      for (final SukoonPhotoAppIconSpec i in icons) i.toJson(),
    ],
    'wallpapers': <Map<String, Object?>>[
      for (final SukoonLockWallpaperSpec w in wallpapers) w.toJson(),
    ],
    'platformNote':
        'Spec hand-off only: applying icons/wallpapers needs platform '
        'APIs (Android launcher icon pack + WallpaperManager; iOS '
        'Shortcuts/profiles — no public wallpaper API).',
  };

  /// Pretty JSON string of [toJson], ready to write to a file.
  String toJsonString({bool indent = true}) => indent
      ? const JsonEncoder.withIndent('  ').convert(toJson())
      : jsonEncode(toJson());

  factory SukoonPhotoPackManifest.fromJson(Map<String, Object?> json) =>
      SukoonPhotoPackManifest(
        presetName: json['presetName']! as String,
        seed: _parseHex(json['seed']! as String),
        accent: _parseHex(json['accent']! as String),
        dark: json['dark']! as bool,
        icons: List<SukoonPhotoAppIconSpec>.unmodifiable(
          <SukoonPhotoAppIconSpec>[
            for (final Object? entry in json['icons']! as List<Object?>)
              SukoonPhotoAppIconSpec.fromJson(
                (entry! as Map).cast<String, Object?>(),
              ),
          ],
        ),
        wallpapers: List<SukoonLockWallpaperSpec>.unmodifiable(
          <SukoonLockWallpaperSpec>[
            for (final Object? entry in json['wallpapers']! as List<Object?>)
              SukoonLockWallpaperSpec.fromJson(
                (entry! as Map).cast<String, Object?>(),
              ),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Arabic clock/date formatting for previews (no intl dependency)
// ---------------------------------------------------------------------------

/// Arabic-Indic numerals + clock/date strings for lock previews.
abstract final class SukoonPhotoPackFormat {
  static const List<String> _digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Convert ASCII digits in [value] to Arabic-Indic digits.
  static String arabicDigits(Object value) =>
      value.toString().split('').map((String ch) {
        final int? digit = int.tryParse(ch);
        return digit == null ? ch : _digits[digit];
      }).join();

  /// 12-hour Arabic clock, e.g. «٩:٤١ ص».
  static String clockAr(DateTime time) {
    final int hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String suffix = time.hour < 12 ? 'ص' : 'م';
    return '${arabicDigits(hour12)}:${arabicDigits(minute)} $suffix';
  }

  /// Arabic date, e.g. «الخميس، ٢٥ ديسمبر».
  static String dateAr(DateTime time) =>
      '${_weekdays[time.weekday - 1]}، '
      '${arabicDigits(time.day)} ${_months[time.month - 1]}';
}

// ---------------------------------------------------------------------------
// 5) Preview widgets (calm, matte, no glow, RTL-first)
// ---------------------------------------------------------------------------

/// One app-icon tile from a [SukoonPhotoAppIconSpec]: matte duotone
/// gradient, petal corner, hairline edge, subtle gold seed dot at the
/// start-bottom corner. Optionally shows the Arabic label beneath.
class SukoonPhotoAppIcon extends StatelessWidget {
  const SukoonPhotoAppIcon({
    super.key,
    required this.spec,
    this.size = 60,
    this.showLabel = false,
    this.labelColor,
    this.onTap,
  });

  final SukoonPhotoAppIconSpec spec;
  final double size;
  final bool showLabel;

  /// Label colour when [showLabel]; defaults to the glyph colour.
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = spec.tile.borderRadius(
      size,
      Directionality.of(context),
    );
    final Widget tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[spec.background, spec.backgroundAlt],
        ),
        borderRadius: radius,
        border: Border.all(color: spec.edge, width: spec.tile.borderWidth),
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Icon(spec.glyph, size: size * 0.46, color: spec.foreground),
          ),
          PositionedDirectional(
            start: size * 0.13,
            bottom: size * 0.13,
            child: SukoonGlassSeed(
              size: math.max(4, spec.tile.seedDotSize * size / 60),
              color: spec.seedDot,
            ),
          ),
        ],
      ),
    );
    final Widget content = showLabel
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              tile,
              const SizedBox(height: 5),
              Text(
                spec.labelAr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? spec.foreground,
                  height: 1.3,
                ),
              ),
            ],
          )
        : tile;
    return Semantics(
      button: onTap != null,
      label: spec.labelAr,
      child: onTap == null
          ? content
          : GestureDetector(onTap: onTap, child: content),
    );
  }
}

/// Home-screen-like preview of a whole [SukoonPhotoIconPack]: the
/// synced backdrop wash, preset name with gold seed, and the icon
/// grid with Arabic labels. A preview only — applying the pack to a
/// real launcher needs platform icon-pack tooling (see manifest).
class SukoonPhotoIconPackPreview extends StatelessWidget {
  const SukoonPhotoIconPackPreview({
    super.key,
    required this.pack,
    this.columns = 4,
    this.tileSize = 60,
    this.showHeader = true,
  });

  final SukoonPhotoIconPack pack;
  final int columns;
  final double tileSize;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final Color ink = pack.dark ? pack.preset.inkDark : pack.preset.inkLight;
    final Color accent = pack.dark
        ? pack.preset.accentDark
        : pack.preset.accent;
    return ClipRRect(
      borderRadius: sukoonGlassPetalRadius(28, Directionality.of(context)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: pack.washStops,
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showHeader) ...<Widget>[
              Row(
                children: <Widget>[
                  SukoonGlassSeed(size: 9, color: accent),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      pack.presetName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.3,
                      ),
                    ),
                  ),
                  Text(
                    pack.dark ? 'حزمة داكنة' : 'حزمة فاتحة',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: ink.withValues(alpha: 0.65),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pack.icons.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 14,
                crossAxisSpacing: 10,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (BuildContext context, int index) {
                return SukoonPhotoAppIcon(
                  spec: pack.icons[index],
                  size: tileSize,
                  showLabel: true,
                  labelColor: ink,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Lock/home wallpaper preview from a [SukoonLockWallpaperSpec]:
/// synced gradient wash, black island pill with gold seed, Arabic
/// date + clock, and frosted flashlight/camera glass buttons (lock)
/// or a glass dock (home). Matte fills and hairlines — no glow.
class SukoonLockWallpaperPreview extends StatelessWidget {
  const SukoonLockWallpaperPreview({
    super.key,
    required this.spec,
    this.now,
    this.width = 260,
    this.height = 520,
  });

  final SukoonLockWallpaperSpec spec;

  /// Clock override for demos/tests; defaults to the current time.
  final DateTime? now;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final DateTime time = now ?? DateTime.now();
    final bool lock = spec.kind == SukoonWallpaperKind.lock;
    return Semantics(
      label: 'خلفية ${spec.kind.labelAr} — ${spec.presetName}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: spec.gradientStops,
            ),
            border: Border.all(color: spec.edge),
            borderRadius: BorderRadius.circular(36),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Island pill.
              Center(
                child: Container(
                  width: 92,
                  height: 27,
                  decoration: BoxDecoration(
                    color: spec.island,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SukoonGlassSeed(size: 6, color: spec.islandSeed),
                      const SizedBox(width: 7),
                      Container(
                        width: 32,
                        height: 5,
                        decoration: BoxDecoration(
                          color: SukoonGlassColors.inkDark.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 34),
              // Arabic date + clock.
              Text(
                SukoonPhotoPackFormat.dateAr(time),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: spec.mutedInk,
                  height: 1.35,
                ),
              ),
              Text(
                SukoonPhotoPackFormat.clockAr(time),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: spec.ink,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Center(child: SukoonGlassSeed(size: 8, color: spec.accent)),
              const Spacer(),
              if (lock)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _glassButton(Icons.flashlight_on_rounded, 'المصباح'),
                    _glassButton(Icons.photo_camera_rounded, 'الكاميرا'),
                  ],
                )
              else
                _dock(),
              const SizedBox(height: 14),
              // Home indicator.
              Center(
                child: Container(
                  width: 110,
                  height: 5,
                  decoration: BoxDecoration(
                    color: spec.ink.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassButton(IconData glyph, String label) {
    return Semantics(
      label: label,
      child: ClipOval(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: spec.buttonTint.withValues(alpha: 0.38),
              shape: BoxShape.circle,
              border: Border.all(color: spec.edge),
            ),
            child: Icon(glyph, size: 22, color: spec.buttonIcon),
          ),
        ),
      ),
    );
  }

  Widget _dock() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: spec.glassTint.withValues(alpha: spec.glassOpacity),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: spec.edge),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              for (final IconData glyph in const <IconData>[
                Icons.call_rounded,
                Icons.chat_bubble_rounded,
                Icons.public_rounded,
                Icons.photo_camera_rounded,
              ])
                Icon(glyph, size: 26, color: spec.buttonIcon),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preset extension sugar
// ---------------------------------------------------------------------------

/// v20 pack derivations hanging directly off the v18 preset.
extension SukoonPhotoThemeExtV20 on SukoonPhotoThemePreset {
  /// Full app-icon pack for this preset.
  SukoonPhotoIconPack photoIconPack({bool dark = false}) =>
      SukoonPhotoIconPack.fromPreset(this, dark: dark);

  /// One synced wallpaper (lock by default) for this preset.
  SukoonLockWallpaperSpec photoWallpaper({
    SukoonWallpaperKind kind = SukoonWallpaperKind.lock,
    bool dark = false,
  }) => SukoonLockWallpaperSpec.derive(this, kind: kind, dark: dark);

  /// Whole-pack JSON manifest for platform tooling.
  SukoonPhotoPackManifest photoPackManifest({bool dark = false}) =>
      SukoonPhotoPackManifest.fromPreset(this, dark: dark);
}
