// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Sukoon button variants: filled jewel primary, tonal secondary, quiet ghost.
public enum SukoonButtonVariant: Sendable {
    case primary, secondary, ghost
}

/// Button style with the petal shape, seed-dot-ready padding and the soft
/// clay press (scale 0.97, spring back). Disabled state dims to 45%.
///
/// ```swift
/// Button("متابعة") { }.buttonStyle(.sukoonPrimary)
/// ```
public struct SukoonButtonStyle: ButtonStyle {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.isEnabled) private var isEnabled
    private let variant: SukoonButtonVariant
    private let fullWidth: Bool
    private let foregroundOverride: Color?

    public init(
        _ variant: SukoonButtonVariant = .primary,
        fullWidth: Bool = false,
        foregroundOverride: Color? = nil
    ) {
        self.variant = variant
        self.fullWidth = fullWidth
        self.foregroundOverride = foregroundOverride
    }

    public func makeBody(configuration: Configuration) -> some View {
        let palette = theme.palette
        let shape = PetalShape.small(layoutDirection: layoutDirection)
        return configuration.label
            .sukoonFont(.label)
            .foregroundStyle(foregroundOverride ?? foreground(palette))
            .padding(.horizontal, SukoonSpacing.lg)
            .frame(minHeight: SukoonSpacing.touch)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background { shape.fill(background(palette)) }
            .overlay {
                if variant == .secondary {
                    shape.stroke(palette.outlineVariant, lineWidth: 1)
                }
            }
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.sukoonPress, value: configuration.isPressed)
    }

    private func background(_ palette: SukoonPalette) -> Color {
        switch variant {
        case .primary: return palette.primary
        case .secondary: return palette.primaryContainer
        case .ghost: return .clear
        }
    }

    private func foreground(_ palette: SukoonPalette) -> Color {
        switch variant {
        case .primary: return palette.onPrimary
        case .secondary: return palette.onPrimaryContainer
        case .ghost: return palette.primary
        }
    }
}

public extension ButtonStyle where Self == SukoonButtonStyle {
    static var sukoonPrimary: SukoonButtonStyle { SukoonButtonStyle(.primary) }
    static var sukoonSecondary: SukoonButtonStyle { SukoonButtonStyle(.secondary) }
    static var sukoonGhost: SukoonButtonStyle { SukoonButtonStyle(.ghost) }
    static func sukoon(_ variant: SukoonButtonVariant, fullWidth: Bool = false) -> SukoonButtonStyle {
        SukoonButtonStyle(variant, fullWidth: fullWidth)
    }
}

/// Convenience button with an optional leading icon and golden seed dot.
///
/// ```swift
/// SukoonButton("ابدأ الآن", systemImage: "leaf.fill", seedDot: true) { start() }
/// ```
public struct SukoonButton: View {
    @Environment(\.sukoonTheme) private var theme
    private let title: String
    private let systemImage: String?
    private let variant: SukoonButtonVariant
    private let seedDot: Bool
    private let fullWidth: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        variant: SukoonButtonVariant = .primary,
        seedDot: Bool = false,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.variant = variant
        self.seedDot = seedDot
        self.fullWidth = fullWidth
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: SukoonSpacing.xs) {
                if seedDot {
                    SeedDot(size: 7, color: variant == .primary ? theme.palette.tertiaryContainer : nil)
                }
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
        }
        .buttonStyle(.sukoon(variant, fullWidth: fullWidth))
    }
}
