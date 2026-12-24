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
/// The logos are the real brand marks, bundled as SVG assets under
/// `assets/brands/` from the CC0-1.0 Iconify "SVG Logos" collection
/// (Gil Barbara) and Simple Icons (CC0-1.0) — see
/// `docs/BRAND_ICONS.md` for the per-brand source list and licenses.
///
/// Trademark notice: brand names and logos belong to their respective
/// owners and are referenced nominatively, only so an app can identify
/// the service or language it connects to. Follow each owner's brand
/// guidelines for production use.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../color_scheme.dart';
import '../../theme.dart';

/// A service, platform, or programming language with a real logo.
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

  /// Bundled real-logo SVG asset for this brand.
  String get assetPath => 'assets/brands/$name.svg';

  /// Package-qualified asset key (for [SvgPicture.asset] `package:`).
  static const String assetPackage = 'sukoon_ui';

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

  /// Real full-color logo on a white app-icon petal tile with a
  /// brand-tinted border and a golden seed dot. (A flat tint would
  /// destroy logos that carry their own background — Facebook,
  /// Telegram, JavaScript… — so the tile keeps the true colors.)
  tile,
}

/// The real brand / language logo, rendered from the bundled SVG
/// asset (see `docs/BRAND_ICONS.md` for sources and licenses).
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

  /// Which brand logo to show.
  final SukoonBrand brand;

  /// Edge length of the square icon box. Wide wordmarks (Visa, PHP,
  /// Go…) are contain-fitted inside it, never distorted or clipped.
  final double size;

  /// Color, mono, or petal-tile presentation.
  final SukoonBrandVariant variant;

  /// Flat color for [SukoonBrandVariant.mono]; ignored otherwise.
  final Color? color;

  /// Accessibility label. Defaults to the brand name; pass an empty
  /// string to exclude the icon from semantics (decorative use).
  final String? semanticLabel;

  Widget _logo(Color? tint, double edge) {
    return SvgPicture.asset(
      brand.assetPath,
      package: SukoonBrand.assetPackage,
      width: edge,
      height: edge,
      fit: BoxFit.contain,
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
      semanticsLabel: '',
      excludeFromSemantics: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget glyph = switch (variant) {
      SukoonBrandVariant.color => SizedBox.square(
        dimension: size,
        child: _logo(null, size),
      ),
      SukoonBrandVariant.mono => SizedBox.square(
        dimension: size,
        child: _logo(color ?? scheme.onSurface, size),
      ),
      SukoonBrandVariant.tile => SizedBox.square(
        dimension: size,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  border: Border.all(
                    color: brand.color.withValues(alpha: 0.35),
                    width: size * 0.022,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size * 0.31),
                    topRight: Radius.circular(size * 0.31),
                    bottomRight: Radius.circular(size * 0.31),
                    bottomLeft: Radius.circular(size * 0.13),
                  ),
                ),
              ),
            ),
            Center(child: _logo(null, size * 0.7)),
            PositionedDirectional(
              start: size * 0.13,
              bottom: size * 0.11,
              child: Container(
                width: size * 0.085,
                height: size * 0.085,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    };
    final String label = semanticLabel ?? brand.label;
    if (label.isEmpty) return ExcludeSemantics(child: glyph);
    return Semantics(label: label, image: true, child: glyph);
  }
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
              color: const Color(0xFFFFFFFF),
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
