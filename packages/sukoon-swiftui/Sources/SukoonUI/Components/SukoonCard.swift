// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Petal card on a luminous surface with a hairline outline and whisper
/// shadow. Pass `action` to make the whole card a button with clay press.
public struct SukoonCard<Content: View>: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let padding: CGFloat
    private let action: (() -> Void)?
    private let content: Content

    public init(
        padding: CGFloat = SukoonSpacing.lg,
        action: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.action = action
        self.content = content()
    }

    public var body: some View {
        let palette = theme.palette
        let shape = PetalShape(layoutDirection: layoutDirection)
        let card = content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { shape.fill(palette.card) }
            .overlay { shape.stroke(palette.outlineVariant, lineWidth: 1) }
            .shadow(color: palette.shadowColor.opacity(0.6), radius: SukoonElevation.card, y: 2)

        if let action {
            Button(action: action) { card }
                .buttonStyle(SukoonCardPressStyle())
        } else {
            card
        }
    }
}

private struct SukoonCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.sukoonPress, value: configuration.isPressed)
    }
}

/// Selectable pill chip. Selected chips fill with the primary container and
/// gain the golden seed dot.
public struct SukoonChip: View {
    @Environment(\.sukoonTheme) private var theme
    private let title: String
    private let systemImage: String?
    private let isSelected: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        isSelected: Bool = false,
        action: @escaping () -> Void = {}
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        let palette = theme.palette
        return Button(action: action) {
            HStack(spacing: SukoonSpacing.xs) {
                if isSelected { SeedDot(size: 6) }
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .sukoonFont(.label)
            .foregroundStyle(isSelected ? palette.onPrimaryContainer : palette.onSurfaceVariant)
            .padding(.horizontal, SukoonSpacing.md)
            .frame(minHeight: 38)
            .background {
                Capsule().fill(isSelected ? palette.primaryContainer : palette.surfaceContainer)
            }
            .overlay {
                Capsule().stroke(isSelected ? Color.clear : palette.outlineVariant, lineWidth: 1)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.sukoonQuick, value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// Section title with the seed dot, optional subtitle and trailing action.
public struct SukoonSectionHeader: View {
    @Environment(\.sukoonTheme) private var theme
    private let title: String
    private let subtitle: String?
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(
        _ title: String,
        subtitle: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        let palette = theme.palette
        return HStack(alignment: .firstTextBaseline, spacing: SukoonSpacing.xs) {
            SeedDot(size: 7)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .sukoonFont(.title)
                    .foregroundStyle(palette.onSurface)
                if let subtitle {
                    Text(subtitle)
                        .sukoonFont(.caption)
                        .foregroundStyle(palette.muted)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .sukoonFont(.label)
                    .foregroundStyle(palette.primary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Settings-style row: petal icon tile, title/subtitle, and a trailing slot
/// (value text, chevron, `SukoonToggle`, ...). Pass `action` for a tappable
/// row; the trailing chevron mirrors automatically in RTL.
public struct SukoonSettingsRow<Trailing: View>: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let systemImage: String
    private let title: String
    private let subtitle: String?
    private let showsChevron: Bool
    private let action: (() -> Void)?
    private let trailing: Trailing

    public init(
        systemImage: String,
        title: String,
        subtitle: String? = nil,
        showsChevron: Bool = false,
        action: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.showsChevron = showsChevron
        self.action = action
        self.trailing = trailing()
    }

    public var body: some View {
        let palette = theme.palette
        let row = HStack(spacing: SukoonSpacing.sm) {
            Image(systemName: systemImage)
                .foregroundStyle(palette.onPrimaryContainer)
                .frame(width: 40, height: 40)
                .background {
                    PetalShape.small(layoutDirection: layoutDirection)
                        .fill(palette.primaryContainer)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .sukoonFont(.body)
                    .foregroundStyle(palette.onSurface)
                if let subtitle {
                    Text(subtitle)
                        .sukoonFont(.caption)
                        .foregroundStyle(palette.muted)
                }
            }
            Spacer(minLength: SukoonSpacing.sm)
            trailing
            if showsChevron {
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(palette.muted)
            }
        }
        .padding(.vertical, SukoonSpacing.xs)
        .contentShape(Rectangle())

        if let action {
            Button(action: action) { row }.buttonStyle(.plain)
        } else {
            row
        }
    }
}

public extension SukoonSettingsRow where Trailing == EmptyView {
    init(
        systemImage: String,
        title: String,
        subtitle: String? = nil,
        showsChevron: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.init(
            systemImage: systemImage, title: title, subtitle: subtitle,
            showsChevron: showsChevron, action: action
        ) { EmptyView() }
    }
}
