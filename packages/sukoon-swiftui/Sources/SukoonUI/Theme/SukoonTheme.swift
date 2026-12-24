// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// The active Sukoon theme: a preset resolved against the current
/// `ColorScheme`. Read it with `@Environment(\.sukoonTheme)` and set it with
/// the `View.sukoonTheme(_:)` modifier.
public struct SukoonTheme: Equatable, Sendable {
    public let preset: SukoonPreset
    public let palette: SukoonPalette
    public let isDark: Bool

    public init(preset: SukoonPreset = .sukoon, colorScheme: ColorScheme = .light) {
        self.preset = preset
        self.palette = preset.palette(for: colorScheme)
        self.isDark = colorScheme == .dark
    }

    /// Flagship light theme, used as the environment default.
    public static let flagship = SukoonTheme()
}

private struct SukoonThemeKey: EnvironmentKey {
    static let defaultValue = SukoonTheme.flagship
}

public extension EnvironmentValues {
    /// The active Sukoon theme. Defaults to flagship light until a
    /// `sukoonTheme(_:)` modifier resolves it against the color scheme.
    var sukoonTheme: SukoonTheme {
        get { self[SukoonThemeKey.self] }
        set { self[SukoonThemeKey.self] = newValue }
    }
}

private struct SukoonThemeModifier: ViewModifier {
    let preset: SukoonPreset
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .environment(\.sukoonTheme, SukoonTheme(preset: preset, colorScheme: colorScheme))
            .tint(preset.palette(for: colorScheme).primary)
    }
}

public extension View {
    /// Applies a Sukoon preset to this view subtree. The palette follows the
    /// system light/dark appearance automatically; combine with
    /// `preferredColorScheme(_:)` to force one brightness.
    ///
    /// ```swift
    /// WindowGroup { ContentView().sukoonTheme(.onyxOlive) }
    /// ```
    func sukoonTheme(_ preset: SukoonPreset = .sukoon) -> some View {
        modifier(SukoonThemeModifier(preset: preset))
    }

    /// Paints the Sukoon page background behind this view, ignoring safe areas.
    func sukoonBackground() -> some View {
        modifier(SukoonBackgroundModifier())
    }
}

private struct SukoonBackgroundModifier: ViewModifier {
    @Environment(\.sukoonTheme) private var theme

    func body(content: Content) -> some View {
        content.background(theme.palette.surface.ignoresSafeArea())
    }
}
