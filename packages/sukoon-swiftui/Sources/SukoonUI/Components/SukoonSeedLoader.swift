// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Loading indicator: three seeds blooming in sequence — the center seed
/// grows golden, its neighbors follow in primary. Honors Reduce Motion by
/// showing a calm static row with a fading label.
public struct SukoonSeedLoader: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let label: String?
    @State private var phase = 0

    public init(label: String? = nil) {
        self.label = label
    }

    public var body: some View {
        let palette = theme.palette
        return VStack(spacing: SukoonSpacing.sm) {
            HStack(spacing: SukoonSpacing.sm) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(index == 1 ? palette.seed : palette.primary)
                        .frame(width: 12, height: 12)
                        .scaleEffect(scale(for: index))
                        .opacity(opacity(for: index))
                }
            }
            if let label {
                Text(label)
                    .sukoonFont(.caption)
                    .foregroundStyle(palette.muted)
            }
        }
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 280_000_000)
                withAnimation(.sukoonBloom) { phase = (phase + 1) % 3 }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Loading")
    }

    private func scale(for index: Int) -> CGFloat {
        guard !reduceMotion else { return 1 }
        return phase == index ? 1.45 : 0.8
    }

    private func opacity(for index: Int) -> Double {
        guard !reduceMotion else { return 0.7 }
        return phase == index ? 1 : 0.35
    }
}
