// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonTheme: the complete Sukoon identity applied to the upgraded
// Material 3 component set. Use it as your MaterialApp theme:
//
//   MaterialApp(theme: SukoonTheme.light(), darkTheme: SukoonTheme.dark())

import 'package:flutter/widgets.dart';

import 'v72/sukoon_motion_v72.dart';

import '../app_bar_theme.dart';
import '../badge_theme.dart';
import '../bottom_sheet_theme.dart';
import '../button_style.dart';
import '../card_theme.dart';
import '../checkbox_theme.dart';
import '../chip_theme.dart';
import '../color_scheme.dart';
import '../colors.dart';
import '../input_border.dart';
import '../tabs.dart' show TabBarIndicatorSize;
import '../dialog_theme.dart';
import '../divider_theme.dart';
import '../drawer_theme.dart';
import '../elevated_button_theme.dart';
import '../expansion_tile_theme.dart';
import '../filled_button_theme.dart';
import '../floating_action_button_theme.dart';
import '../icon_button_theme.dart';
import '../input_decorator.dart';
import '../list_tile_theme.dart';
import '../loading_indicator_theme.dart';
import '../navigation_bar_theme.dart';
import '../navigation_rail_theme.dart';
import '../outlined_button_theme.dart';
import '../page_transitions_theme.dart';
import '../progress_indicator_theme.dart';
import '../radio_theme.dart';
import '../search_bar_theme.dart';
import '../segmented_button_theme.dart';
import '../slider_parts.dart';
import '../slider_theme.dart';
import '../slider_value_indicator_shape.dart';
import '../snack_bar_theme.dart';
import '../switch_theme.dart';
import '../tab_bar_theme.dart';
import '../text_button_theme.dart';
import '../text_selection_theme.dart';
import '../text_theme.dart';
import '../theme_data.dart';
import '../toggle_buttons_theme.dart';
import '../tooltip_theme.dart';
import 'foundation/sukoon_presets.dart';
import 'sukoon_shapes.dart';
import 'sukoon_tokens.dart';

/// SukoonTheme: the complete Sukoon identity applied to the upgraded
/// Material 3 component set.
///
/// Quick start — one line per brightness, optional preset:
///
/// ```dart
/// MaterialApp(
///   theme: SukoonTheme.light(preset: SukoonPreset.ocean),
///   darkTheme: SukoonTheme.dark(preset: SukoonPreset.ocean),
/// )
/// ```
///
/// Or use [SukoonApp] for a full one-liner app shell. Any seed color works
/// too: `SukoonTheme.fromSeed(const Color(0xFF7C4DFF))`.
abstract final class SukoonTheme {
  /// Light theme for [preset] (flagship Sukoon sage-teal by default).
  static ThemeData light({SukoonPreset preset = SukoonPreset.sukoon}) =>
      _build(Brightness.light, preset.colorScheme(Brightness.light));

  /// Dark theme for [preset] (flagship Sukoon sage-teal by default).
  static ThemeData dark({SukoonPreset preset = SukoonPreset.sukoon}) =>
      _build(Brightness.dark, preset.colorScheme(Brightness.dark));

  /// Full Sukoon theme generated from any seed color — pair it with a
  /// wallpaper/dynamic color value on Android 12+ for Material You style
  /// personalization with Sukoon shapes, type and motion.
  static ThemeData fromSeed(
    Color seed, {
    Brightness brightness = Brightness.light,
    Color? accent,
  }) => _build(
    brightness,
    SukoonPresetScheme.fromSeed(seed, brightness, accent: accent),
  );

  /// The [ColorScheme] behind a preset, if you need raw colors.
  static ColorScheme colorScheme(
    Brightness brightness, {
    SukoonPreset preset = SukoonPreset.sukoon,
  }) => preset.colorScheme(brightness);

  static TextTheme textTheme(Brightness brightness) {
    final Color ink = brightness == Brightness.light
        ? SukoonColors.lightInk
        : SukoonColors.darkInk;
    final Color muted = brightness == Brightness.light
        ? SukoonColors.lightMuted
        : SukoonColors.darkMuted;
    TextStyle style(
      double size,
      FontWeight weight, {
      double height = 1.25,
      double spacing = -0.2,
      Color? color,
    }) => TextStyle(
      fontFamily: SukoonType.arabicFamily,
      fontFamilyFallback: const <String>[SukoonType.latinFamily],
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color ?? ink,
    );
    return TextTheme(
      displayLarge: style(52, FontWeight.w700, height: 1.12, spacing: -1.2),
      displayMedium: style(42, FontWeight.w700, height: 1.14, spacing: -1.0),
      displaySmall: style(34, FontWeight.w700, height: 1.16, spacing: -0.8),
      headlineLarge: style(30, FontWeight.w700, height: 1.2, spacing: -0.6),
      headlineMedium: style(26, FontWeight.w700, height: 1.22, spacing: -0.5),
      headlineSmall: style(22, FontWeight.w600, height: 1.25, spacing: -0.4),
      titleLarge: style(20, FontWeight.w600, height: 1.3, spacing: -0.3),
      titleMedium: style(16.5, FontWeight.w600, height: 1.35, spacing: -0.2),
      titleSmall: style(14.5, FontWeight.w600, height: 1.35),
      bodyLarge: style(16.5, FontWeight.w400, height: 1.55, spacing: 0),
      bodyMedium: style(14.5, FontWeight.w400, height: 1.55, spacing: 0),
      bodySmall: style(
        12.5,
        FontWeight.w400,
        height: 1.5,
        spacing: 0,
        color: muted,
      ),
      labelLarge: style(15, FontWeight.w600, height: 1.3, spacing: -0.1),
      labelMedium: style(12.5, FontWeight.w600, height: 1.3, spacing: 0),
      labelSmall: style(
        11,
        FontWeight.w600,
        height: 1.3,
        spacing: 0.2,
        color: muted,
      ),
    );
  }

  static ThemeData _build(Brightness brightness, ColorScheme scheme) {
    final bool dark = brightness == Brightness.dark;
    final TextTheme text = textTheme(brightness);
    final Color surfaceCard = scheme.surfaceBright;
    final Color fieldFill = scheme.surfaceContainer;

    ButtonStyle pillButton({
      Color? background,
      Color? foreground,
      BorderSide? side,
      double height = 52,
    }) {
      return ButtonStyle(
        backgroundColor: background == null
            ? null
            : WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return scheme.onSurface.withValues(alpha: 0.10);
                }
                if (states.contains(WidgetState.pressed)) {
                  return Color.alphaBlend(
                    (foreground ?? scheme.onPrimary).withValues(alpha: 0.10),
                    background,
                  );
                }
                return background;
              }),
        foregroundColor: foreground == null
            ? null
            : WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return scheme.onSurface.withValues(alpha: 0.38);
                }
                return foreground;
              }),
        overlayColor: foreground == null
            ? null
            : WidgetStatePropertyAll<Color>(foreground.withValues(alpha: 0.08)),
        shadowColor: WidgetStatePropertyAll<Color>(
          scheme.shadow.withValues(alpha: dark ? 0.18 : 0.08),
        ),
        elevation: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed) ? 0.0 : 0.5,
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        ),
        minimumSize: WidgetStatePropertyAll<Size>(Size(72, height)),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          SukoonPetalBorder(radius: 27, seedRadius: 12),
        ),
        side: side == null ? null : WidgetStatePropertyAll<BorderSide>(side),
        textStyle: WidgetStatePropertyAll<TextStyle?>(text.labelLarge),
        iconSize: const WidgetStatePropertyAll<double>(20),
        animationDuration: SukoonMotion.bloom,
      );
    }

    final RoundedRectangleBorder cardShape = RoundedRectangleBorder(
      borderRadius: SukoonRadius.petal,
      side: BorderSide(color: scheme.outlineVariant, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      fontFamily: SukoonType.arabicFamily,
      fontFamilyFallback: const <String>[SukoonType.latinFamily],
      textTheme: text,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      dividerColor: scheme.outlineVariant,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SukoonCalmPageTransitionsBuilder(),
          TargetPlatform.iOS: SukoonCalmPageTransitionsBuilder(),
          TargetPlatform.macOS: SukoonCalmPageTransitionsBuilder(),
          TargetPlatform.windows: SukoonCalmPageTransitionsBuilder(),
          TargetPlatform.linux: SukoonCalmPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      filledButtonTheme: FilledButtonThemeData(
        // Colors intentionally left to the variant defaults so that
        // FilledButton (primary) and FilledButton.tonal
        // (secondaryContainer) stay visually distinct.
        style: pillButton(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: pillButton(background: surfaceCard, foreground: scheme.primary),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: pillButton(
          background: Colors.transparent,
          foreground: scheme.onSurface,
          side: BorderSide(color: scheme.outline, width: 1.2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: pillButton(
          background: Colors.transparent,
          foreground: scheme.primary,
          height: 48,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          // Variant colors (filled / tonal / outlined / plain) come from
          // the component defaults; Sukoon shapes them.
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            SukoonPetalBorder(radius: 18, seedRadius: 8),
          ),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          iconSize: const WidgetStatePropertyAll<double>(22),
          animationDuration: SukoonMotion.bloom,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 1,
        focusElevation: 1,
        hoverElevation: 1,
        highlightElevation: 0,
        shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
        iconSize: 26,
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        shadowColor: scheme.shadow.withValues(alpha: dark ? 0.16 : 0.06),
        surfaceTintColor: Colors.transparent,
        elevation: 0.3,
        margin: EdgeInsets.zero,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer.withValues(alpha: 0.7),
        selectedColor: scheme.primaryContainer,
        secondarySelectedColor: scheme.primaryContainer,
        disabledColor: scheme.onSurface.withValues(alpha: 0.08),
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: text.labelMedium,
        secondaryLabelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        side: BorderSide(color: scheme.outlineVariant),
        shape: const SukoonPetalBorder(radius: 18, seedRadius: 8),
        showCheckmark: true,
        elevation: 0,
        pressElevation: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return dark ? scheme.onSurfaceVariant : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(0),
        overlayColor: WidgetStatePropertyAll<Color>(
          scheme.primary.withValues(alpha: 0.10),
        ),
        splashRadius: 26,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 10,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        disabledActiveTrackColor: scheme.onSurface.withValues(alpha: 0.25),
        disabledInactiveTrackColor: scheme.onSurface.withValues(alpha: 0.10),
        thumbColor: scheme.tertiary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        valueIndicatorColor: scheme.primary,
        valueIndicatorTextStyle: text.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        activeTickMarkColor: scheme.onPrimary.withValues(alpha: 0.65),
        inactiveTickMarkColor: scheme.onSurfaceVariant.withValues(alpha: 0.5),
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 12,
          pressedElevation: 0,
          elevation: 0,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 26),
        tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2.2),
        valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
        showValueIndicator: ShowValueIndicator.onlyForDiscrete,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: surfaceCard.withValues(alpha: 0.92),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surfaceCard,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
        selectedIconTheme: IconThemeData(
          color: scheme.onPrimaryContainer,
          size: 24,
        ),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 24,
        ),
        selectedLabelTextStyle: text.labelSmall,
        unselectedLabelTextStyle: text.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicator: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: SukoonRadius.petalSmallFixed,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        labelColor: scheme.onPrimaryContainer,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
        splashBorderRadius: BorderRadius.circular(20),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }
            return scheme.surfaceContainer.withValues(alpha: 0.75);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimary;
            }
            return scheme.onSurfaceVariant;
          }),
          side: const WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: Colors.transparent),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            SukoonPetalBorder(radius: 20, seedRadius: 9),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle?>(text.labelLarge),
          animationDuration: SukoonMotion.bloom,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: text.labelMedium?.copyWith(color: scheme.primary),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide.none,
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll<double>(0),
        backgroundColor: WidgetStatePropertyAll<Color>(fieldFill),
        surfaceTintColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: scheme.outlineVariant),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          SukoonPetalBorder(radius: 24, seedRadius: 10),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 18),
        ),
        textStyle: WidgetStatePropertyAll<TextStyle?>(text.bodyMedium),
        hintStyle: WidgetStatePropertyAll<TextStyle?>(
          text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
        tileColor: Colors.transparent,
        selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.55),
        selectedColor: scheme.onPrimaryContainer,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        horizontalTitleGap: 14,
        minTileHeight: 64,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceCard,
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        shape: const SukoonPetalBorder(radius: 32, seedRadius: 14),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        clipBehavior: Clip.antiAlias,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceCard,
        modalBackgroundColor: surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        modalElevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.12),
        modalBarrierColor: scheme.scrim.withValues(alpha: 0.38),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        ),
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(44, 5),
        clipBehavior: Clip.antiAlias,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: 1,
        shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        showCloseIcon: true,
        closeIconColor: scheme.onInverseSurface,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(99),
        strokeWidth: 4,
        strokeCap: StrokeCap.round,
      ),
      loadingIndicatorTheme: LoadingIndicatorThemeData(
        color: scheme.primary,
        containerColor: scheme.primaryContainer,
        containerShape: const SukoonPetalBorder(radius: 24, seedRadius: 10),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: scheme.outline, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(scheme.onPrimary),
        overlayColor: WidgetStatePropertyAll<Color>(
          scheme.primary.withValues(alpha: 0.10),
        ),
        splashRadius: 24,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.onSurfaceVariant;
        }),
        overlayColor: WidgetStatePropertyAll<Color>(
          scheme.primary.withValues(alpha: 0.10),
        ),
        splashRadius: 24,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.tertiary,
        textColor: scheme.onTertiary,
        textStyle: text.labelSmall?.copyWith(
          color: scheme.onTertiary,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        scrimColor: scheme.scrim.withValues(alpha: 0.36),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.only(
            topEnd: Radius.circular(34),
            bottomEnd: Radius.circular(34),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: surfaceCard,
        collapsedBackgroundColor: surfaceCard,
        iconColor: scheme.primary,
        collapsedIconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        shape: cardShape,
        collapsedShape: cardShape,
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        clipBehavior: Clip.antiAlias,
      ),
      toggleButtonsTheme: ToggleButtonsThemeData(
        color: scheme.onSurfaceVariant,
        selectedColor: scheme.onPrimary,
        fillColor: scheme.primary,
        borderColor: scheme.outlineVariant,
        selectedBorderColor: scheme.primary,
        borderRadius: BorderRadius.circular(20),
        borderWidth: 1,
        textStyle: text.labelLarge,
        constraints: const BoxConstraints(minHeight: 50, minWidth: 64),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: SukoonRadius.petalSmallFixed,
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.all(16),
        waitDuration: const Duration(milliseconds: 450),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.22),
        selectionHandleColor: scheme.primary,
      ),
    );
  }
}
