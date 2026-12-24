package com.sukoon.ui.theme

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.sukoon.ui.tokens.SukoonTokens

/**
 * Sukoon UI theme for Jetpack Compose.
 *
 * Ten identities, each with a complete light and dark [ColorScheme] generated
 * from the shared `tokens.json` source of truth (see packages/sukoon-tokens).
 * Petal corners (28/28/28/10) mirror automatically in RTL, and Seed Bloom
 * motion specs are exposed via [SukoonMotion].
 */
enum class SukoonPreset(val arabicName: String) {
    Sukoon("سكون"),
    Ocean("محيط"),
    Sunset("غروب"),
    Violet("بنفسجي"),
    Rose("وردي"),
    Mono("أحادي"),
    Aurora("أورورا"),
    Pearl("لؤلؤي"),
    Midnight("منتصف الليل"),
    OnyxOlive("زيتوني ليلي"),
}

/** Spacing scale (dp) — mirrors SukoonTokens.Spacing. */
object SukoonSpacing {
    val xxs = SukoonTokens.Spacing.xxs
    val xs = SukoonTokens.Spacing.xs
    val sm = SukoonTokens.Spacing.sm
    val md = SukoonTokens.Spacing.md
    val lg = SukoonTokens.Spacing.lg
    val xl = SukoonTokens.Spacing.xl
    val xxl = SukoonTokens.Spacing.xxl
    val page = SukoonTokens.Spacing.page
    val touch = SukoonTokens.Spacing.touch
}

/** Corner radii (dp) — mirrors SukoonTokens.Radius. */
object SukoonRadius {
    val xs = SukoonTokens.Radius.xs
    val sm = SukoonTokens.Radius.sm
    val md = SukoonTokens.Radius.md
    val lg = SukoonTokens.Radius.lg
    val xl = SukoonTokens.Radius.xl
    val pill = SukoonTokens.Radius.pill
}

/**
 * Seed Bloom motion — anticipation, bloom, settle.
 * Durations come from the shared tokens; curves are Sukoon's signature.
 */
object SukoonMotion {
    const val anticipationMs = SukoonTokens.Motion.anticipationMs
    const val bloomMs = SukoonTokens.Motion.bloomMs
    const val settleMs = SukoonTokens.Motion.settleMs
    const val travelMs = SukoonTokens.Motion.travelMs
    const val quickMs = SukoonTokens.Motion.quickMs

    /** Bloom curve: gentle overshoot as the seed opens. */
    val bloomEasing = CubicBezierEasing(0.22f, 1.36f, 0.36f, 1f)

    /** Travel curve: calm acceleration for moving elements. */
    val travelEasing = CubicBezierEasing(0.65f, 0f, 0.2f, 1f)

    fun <T> bloom(): FiniteAnimationSpec<T> = tween(bloomMs, easing = bloomEasing)
    fun <T> travel(): FiniteAnimationSpec<T> = tween(travelMs, easing = travelEasing)
    fun <T> quick(): FiniteAnimationSpec<T> = tween(quickMs, easing = travelEasing)

    /** Calm elastic settle — shape settles, position does not bounce. */
    fun <T> settle(): FiniteAnimationSpec<T> = spring(
        dampingRatio = 0.72f,
        stiffness = Spring.StiffnessMediumLow,
    )

    /** Press feedback: quick, soft, no layout shift. */
    fun <T> press(): FiniteAnimationSpec<T> = spring(
        dampingRatio = 0.8f,
        stiffness = Spring.StiffnessMedium,
    )
}

/**
 * Petal shape: three generous corners and one small seed corner.
 * In RTL the small corner mirrors to the bottom-end, matching Flutter.
 */
@Composable
fun sukoonPetalShape(
    large: androidx.compose.ui.unit.Dp = SukoonTokens.Radius.petalTopStart,
    small: androidx.compose.ui.unit.Dp = SukoonTokens.Radius.petalBottomStart,
): RoundedCornerShape {
    val rtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    return if (rtl) {
        RoundedCornerShape(
            topStart = large, topEnd = large,
            bottomEnd = small, bottomStart = large,
        )
    } else {
        RoundedCornerShape(
            topStart = large, topEnd = large,
            bottomEnd = large, bottomStart = small,
        )
    }
}

/** Material shapes with Sukoon petal logic. */
@Composable
fun sukoonShapes(): Shapes = Shapes(
    extraSmall = RoundedCornerShape(SukoonRadius.xs),
    small = RoundedCornerShape(SukoonRadius.sm),
    medium = sukoonPetalShape(20.dp, 8.dp),
    large = sukoonPetalShape(),
    extraLarge = sukoonPetalShape(36.dp, 14.dp),
)

/** Calm typography: tight display, readable body, tabular-friendly numerals. */
fun sukoonTypography(fontFamily: FontFamily = FontFamily.Default): Typography {
    fun style(size: Int, weight: FontWeight, line: Int, tracking: Double = 0.0) = TextStyle(
        fontFamily = fontFamily,
        fontSize = size.sp,
        fontWeight = weight,
        lineHeight = line.sp,
        letterSpacing = tracking.sp,
    )
    return Typography(
        displayLarge = style(44, FontWeight.Bold, 52, -0.5),
        displayMedium = style(36, FontWeight.Bold, 44, -0.4),
        headlineLarge = style(30, FontWeight.Bold, 38, -0.3),
        headlineMedium = style(26, FontWeight.SemiBold, 34, -0.2),
        titleLarge = style(21, FontWeight.SemiBold, 28),
        titleMedium = style(17, FontWeight.SemiBold, 24),
        titleSmall = style(15, FontWeight.SemiBold, 21),
        bodyLarge = style(16, FontWeight.Normal, 24),
        bodyMedium = style(14, FontWeight.Normal, 21),
        bodySmall = style(12, FontWeight.Normal, 17),
        labelLarge = style(14, FontWeight.SemiBold, 19),
        labelMedium = style(12, FontWeight.SemiBold, 16),
        labelSmall = style(11, FontWeight.Medium, 15),
    )
}

val LocalSukoonPreset = staticCompositionLocalOf { SukoonPreset.Sukoon }
val LocalSukoonDark = staticCompositionLocalOf { false }

/**
 * Sukoon theme entry point.
 *
 * ```
 * SukoonTheme(preset = SukoonPreset.OnyxOlive, darkTheme = true) {
 *     SukoonButton(text = "ابدأ", onClick = { })
 * }
 * ```
 */
@Composable
fun SukoonTheme(
    preset: SukoonPreset = SukoonPreset.Sukoon,
    darkTheme: Boolean = isSystemInDarkTheme(),
    fontFamily: FontFamily = FontFamily.Default,
    content: @Composable () -> Unit,
) {
    CompositionLocalProvider(
        LocalSukoonPreset provides preset,
        LocalSukoonDark provides darkTheme,
    ) {
        MaterialTheme(
            colorScheme = sukoonColorScheme(preset, darkTheme),
            shapes = sukoonShapes(),
            typography = sukoonTypography(fontFamily),
            content = content,
        )
    }
}

/** Complete light/dark scheme for a preset, from generated tokens. */
fun sukoonColorScheme(preset: SukoonPreset, darkTheme: Boolean): ColorScheme =
    when (preset) {
        SukoonPreset.Sukoon -> if (darkTheme) SukoonDarkScheme() else SukoonLightScheme()
        SukoonPreset.Ocean -> if (darkTheme) OceanDarkScheme() else OceanLightScheme()
        SukoonPreset.Sunset -> if (darkTheme) SunsetDarkScheme() else SunsetLightScheme()
        SukoonPreset.Violet -> if (darkTheme) VioletDarkScheme() else VioletLightScheme()
        SukoonPreset.Rose -> if (darkTheme) RoseDarkScheme() else RoseLightScheme()
        SukoonPreset.Mono -> if (darkTheme) MonoDarkScheme() else MonoLightScheme()
        SukoonPreset.Aurora -> if (darkTheme) AuroraDarkScheme() else AuroraLightScheme()
        SukoonPreset.Pearl -> if (darkTheme) PearlDarkScheme() else PearlLightScheme()
        SukoonPreset.Midnight -> if (darkTheme) MidnightDarkScheme() else MidnightLightScheme()
        SukoonPreset.OnyxOlive -> if (darkTheme) OnyxOliveDarkScheme() else OnyxOliveLightScheme()
    }

private fun SukoonLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.SukoonLight.primary,
    onPrimary = SukoonTokens.SukoonLight.onPrimary,
    primaryContainer = SukoonTokens.SukoonLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.SukoonLight.onPrimaryContainer,
    secondary = SukoonTokens.SukoonLight.secondary,
    onSecondary = SukoonTokens.SukoonLight.onSecondary,
    secondaryContainer = SukoonTokens.SukoonLight.secondaryContainer,
    tertiary = SukoonTokens.SukoonLight.tertiary,
    onTertiary = SukoonTokens.SukoonLight.onTertiary,
    tertiaryContainer = SukoonTokens.SukoonLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.SukoonLight.onTertiaryContainer,
    error = SukoonTokens.SukoonLight.error,
    onError = SukoonTokens.SukoonLight.onError,
    errorContainer = SukoonTokens.SukoonLight.errorContainer,
    surface = SukoonTokens.SukoonLight.surface,
    onSurface = SukoonTokens.SukoonLight.onSurface,
    surfaceContainerLow = SukoonTokens.SukoonLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.SukoonLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.SukoonLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.SukoonLight.onSurfaceVariant,
    outline = SukoonTokens.SukoonLight.outline,
    outlineVariant = SukoonTokens.SukoonLight.outlineVariant,
    inverseSurface = SukoonTokens.SukoonLight.inverseSurface,
    onInverseSurface = SukoonTokens.SukoonLight.onInverseSurface,
    inversePrimary = SukoonTokens.SukoonLight.inversePrimary,
)

private fun SukoonDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.SukoonDark.primary,
    onPrimary = SukoonTokens.SukoonDark.onPrimary,
    primaryContainer = SukoonTokens.SukoonDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.SukoonDark.onPrimaryContainer,
    secondary = SukoonTokens.SukoonDark.secondary,
    onSecondary = SukoonTokens.SukoonDark.onSecondary,
    secondaryContainer = SukoonTokens.SukoonDark.secondaryContainer,
    tertiary = SukoonTokens.SukoonDark.tertiary,
    onTertiary = SukoonTokens.SukoonDark.onTertiary,
    tertiaryContainer = SukoonTokens.SukoonDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.SukoonDark.onTertiaryContainer,
    error = SukoonTokens.SukoonDark.error,
    onError = SukoonTokens.SukoonDark.onError,
    errorContainer = SukoonTokens.SukoonDark.errorContainer,
    surface = SukoonTokens.SukoonDark.surface,
    onSurface = SukoonTokens.SukoonDark.onSurface,
    surfaceContainerLow = SukoonTokens.SukoonDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.SukoonDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.SukoonDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.SukoonDark.onSurfaceVariant,
    outline = SukoonTokens.SukoonDark.outline,
    outlineVariant = SukoonTokens.SukoonDark.outlineVariant,
    inverseSurface = SukoonTokens.SukoonDark.inverseSurface,
    onInverseSurface = SukoonTokens.SukoonDark.onInverseSurface,
    inversePrimary = SukoonTokens.SukoonDark.inversePrimary,
)

private fun OceanLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.OceanLight.primary,
    onPrimary = SukoonTokens.OceanLight.onPrimary,
    primaryContainer = SukoonTokens.OceanLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.OceanLight.onPrimaryContainer,
    secondary = SukoonTokens.OceanLight.secondary,
    onSecondary = SukoonTokens.OceanLight.onSecondary,
    secondaryContainer = SukoonTokens.OceanLight.secondaryContainer,
    tertiary = SukoonTokens.OceanLight.tertiary,
    onTertiary = SukoonTokens.OceanLight.onTertiary,
    tertiaryContainer = SukoonTokens.OceanLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.OceanLight.onTertiaryContainer,
    error = SukoonTokens.OceanLight.error,
    onError = SukoonTokens.OceanLight.onError,
    errorContainer = SukoonTokens.OceanLight.errorContainer,
    surface = SukoonTokens.OceanLight.surface,
    onSurface = SukoonTokens.OceanLight.onSurface,
    surfaceContainerLow = SukoonTokens.OceanLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.OceanLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.OceanLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.OceanLight.onSurfaceVariant,
    outline = SukoonTokens.OceanLight.outline,
    outlineVariant = SukoonTokens.OceanLight.outlineVariant,
    inverseSurface = SukoonTokens.OceanLight.inverseSurface,
    onInverseSurface = SukoonTokens.OceanLight.onInverseSurface,
    inversePrimary = SukoonTokens.OceanLight.inversePrimary,
)

private fun OceanDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.OceanDark.primary,
    onPrimary = SukoonTokens.OceanDark.onPrimary,
    primaryContainer = SukoonTokens.OceanDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.OceanDark.onPrimaryContainer,
    secondary = SukoonTokens.OceanDark.secondary,
    onSecondary = SukoonTokens.OceanDark.onSecondary,
    secondaryContainer = SukoonTokens.OceanDark.secondaryContainer,
    tertiary = SukoonTokens.OceanDark.tertiary,
    onTertiary = SukoonTokens.OceanDark.onTertiary,
    tertiaryContainer = SukoonTokens.OceanDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.OceanDark.onTertiaryContainer,
    error = SukoonTokens.OceanDark.error,
    onError = SukoonTokens.OceanDark.onError,
    errorContainer = SukoonTokens.OceanDark.errorContainer,
    surface = SukoonTokens.OceanDark.surface,
    onSurface = SukoonTokens.OceanDark.onSurface,
    surfaceContainerLow = SukoonTokens.OceanDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.OceanDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.OceanDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.OceanDark.onSurfaceVariant,
    outline = SukoonTokens.OceanDark.outline,
    outlineVariant = SukoonTokens.OceanDark.outlineVariant,
    inverseSurface = SukoonTokens.OceanDark.inverseSurface,
    onInverseSurface = SukoonTokens.OceanDark.onInverseSurface,
    inversePrimary = SukoonTokens.OceanDark.inversePrimary,
)

private fun SunsetLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.SunsetLight.primary,
    onPrimary = SukoonTokens.SunsetLight.onPrimary,
    primaryContainer = SukoonTokens.SunsetLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.SunsetLight.onPrimaryContainer,
    secondary = SukoonTokens.SunsetLight.secondary,
    onSecondary = SukoonTokens.SunsetLight.onSecondary,
    secondaryContainer = SukoonTokens.SunsetLight.secondaryContainer,
    tertiary = SukoonTokens.SunsetLight.tertiary,
    onTertiary = SukoonTokens.SunsetLight.onTertiary,
    tertiaryContainer = SukoonTokens.SunsetLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.SunsetLight.onTertiaryContainer,
    error = SukoonTokens.SunsetLight.error,
    onError = SukoonTokens.SunsetLight.onError,
    errorContainer = SukoonTokens.SunsetLight.errorContainer,
    surface = SukoonTokens.SunsetLight.surface,
    onSurface = SukoonTokens.SunsetLight.onSurface,
    surfaceContainerLow = SukoonTokens.SunsetLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.SunsetLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.SunsetLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.SunsetLight.onSurfaceVariant,
    outline = SukoonTokens.SunsetLight.outline,
    outlineVariant = SukoonTokens.SunsetLight.outlineVariant,
    inverseSurface = SukoonTokens.SunsetLight.inverseSurface,
    onInverseSurface = SukoonTokens.SunsetLight.onInverseSurface,
    inversePrimary = SukoonTokens.SunsetLight.inversePrimary,
)

private fun SunsetDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.SunsetDark.primary,
    onPrimary = SukoonTokens.SunsetDark.onPrimary,
    primaryContainer = SukoonTokens.SunsetDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.SunsetDark.onPrimaryContainer,
    secondary = SukoonTokens.SunsetDark.secondary,
    onSecondary = SukoonTokens.SunsetDark.onSecondary,
    secondaryContainer = SukoonTokens.SunsetDark.secondaryContainer,
    tertiary = SukoonTokens.SunsetDark.tertiary,
    onTertiary = SukoonTokens.SunsetDark.onTertiary,
    tertiaryContainer = SukoonTokens.SunsetDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.SunsetDark.onTertiaryContainer,
    error = SukoonTokens.SunsetDark.error,
    onError = SukoonTokens.SunsetDark.onError,
    errorContainer = SukoonTokens.SunsetDark.errorContainer,
    surface = SukoonTokens.SunsetDark.surface,
    onSurface = SukoonTokens.SunsetDark.onSurface,
    surfaceContainerLow = SukoonTokens.SunsetDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.SunsetDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.SunsetDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.SunsetDark.onSurfaceVariant,
    outline = SukoonTokens.SunsetDark.outline,
    outlineVariant = SukoonTokens.SunsetDark.outlineVariant,
    inverseSurface = SukoonTokens.SunsetDark.inverseSurface,
    onInverseSurface = SukoonTokens.SunsetDark.onInverseSurface,
    inversePrimary = SukoonTokens.SunsetDark.inversePrimary,
)

private fun VioletLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.VioletLight.primary,
    onPrimary = SukoonTokens.VioletLight.onPrimary,
    primaryContainer = SukoonTokens.VioletLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.VioletLight.onPrimaryContainer,
    secondary = SukoonTokens.VioletLight.secondary,
    onSecondary = SukoonTokens.VioletLight.onSecondary,
    secondaryContainer = SukoonTokens.VioletLight.secondaryContainer,
    tertiary = SukoonTokens.VioletLight.tertiary,
    onTertiary = SukoonTokens.VioletLight.onTertiary,
    tertiaryContainer = SukoonTokens.VioletLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.VioletLight.onTertiaryContainer,
    error = SukoonTokens.VioletLight.error,
    onError = SukoonTokens.VioletLight.onError,
    errorContainer = SukoonTokens.VioletLight.errorContainer,
    surface = SukoonTokens.VioletLight.surface,
    onSurface = SukoonTokens.VioletLight.onSurface,
    surfaceContainerLow = SukoonTokens.VioletLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.VioletLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.VioletLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.VioletLight.onSurfaceVariant,
    outline = SukoonTokens.VioletLight.outline,
    outlineVariant = SukoonTokens.VioletLight.outlineVariant,
    inverseSurface = SukoonTokens.VioletLight.inverseSurface,
    onInverseSurface = SukoonTokens.VioletLight.onInverseSurface,
    inversePrimary = SukoonTokens.VioletLight.inversePrimary,
)

private fun VioletDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.VioletDark.primary,
    onPrimary = SukoonTokens.VioletDark.onPrimary,
    primaryContainer = SukoonTokens.VioletDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.VioletDark.onPrimaryContainer,
    secondary = SukoonTokens.VioletDark.secondary,
    onSecondary = SukoonTokens.VioletDark.onSecondary,
    secondaryContainer = SukoonTokens.VioletDark.secondaryContainer,
    tertiary = SukoonTokens.VioletDark.tertiary,
    onTertiary = SukoonTokens.VioletDark.onTertiary,
    tertiaryContainer = SukoonTokens.VioletDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.VioletDark.onTertiaryContainer,
    error = SukoonTokens.VioletDark.error,
    onError = SukoonTokens.VioletDark.onError,
    errorContainer = SukoonTokens.VioletDark.errorContainer,
    surface = SukoonTokens.VioletDark.surface,
    onSurface = SukoonTokens.VioletDark.onSurface,
    surfaceContainerLow = SukoonTokens.VioletDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.VioletDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.VioletDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.VioletDark.onSurfaceVariant,
    outline = SukoonTokens.VioletDark.outline,
    outlineVariant = SukoonTokens.VioletDark.outlineVariant,
    inverseSurface = SukoonTokens.VioletDark.inverseSurface,
    onInverseSurface = SukoonTokens.VioletDark.onInverseSurface,
    inversePrimary = SukoonTokens.VioletDark.inversePrimary,
)

private fun RoseLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.RoseLight.primary,
    onPrimary = SukoonTokens.RoseLight.onPrimary,
    primaryContainer = SukoonTokens.RoseLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.RoseLight.onPrimaryContainer,
    secondary = SukoonTokens.RoseLight.secondary,
    onSecondary = SukoonTokens.RoseLight.onSecondary,
    secondaryContainer = SukoonTokens.RoseLight.secondaryContainer,
    tertiary = SukoonTokens.RoseLight.tertiary,
    onTertiary = SukoonTokens.RoseLight.onTertiary,
    tertiaryContainer = SukoonTokens.RoseLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.RoseLight.onTertiaryContainer,
    error = SukoonTokens.RoseLight.error,
    onError = SukoonTokens.RoseLight.onError,
    errorContainer = SukoonTokens.RoseLight.errorContainer,
    surface = SukoonTokens.RoseLight.surface,
    onSurface = SukoonTokens.RoseLight.onSurface,
    surfaceContainerLow = SukoonTokens.RoseLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.RoseLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.RoseLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.RoseLight.onSurfaceVariant,
    outline = SukoonTokens.RoseLight.outline,
    outlineVariant = SukoonTokens.RoseLight.outlineVariant,
    inverseSurface = SukoonTokens.RoseLight.inverseSurface,
    onInverseSurface = SukoonTokens.RoseLight.onInverseSurface,
    inversePrimary = SukoonTokens.RoseLight.inversePrimary,
)

private fun RoseDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.RoseDark.primary,
    onPrimary = SukoonTokens.RoseDark.onPrimary,
    primaryContainer = SukoonTokens.RoseDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.RoseDark.onPrimaryContainer,
    secondary = SukoonTokens.RoseDark.secondary,
    onSecondary = SukoonTokens.RoseDark.onSecondary,
    secondaryContainer = SukoonTokens.RoseDark.secondaryContainer,
    tertiary = SukoonTokens.RoseDark.tertiary,
    onTertiary = SukoonTokens.RoseDark.onTertiary,
    tertiaryContainer = SukoonTokens.RoseDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.RoseDark.onTertiaryContainer,
    error = SukoonTokens.RoseDark.error,
    onError = SukoonTokens.RoseDark.onError,
    errorContainer = SukoonTokens.RoseDark.errorContainer,
    surface = SukoonTokens.RoseDark.surface,
    onSurface = SukoonTokens.RoseDark.onSurface,
    surfaceContainerLow = SukoonTokens.RoseDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.RoseDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.RoseDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.RoseDark.onSurfaceVariant,
    outline = SukoonTokens.RoseDark.outline,
    outlineVariant = SukoonTokens.RoseDark.outlineVariant,
    inverseSurface = SukoonTokens.RoseDark.inverseSurface,
    onInverseSurface = SukoonTokens.RoseDark.onInverseSurface,
    inversePrimary = SukoonTokens.RoseDark.inversePrimary,
)

private fun MonoLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.MonoLight.primary,
    onPrimary = SukoonTokens.MonoLight.onPrimary,
    primaryContainer = SukoonTokens.MonoLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.MonoLight.onPrimaryContainer,
    secondary = SukoonTokens.MonoLight.secondary,
    onSecondary = SukoonTokens.MonoLight.onSecondary,
    secondaryContainer = SukoonTokens.MonoLight.secondaryContainer,
    tertiary = SukoonTokens.MonoLight.tertiary,
    onTertiary = SukoonTokens.MonoLight.onTertiary,
    tertiaryContainer = SukoonTokens.MonoLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.MonoLight.onTertiaryContainer,
    error = SukoonTokens.MonoLight.error,
    onError = SukoonTokens.MonoLight.onError,
    errorContainer = SukoonTokens.MonoLight.errorContainer,
    surface = SukoonTokens.MonoLight.surface,
    onSurface = SukoonTokens.MonoLight.onSurface,
    surfaceContainerLow = SukoonTokens.MonoLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.MonoLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.MonoLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.MonoLight.onSurfaceVariant,
    outline = SukoonTokens.MonoLight.outline,
    outlineVariant = SukoonTokens.MonoLight.outlineVariant,
    inverseSurface = SukoonTokens.MonoLight.inverseSurface,
    onInverseSurface = SukoonTokens.MonoLight.onInverseSurface,
    inversePrimary = SukoonTokens.MonoLight.inversePrimary,
)

private fun MonoDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.MonoDark.primary,
    onPrimary = SukoonTokens.MonoDark.onPrimary,
    primaryContainer = SukoonTokens.MonoDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.MonoDark.onPrimaryContainer,
    secondary = SukoonTokens.MonoDark.secondary,
    onSecondary = SukoonTokens.MonoDark.onSecondary,
    secondaryContainer = SukoonTokens.MonoDark.secondaryContainer,
    tertiary = SukoonTokens.MonoDark.tertiary,
    onTertiary = SukoonTokens.MonoDark.onTertiary,
    tertiaryContainer = SukoonTokens.MonoDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.MonoDark.onTertiaryContainer,
    error = SukoonTokens.MonoDark.error,
    onError = SukoonTokens.MonoDark.onError,
    errorContainer = SukoonTokens.MonoDark.errorContainer,
    surface = SukoonTokens.MonoDark.surface,
    onSurface = SukoonTokens.MonoDark.onSurface,
    surfaceContainerLow = SukoonTokens.MonoDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.MonoDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.MonoDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.MonoDark.onSurfaceVariant,
    outline = SukoonTokens.MonoDark.outline,
    outlineVariant = SukoonTokens.MonoDark.outlineVariant,
    inverseSurface = SukoonTokens.MonoDark.inverseSurface,
    onInverseSurface = SukoonTokens.MonoDark.onInverseSurface,
    inversePrimary = SukoonTokens.MonoDark.inversePrimary,
)

private fun AuroraLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.AuroraLight.primary,
    onPrimary = SukoonTokens.AuroraLight.onPrimary,
    primaryContainer = SukoonTokens.AuroraLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.AuroraLight.onPrimaryContainer,
    secondary = SukoonTokens.AuroraLight.secondary,
    onSecondary = SukoonTokens.AuroraLight.onSecondary,
    secondaryContainer = SukoonTokens.AuroraLight.secondaryContainer,
    tertiary = SukoonTokens.AuroraLight.tertiary,
    onTertiary = SukoonTokens.AuroraLight.onTertiary,
    tertiaryContainer = SukoonTokens.AuroraLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.AuroraLight.onTertiaryContainer,
    error = SukoonTokens.AuroraLight.error,
    onError = SukoonTokens.AuroraLight.onError,
    errorContainer = SukoonTokens.AuroraLight.errorContainer,
    surface = SukoonTokens.AuroraLight.surface,
    onSurface = SukoonTokens.AuroraLight.onSurface,
    surfaceContainerLow = SukoonTokens.AuroraLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.AuroraLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.AuroraLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.AuroraLight.onSurfaceVariant,
    outline = SukoonTokens.AuroraLight.outline,
    outlineVariant = SukoonTokens.AuroraLight.outlineVariant,
    inverseSurface = SukoonTokens.AuroraLight.inverseSurface,
    onInverseSurface = SukoonTokens.AuroraLight.onInverseSurface,
    inversePrimary = SukoonTokens.AuroraLight.inversePrimary,
)

private fun AuroraDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.AuroraDark.primary,
    onPrimary = SukoonTokens.AuroraDark.onPrimary,
    primaryContainer = SukoonTokens.AuroraDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.AuroraDark.onPrimaryContainer,
    secondary = SukoonTokens.AuroraDark.secondary,
    onSecondary = SukoonTokens.AuroraDark.onSecondary,
    secondaryContainer = SukoonTokens.AuroraDark.secondaryContainer,
    tertiary = SukoonTokens.AuroraDark.tertiary,
    onTertiary = SukoonTokens.AuroraDark.onTertiary,
    tertiaryContainer = SukoonTokens.AuroraDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.AuroraDark.onTertiaryContainer,
    error = SukoonTokens.AuroraDark.error,
    onError = SukoonTokens.AuroraDark.onError,
    errorContainer = SukoonTokens.AuroraDark.errorContainer,
    surface = SukoonTokens.AuroraDark.surface,
    onSurface = SukoonTokens.AuroraDark.onSurface,
    surfaceContainerLow = SukoonTokens.AuroraDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.AuroraDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.AuroraDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.AuroraDark.onSurfaceVariant,
    outline = SukoonTokens.AuroraDark.outline,
    outlineVariant = SukoonTokens.AuroraDark.outlineVariant,
    inverseSurface = SukoonTokens.AuroraDark.inverseSurface,
    onInverseSurface = SukoonTokens.AuroraDark.onInverseSurface,
    inversePrimary = SukoonTokens.AuroraDark.inversePrimary,
)

private fun PearlLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.PearlLight.primary,
    onPrimary = SukoonTokens.PearlLight.onPrimary,
    primaryContainer = SukoonTokens.PearlLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.PearlLight.onPrimaryContainer,
    secondary = SukoonTokens.PearlLight.secondary,
    onSecondary = SukoonTokens.PearlLight.onSecondary,
    secondaryContainer = SukoonTokens.PearlLight.secondaryContainer,
    tertiary = SukoonTokens.PearlLight.tertiary,
    onTertiary = SukoonTokens.PearlLight.onTertiary,
    tertiaryContainer = SukoonTokens.PearlLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.PearlLight.onTertiaryContainer,
    error = SukoonTokens.PearlLight.error,
    onError = SukoonTokens.PearlLight.onError,
    errorContainer = SukoonTokens.PearlLight.errorContainer,
    surface = SukoonTokens.PearlLight.surface,
    onSurface = SukoonTokens.PearlLight.onSurface,
    surfaceContainerLow = SukoonTokens.PearlLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.PearlLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.PearlLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.PearlLight.onSurfaceVariant,
    outline = SukoonTokens.PearlLight.outline,
    outlineVariant = SukoonTokens.PearlLight.outlineVariant,
    inverseSurface = SukoonTokens.PearlLight.inverseSurface,
    onInverseSurface = SukoonTokens.PearlLight.onInverseSurface,
    inversePrimary = SukoonTokens.PearlLight.inversePrimary,
)

private fun PearlDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.PearlDark.primary,
    onPrimary = SukoonTokens.PearlDark.onPrimary,
    primaryContainer = SukoonTokens.PearlDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.PearlDark.onPrimaryContainer,
    secondary = SukoonTokens.PearlDark.secondary,
    onSecondary = SukoonTokens.PearlDark.onSecondary,
    secondaryContainer = SukoonTokens.PearlDark.secondaryContainer,
    tertiary = SukoonTokens.PearlDark.tertiary,
    onTertiary = SukoonTokens.PearlDark.onTertiary,
    tertiaryContainer = SukoonTokens.PearlDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.PearlDark.onTertiaryContainer,
    error = SukoonTokens.PearlDark.error,
    onError = SukoonTokens.PearlDark.onError,
    errorContainer = SukoonTokens.PearlDark.errorContainer,
    surface = SukoonTokens.PearlDark.surface,
    onSurface = SukoonTokens.PearlDark.onSurface,
    surfaceContainerLow = SukoonTokens.PearlDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.PearlDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.PearlDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.PearlDark.onSurfaceVariant,
    outline = SukoonTokens.PearlDark.outline,
    outlineVariant = SukoonTokens.PearlDark.outlineVariant,
    inverseSurface = SukoonTokens.PearlDark.inverseSurface,
    onInverseSurface = SukoonTokens.PearlDark.onInverseSurface,
    inversePrimary = SukoonTokens.PearlDark.inversePrimary,
)

private fun MidnightLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.MidnightLight.primary,
    onPrimary = SukoonTokens.MidnightLight.onPrimary,
    primaryContainer = SukoonTokens.MidnightLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.MidnightLight.onPrimaryContainer,
    secondary = SukoonTokens.MidnightLight.secondary,
    onSecondary = SukoonTokens.MidnightLight.onSecondary,
    secondaryContainer = SukoonTokens.MidnightLight.secondaryContainer,
    tertiary = SukoonTokens.MidnightLight.tertiary,
    onTertiary = SukoonTokens.MidnightLight.onTertiary,
    tertiaryContainer = SukoonTokens.MidnightLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.MidnightLight.onTertiaryContainer,
    error = SukoonTokens.MidnightLight.error,
    onError = SukoonTokens.MidnightLight.onError,
    errorContainer = SukoonTokens.MidnightLight.errorContainer,
    surface = SukoonTokens.MidnightLight.surface,
    onSurface = SukoonTokens.MidnightLight.onSurface,
    surfaceContainerLow = SukoonTokens.MidnightLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.MidnightLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.MidnightLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.MidnightLight.onSurfaceVariant,
    outline = SukoonTokens.MidnightLight.outline,
    outlineVariant = SukoonTokens.MidnightLight.outlineVariant,
    inverseSurface = SukoonTokens.MidnightLight.inverseSurface,
    onInverseSurface = SukoonTokens.MidnightLight.onInverseSurface,
    inversePrimary = SukoonTokens.MidnightLight.inversePrimary,
)

private fun MidnightDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.MidnightDark.primary,
    onPrimary = SukoonTokens.MidnightDark.onPrimary,
    primaryContainer = SukoonTokens.MidnightDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.MidnightDark.onPrimaryContainer,
    secondary = SukoonTokens.MidnightDark.secondary,
    onSecondary = SukoonTokens.MidnightDark.onSecondary,
    secondaryContainer = SukoonTokens.MidnightDark.secondaryContainer,
    tertiary = SukoonTokens.MidnightDark.tertiary,
    onTertiary = SukoonTokens.MidnightDark.onTertiary,
    tertiaryContainer = SukoonTokens.MidnightDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.MidnightDark.onTertiaryContainer,
    error = SukoonTokens.MidnightDark.error,
    onError = SukoonTokens.MidnightDark.onError,
    errorContainer = SukoonTokens.MidnightDark.errorContainer,
    surface = SukoonTokens.MidnightDark.surface,
    onSurface = SukoonTokens.MidnightDark.onSurface,
    surfaceContainerLow = SukoonTokens.MidnightDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.MidnightDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.MidnightDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.MidnightDark.onSurfaceVariant,
    outline = SukoonTokens.MidnightDark.outline,
    outlineVariant = SukoonTokens.MidnightDark.outlineVariant,
    inverseSurface = SukoonTokens.MidnightDark.inverseSurface,
    onInverseSurface = SukoonTokens.MidnightDark.onInverseSurface,
    inversePrimary = SukoonTokens.MidnightDark.inversePrimary,
)

private fun OnyxOliveLightScheme(): ColorScheme = lightColorScheme(
    primary = SukoonTokens.OnyxOliveLight.primary,
    onPrimary = SukoonTokens.OnyxOliveLight.onPrimary,
    primaryContainer = SukoonTokens.OnyxOliveLight.primaryContainer,
    onPrimaryContainer = SukoonTokens.OnyxOliveLight.onPrimaryContainer,
    secondary = SukoonTokens.OnyxOliveLight.secondary,
    onSecondary = SukoonTokens.OnyxOliveLight.onSecondary,
    secondaryContainer = SukoonTokens.OnyxOliveLight.secondaryContainer,
    tertiary = SukoonTokens.OnyxOliveLight.tertiary,
    onTertiary = SukoonTokens.OnyxOliveLight.onTertiary,
    tertiaryContainer = SukoonTokens.OnyxOliveLight.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.OnyxOliveLight.onTertiaryContainer,
    error = SukoonTokens.OnyxOliveLight.error,
    onError = SukoonTokens.OnyxOliveLight.onError,
    errorContainer = SukoonTokens.OnyxOliveLight.errorContainer,
    surface = SukoonTokens.OnyxOliveLight.surface,
    onSurface = SukoonTokens.OnyxOliveLight.onSurface,
    surfaceContainerLow = SukoonTokens.OnyxOliveLight.surfaceContainerLow,
    surfaceContainer = SukoonTokens.OnyxOliveLight.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.OnyxOliveLight.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.OnyxOliveLight.onSurfaceVariant,
    outline = SukoonTokens.OnyxOliveLight.outline,
    outlineVariant = SukoonTokens.OnyxOliveLight.outlineVariant,
    inverseSurface = SukoonTokens.OnyxOliveLight.inverseSurface,
    onInverseSurface = SukoonTokens.OnyxOliveLight.onInverseSurface,
    inversePrimary = SukoonTokens.OnyxOliveLight.inversePrimary,
)

private fun OnyxOliveDarkScheme(): ColorScheme = darkColorScheme(
    primary = SukoonTokens.OnyxOliveDark.primary,
    onPrimary = SukoonTokens.OnyxOliveDark.onPrimary,
    primaryContainer = SukoonTokens.OnyxOliveDark.primaryContainer,
    onPrimaryContainer = SukoonTokens.OnyxOliveDark.onPrimaryContainer,
    secondary = SukoonTokens.OnyxOliveDark.secondary,
    onSecondary = SukoonTokens.OnyxOliveDark.onSecondary,
    secondaryContainer = SukoonTokens.OnyxOliveDark.secondaryContainer,
    tertiary = SukoonTokens.OnyxOliveDark.tertiary,
    onTertiary = SukoonTokens.OnyxOliveDark.onTertiary,
    tertiaryContainer = SukoonTokens.OnyxOliveDark.tertiaryContainer,
    onTertiaryContainer = SukoonTokens.OnyxOliveDark.onTertiaryContainer,
    error = SukoonTokens.OnyxOliveDark.error,
    onError = SukoonTokens.OnyxOliveDark.onError,
    errorContainer = SukoonTokens.OnyxOliveDark.errorContainer,
    surface = SukoonTokens.OnyxOliveDark.surface,
    onSurface = SukoonTokens.OnyxOliveDark.onSurface,
    surfaceContainerLow = SukoonTokens.OnyxOliveDark.surfaceContainerLow,
    surfaceContainer = SukoonTokens.OnyxOliveDark.surfaceContainer,
    surfaceContainerHigh = SukoonTokens.OnyxOliveDark.surfaceContainerHigh,
    onSurfaceVariant = SukoonTokens.OnyxOliveDark.onSurfaceVariant,
    outline = SukoonTokens.OnyxOliveDark.outline,
    outlineVariant = SukoonTokens.OnyxOliveDark.outlineVariant,
    inverseSurface = SukoonTokens.OnyxOliveDark.inverseSurface,
    onInverseSurface = SukoonTokens.OnyxOliveDark.onInverseSurface,
    inversePrimary = SukoonTokens.OnyxOliveDark.inversePrimary,
)

