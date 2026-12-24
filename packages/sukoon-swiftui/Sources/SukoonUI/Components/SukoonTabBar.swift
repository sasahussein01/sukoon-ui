// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// One item in a ``SukoonTabBar``.
public struct SukoonTabItem<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String
    public let systemImage: String
    public let badge: String?

    public init(id: ID, title: String, systemImage: String, badge: String? = nil) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.badge = badge
    }
}

/// Floating pill tab bar: a lifted capsule with a sliding primary-container
/// indicator behind the selected tab and the seed dot under its icon.
/// Overlay it at the bottom of your content:
///
/// ```swift
/// ZStack(alignment: .bottom) {
///     content
///     SukoonTabBar(items: tabs, selection: $tab).padding(.horizontal, 20)
/// }
/// ```
public struct SukoonTabBar<ID: Hashable>: View {
    @Environment(\.sukoonTheme) private var theme
    private let items: [SukoonTabItem<ID>]
    @Binding private var selection: ID
    @Namespace private var indicatorNamespace

    public init(items: [SukoonTabItem<ID>], selection: Binding<ID>) {
        self.items = items
        self._selection = selection
    }

    public var body: some View {
        let palette = theme.palette
        return HStack(spacing: SukoonSpacing.xxs) {
            ForEach(items) { item in
                tabButton(item, palette: palette)
            }
        }
        .padding(SukoonSpacing.xs)
        .background {
            Capsule()
                .fill(palette.surfaceContainerLowest)
                .overlay { Capsule().stroke(palette.outlineVariant, lineWidth: 1) }
                .shadow(color: palette.shadowColor, radius: SukoonElevation.floating, y: 8)
        }
    }

    private func tabButton(_ item: SukoonTabItem<ID>, palette: SukoonPalette) -> some View {
        let isSelected = item.id == selection
        return Button {
            withAnimation(.sukoonBloom) { selection = item.id }
        } label: {
            VStack(spacing: 3) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 19, weight: isSelected ? .semibold : .regular))
                    if let badge = item.badge {
                        Text(badge)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(palette.onError)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background { Capsule().fill(palette.error) }
                            .offset(x: 12, y: -7)
                    }
                }
                Text(item.title)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
                    .lineLimit(1)
                Circle()
                    .fill(palette.seed)
                    .frame(width: 5, height: 5)
                    .opacity(isSelected ? 1 : 0)
            }
            .foregroundStyle(isSelected ? palette.onPrimaryContainer : palette.muted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, SukoonSpacing.xs)
            .background {
                if isSelected {
                    Capsule()
                        .fill(palette.primaryContainer)
                        .matchedGeometryEffect(id: "sukoonTabIndicator", in: indicatorNamespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
