// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Sukoon switch: a calm tonal track that fills with primary when on, and a
/// thumb carrying the golden seed dot. Works as a drop-in for `Toggle`:
///
/// ```swift
/// SukoonToggle("الإشعارات", isOn: $notifications)
/// ```
public struct SukoonToggle: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    private let title: String?
    @Binding private var isOn: Bool

    public init(_ title: String? = nil, isOn: Binding<Bool>) {
        self.title = title
        self._isOn = isOn
    }

    public var body: some View {
        Button {
            withAnimation(.sukoonPress) { isOn.toggle() }
        } label: {
            HStack(spacing: SukoonSpacing.sm) {
                if let title {
                    Text(title)
                        .sukoonFont(.body)
                        .foregroundStyle(theme.palette.onSurface)
                    Spacer(minLength: SukoonSpacing.md)
                }
                track
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.45)
        .accessibilityLabel(title ?? "Toggle")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isButton)
    }

    private var track: some View {
        let palette = theme.palette
        return ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn ? palette.primary : palette.surfaceContainerHighest)
                .overlay {
                    Capsule().stroke(palette.outlineVariant, lineWidth: isOn ? 0 : 1)
                }
            ZStack {
                Circle()
                    .fill(isOn ? palette.onPrimary : palette.surfaceContainerLowest)
                    .shadow(color: palette.shadowColor, radius: 3, y: 1)
                Circle()
                    .fill(palette.seed)
                    .frame(width: 7, height: 7)
                    .opacity(isOn ? 1 : 0.35)
            }
            .frame(width: 26, height: 26)
            .padding(3)
        }
        .frame(width: 54, height: 32)
        .animation(.sukoonPress, value: isOn)
    }
}

extension SukoonPalette {
    /// Soft tinted shadow color (never pure black in light mode).
    var shadowColor: Color { onSurface.opacity(0.14) }
}
