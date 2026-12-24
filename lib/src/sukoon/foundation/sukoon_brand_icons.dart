// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Professional brand & programming-language icons for Sukoon UI.
///
/// A "connect account" button should never need a hand-wired logo asset:
/// [SukoonConnectButton] shows the right mark automatically, and
/// [SukoonLanguageChip] resolves a file name such as `main.py` or
/// `index.html` to its language icon, color, and name.
///
/// ```dart
/// SukoonBrandIcon(SukoonBrand.gmail, size: 28)
/// SukoonBrandIcon(SukoonBrand.python, variant: SukoonBrandVariant.tile)
/// SukoonConnectButton(brand: SukoonBrand.gmail, onPressed: connectGmail)
/// SukoonLanguageChip.forFile('lib/main.dart')
/// SukoonBrandGallery(onTap: (brand) => connect(brand))
/// ```
///
/// Trademark notice: every glyph here is an original, simplified
/// vector rendering drawn in code (letters, geometric shapes, and brand
/// colors) — no official logo artwork files are bundled or copied.
/// Brand names and marks belong to their respective owners and are
/// referenced nominatively, only so an app can identify the service or
/// language it connects to. Follow each owner's brand guidelines for
/// production use.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../theme.dart';

/// A service, platform, or programming language Sukoon can draw.
enum SukoonBrand {
  gmail('Gmail', 'جيميل', Color(0xFFEA4335), Color(0xFFFFFFFF)),
  google('Google', 'جوجل', Color(0xFF4285F4), Color(0xFFFFFFFF)),
  github('GitHub', 'جيت هاب', Color(0xFF181717), Color(0xFFFFFFFF)),
  gitlab('GitLab', 'جيت لاب', Color(0xFFFC6D26), Color(0xFFFFFFFF)),
  apple('Apple', 'آبل', Color(0xFF000000), Color(0xFFFFFFFF)),
  microsoft('Microsoft', 'مايكروسوفت', Color(0xFF00A4EF), Color(0xFFFFFFFF)),
  facebook('Facebook', 'فيسبوك', Color(0xFF1877F2), Color(0xFFFFFFFF)),
  instagram('Instagram', 'إنستجرام', Color(0xFFE4405F), Color(0xFFFFFFFF)),
  x('X', 'إكس', Color(0xFF000000), Color(0xFFFFFFFF)),
  whatsapp('WhatsApp', 'واتساب', Color(0xFF25D366), Color(0xFFFFFFFF)),
  telegram('Telegram', 'تيليجرام', Color(0xFF26A5E4), Color(0xFFFFFFFF)),
  youtube('YouTube', 'يوتيوب', Color(0xFFFF0000), Color(0xFFFFFFFF)),
  spotify('Spotify', 'سبوتيفاي', Color(0xFF1DB954), Color(0xFF000000)),
  netflix('Netflix', 'نتفليكس', Color(0xFFE50914), Color(0xFFFFFFFF)),
  amazon('Amazon', 'أمازون', Color(0xFFFF9900), Color(0xFF131921)),
  paypal('PayPal', 'باي بال', Color(0xFF003087), Color(0xFFFFFFFF)),
  visa('Visa', 'فيزا', Color(0xFF1A1F71), Color(0xFFFFFFFF)),
  mastercard('Mastercard', 'ماستركارد', Color(0xFFEB001B), Color(0xFFFFFFFF)),
  python('Python', 'بايثون', Color(0xFF3776AB), Color(0xFFFFFFFF)),
  html5('HTML5', 'HTML5', Color(0xFFE34F26), Color(0xFFFFFFFF)),
  css3('CSS3', 'CSS3', Color(0xFF1572B6), Color(0xFFFFFFFF)),
  javascript('JavaScript', 'جافا سكريبت', Color(0xFFF7DF1E), Color(0xFF000000)),
  typescript('TypeScript', 'تايب سكريبت', Color(0xFF3178C6), Color(0xFFFFFFFF)),
  java('Java', 'جافا', Color(0xFFED8B00), Color(0xFFFFFFFF)),
  kotlin('Kotlin', 'كوتلن', Color(0xFF7F52FF), Color(0xFFFFFFFF)),
  swift('Swift', 'سويفت', Color(0xFFF05138), Color(0xFFFFFFFF)),
  dart('Dart', 'دارت', Color(0xFF0175C2), Color(0xFFFFFFFF)),
  flutter('Flutter', 'فلاتر', Color(0xFF02569B), Color(0xFFFFFFFF)),
  react('React', 'ريأكت', Color(0xFF61DAFB), Color(0xFF20232A)),
  vue('Vue', 'فيو', Color(0xFF42B883), Color(0xFFFFFFFF)),
  angular('Angular', 'أنجولار', Color(0xFFDD0031), Color(0xFFFFFFFF)),
  node('Node.js', 'نود', Color(0xFF339933), Color(0xFFFFFFFF)),
  php('PHP', 'PHP', Color(0xFF777BB4), Color(0xFFFFFFFF)),
  ruby('Ruby', 'روبي', Color(0xFFCC342D), Color(0xFFFFFFFF)),
  go('Go', 'جو', Color(0xFF00ADD8), Color(0xFFFFFFFF)),
  rust('Rust', 'راست', Color(0xFFDEA584), Color(0xFF000000)),
  cpp('C++', 'C++', Color(0xFF00599C), Color(0xFFFFFFFF)),
  csharp('C#', 'C#', Color(0xFF68217A), Color(0xFFFFFFFF)),
  docker('Docker', 'دوكر', Color(0xFF2496ED), Color(0xFFFFFFFF)),
  firebase('Firebase', 'فايربيس', Color(0xFFFFCA28), Color(0xFF5D4037)),
  figma('Figma', 'فيجما', Color(0xFFF24E1E), Color(0xFFFFFFFF)),
  vscode('VS Code', 'VS Code', Color(0xFF007ACC), Color(0xFFFFFFFF)),
  android('Android', 'أندرويد', Color(0xFF3DDC84), Color(0xFF073042)),
  ios('iOS', 'iOS', Color(0xFF000000), Color(0xFFFFFFFF));

  const SukoonBrand(this.label, this.arabicLabel, this.color, this.onColor);

  /// English display name, e.g. `Gmail`.
  final String label;

  /// Arabic display name, e.g. `جيميل`.
  final String arabicLabel;

  /// Primary brand color.
  final Color color;

  /// Legible foreground color on top of [color].
  final Color onColor;

  /// Whether this brand is a programming language / dev tool.
  bool get isLanguage => index >= SukoonBrand.python.index;

  static const Map<String, SukoonBrand> _byExtension = <String, SukoonBrand>{
    'py': SukoonBrand.python,
    'pyw': SukoonBrand.python,
    'html': SukoonBrand.html5,
    'htm': SukoonBrand.html5,
    'css': SukoonBrand.css3,
    'scss': SukoonBrand.css3,
    'js': SukoonBrand.javascript,
    'mjs': SukoonBrand.javascript,
    'cjs': SukoonBrand.javascript,
    'jsx': SukoonBrand.react,
    'ts': SukoonBrand.typescript,
    'tsx': SukoonBrand.typescript,
    'java': SukoonBrand.java,
    'kt': SukoonBrand.kotlin,
    'kts': SukoonBrand.kotlin,
    'swift': SukoonBrand.swift,
    'dart': SukoonBrand.dart,
    'vue': SukoonBrand.vue,
    'php': SukoonBrand.php,
    'rb': SukoonBrand.ruby,
    'go': SukoonBrand.go,
    'rs': SukoonBrand.rust,
    'cpp': SukoonBrand.cpp,
    'cc': SukoonBrand.cpp,
    'cxx': SukoonBrand.cpp,
    'hpp': SukoonBrand.cpp,
    'c': SukoonBrand.cpp,
    'h': SukoonBrand.cpp,
    'cs': SukoonBrand.csharp,
  };

  /// Resolves a file extension (`py`, `.py`, or `PY`) to its brand, or
  /// null for extensions with no brand glyph (json, md, txt, …).
  static SukoonBrand? forExtension(String extension) {
    final String ext = extension.trim().toLowerCase().replaceFirst('.', '');
    return _byExtension[ext];
  }

  /// Resolves a file name or path (`src/main.py`, `Dockerfile`,
  /// `pubspec.yaml`) to its brand, or null when unknown.
  static SukoonBrand? forFileName(String fileName) {
    final String base = fileName.split(RegExp(r'[/\\]')).last.toLowerCase();
    switch (base) {
      case 'dockerfile':
      case 'docker-compose.yml':
      case 'docker-compose.yaml':
        return SukoonBrand.docker;
      case 'pubspec.yaml':
      case 'pubspec.yml':
        return SukoonBrand.flutter;
      case 'package.json':
        return SukoonBrand.node;
      case 'gemfile':
        return SukoonBrand.ruby;
      case 'go.mod':
        return SukoonBrand.go;
      case 'cargo.toml':
        return SukoonBrand.rust;
    }
    final int dot = base.lastIndexOf('.');
    if (dot <= 0 || dot == base.length - 1) return null;
    return forExtension(base.substring(dot + 1));
  }
}

/// How a [SukoonBrandIcon] is rendered.
enum SukoonBrandVariant {
  /// Full brand colors, transparent background.
  color,

  /// One flat color (the icon `color`, else the scheme `onSurface`).
  mono,

  /// Full-color glyph inset on a soft brand-tinted petal tile with a
  /// golden seed dot — the spectacular Sukoon presentation.
  tile,
}

/// A brand / language glyph drawn entirely with vector shapes.
///
/// ```dart
/// SukoonBrandIcon(SukoonBrand.github, size: 24)
/// SukoonBrandIcon(SukoonBrand.gmail, variant: SukoonBrandVariant.tile, size: 48)
/// ```
class SukoonBrandIcon extends StatelessWidget {
  const SukoonBrandIcon(
    this.brand, {
    super.key,
    this.size = 24,
    this.variant = SukoonBrandVariant.color,
    this.color,
    this.semanticLabel,
  });

  /// Which brand to draw.
  final SukoonBrand brand;

  /// Edge length of the square icon.
  final double size;

  /// Color, mono, or petal-tile presentation.
  final SukoonBrandVariant variant;

  /// Flat color for [SukoonBrandVariant.mono]; ignored otherwise.
  final Color? color;

  /// Accessibility label. Defaults to the brand name; pass an empty
  /// string to exclude the icon from semantics (decorative use).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget glyph = CustomPaint(
      size: Size.square(size),
      painter: _BrandPainter(
        brand: brand,
        variant: variant,
        monoColor: color ?? scheme.onSurface,
        surfaceColor: scheme.surface,
        tileColor: Color.alphaBlend(
          brand.color.withValues(alpha: 0.13),
          scheme.surfaceContainerLow,
        ),
        borderColor: brand.color.withValues(alpha: 0.28),
        seedColor: scheme.tertiary,
        textDirection: Directionality.of(context),
      ),
    );
    final String label = semanticLabel ?? brand.label;
    if (label.isEmpty) return ExcludeSemantics(child: glyph);
    return Semantics(label: label, image: true, child: glyph);
  }
}

/// Draws every glyph on a 48-unit grid with original simplified shapes.
class _BrandPainter extends CustomPainter {
  const _BrandPainter({
    required this.brand,
    required this.variant,
    required this.monoColor,
    required this.surfaceColor,
    required this.tileColor,
    required this.borderColor,
    required this.seedColor,
    required this.textDirection,
  });

  final SukoonBrand brand;
  final SukoonBrandVariant variant;
  final Color monoColor;
  final Color surfaceColor;
  final Color tileColor;
  final Color borderColor;
  final Color seedColor;
  final TextDirection textDirection;

  bool get _mono => variant == SukoonBrandVariant.mono;

  /// A brand color, collapsed to the mono color in mono variant.
  Color p(Color color) => _mono ? monoColor : color;

  /// A cut-out / on-brand color, collapsed to the surface in mono.
  Color cut(Color color) => _mono ? surfaceColor : color;

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide / 48;
    canvas.save();
    canvas.translate((size.width - 48 * s) / 2, (size.height - 48 * s) / 2);
    canvas.scale(s);
    if (variant == SukoonBrandVariant.tile) {
      final RRect tile = RRect.fromRectAndCorners(
        const Rect.fromLTWH(1, 1, 46, 46),
        topLeft: const Radius.circular(15),
        topRight: const Radius.circular(15),
        bottomRight: const Radius.circular(15),
        bottomLeft: const Radius.circular(6),
      );
      canvas.drawRRect(tile, Paint()..color = tileColor);
      canvas.drawRRect(
        tile,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      // Golden seed dot in the small corner.
      canvas.drawCircle(
        const Offset(8.5, 40.5),
        2.1,
        Paint()..color = seedColor,
      );
      canvas.translate(24, 24);
      canvas.scale(0.72);
      canvas.translate(-24, -24);
    }
    _draw(canvas);
    canvas.restore();
  }

  // ---------------------------------------------------------- primitives
  Paint _fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  void _rr(Canvas c, Rect r, double radius, Color color) => c.drawRRect(
    RRect.fromRectAndRadius(r, Radius.circular(radius)),
    _fill(color),
  );

  void _circle(Canvas c, Offset o, double r, Color color) =>
      c.drawCircle(o, r, _fill(color));

  void _poly(Canvas c, List<Offset> pts, Color color) {
    final Path path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final Offset pt in pts.skip(1)) {
      path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    c.drawPath(path, _fill(color));
  }

  void _line(Canvas c, List<Offset> pts, Color color, double w) {
    final Path path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final Offset pt in pts.skip(1)) {
      path.lineTo(pt.dx, pt.dy);
    }
    c.drawPath(path, _stroke(color, w));
  }

  void _arc(
    Canvas c,
    Rect r,
    double startDeg,
    double sweepDeg,
    Color color,
    double w,
  ) {
    c.drawArc(
      r,
      startDeg * math.pi / 180,
      sweepDeg * math.pi / 180,
      false,
      _stroke(color, w),
    );
  }

  /// A bold letter glyph centered at [center] (JS, TS, f, 5, …).
  void _text(
    Canvas c,
    String text,
    Offset center,
    double fontSize,
    Color color, {
    FontStyle style = FontStyle.normal,
    double letterSpacing = 0,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'SukoonSans',
          fontFamilyFallback: const <String>['SukoonArabic'],
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          fontStyle: style,
          letterSpacing: letterSpacing,
          height: 1,
        ),
      ),
      textDirection: textDirection,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _shield(Canvas c, Color color) {
    final Path path = Path()
      ..moveTo(9, 6)
      ..lineTo(39, 6)
      ..lineTo(36.5, 35)
      ..lineTo(24, 43)
      ..lineTo(11.5, 35)
      ..close();
    c.drawPath(path, _fill(color));
  }

  void _hexagon(Canvas c, Color color) {
    final List<Offset> pts = <Offset>[
      for (int i = 0; i < 6; i++)
        Offset(
          24 + 19 * math.cos((60 * i - 90) * math.pi / 180),
          24 + 19 * math.sin((60 * i - 90) * math.pi / 180),
        ),
    ];
    _poly(c, pts, color);
  }

  void _appleShape(Canvas c, Color color, {double scale = 1}) {
    c.save();
    c.translate(24, 25);
    c.scale(scale);
    c.translate(-24, -25);
    // Leaf.
    final Path leaf = Path()
      ..moveTo(25, 13)
      ..quadraticBezierTo(25, 5, 33, 4)
      ..quadraticBezierTo(33, 12, 25, 13)
      ..close();
    c.drawPath(leaf, _fill(color));
    // Body: two lobes with a bite taken out of the right side.
    final Path body = Path()
      ..moveTo(24, 16)
      ..quadraticBezierTo(18, 11, 13, 15)
      ..quadraticBezierTo(6, 20, 9, 32)
      ..quadraticBezierTo(12, 42, 18, 42)
      ..quadraticBezierTo(21, 42, 24, 40.5)
      ..quadraticBezierTo(27, 42, 30, 42)
      ..quadraticBezierTo(34, 42, 37, 36)
      ..quadraticBezierTo(31, 33, 31, 27)
      ..quadraticBezierTo(31, 21, 37, 18)
      ..quadraticBezierTo(33, 12, 28, 13)
      ..quadraticBezierTo(25.5, 13.5, 24, 16)
      ..close();
    c.drawPath(body, _fill(color));
    c.restore();
  }

  // -------------------------------------------------------------- glyphs
  void _draw(Canvas c) {
    switch (brand) {
      case SukoonBrand.gmail:
        // Multicolor "M" envelope.
        _line(
          c,
          const <Offset>[Offset(8, 38), Offset(8, 14)],
          p(const Color(0xFF4285F4)),
          6.5,
        );
        _line(
          c,
          const <Offset>[Offset(8, 13), Offset(24, 27), Offset(40, 13)],
          p(const Color(0xFFEA4335)),
          6.5,
        );
        _line(
          c,
          const <Offset>[Offset(40, 14), Offset(40, 38)],
          p(const Color(0xFFFBBC04)),
          6.5,
        );
        _line(
          c,
          const <Offset>[Offset(11, 39), Offset(37, 39)],
          p(const Color(0xFF34A853)),
          5,
        );
      case SukoonBrand.google:
        const Rect r = Rect.fromLTWH(8, 8, 32, 32);
        _arc(c, r, -55, 105, p(const Color(0xFFEA4335)), 7);
        _arc(c, r, 50, 95, p(const Color(0xFFFBBC04)), 7);
        _arc(c, r, 145, 95, p(const Color(0xFF34A853)), 7);
        _arc(c, r, -55, -65, p(const Color(0xFF4285F4)), 7);
        _line(
          c,
          const <Offset>[Offset(24, 24), Offset(41, 24)],
          p(const Color(0xFF4285F4)),
          7,
        );
      case SukoonBrand.github:
        _circle(c, const Offset(24, 24), 20, p(const Color(0xFF181717)));
        // Simplified cat head: ears + face + eyes.
        _poly(c, const <Offset>[
          Offset(13, 20),
          Offset(12, 10),
          Offset(20, 15),
        ], cut(_white));
        _poly(c, const <Offset>[
          Offset(35, 20),
          Offset(36, 10),
          Offset(28, 15),
        ], cut(_white));
        _circle(c, const Offset(24, 25), 11.5, cut(_white));
        _circle(c, const Offset(19.5, 24), 1.9, p(const Color(0xFF181717)));
        _circle(c, const Offset(28.5, 24), 1.9, p(const Color(0xFF181717)));
        _arc(
          c,
          const Rect.fromLTWH(19, 25, 10, 8),
          15,
          150,
          p(const Color(0xFF181717)),
          2,
        );
      case SukoonBrand.gitlab:
        _poly(c, const <Offset>[
          Offset(24, 42),
          Offset(10, 18),
          Offset(38, 18),
        ], p(const Color(0xFFFC6D26)));
        _poly(c, const <Offset>[
          Offset(10, 18),
          Offset(6, 8),
          Offset(18, 18),
        ], p(const Color(0xFFE24329)));
        _poly(c, const <Offset>[
          Offset(38, 18),
          Offset(42, 8),
          Offset(30, 18),
        ], p(const Color(0xFFFCA326)));
        _poly(c, const <Offset>[
          Offset(18, 18),
          Offset(30, 18),
          Offset(24, 42),
        ], p(const Color(0xFFFC6D26)));
      case SukoonBrand.apple:
        _appleShape(c, p(_black));
      case SukoonBrand.microsoft:
        _rr(
          c,
          const Rect.fromLTWH(7, 7, 16, 16),
          1.5,
          p(const Color(0xFFF25022)),
        );
        _rr(
          c,
          const Rect.fromLTWH(25, 7, 16, 16),
          1.5,
          p(const Color(0xFF7FBA00)),
        );
        _rr(
          c,
          const Rect.fromLTWH(7, 25, 16, 16),
          1.5,
          p(const Color(0xFF00A4EF)),
        );
        _rr(
          c,
          const Rect.fromLTWH(25, 25, 16, 16),
          1.5,
          p(const Color(0xFFFFB900)),
        );
      case SukoonBrand.facebook:
        _circle(c, const Offset(24, 24), 20, p(const Color(0xFF1877F2)));
        _text(c, 'f', const Offset(25, 27), 34, cut(_white));
      case SukoonBrand.instagram:
        final Rect r = const Rect.fromLTWH(6, 6, 36, 36);
        if (_mono) {
          _rr(c, r, 11, monoColor);
        } else {
          c.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(11)),
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: <Color>[
                  Color(0xFFFEDA75),
                  Color(0xFFFA7E1E),
                  Color(0xFFD62976),
                  Color(0xFF962FBF),
                  Color(0xFF4F5BD5),
                ],
              ).createShader(r),
          );
        }
        c.drawCircle(const Offset(24, 24), 9, _stroke(cut(_white), 3.4));
        _circle(c, const Offset(35, 13), 2.4, cut(_white));
      case SukoonBrand.x:
        _line(c, const <Offset>[Offset(10, 8), Offset(38, 40)], p(_black), 7);
        _line(c, const <Offset>[Offset(38, 8), Offset(10, 40)], p(_black), 7);
      case SukoonBrand.whatsapp:
        _circle(c, const Offset(24, 23), 18, p(const Color(0xFF25D366)));
        _poly(c, const <Offset>[
          Offset(12, 35),
          Offset(8, 44),
          Offset(19, 40),
        ], p(const Color(0xFF25D366)));
        // Simplified handset.
        _arc(c, const Rect.fromLTWH(14, 12, 20, 20), 100, 160, cut(_white), 5);
        _circle(c, const Offset(15.5, 18), 3.6, cut(_white));
        _circle(c, const Offset(30, 32.5), 3.6, cut(_white));
      case SukoonBrand.telegram:
        _circle(c, const Offset(24, 24), 20, p(const Color(0xFF26A5E4)));
        _poly(c, const <Offset>[
          Offset(38, 12),
          Offset(11, 23),
          Offset(20, 27),
          Offset(23, 37),
          Offset(28, 29),
        ], cut(_white));
      case SukoonBrand.youtube:
        _rr(
          c,
          const Rect.fromLTWH(4, 11, 40, 26),
          8,
          p(const Color(0xFFFF0000)),
        );
        _poly(c, const <Offset>[
          Offset(20, 17),
          Offset(20, 31),
          Offset(32, 24),
        ], cut(_white));
      case SukoonBrand.spotify:
        _circle(c, const Offset(24, 24), 20, p(const Color(0xFF1DB954)));
        for (int i = 0; i < 3; i++) {
          final double y = 18.0 + i * 6;
          final double half = 12.0 - i * 2.5;
          final Path wave = Path()
            ..moveTo(24 - half, y + 3)
            ..quadraticBezierTo(24, y - 4, 24 + half, y + 3);
          c.drawPath(wave, _stroke(cut(_black), 3.6));
        }
      case SukoonBrand.netflix:
        _rr(
          c,
          const Rect.fromLTWH(8, 4, 32, 40),
          4,
          p(const Color(0xFF141414)),
        );
        _poly(c, const <Offset>[
          Offset(16, 10),
          Offset(21, 10),
          Offset(21, 38),
          Offset(16, 38),
        ], p(const Color(0xFFB00610)));
        _poly(c, const <Offset>[
          Offset(27, 10),
          Offset(32, 10),
          Offset(32, 38),
          Offset(27, 38),
        ], p(const Color(0xFFB00610)));
        _poly(c, const <Offset>[
          Offset(16, 10),
          Offset(21, 10),
          Offset(32, 38),
          Offset(27, 38),
        ], p(const Color(0xFFE50914)));
      case SukoonBrand.amazon:
        _text(c, 'a', const Offset(24, 21), 34, p(const Color(0xFF131921)));
        _arc(
          c,
          const Rect.fromLTWH(8, 22, 30, 18),
          15,
          150,
          p(const Color(0xFFFF9900)),
          3.6,
        );
        _poly(c, const <Offset>[
          Offset(36, 31),
          Offset(41, 29),
          Offset(38, 36),
        ], p(const Color(0xFFFF9900)));
      case SukoonBrand.paypal:
        _text(
          c,
          'P',
          const Offset(20, 24),
          38,
          p(const Color(0xFF003087)),
          style: FontStyle.italic,
        );
        _text(
          c,
          'P',
          const Offset(29, 24),
          38,
          _mono
              ? monoColor.withValues(alpha: 0.55)
              : const Color(0xFF0079C1).withValues(alpha: 0.85),
          style: FontStyle.italic,
        );
      case SukoonBrand.visa:
        _text(
          c,
          'VISA',
          const Offset(24, 24),
          19,
          p(const Color(0xFF1A1F71)),
          style: FontStyle.italic,
          letterSpacing: 1,
        );
      case SukoonBrand.mastercard:
        _circle(c, const Offset(18, 24), 13, p(const Color(0xFFEB001B)));
        _circle(
          c,
          const Offset(30, 24),
          13,
          _mono
              ? monoColor.withValues(alpha: 0.55)
              : const Color(0xFFF79E1B).withValues(alpha: 0.85),
        );
      case SukoonBrand.python:
        // Two-tone interlocking blocks with eyes.
        _rr(
          c,
          const Rect.fromLTWH(10, 5, 24, 24),
          7,
          p(const Color(0xFF3776AB)),
        );
        _rr(
          c,
          const Rect.fromLTWH(14, 19, 24, 24),
          7,
          p(const Color(0xFFFFD343)),
        );
        _rr(c, const Rect.fromLTWH(14, 19, 20, 10), 5, cut(_white));
        _circle(c, const Offset(18, 13), 2.4, cut(_white));
        _circle(c, const Offset(30, 35), 2.4, p(const Color(0xFF3776AB)));
      case SukoonBrand.html5:
        _shield(c, p(const Color(0xFFE34F26)));
        _text(c, '5', const Offset(24, 24), 28, cut(_white));
      case SukoonBrand.css3:
        _shield(c, p(const Color(0xFF1572B6)));
        _text(c, '3', const Offset(24, 24), 28, cut(_white));
      case SukoonBrand.javascript:
        _rr(
          c,
          const Rect.fromLTWH(5, 5, 38, 38),
          4,
          p(const Color(0xFFF7DF1E)),
        );
        _text(c, 'JS', const Offset(29, 33), 21, cut(_black));
      case SukoonBrand.typescript:
        _rr(
          c,
          const Rect.fromLTWH(5, 5, 38, 38),
          4,
          p(const Color(0xFF3178C6)),
        );
        _text(c, 'TS', const Offset(29, 33), 21, cut(_white));
      case SukoonBrand.java:
        // Steaming coffee cup.
        _arc(
          c,
          const Rect.fromLTWH(15, 4, 7, 13),
          90,
          180,
          p(const Color(0xFFED8B00)),
          3,
        );
        _arc(
          c,
          const Rect.fromLTWH(26, 4, 7, 13),
          90,
          180,
          p(const Color(0xFF5382A1)),
          3,
        );
        _poly(c, const <Offset>[
          Offset(11, 22),
          Offset(35, 22),
          Offset(32, 38),
          Offset(14, 38),
        ], p(const Color(0xFFED8B00)));
        _arc(
          c,
          const Rect.fromLTWH(32, 24, 10, 11),
          -80,
          160,
          p(const Color(0xFFED8B00)),
          3.4,
        );
        _line(
          c,
          const <Offset>[Offset(9, 43), Offset(37, 43)],
          p(const Color(0xFF5382A1)),
          3.4,
        );
      case SukoonBrand.kotlin:
        _poly(c, const <Offset>[
          Offset(8, 6),
          Offset(40, 6),
          Offset(24, 24),
        ], p(const Color(0xFFC811E1)));
        _poly(c, const <Offset>[
          Offset(8, 6),
          Offset(24, 24),
          Offset(8, 42),
        ], p(const Color(0xFF7F52FF)));
        _poly(c, const <Offset>[
          Offset(24, 24),
          Offset(40, 42),
          Offset(8, 42),
        ], p(const Color(0xFF0095D5)));
      case SukoonBrand.swift:
        // Stylized swift in flight: swept wing over a curved body.
        final Path wing = Path()
          ..moveTo(6, 14)
          ..quadraticBezierTo(24, 4, 42, 10)
          ..quadraticBezierTo(28, 14, 20, 24)
          ..quadraticBezierTo(28, 22, 36, 26)
          ..quadraticBezierTo(24, 38, 10, 36)
          ..quadraticBezierTo(20, 28, 18, 20)
          ..quadraticBezierTo(12, 18, 6, 14)
          ..close();
        c.drawPath(wing, _fill(p(const Color(0xFFF05138))));
        _circle(c, const Offset(36, 13), 2, cut(_white));
      case SukoonBrand.dart:
        _poly(c, const <Offset>[
          Offset(24, 5),
          Offset(43, 24),
          Offset(24, 43),
          Offset(5, 24),
        ], p(const Color(0xFF0175C2)));
        _poly(c, const <Offset>[
          Offset(24, 13),
          Offset(35, 24),
          Offset(24, 35),
          Offset(13, 24),
        ], p(const Color(0xFF13B9FD)));
        _circle(c, const Offset(24, 24), 4.5, cut(_white));
      case SukoonBrand.flutter:
        _poly(c, const <Offset>[
          Offset(28, 5),
          Offset(14, 24),
          Offset(20, 30),
          Offset(40, 5),
        ], p(const Color(0xFF47C5FB)));
        _poly(c, const <Offset>[
          Offset(20, 30),
          Offset(28, 38),
          Offset(40, 26),
          Offset(32, 26),
        ], p(const Color(0xFF02569B)));
        _poly(c, const <Offset>[
          Offset(28, 38),
          Offset(22, 44),
          Offset(16, 38),
        ], p(const Color(0xFF13B9FD)));
      case SukoonBrand.react:
        final Color atom = p(const Color(0xFF61DAFB));
        for (int i = 0; i < 3; i++) {
          c.save();
          c.translate(24, 24);
          c.rotate(i * math.pi / 3);
          c.drawOval(const Rect.fromLTWH(-20, -8, 40, 16), _stroke(atom, 2.8));
          c.restore();
        }
        _circle(c, const Offset(24, 24), 4, atom);
      case SukoonBrand.vue:
        _poly(c, const <Offset>[
          Offset(4, 8),
          Offset(14, 8),
          Offset(24, 26),
          Offset(34, 8),
          Offset(44, 8),
          Offset(24, 42),
        ], p(const Color(0xFF42B883)));
        _poly(c, const <Offset>[
          Offset(14, 8),
          Offset(19, 8),
          Offset(24, 17),
          Offset(29, 8),
          Offset(34, 8),
          Offset(24, 26),
        ], p(const Color(0xFF35495E)));
      case SukoonBrand.angular:
        _shield(c, p(const Color(0xFFDD0031)));
        _text(c, 'A', const Offset(24, 24), 27, cut(_white));
      case SukoonBrand.node:
        _hexagon(c, p(const Color(0xFF339933)));
        _text(c, 'JS', const Offset(24, 25), 17, cut(_white));
      case SukoonBrand.php:
        c.drawOval(
          const Rect.fromLTWH(3, 13, 42, 22),
          _fill(p(const Color(0xFF777BB4))),
        );
        _text(
          c,
          'php',
          const Offset(24, 24),
          16,
          cut(_white),
          style: FontStyle.italic,
        );
      case SukoonBrand.ruby:
        _poly(c, const <Offset>[
          Offset(13, 8),
          Offset(35, 8),
          Offset(43, 20),
          Offset(24, 42),
          Offset(5, 20),
        ], p(const Color(0xFFCC342D)));
        _poly(c, const <Offset>[
          Offset(13, 8),
          Offset(24, 42),
          Offset(5, 20),
        ], _mono ? monoColor.withValues(alpha: 0.6) : const Color(0xFF9B1B30));
        _line(
          c,
          const <Offset>[Offset(5, 20), Offset(43, 20)],
          cut(_white),
          1.6,
        );
      case SukoonBrand.go:
        _text(
          c,
          'GO',
          const Offset(24, 24),
          24,
          p(const Color(0xFF00ADD8)),
          letterSpacing: 1,
        );
        _circle(c, const Offset(15, 10), 3.4, p(const Color(0xFF00ADD8)));
        _circle(c, const Offset(33, 10), 3.4, p(const Color(0xFF00ADD8)));
      case SukoonBrand.rust:
        // Gear ring with an R hub.
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          _line(
            c,
            <Offset>[
              Offset(24 + 14 * math.cos(a), 24 + 14 * math.sin(a)),
              Offset(24 + 19.5 * math.cos(a), 24 + 19.5 * math.sin(a)),
            ],
            p(const Color(0xFF000000)),
            5.5,
          );
        }
        c.drawCircle(
          const Offset(24, 24),
          14.5,
          _stroke(p(const Color(0xFF000000)), 4.5),
        );
        _text(c, 'R', const Offset(24, 24), 19, p(const Color(0xFF000000)));
      case SukoonBrand.cpp:
        _hexagon(c, p(const Color(0xFF00599C)));
        _text(c, 'C++', const Offset(24, 25), 16, cut(_white));
      case SukoonBrand.csharp:
        _hexagon(c, p(const Color(0xFF68217A)));
        _text(c, 'C#', const Offset(24, 25), 18, cut(_white));
      case SukoonBrand.docker:
        // Whale carrying containers.
        for (int row = 0; row < 2; row++) {
          for (int col = 0; col < 3 - row; col++) {
            _rr(
              c,
              Rect.fromLTWH(14.0 + col * 8, 12.0 + row * 8, 7, 7),
              1.2,
              p(const Color(0xFF2496ED)),
            );
          }
        }
        final Path whale = Path()
          ..moveTo(5, 30)
          ..quadraticBezierTo(6, 40, 18, 41)
          ..lineTo(34, 41)
          ..quadraticBezierTo(43, 40, 44, 30)
          ..quadraticBezierTo(40, 33, 36, 30)
          ..close();
        c.drawPath(whale, _fill(p(const Color(0xFF2496ED))));
        _circle(c, const Offset(12, 35), 1.8, cut(_white));
      case SukoonBrand.firebase:
        _poly(c, const <Offset>[
          Offset(24, 4),
          Offset(38, 28),
          Offset(30, 42),
          Offset(16, 42),
          Offset(10, 26),
        ], p(const Color(0xFFFFA000)));
        _poly(c, const <Offset>[
          Offset(24, 16),
          Offset(33, 30),
          Offset(28, 42),
          Offset(19, 42),
          Offset(15, 29),
        ], p(const Color(0xFFFFCA28)));
        _poly(c, const <Offset>[
          Offset(24, 27),
          Offset(29, 35),
          Offset(26, 42),
          Offset(21, 42),
          Offset(19, 34),
        ], p(const Color(0xFFFFF59D)));
      case SukoonBrand.figma:
        _rr(
          c,
          const Rect.fromLTWH(13, 5, 11, 12),
          5.5,
          p(const Color(0xFFF24E1E)),
        );
        _rr(
          c,
          const Rect.fromLTWH(24, 5, 11, 12),
          5.5,
          p(const Color(0xFFFF7262)),
        );
        _rr(
          c,
          const Rect.fromLTWH(13, 17, 11, 12),
          5.5,
          p(const Color(0xFFA259FF)),
        );
        _circle(c, const Offset(29.5, 23), 5.5, p(const Color(0xFF1ABCFE)));
        _rr(
          c,
          const Rect.fromLTWH(13, 29, 11, 13),
          5.5,
          p(const Color(0xFF0ACF83)),
        );
      case SukoonBrand.vscode:
        _poly(c, const <Offset>[
          Offset(34, 5),
          Offset(14, 20),
          Offset(34, 35),
          Offset(34, 43),
          Offset(42, 38),
          Offset(42, 10),
        ], p(const Color(0xFF007ACC)));
        _poly(c, const <Offset>[
          Offset(14, 20),
          Offset(6, 14),
          Offset(6, 34),
          Offset(14, 28),
        ], p(const Color(0xFF1F9CF0)));
      case SukoonBrand.android:
        _line(
          c,
          const <Offset>[Offset(15, 12), Offset(11, 5)],
          p(const Color(0xFF3DDC84)),
          3.4,
        );
        _line(
          c,
          const <Offset>[Offset(33, 12), Offset(37, 5)],
          p(const Color(0xFF3DDC84)),
          3.4,
        );
        final Path head = Path()
          ..moveTo(9, 30)
          ..arcToPoint(
            const Offset(39, 30),
            radius: const Radius.circular(15),
            clockwise: true,
          )
          ..close();
        c.drawPath(head, _fill(p(const Color(0xFF3DDC84))));
        _rr(
          c,
          const Rect.fromLTWH(11, 32, 26, 11),
          3,
          p(const Color(0xFF3DDC84)),
        );
        _circle(c, const Offset(18, 23), 2.2, cut(_white));
        _circle(c, const Offset(30, 23), 2.2, cut(_white));
      case SukoonBrand.ios:
        _rr(c, const Rect.fromLTWH(5, 5, 38, 38), 10, p(_black));
        _appleShape(c, cut(_white), scale: 0.78);
    }
  }

  @override
  bool shouldRepaint(_BrandPainter old) =>
      old.brand != brand ||
      old.variant != variant ||
      old.monoColor != monoColor ||
      old.surfaceColor != surfaceColor ||
      old.tileColor != tileColor ||
      old.seedColor != seedColor;
}

/// Visual style of a [SukoonConnectButton].
enum SukoonConnectButtonStyle {
  /// Brand-tinted surface with a brand border (default, calm).
  tonal,

  /// Solid brand color with [SukoonBrand.onColor] text.
  filled,

  /// Transparent surface, brand-tinted border.
  outline,
}

/// A "connect / continue with" button that shows the brand logo
/// automatically — no asset wiring needed.
///
/// ```dart
/// SukoonConnectButton(brand: SukoonBrand.gmail, onPressed: connect)
/// // Arabic locale → «ربط حساب Gmail» with the Gmail glyph beside it.
/// // English locale → "Continue with Gmail".
/// SukoonConnectButton(
///   brand: SukoonBrand.github,
///   label: 'Sign in with GitHub',
///   style: SukoonConnectButtonStyle.filled,
///   onPressed: signIn,
/// )
/// ```
class SukoonConnectButton extends StatefulWidget {
  const SukoonConnectButton({
    super.key,
    required this.brand,
    required this.onPressed,
    this.label,
    this.style = SukoonConnectButtonStyle.tonal,
    this.loading = false,
    this.expanded = true,
    this.iconSize = 24,
  });

  /// Service being connected; drives the logo, colors, and default label.
  final SukoonBrand brand;

  /// Tap handler; null disables the button.
  final VoidCallback? onPressed;

  /// Custom label. Defaults to «ربط حساب X» in Arabic locales and
  /// "Continue with X" otherwise.
  final String? label;

  /// Tonal, filled, or outline presentation.
  final SukoonConnectButtonStyle style;

  /// Shows a spinner in place of the logo and blocks taps.
  final bool loading;

  /// Stretch to the full available width (default).
  final bool expanded;

  /// Logo edge length.
  final double iconSize;

  @override
  State<SukoonConnectButton> createState() => _SukoonConnectButtonState();
}

class _SukoonConnectButtonState extends State<SukoonConnectButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.loading) _spin.repeat();
  }

  @override
  void didUpdateWidget(SukoonConnectButton old) {
    super.didUpdateWidget(old);
    if (widget.loading && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!widget.loading && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonBrand brand = widget.brand;
    final bool enabled = widget.onPressed != null && !widget.loading;
    final bool arabic =
        Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    final String label =
        widget.label ??
        (arabic ? 'ربط حساب ${brand.label}' : 'Continue with ${brand.label}');

    final (Color bg, Color fg, Color border) = switch (widget.style) {
      SukoonConnectButtonStyle.tonal => (
        Color.alphaBlend(
          brand.color.withValues(alpha: 0.10),
          scheme.surfaceContainerLow,
        ),
        scheme.onSurface,
        brand.color.withValues(alpha: 0.35),
      ),
      SukoonConnectButtonStyle.filled => (
        brand.color,
        brand.onColor,
        brand.color,
      ),
      SukoonConnectButtonStyle.outline => (
        scheme.surface.withValues(alpha: 0),
        scheme.onSurface,
        brand.color.withValues(alpha: 0.45),
      ),
    };

    final Widget leading = widget.loading
        ? RotationTransition(
            turns: _spin,
            child: CustomPaint(
              size: Size.square(widget.iconSize),
              painter: _SpinnerPainter(
                color: widget.style == SukoonConnectButtonStyle.filled
                    ? brand.onColor
                    : brand.color,
              ),
            ),
          )
        : widget.style == SukoonConnectButtonStyle.filled
        ? Container(
            width: widget.iconSize + 10,
            height: widget.iconSize + 10,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _BrandPainter._white,
              shape: BoxShape.circle,
            ),
            child: SukoonBrandIcon(
              brand,
              size: widget.iconSize,
              semanticLabel: '',
            ),
          )
        : SukoonBrandIcon(brand, size: widget.iconSize, semanticLabel: '');

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: widget.expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              color: enabled ? bg : bg.withValues(alpha: 0.45),
              border: Border.all(color: border, width: 1.3),
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(20),
                topEnd: Radius.circular(20),
                bottomEnd: Radius.circular(20),
                bottomStart: Radius.circular(8),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: brand.color.withValues(alpha: _pressed ? 0.10 : 0.18),
                  blurRadius: _pressed ? 8 : 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: widget.expanded
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                leading,
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled ? fg : fg.withValues(alpha: 0.5),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawArc(
      rect.deflate(size.shortestSide * 0.14),
      -math.pi / 2,
      math.pi * 1.35,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.13
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}

/// Resolved language metadata for a file name or extension, including
/// formats with no brand glyph (JSON, Markdown, …).
class SukoonLanguageInfo {
  const SukoonLanguageInfo({
    required this.name,
    required this.arabicName,
    required this.extension,
    required this.color,
    this.brand,
  });

  /// English language / format name, e.g. `Python`.
  final String name;

  /// Arabic language / format name.
  final String arabicName;

  /// Normalized extension without the dot, e.g. `py`.
  final String extension;

  /// Accent color for chips and file rows.
  final Color color;

  /// Brand glyph for this language, when one exists.
  final SukoonBrand? brand;

  static const Map<String, (String, String, Color)> _formats =
      <String, (String, String, Color)>{
        'json': ('JSON', 'JSON', Color(0xFFB8860B)),
        'md': ('Markdown', 'ماركداون', Color(0xFF083FA1)),
        'markdown': ('Markdown', 'ماركداون', Color(0xFF083FA1)),
        'txt': ('Text', 'نص', Color(0xFF607D8B)),
        'yml': ('YAML', 'YAML', Color(0xFFCB171E)),
        'yaml': ('YAML', 'YAML', Color(0xFFCB171E)),
        'toml': ('TOML', 'TOML', Color(0xFF9C4221)),
        'xml': ('XML', 'XML', Color(0xFFF16529)),
        'sql': ('SQL', 'SQL', Color(0xFF336791)),
        'sh': ('Shell', 'شل', Color(0xFF4EAA25)),
        'c': ('C', 'C', Color(0xFF00599C)),
      };

  /// Resolves [fileName] (`main.py`, `README.md`) or a bare [extension]
  /// (`.py`) to language metadata. Unknown files resolve to a generic
  /// "File" entry so a chip can always render.
  static SukoonLanguageInfo resolve({String? fileName, String? extension}) {
    String ext = (extension ?? '').trim().toLowerCase().replaceFirst('.', '');
    if (ext.isEmpty && fileName != null) {
      final String base = fileName.split(RegExp(r'[/\\]')).last;
      final int dot = base.lastIndexOf('.');
      if (dot > 0 && dot < base.length - 1) {
        ext = base.substring(dot + 1).toLowerCase();
      }
    }
    final SukoonBrand? brand = fileName != null
        ? SukoonBrand.forFileName(fileName)
        : SukoonBrand.forExtension(ext);
    final (String, String, Color)? format = _formats[ext];
    if (format != null && ext != 'c') {
      return SukoonLanguageInfo(
        name: format.$1,
        arabicName: format.$2,
        extension: ext,
        color: format.$3,
        brand: brand,
      );
    }
    if (brand != null) {
      return SukoonLanguageInfo(
        name: ext == 'c' ? 'C' : brand.label,
        arabicName: ext == 'c' ? 'C' : brand.arabicLabel,
        extension: ext,
        color: brand.color,
        brand: brand,
      );
    }
    return SukoonLanguageInfo(
      name: ext.isEmpty ? 'File' : ext.toUpperCase(),
      arabicName: ext.isEmpty ? 'ملف' : ext.toUpperCase(),
      extension: ext,
      color: const Color(0xFF607D8B),
    );
  }
}

/// A pill that identifies a file's language automatically:
///
/// ```dart
/// SukoonLanguageChip.forFile('lib/main.dart')   // Dart glyph + "Dart"
/// SukoonLanguageChip.forExtension('.py')          // Python glyph + "Python"
/// SukoonLanguageChip.forFile('data.json')        // generic doc + "JSON"
/// ```
class SukoonLanguageChip extends StatelessWidget {
  const SukoonLanguageChip({
    super.key,
    this.fileName,
    this.extension,
    this.showExtension = false,
    this.selected = false,
    this.onTap,
  });

  /// Chip for a file name or path.
  const SukoonLanguageChip.forFile(
    String fileName, {
    Key? key,
    bool showExtension = false,
    bool selected = false,
    VoidCallback? onTap,
  }) : this(
         key: key,
         fileName: fileName,
         showExtension: showExtension,
         selected: selected,
         onTap: onTap,
       );

  /// Chip for a bare extension such as `.py` or `html`.
  const SukoonLanguageChip.forExtension(
    String extension, {
    Key? key,
    bool showExtension = false,
    bool selected = false,
    VoidCallback? onTap,
  }) : this(
         key: key,
         extension: extension,
         showExtension: showExtension,
         selected: selected,
         onTap: onTap,
       );

  /// File name or path to resolve, e.g. `src/app.ts`.
  final String? fileName;

  /// Bare extension to resolve, e.g. `.py`. Ignored when [fileName] set.
  final String? extension;

  /// Append the extension, e.g. "Python · .py".
  final bool showExtension;

  /// Stronger brand-tinted fill for the active language.
  final bool selected;

  /// Optional tap handler.
  final VoidCallback? onTap;

  /// The resolved language metadata.
  SukoonLanguageInfo get info =>
      SukoonLanguageInfo.resolve(fileName: fileName, extension: extension);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonLanguageInfo resolved = info;
    final bool arabic =
        Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    final String name = arabic ? resolved.arabicName : resolved.name;
    final String label = showExtension && resolved.extension.isNotEmpty
        ? '$name · .${resolved.extension}'
        : name;

    final Widget chip = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 12, 5),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          resolved.color.withValues(alpha: selected ? 0.22 : 0.11),
          scheme.surfaceContainerLow,
        ),
        border: Border.all(
          color: resolved.color.withValues(alpha: selected ? 0.65 : 0.32),
          width: selected ? 1.5 : 1.1,
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (resolved.brand != null)
            SukoonBrandIcon(resolved.brand!, size: 18, semanticLabel: '')
          else
            CustomPaint(
              size: const Size.square(18),
              painter: _DocPainter(color: resolved.color),
            ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(onTap: onTap, child: chip),
    );
  }
}

/// Generic document glyph for formats without a brand mark.
class _DocPainter extends CustomPainter {
  const _DocPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide / 48;
    canvas.scale(s);
    final Path doc = Path()
      ..moveTo(13, 5)
      ..lineTo(29, 5)
      ..lineTo(37, 13)
      ..lineTo(37, 43)
      ..lineTo(13, 43)
      ..close();
    canvas.drawPath(doc, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawPath(
      doc,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    final Paint lines = Paint()
      ..color = color
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(19, 24), const Offset(31, 24), lines);
    canvas.drawLine(const Offset(19, 32), const Offset(27, 32), lines);
  }

  @override
  bool shouldRepaint(_DocPainter old) => old.color != color;
}

/// A grid of every brand as a petal tile with EN/AR names — drop it in
/// a demo, a connect-accounts screen, or a language picker.
///
/// ```dart
/// SukoonBrandGallery(onTap: (brand) => connect(brand))
/// ```
class SukoonBrandGallery extends StatelessWidget {
  const SukoonBrandGallery({
    super.key,
    this.brands = SukoonBrand.values,
    this.crossAxisCount = 4,
    this.onTap,
    this.showArabicName = true,
  });

  /// Brands to show; defaults to all of them.
  final List<SukoonBrand> brands;

  /// Grid columns.
  final int crossAxisCount;

  /// Called with the tapped brand.
  final ValueChanged<SukoonBrand>? onTap;

  /// Show the Arabic name under the English one.
  final bool showArabicName;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: brands.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (BuildContext context, int index) {
        final SukoonBrand brand = brands[index];
        final Widget cell = FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SukoonBrandIcon(
                brand,
                size: 52,
                variant: SukoonBrandVariant.tile,
                semanticLabel: '',
              ),
              const SizedBox(height: 7),
              Text(
                brand.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (showArabicName)
                Text(
                  brand.arabicLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        );
        if (onTap == null) return cell;
        return Semantics(
          button: true,
          label: brand.label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap!(brand),
            child: cell,
          ),
        );
      },
    );
  }
}
