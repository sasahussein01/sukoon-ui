// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Spacing scale (points). Mirrors `SukoonSpacing` in the Flutter package.
public enum SukoonSpacing {
    public static let xxs: CGFloat = 4
    public static let xs: CGFloat = 8
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 20
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
    /// Standard page gutter.
    public static let page: CGFloat = 20
    /// Minimum comfortable touch target.
    public static let touch: CGFloat = 48
}

/// Corner-radius scale. The signature petal corner pairs three generous
/// corners (`lg` = 28) with one small "seed" corner (`xs` = 10) at the
/// bottom-leading edge; see ``PetalShape``.
public enum SukoonRadius {
    public static let xs: CGFloat = 10
    public static let sm: CGFloat = 14
    public static let md: CGFloat = 20
    public static let lg: CGFloat = 28
    public static let xl: CGFloat = 36
    public static let pill: CGFloat = 999
}

/// Elevation tokens. Sukoon prefers tonal layering and hairline outlines over
/// heavy shadows; these are shadow radii, kept whisper-soft.
public enum SukoonElevation {
    public static let flat: CGFloat = 0
    public static let card: CGFloat = 6
    public static let raised: CGFloat = 14
    public static let floating: CGFloat = 24
    public static let overlay: CGFloat = 36
}

/// Type scale. Uses the system font (SF Pro on Apple platforms, with automatic
/// Arabic fallback) at Sukoon's weights and tracking, so Dynamic Type and
/// Arabic shaping work out of the box. To use bundled Inter / IBM Plex Sans
/// Arabic instead, register the fonts in your app and pass their names to
/// ``font(_:family:)``.
public enum SukoonTypography {
    public enum Style: Sendable {
        case display, headline, title, subtitle, body, bodySmall, label, caption, overline

        var textStyle: Font.TextStyle {
            switch self {
            case .display: return .largeTitle
            case .headline: return .title
            case .title: return .title3
            case .subtitle: return .headline
            case .body: return .body
            case .bodySmall: return .callout
            case .label: return .subheadline
            case .caption: return .caption
            case .overline: return .caption2
            }
        }

        var weight: Font.Weight {
            switch self {
            case .display, .headline: return .bold
            case .title, .subtitle, .label, .overline: return .semibold
            case .body, .bodySmall, .caption: return .regular
            }
        }

        /// Letter tracking in points. Arabic script must not be tracked, so
        /// only the Latin overline style carries tracking; apply it to Latin
        /// labels only.
        var tracking: CGFloat { self == .overline ? 1.2 : 0 }
    }

    /// System-font Sukoon style, scaling with Dynamic Type.
    public static func font(_ style: Style) -> Font {
        .system(style.textStyle, design: .default, weight: style.weight)
    }

    /// Custom-family Sukoon style (e.g. "Inter", "IBMPlexSansArabic"),
    /// scaling with Dynamic Type relative to the style's text style.
    public static func font(_ style: Style, family: String) -> Font {
        .custom(family, size: baseSize(style), relativeTo: style.textStyle).weight(style.weight)
    }

    private static func baseSize(_ style: Style) -> CGFloat {
        switch style {
        case .display: return 34
        case .headline: return 28
        case .title: return 20
        case .subtitle: return 17
        case .body: return 17
        case .bodySmall: return 16
        case .label: return 15
        case .caption: return 13
        case .overline: return 11
        }
    }
}

public extension View {
    /// Applies a Sukoon type style (font + its tracking).
    func sukoonFont(_ style: SukoonTypography.Style) -> some View {
        font(SukoonTypography.font(style)).tracking(style.tracking)
    }
}
