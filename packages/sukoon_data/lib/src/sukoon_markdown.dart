// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_island_feedback.dart';

/// إعدادات أسلوب ماركداون سكون — tunable knobs for [SukoonMarkdown].
/// The defaults follow Sukoon typography (Arabic-first, calm line
/// height); every value can be overridden per widget.
class SukoonMarkdownStyle {
  const SukoonMarkdownStyle({
    this.bodyFontSize = 15.5,
    this.bodyHeight = 1.65,
    this.codeFontSize = 13,
    this.headingScale = 1.0,
    this.blockSpacing = SukoonSpacing.sm,
    this.listIndent = 22,
    this.codeBlockRadius = SukoonRadius.md,
    this.showCodeCopyButton = true,
    this.showCodeLanguage = true,
  });

  /// Agent-chat density: slightly smaller, tighter.
  static const SukoonMarkdownStyle compact = SukoonMarkdownStyle(
    bodyFontSize: 14.5,
    bodyHeight: 1.55,
    blockSpacing: SukoonSpacing.xs,
  );

  /// Reading density for articles/docs.
  static const SukoonMarkdownStyle reading = SukoonMarkdownStyle(
    bodyFontSize: 17,
    bodyHeight: 1.8,
    blockSpacing: SukoonSpacing.md,
  );

  final double bodyFontSize;
  final double bodyHeight;
  final double codeFontSize;

  /// Multiplier applied to every heading size.
  final double headingScale;

  final double blockSpacing;
  final double listIndent;
  final double codeBlockRadius;
  final bool showCodeCopyButton;
  final bool showCodeLanguage;
}

/// Builds the [MarkdownStyleSheet] from a Sukoon [ColorScheme] +
/// [TextTheme]. Pure given its inputs — unit-testable without pumping
/// a widget.
abstract final class SukoonMarkdownStylesheet {
  static MarkdownStyleSheet build({
    required ColorScheme scheme,
    required TextTheme textTheme,
    SukoonMarkdownStyle style = const SukoonMarkdownStyle(),
  }) {
    TextStyle base(double size, FontWeight weight, {double? height}) {
      return TextStyle(
        fontFamily: SukoonType.arabicFamily,
        fontFamilyFallback: const <String>[SukoonType.latinFamily],
        fontSize: size,
        fontWeight: weight,
        height: height ?? style.bodyHeight,
        color: scheme.onSurface,
      );
    }

    final TextStyle body = base(style.bodyFontSize, FontWeight.w400);
    final TextStyle code = TextStyle(
      fontFamily: 'monospace',
      fontSize: style.codeFontSize,
      height: 1.5,
      color: scheme.onSurface,
      backgroundColor: scheme.surfaceContainerHigh,
    );

    return MarkdownStyleSheet(
      a: body.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
        decorationColor: scheme.primary.withValues(alpha: 0.45),
      ),
      p: body,
      pPadding: EdgeInsets.zero,
      code: code,
      h1: base(27 * style.headingScale, FontWeight.w700, height: 1.3),
      h1Padding: const EdgeInsets.only(top: SukoonSpacing.md),
      h2: base(22.5 * style.headingScale, FontWeight.w700, height: 1.35),
      h2Padding: const EdgeInsets.only(top: SukoonSpacing.md),
      h3: base(19 * style.headingScale, FontWeight.w600, height: 1.4),
      h3Padding: const EdgeInsets.only(top: SukoonSpacing.sm),
      h4: base(17 * style.headingScale, FontWeight.w600, height: 1.45),
      h5: base(15.5 * style.headingScale, FontWeight.w600, height: 1.5),
      h6: base(
        14 * style.headingScale,
        FontWeight.w600,
        height: 1.5,
      ).copyWith(color: scheme.onSurfaceVariant),
      em: body.copyWith(fontStyle: FontStyle.italic),
      strong: body.copyWith(fontWeight: FontWeight.w700),
      del: body.copyWith(
        decoration: TextDecoration.lineThrough,
        color: scheme.onSurfaceVariant,
      ),
      blockquote: body.copyWith(color: scheme.onSurfaceVariant),
      // flutter_markdown only accepts physical EdgeInsets here, so
      // keep it symmetric — correct in both RTL and LTR.
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.xs,
      ),
      blockquoteDecoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(SukoonRadius.sm),
        border: BorderDirectional(
          start: BorderSide(color: scheme.tertiary, width: 3),
        ),
      ),
      img: body,
      checkbox: body.copyWith(color: scheme.primary),
      blockSpacing: style.blockSpacing,
      listIndent: style.listIndent,
      listBullet: body.copyWith(color: scheme.tertiary),
      listBulletPadding: const EdgeInsets.symmetric(horizontal: 3),
      tableHead: base(style.bodyFontSize - 0.5, FontWeight.w700, height: 1.4),
      tableBody: base(style.bodyFontSize - 0.5, FontWeight.w400, height: 1.45),
      tableBorder: TableBorder.all(
        color: scheme.outlineVariant,
        borderRadius: BorderRadius.circular(SukoonRadius.sm),
      ),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      tableCellsDecoration: BoxDecoration(color: scheme.surfaceBright),
      codeblockPadding: const EdgeInsets.all(SukoonSpacing.md),
      codeblockDecoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(style.codeBlockRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      // WrapAlignment.start is direction-aware: RTL text aligns right,
      // LTR text aligns left, with no per-locale branching.
      textAlign: WrapAlignment.start,
      h1Align: WrapAlignment.start,
      h2Align: WrapAlignment.start,
      h3Align: WrapAlignment.start,
      h4Align: WrapAlignment.start,
      h5Align: WrapAlignment.start,
      h6Align: WrapAlignment.start,
      unorderedListAlign: WrapAlignment.start,
      orderedListAlign: WrapAlignment.start,
      blockquoteAlign: WrapAlignment.start,
      codeblockAlign: WrapAlignment.start,
    );
  }
}

/// ماركداون سكون — Markdown rendered in Sukoon typography.
///
/// ```dart
/// SukoonMarkdown(
///   data: agentReply,                 // Arabic/RTL just works
///   onTapLink: (text, href, title) => open(href),
/// )
/// ```
///
/// Headings/body use the Sukoon Arabic type scale, links take the
/// preset primary, blockquotes get the golden-seed edge, tables and
/// inline code sit on calm Sukoon surfaces, and fenced code blocks
/// render LTR in a rounded card with a language label and a copy
/// button (copying confirms on the Island). Tapping a link with no
/// [onTapLink] handler shows its destination on the Island instead of
/// doing nothing. Images load over http(s) with a graceful
/// placeholder; anything else degrades to the placeholder too.
class SukoonMarkdown extends StatelessWidget {
  const SukoonMarkdown({
    super.key,
    required this.data,
    this.style = const SukoonMarkdownStyle(),
    this.selectable = true,
    this.shrinkWrap = true,
    this.padding,
    this.textDirection,
    this.onTapLink,
    this.showLinkIsland,
    this.styleSheetOverride,
  });

  /// Markdown source.
  final String data;

  final SukoonMarkdownStyle style;

  /// Allow text selection (agent replies: yes).
  final bool selectable;

  /// Wrap content height instead of expanding.
  final bool shrinkWrap;

  final EdgeInsetsGeometry? padding;

  /// Force a direction; null inherits the ambient [Directionality]
  /// (Arabic locale → RTL).
  final TextDirection? textDirection;

  /// Link handler `(text, href, title)`.
  final MarkdownTapLinkCallback? onTapLink;

  /// Show the tapped link on the Island. Defaults to true when no
  /// [onTapLink] is given, false when one is (it owns the tap).
  final bool? showLinkIsland;

  /// Merged over the Sukoon stylesheet for one-off tweaks.
  final MarkdownStyleSheet? styleSheetOverride;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    MarkdownStyleSheet sheet = SukoonMarkdownStylesheet.build(
      scheme: scheme,
      textTheme: theme.textTheme,
      style: style,
    );
    if (styleSheetOverride != null) {
      sheet = sheet.merge(styleSheetOverride);
    }

    final bool islandOnLink = showLinkIsland ?? (onTapLink == null);

    Widget content = MarkdownBody(
      data: data,
      selectable: selectable,
      shrinkWrap: shrinkWrap,
      styleSheet: sheet,
      // The explicit stylesheet above is the source of truth; the
      // material shim below only keeps flutter_markdown's internal
      // Theme.of(context) fallback from throwing inside a Sukoon app
      // (Sukoon's ThemeData is its own fork type).
      styleSheetTheme: MarkdownStyleSheetBaseTheme.material,
      onTapLink: (String text, String? href, String title) {
        onTapLink?.call(text, href, title);
        if (islandOnLink && href != null && href.isNotEmpty) {
          SukoonIslandFeedback.info(
            () => context,
            href,
            icon: Icons.link_rounded,
            category: 'الروابط',
          );
        }
      },
      builders: <String, MarkdownElementBuilder>{
        'pre': _SukoonCodeBlockBuilder(style: style),
      },
      checkboxBuilder: (bool value) => Icon(
        value ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
        size: 20,
        color: value ? scheme.primary : scheme.onSurfaceVariant,
      ),
      bulletBuilder: (MarkdownBulletParameters parameters) {
        if (parameters.style == BulletStyle.orderedList) {
          return Text(
            '${parameters.index + 1}.',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: style.bodyFontSize - 0.5,
              fontWeight: FontWeight.w600,
              color: scheme.tertiary,
            ),
          );
        }
        return Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(top: 9),
          decoration: BoxDecoration(
            color: scheme.tertiary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(1),
            ),
          ),
        );
      },
      sizedImageBuilder: (MarkdownImageConfig config) =>
          _SukoonMarkdownImage(config: config),
    );

    content = material.Theme(
      data: _materialShim(scheme, theme.textTheme),
      child: content,
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (textDirection != null) {
      content = Directionality(textDirection: textDirection!, child: content);
    }
    return content;
  }

  /// A Flutter-Material [material.ThemeData] mirroring the active
  /// Sukoon scheme/type, solely so flutter_markdown's internal
  /// fallback lookup succeeds. Sukoon widgets above/below are
  /// unaffected (they read the Sukoon [Theme]).
  static material.ThemeData _materialShim(ColorScheme s, TextTheme t) {
    return material.ThemeData(
      brightness: s.brightness,
      colorScheme: material.ColorScheme(
        brightness: s.brightness,
        primary: s.primary,
        onPrimary: s.onPrimary,
        primaryContainer: s.primaryContainer,
        onPrimaryContainer: s.onPrimaryContainer,
        secondary: s.secondary,
        onSecondary: s.onSecondary,
        secondaryContainer: s.secondaryContainer,
        onSecondaryContainer: s.onSecondaryContainer,
        tertiary: s.tertiary,
        onTertiary: s.onTertiary,
        tertiaryContainer: s.tertiaryContainer,
        onTertiaryContainer: s.onTertiaryContainer,
        error: s.error,
        onError: s.onError,
        errorContainer: s.errorContainer,
        onErrorContainer: s.onErrorContainer,
        surface: s.surface,
        onSurface: s.onSurface,
        surfaceDim: s.surfaceDim,
        surfaceBright: s.surfaceBright,
        surfaceContainerLowest: s.surfaceContainerLowest,
        surfaceContainerLow: s.surfaceContainerLow,
        surfaceContainer: s.surfaceContainer,
        surfaceContainerHigh: s.surfaceContainerHigh,
        surfaceContainerHighest: s.surfaceContainerHighest,
        onSurfaceVariant: s.onSurfaceVariant,
        outline: s.outline,
        outlineVariant: s.outlineVariant,
        shadow: s.shadow,
        scrim: s.scrim,
        inverseSurface: s.inverseSurface,
        onInverseSurface: s.onInverseSurface,
        inversePrimary: s.inversePrimary,
        surfaceTint: s.surfaceTint,
      ),
      textTheme: material.TextTheme(
        displayLarge: t.displayLarge,
        displayMedium: t.displayMedium,
        displaySmall: t.displaySmall,
        headlineLarge: t.headlineLarge,
        headlineMedium: t.headlineMedium,
        headlineSmall: t.headlineSmall,
        titleLarge: t.titleLarge,
        titleMedium: t.titleMedium,
        titleSmall: t.titleSmall,
        bodyLarge: t.bodyLarge,
        bodyMedium: t.bodyMedium,
        bodySmall: t.bodySmall,
        labelLarge: t.labelLarge,
        labelMedium: t.labelMedium,
        labelSmall: t.labelSmall,
      ),
    );
  }
}

/// Fenced code block: LTR card, language label, copy button.
class _SukoonCodeBlockBuilder extends MarkdownElementBuilder {
  _SukoonCodeBlockBuilder({required this.style});

  final SukoonMarkdownStyle style;

  @override
  bool isBlockElement() => true;

  String? _languageOf(md.Element element) {
    final List<md.Node>? children = element.children;
    if (children == null) return null;
    for (final md.Node child in children) {
      if (child is md.Element) {
        final String? classes = child.attributes['class'];
        if (classes != null) {
          for (final String name in classes.split(' ')) {
            if (name.startsWith('language-') && name.length > 9) {
              return name.substring(9);
            }
          }
        }
      }
    }
    return null;
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String code = element.textContent.replaceAll(RegExp(r'\n+$'), '');
    final String? language = _languageOf(element);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(style.codeBlockRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if ((style.showCodeLanguage && language != null) ||
              style.showCodeCopyButton)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                SukoonSpacing.md,
                SukoonSpacing.xs,
                SukoonSpacing.xs,
                0,
              ),
              child: Row(
                children: <Widget>[
                  if (style.showCodeLanguage && language != null)
                    Text(
                      language,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  const Spacer(),
                  if (style.showCodeCopyButton)
                    IconButton(
                      tooltip: 'نسخ الكود',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.content_copy_rounded,
                        size: 17,
                        color: scheme.onSurfaceVariant,
                      ),
                      onPressed: () async {
                        try {
                          await Clipboard.setData(ClipboardData(text: code));
                        } catch (_) {
                          return;
                        }
                        SukoonIslandFeedback.success(
                          () => context,
                          'تم نسخ الكود',
                        );
                      },
                    ),
                ],
              ),
            ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                SukoonSpacing.md,
                SukoonSpacing.xs,
                SukoonSpacing.md,
                SukoonSpacing.md,
              ),
              child: SelectableText(
                code,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: style.codeFontSize,
                  height: 1.55,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Network image with a calm placeholder for anything unloadable.
class _SukoonMarkdownImage extends StatelessWidget {
  const _SukoonMarkdownImage({required this.config});

  final MarkdownImageConfig config;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool loadable =
        config.uri.scheme == 'http' || config.uri.scheme == 'https';

    Widget placeholder() {
      return Container(
        width: config.width,
        height: config.height ?? 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(SukoonRadius.md),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.image_not_supported_rounded,
              color: scheme.onSurfaceVariant,
            ),
            if (config.alt != null && config.alt!.isNotEmpty) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                ),
                child: Text(
                  config.alt!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (!loadable) return placeholder();
    return ClipRRect(
      borderRadius: BorderRadius.circular(SukoonRadius.md),
      child: Image.network(
        config.uri.toString(),
        width: config.width,
        height: config.height,
        fit: BoxFit.cover,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) => placeholder(),
      ),
    );
  }
}
