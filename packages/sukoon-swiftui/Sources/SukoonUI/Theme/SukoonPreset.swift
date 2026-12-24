// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Built-in Sukoon color presets. Switch the whole app identity in one line:
///
/// ```swift
/// ContentView().sukoonTheme(.sunset)
/// ```
///
/// Every preset ships a complete light + dark ``SukoonPalette``. The flagship
/// ``sukoon`` and ``onyxOlive`` schemes are hand-tuned and identical to the
/// Flutter package; the other eight are derived from their seed/accent pair
/// with the same recipe the Flutter `fromSeed` builder uses (calm warm-tinted
/// surfaces, accent in the tertiary / golden-seed role).
public enum SukoonPreset: String, CaseIterable, Identifiable, Sendable {
    /// Flagship: jewel sage-teal, luminous mint, golden seed, warm ivory.
    case sukoon
    /// Deep blue-teal ocean with a warm sand accent.
    case ocean
    /// Warm coral and amber, like golden hour.
    case sunset
    /// Royal violet with a soft gold accent.
    case violet
    /// Calm rose with a sage accent.
    case rose
    /// Graphite mono — near-neutral, for ultra-minimal apps.
    case mono
    /// Iridescent teal shifting into violet, like polar light on water.
    case aurora
    /// Luminous warm neutral with a champagne-gold accent.
    case pearl
    /// Deep navy night sky with a molten-gold accent.
    case midnight
    /// Premium dark-fintech olive: near-black olive surfaces, luminous
    /// mint-teal primary, warm gold accent. Hand-tuned both ways.
    case onyxOlive

    public var id: String { rawValue }

    /// English display name.
    public var label: String {
        switch self {
        case .sukoon: return "Sukoon"
        case .ocean: return "Ocean"
        case .sunset: return "Sunset"
        case .violet: return "Violet"
        case .rose: return "Rose"
        case .mono: return "Mono"
        case .aurora: return "Aurora"
        case .pearl: return "Pearl"
        case .midnight: return "Midnight"
        case .onyxOlive: return "Onyx Olive"
        }
    }

    /// Arabic display name.
    public var arabicLabel: String {
        switch self {
        case .sukoon: return "سكون"
        case .ocean: return "محيط"
        case .sunset: return "غروب"
        case .violet: return "بنفسجي"
        case .rose: return "وردي"
        case .mono: return "أحادي"
        case .aurora: return "أورورا"
        case .pearl: return "لؤلؤي"
        case .midnight: return "منتصف الليل"
        case .onyxOlive: return "زيتوني ليلي"
        }
    }

    /// Primary seed color of the preset.
    public var seed: Color {
        switch self {
        case .sukoon: return Color(hex: 0x0B6552)
        case .ocean: return Color(hex: 0x0A6484)
        case .sunset: return Color(hex: 0xC8562B)
        case .violet: return Color(hex: 0x6842B4)
        case .rose: return Color(hex: 0xB8365F)
        case .mono: return Color(hex: 0x363E47)
        case .aurora: return Color(hex: 0x0E7C86)
        case .pearl: return Color(hex: 0x8A7B5C)
        case .midnight: return Color(hex: 0x1B3A6B)
        case .onyxOlive: return Color(hex: 0x7FE3C0)
        }
    }

    /// Accent (golden-seed dot / tertiary) color of the preset.
    public var accent: Color {
        switch self {
        case .sukoon: return Color(hex: 0xC98A2E)
        case .ocean: return Color(hex: 0xE3A653)
        case .sunset: return Color(hex: 0xECB84E)
        case .violet: return Color(hex: 0xDFA845)
        case .rose: return Color(hex: 0x7FA98C)
        case .mono: return Color(hex: 0xC98A2E)
        case .aurora: return Color(hex: 0x7C5CD6)
        case .pearl: return Color(hex: 0xC9A86A)
        case .midnight: return Color(hex: 0xD9A441)
        case .onyxOlive: return Color(hex: 0xD9B36A)
        }
    }

    /// The full palette for this preset at the given color scheme.
    public func palette(for colorScheme: ColorScheme) -> SukoonPalette {
        colorScheme == .dark ? darkPalette : lightPalette
    }

    /// Light palette. Flagship and Onyx Olive values are hand-tuned and match
    /// the Flutter package exactly; the rest follow its `fromSeed` recipe.
    public var lightPalette: SukoonPalette {
        switch self {
    case .sukoon: return SukoonPalette(
        primary: Color(hex: 0x0B6552), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xC9EAD9),
        onPrimaryContainer: Color(hex: 0x06382C), secondary: Color(hex: 0x4E6E60), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xDDE8DC), onSecondaryContainer: Color(hex: 0x1C2E26), tertiary: Color(hex: 0xB57E24),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF6E3BC), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF6F3EC), onSurface: Color(hex: 0x15211C),
        surfaceDim: Color(hex: 0xECE6D8), surfaceBright: Color(hex: 0xFFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xFBF8F1), surfaceContainer: Color(hex: 0xF0EBDD), surfaceContainerHigh: Color(hex: 0xE7DFCC),
        surfaceContainerHighest: Color(hex: 0xDDD3BA), onSurfaceVariant: Color(hex: 0x55665C), outline: Color(hex: 0xB9AF97),
        outlineVariant: Color(hex: 0xE3DAC6), shadow: Color(hex: 0x16302A), scrim: Color(hex: 0x0C1712),, inverseSurface: Color(hex: 0x1E2E27), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0x7FD1B9)
    )
    case .ocean: return SukoonPalette(
        primary: Color(hex: 0x0A6484), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xC9DDE4),
        onPrimaryContainer: Color(hex: 0x02151C), secondary: Color(hex: 0x1C5468), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xD6E0E4), onSecondaryContainer: Color(hex: 0x061318), tertiary: Color(hex: 0x8B642D),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF2D6A5), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xEFEFEA), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xDCDDD2), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF5F4EE), surfaceContainer: Color(hex: 0xE3E4D8), surfaceContainerHigh: Color(hex: 0xD5D5C6),
        surfaceContainerHighest: Color(hex: 0xC8C8B5), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0x9AA294),
        outlineVariant: Color(hex: 0xD6D3C2), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0x010E12), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0x37BFF0)
    )
    case .sunset: return SukoonPalette(
        primary: Color(hex: 0xC8562B), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xF3DAD0),
        onPrimaryContainer: Color(hex: 0x6C2E17), secondary: Color(hex: 0x9F614A), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xEEE3DE), onSecondaryContainer: Color(hex: 0x59372A), tertiary: Color(hex: 0x947029),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF4DAA4), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF5EEE7), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xE9DCCC), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xFAF4EC), surfaceContainer: Color(hex: 0xEEE3D3), surfaceContainerHigh: Color(hex: 0xE5D4BF),
        surfaceContainerHighest: Color(hex: 0xDBC6AC), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0xBC9F84),
        outlineVariant: Color(hex: 0xE1D2BD), shadow: Color(hex: 0x522312), scrim: Color(hex: 0x421C0E),, inverseSurface: Color(hex: 0x632B15), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0xEBB5A1)
    )
    case .violet: return SukoonPalette(
        primary: Color(hex: 0x6842B4), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xDED5EE),
        onPrimaryContainer: Color(hex: 0x392462), secondary: Color(hex: 0x6F608C), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xE5E2EA), onSecondaryContainer: Color(hex: 0x3F374F), tertiary: Color(hex: 0x826128),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF1D6A2), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF2EEEC), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xE3DBD5), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF7F3EF), surfaceContainer: Color(hex: 0xE9E2DB), surfaceContainerHigh: Color(hex: 0xDDD2CA),
        surfaceContainerHighest: Color(hex: 0xD1C4B9), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0xAA9B9C),
        outlineVariant: Color(hex: 0xDCD1C5), shadow: Color(hex: 0x2C1C4C), scrim: Color(hex: 0x23163D),, inverseSurface: Color(hex: 0x34215A), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0xBFAEE1)
    )
    case .rose: return SukoonPalette(
        primary: Color(hex: 0xB8365F), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xEFD3DC),
        onPrimaryContainer: Color(hex: 0x611D32), secondary: Color(hex: 0x905467), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xEBE0E4), onSecondaryContainer: Color(hex: 0x502E39), tertiary: Color(hex: 0x6D9178),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xDCD6B1), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF5EDE9), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xE8DAD0), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF9F3ED), surfaceContainer: Color(hex: 0xEDE1D6), surfaceContainerHigh: Color(hex: 0xE3D1C3),
        surfaceContainerHighest: Color(hex: 0xD9C3B1), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0xB9998D),
        outlineVariant: Color(hex: 0xE0D0C0), shadow: Color(hex: 0x4A1626), scrim: Color(hex: 0x3A111E),, inverseSurface: Color(hex: 0x591A2E), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0xE4A3B7)
    )
    case .mono: return SukoonPalette(
        primary: Color(hex: 0x363E47), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xD3D5D7),
        onPrimaryContainer: Color(hex: 0x060607), secondary: Color(hex: 0x393939), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xDBDBDB), onSecondaryContainer: Color(hex: 0x060606), tertiary: Color(hex: 0xAD7728),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xECCF9D), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF0EEE8), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xDFDACE), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF6F3ED), surfaceContainer: Color(hex: 0xE6E1D5), surfaceContainerHigh: Color(hex: 0xD9D2C1),
        surfaceContainerHighest: Color(hex: 0xCCC4AE), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0xA19B89),
        outlineVariant: Color(hex: 0xD9D1BE), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0x010101), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0x7B8A9B)
    )
    case .aurora: return SukoonPalette(
        primary: Color(hex: 0x0E7C86), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xCAE2E4),
        onPrimaryContainer: Color(hex: 0x031E20), secondary: Color(hex: 0x206369), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xD7E3E4), onSecondaryContainer: Color(hex: 0x08191B), tertiary: Color(hex: 0x6B4FB8),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xDBC5C2), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xEFF0EA), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xDCDFD2), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF5F5EE), surfaceContainer: Color(hex: 0xE4E5D8), surfaceContainerHigh: Color(hex: 0xD6D7C6),
        surfaceContainerHighest: Color(hex: 0xC8CAB5), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0x9AA694),
        outlineVariant: Color(hex: 0xD6D4C2), shadow: Color(hex: 0x000405), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0x021517), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0x42DDEB)
    )
    case .pearl: return SukoonPalette(
        primary: Color(hex: 0x8A7B5C), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xE5E2DB),
        onPrimaryContainer: Color(hex: 0x473F2F), secondary: Color(hex: 0x6E6E6E), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xE5E5E5), onSecondaryContainer: Color(hex: 0x3B3B3B), tertiary: Color(hex: 0xAD905B),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xECD6AA), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF3F0E9), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xE5DFCF), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF8F5ED), surfaceContainer: Color(hex: 0xEAE5D6), surfaceContainerHigh: Color(hex: 0xE0D7C3),
        surfaceContainerHighest: Color(hex: 0xD5CAB1), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0xB1A68C),
        outlineVariant: Color(hex: 0xDED4C0), shadow: Color(hex: 0x342F23), scrim: Color(hex: 0x28241B),, inverseSurface: Color(hex: 0x413A2B), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0xCCC4B3)
    )
    case .midnight: return SukoonPalette(
        primary: Color(hex: 0x1B3A6B), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xCDD4DE),
        onPrimaryContainer: Color(hex: 0x040911), secondary: Color(hex: 0x2A3952), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xD9DBE0), onSecondaryContainer: Color(hex: 0x070A0F), tertiary: Color(hex: 0xBB8D38),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF0D5A1), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xEFEDE9), onSurface: Color(hex: 0x181D1B),
        surfaceDim: Color(hex: 0xDDDAD0), surfaceBright: Color(hex: 0xFFFEFA), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xF5F3EE), surfaceContainer: Color(hex: 0xE4E1D7), surfaceContainerHigh: Color(hex: 0xD7D2C4),
        surfaceContainerHighest: Color(hex: 0xCAC4B2), onSurfaceVariant: Color(hex: 0x59625D), outline: Color(hex: 0x9D9A8F),
        outlineVariant: Color(hex: 0xD7D0C1), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0x020509), onInverseSurface: Color(hex: 0xF2F5F0),
        inversePrimary: Color(hex: 0x4D81D2)
    )
    case .onyxOlive: return SukoonPalette(
        primary: Color(hex: 0x3E4A2A), onPrimary: Color(hex: 0xFFFFFF), primaryContainer: Color(hex: 0xDCE6C4),
        onPrimaryContainer: Color(hex: 0x243012), secondary: Color(hex: 0x5C6650), onSecondary: Color(hex: 0xFFFFFF),
        secondaryContainer: Color(hex: 0xE3E7D2), onSecondaryContainer: Color(hex: 0x2A301E), tertiary: Color(hex: 0x8A6420),
        onTertiary: Color(hex: 0xFFFFFF), tertiaryContainer: Color(hex: 0xF3E2B8), onTertiaryContainer: Color(hex: 0x45300A),
        error: Color(hex: 0xB3261E), onError: Color(hex: 0xFFFFFF), errorContainer: Color(hex: 0xF9DEDC),
        onErrorContainer: Color(hex: 0x410E0B), surface: Color(hex: 0xF5F3EA), onSurface: Color(hex: 0x1C2014),
        surfaceDim: Color(hex: 0xE9E7D8), surfaceBright: Color(hex: 0xFFFEF8), surfaceContainerLowest: Color(hex: 0xFFFFFF),
        surfaceContainerLow: Color(hex: 0xFAF8F0), surfaceContainer: Color(hex: 0xEFEAD9), surfaceContainerHigh: Color(hex: 0xE6E0C8),
        surfaceContainerHighest: Color(hex: 0xDBD4B8), onSurfaceVariant: Color(hex: 0x59614E), outline: Color(hex: 0xA9AE95),
        outlineVariant: Color(hex: 0xE0DEC9), shadow: Color(hex: 0x23281A), scrim: Color(hex: 0x12140E),, inverseSurface: Color(hex: 0x262B1D), onInverseSurface: Color(hex: 0xF2F1E6),
        inversePrimary: Color(hex: 0x9FE8CB)
    )
        }
    }

    /// Dark palette. Same provenance as ``lightPalette``.
    public var darkPalette: SukoonPalette {
        switch self {
    case .sukoon: return SukoonPalette(
        primary: Color(hex: 0x82D8BC), onPrimary: Color(hex: 0x06382C), primaryContainer: Color(hex: 0x14503F),
        onPrimaryContainer: Color(hex: 0xC9EAD9), secondary: Color(hex: 0xB4CDBE), onSecondary: Color(hex: 0x22362C),
        secondaryContainer: Color(hex: 0x2A3D33), onSecondaryContainer: Color(hex: 0xDDE8DC), tertiary: Color(hex: 0xE4B96E),
        onTertiary: Color(hex: 0x3A2A0E), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x0C130F), onSurface: Color(hex: 0xEDF3EE),
        surfaceDim: Color(hex: 0x090F0C), surfaceBright: Color(hex: 0x1C2921), surfaceContainerLowest: Color(hex: 0x070C09),
        surfaceContainerLow: Color(hex: 0x111A14), surfaceContainer: Color(hex: 0x1A2820), surfaceContainerHigh: Color(hex: 0x24352B),
        surfaceContainerHighest: Color(hex: 0x2F4438), onSurfaceVariant: Color(hex: 0xA3B4AA), outline: Color(hex: 0x42564A),
        outlineVariant: Color(hex: 0x2A3830), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x0B6552)
    )
    case .ocean: return SukoonPalette(
        primary: Color(hex: 0x0CABE3), onPrimary: Color(hex: 0x010709), primaryContainer: Color(hex: 0x042B38),
        onPrimaryContainer: Color(hex: 0xB5D0DA), secondary: Color(hex: 0x2EA6D0), onSecondary: Color(hex: 0x0B2731),
        secondaryContainer: Color(hex: 0x0F3542), onSecondaryContainer: Color(hex: 0xD1EBF5), tertiary: Color(hex: 0xE3A653),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x0C191F), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x091216), surfaceBright: Color(hex: 0x172D35), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x0F1E25), surfaceContainer: Color(hex: 0x162A33), surfaceContainerHigh: Color(hex: 0x1D3742),
        surfaceContainerHighest: Color(hex: 0x244350), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x1A556A),
        outlineVariant: Color(hex: 0x243A44), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x0A6484)
    )
    case .sunset: return SukoonPalette(
        primary: Color(hex: 0xE49070), onPrimary: Color(hex: 0x5B2714), primaryContainer: Color(hex: 0x85391D),
        onPrimaryContainer: Color(hex: 0xEECCBF), secondary: Color(hex: 0xD3A391), onSecondary: Color(hex: 0x74412E),
        secondaryContainer: Color(hex: 0x824A34), onSecondaryContainer: Color(hex: 0xF5EBE7), tertiary: Color(hex: 0xECB84E),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x1F1816), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x141111), surfaceBright: Color(hex: 0x362A27), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x221C1C), surfaceContainer: Color(hex: 0x312827), surfaceContainerHigh: Color(hex: 0x3F3432),
        surfaceContainerHighest: Color(hex: 0x4E403C), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0xA36046),
        outlineVariant: Color(hex: 0x3E3838), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0xC8562B)
    )
    case .violet: return SukoonPalette(
        primary: Color(hex: 0x9D81D6), onPrimary: Color(hex: 0x301E53), primaryContainer: Color(hex: 0x462C78),
        onPrimaryContainer: Color(hex: 0xD2C6E8), secondary: Color(hex: 0xADA1C6), onSecondary: Color(hex: 0x4B3E67),
        secondaryContainer: Color(hex: 0x554674), onSecondaryContainer: Color(hex: 0xEDEAF2), tertiary: Color(hex: 0xDFA845),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x151624), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x0F1019), surfaceBright: Color(hex: 0x26273D), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x191A29), surfaceContainer: Color(hex: 0x23263A), surfaceContainerHigh: Color(hex: 0x2E314A),
        surfaceContainerHighest: Color(hex: 0x383C5A), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x6E5D8F),
        outlineVariant: Color(hex: 0x31354B), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x6842B4)
    )
    case .rose: return SukoonPalette(
        primary: Color(hex: 0xDB7494), onPrimary: Color(hex: 0x51182A), primaryContainer: Color(hex: 0x79233E),
        onPrimaryContainer: Color(hex: 0xEAC3CF), secondary: Color(hex: 0xC995A5), onSecondary: Color(hex: 0x673544),
        secondaryContainer: Color(hex: 0x753C4D), onSecondaryContainer: Color(hex: 0xF3E8EB), tertiary: Color(hex: 0x7FA98C),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x1D151C), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x140F14), surfaceBright: Color(hex: 0x33252F), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x211921), surfaceContainer: Color(hex: 0x2E242E), surfaceContainerHigh: Color(hex: 0x3C2F3B),
        surfaceContainerHighest: Color(hex: 0x4A3948), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x945065),
        outlineVariant: Color(hex: 0x3C333F), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0xB8365F)
    )
    case .mono: return SukoonPalette(
        primary: Color(hex: 0x5B6E82), onPrimary: Color(hex: 0x000000), primaryContainer: Color(hex: 0x131619),
        onPrimaryContainer: Color(hex: 0xC3C5C8), secondary: Color(hex: 0x777777), onSecondary: Color(hex: 0x161616),
        secondaryContainer: Color(hex: 0x202020), onSecondaryContainer: Color(hex: 0xE1E1E1), tertiary: Color(hex: 0xC98A2E),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x101619), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x0C1012), surfaceBright: Color(hex: 0x1E262B), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x141A1E), surfaceContainer: Color(hex: 0x1C252B), surfaceContainerHigh: Color(hex: 0x253037),
        surfaceContainerHighest: Color(hex: 0x2D3B42), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x393939),
        outlineVariant: Color(hex: 0x2A353C), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x363E47)
    )
    case .aurora: return SukoonPalette(
        primary: Color(hex: 0x12D1E3), onPrimary: Color(hex: 0x010D0E), primaryContainer: Color(hex: 0x06383C),
        onPrimaryContainer: Color(hex: 0xB7D8DB), secondary: Color(hex: 0x38C0CC), onSecondary: Color(hex: 0x0E3235),
        secondaryContainer: Color(hex: 0x124145), onSecondaryContainer: Color(hex: 0xD3F1F4), tertiary: Color(hex: 0x7C5CD6),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x0C1C1F), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x091416), surfaceBright: Color(hex: 0x183035), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x102025), surfaceContainer: Color(hex: 0x172E33), surfaceContainerHigh: Color(hex: 0x1E3B42),
        surfaceContainerHighest: Color(hex: 0x254950), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x1E656C),
        outlineVariant: Color(hex: 0x243D45), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x0E7C86)
    )
    case .pearl: return SukoonPalette(
        primary: Color(hex: 0xB9AB8D), onPrimary: Color(hex: 0x3A3427), primaryContainer: Color(hex: 0x594F3B),
        onPrimaryContainer: Color(hex: 0xDCD7CE), secondary: Color(hex: 0xABABAB), onSecondary: Color(hex: 0x4A4A4A),
        secondaryContainer: Color(hex: 0x545454), onSecondaryContainer: Color(hex: 0xEDEDED), tertiary: Color(hex: 0xC9A86A),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x191C1B), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x111414), surfaceBright: Color(hex: 0x2C302F), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x1C2021), surfaceContainer: Color(hex: 0x282E2E), surfaceContainerHigh: Color(hex: 0x343B3A),
        surfaceContainerHighest: Color(hex: 0x404847), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x6E6E6E),
        outlineVariant: Color(hex: 0x363D3F), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x8A7B5C)
    )
    case .midnight: return SukoonPalette(
        primary: Color(hex: 0x2A63BD), onPrimary: Color(hex: 0x000101), primaryContainer: Color(hex: 0x0B172A),
        onPrimaryContainer: Color(hex: 0xBBC4D3), secondary: Color(hex: 0x4D71AA), onSecondary: Color(hex: 0x111825),
        secondaryContainer: Color(hex: 0x172233), onSecondaryContainer: Color(hex: 0xD8E0EC), tertiary: Color(hex: 0xD9A441),
        onTertiary: Color(hex: 0x33260C), tertiaryContainer: Color(hex: 0x4A3A1C), onTertiaryContainer: Color(hex: 0xF6E3BC),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x0E151D), onSurface: Color(hex: 0xEDF1F0),
        surfaceDim: Color(hex: 0x0A1015), surfaceBright: Color(hex: 0x1A2631), surfaceContainerLowest: Color(hex: 0x070A0C),
        surfaceContainerLow: Color(hex: 0x111A22), surfaceContainer: Color(hex: 0x182530), surfaceContainerHigh: Color(hex: 0x202F3D),
        surfaceContainerHighest: Color(hex: 0x273A4A), onSurfaceVariant: Color(hex: 0xA7B2AE), outline: Color(hex: 0x283953),
        outlineVariant: Color(hex: 0x263441), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xE6EDE8), onInverseSurface: Color(hex: 0x1B2821),
        inversePrimary: Color(hex: 0x1B3A6B)
    )
    case .onyxOlive: return SukoonPalette(
        primary: Color(hex: 0x7FE3C0), onPrimary: Color(hex: 0x06231A), primaryContainer: Color(hex: 0x17493A),
        onPrimaryContainer: Color(hex: 0xB8F2DC), secondary: Color(hex: 0xBFC7AC), onSecondary: Color(hex: 0x272E1C),
        secondaryContainer: Color(hex: 0x333A28), onSecondaryContainer: Color(hex: 0xE2E6D4), tertiary: Color(hex: 0xD9B36A),
        onTertiary: Color(hex: 0x33270C), tertiaryContainer: Color(hex: 0x4A3B1C), onTertiaryContainer: Color(hex: 0xF3E2B8),
        error: Color(hex: 0xF2B8B5), onError: Color(hex: 0x601410), errorContainer: Color(hex: 0x8C1D18),
        onErrorContainer: Color(hex: 0xF9DEDC), surface: Color(hex: 0x12140E), onSurface: Color(hex: 0xF4F3EC),
        surfaceDim: Color(hex: 0x0D0F09), surfaceBright: Color(hex: 0x2B2F21), surfaceContainerLowest: Color(hex: 0x0A0C07),
        surfaceContainerLow: Color(hex: 0x1A1D13), surfaceContainer: Color(hex: 0x23261B), surfaceContainerHigh: Color(hex: 0x2B2F21),
        surfaceContainerHighest: Color(hex: 0x353A29), onSurfaceVariant: Color(hex: 0xA9AE9C), outline: Color(hex: 0x5C6350),
        outlineVariant: Color(hex: 0x333829), shadow: Color(hex: 0x000000), scrim: Color(hex: 0x000000),, inverseSurface: Color(hex: 0xEDEBDD), onInverseSurface: Color(hex: 0x22261A),
        inversePrimary: Color(hex: 0x1F6B52)
    )
        }
    }
}
