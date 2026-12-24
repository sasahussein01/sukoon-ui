// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

extension Color {
    /// Creates a color from a `0xRRGGBB` hex literal, e.g. `Color(hex: 0x0B6552)`.
    public init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// A complete Sukoon color scheme for one brightness.
///
/// Role names mirror Material 3 / the Flutter package so designs port 1:1
/// between platforms. `tertiary` is the golden-seed role: the small seed dot,
/// rating stars, and other warm accents read from it.
public struct SukoonPalette: Equatable, Sendable {
    public let primary: Color
    public let onPrimary: Color
    public let primaryContainer: Color
    public let onPrimaryContainer: Color
    public let secondary: Color
    public let onSecondary: Color
    public let secondaryContainer: Color
    public let onSecondaryContainer: Color
    public let tertiary: Color
    public let onTertiary: Color
    public let tertiaryContainer: Color
    public let onTertiaryContainer: Color
    public let error: Color
    public let onError: Color
    public let errorContainer: Color
    public let onErrorContainer: Color
    public let surface: Color
    public let onSurface: Color
    public let surfaceDim: Color
    public let surfaceBright: Color
    public let surfaceContainerLowest: Color
    public let surfaceContainerLow: Color
    public let surfaceContainer: Color
    public let surfaceContainerHigh: Color
    public let surfaceContainerHighest: Color
    public let onSurfaceVariant: Color
    public let outline: Color
    public let outlineVariant: Color
    public let shadow: Color
    public let scrim: Color
    public let inverseSurface: Color
    public let onInverseSurface: Color
    public let inversePrimary: Color

    public init(
        primary: Color,
        onPrimary: Color,
        primaryContainer: Color,
        onPrimaryContainer: Color,
        secondary: Color,
        onSecondary: Color,
        secondaryContainer: Color,
        onSecondaryContainer: Color,
        tertiary: Color,
        onTertiary: Color,
        tertiaryContainer: Color,
        onTertiaryContainer: Color,
        error: Color,
        onError: Color,
        errorContainer: Color,
        onErrorContainer: Color,
        surface: Color,
        onSurface: Color,
        surfaceDim: Color,
        surfaceBright: Color,
        surfaceContainerLowest: Color,
        surfaceContainerLow: Color,
        surfaceContainer: Color,
        surfaceContainerHigh: Color,
        surfaceContainerHighest: Color,
        onSurfaceVariant: Color,
        outline: Color,
        outlineVariant: Color,
        shadow: Color,
        scrim: Color,
        inverseSurface: Color,
        onInverseSurface: Color,
        inversePrimary: Color
    ) {
        self.primary = primary
        self.onPrimary = onPrimary
        self.primaryContainer = primaryContainer
        self.onPrimaryContainer = onPrimaryContainer
        self.secondary = secondary
        self.onSecondary = onSecondary
        self.secondaryContainer = secondaryContainer
        self.onSecondaryContainer = onSecondaryContainer
        self.tertiary = tertiary
        self.onTertiary = onTertiary
        self.tertiaryContainer = tertiaryContainer
        self.onTertiaryContainer = onTertiaryContainer
        self.error = error
        self.onError = onError
        self.errorContainer = errorContainer
        self.onErrorContainer = onErrorContainer
        self.surface = surface
        self.onSurface = onSurface
        self.surfaceDim = surfaceDim
        self.surfaceBright = surfaceBright
        self.surfaceContainerLowest = surfaceContainerLowest
        self.surfaceContainerLow = surfaceContainerLow
        self.surfaceContainer = surfaceContainer
        self.surfaceContainerHigh = surfaceContainerHigh
        self.surfaceContainerHighest = surfaceContainerHighest
        self.onSurfaceVariant = onSurfaceVariant
        self.outline = outline
        self.outlineVariant = outlineVariant
        self.shadow = shadow
        self.scrim = scrim
        self.inverseSurface = inverseSurface
        self.onInverseSurface = onInverseSurface
        self.inversePrimary = inversePrimary
    }

    // MARK: - Convenience aliases

    /// Page background.
    public var background: Color { surface }
    /// Raised card fill (luminous in light, lifted stone in dark).
    public var card: Color { surfaceContainerLowest }
    /// Secondary text.
    public var muted: Color { onSurfaceVariant }
    /// The golden seed dot color.
    public var seed: Color { tertiary }
    /// Hairline divider.
    public var divider: Color { outlineVariant }
}
