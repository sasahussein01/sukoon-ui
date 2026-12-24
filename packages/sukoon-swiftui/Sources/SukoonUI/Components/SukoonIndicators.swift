// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Star rating in the golden-seed color. Interactive when given a binding;
/// read-only display (with half stars) via the value initializer.
public struct SukoonRating: View {
    @Environment(\.sukoonTheme) private var theme
    private let maxRating: Int
    private let value: Double
    private let onChange: ((Int) -> Void)?

    /// Interactive rating.
    public init(rating: Binding<Int>, maxRating: Int = 5) {
        self.maxRating = max(1, maxRating)
        self.value = Double(rating.wrappedValue)
        self.onChange = { rating.wrappedValue = $0 }
    }

    /// Read-only rating, e.g. `SukoonRating(value: 4.5)`.
    public init(value: Double, maxRating: Int = 5) {
        self.maxRating = max(1, maxRating)
        self.value = value
        self.onChange = nil
    }

    public var body: some View {
        HStack(spacing: SukoonSpacing.xxs) {
            ForEach(1...maxRating, id: \.self) { star in
                starView(star)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating")
        .accessibilityValue("\(value.formatted(.number.precision(.fractionLength(0...1)))) of \(maxRating)")
        .accessibilityAdjustableAction { direction in
            guard let onChange else { return }
            switch direction {
            case .increment: onChange(min(maxRating, Int(value) + 1))
            case .decrement: onChange(max(0, Int(value) - 1))
            @unknown default: break
            }
        }
    }

    @ViewBuilder
    private func starView(_ star: Int) -> some View {
        let palette = theme.palette
        let symbol: String
        if value >= Double(star) {
            symbol = "star.fill"
        } else if value >= Double(star) - 0.5 {
            symbol = "star.leadinghalf.filled"
        } else {
            symbol = "star"
        }
        let image = Image(systemName: symbol)
            .foregroundStyle(value >= Double(star) - 0.5 ? palette.seed : palette.outline)
        if let onChange {
            Button {
                withAnimation(.sukoonPress) { onChange(star) }
            } label: {
                image.frame(width: 32, height: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            image
        }
    }
}

/// Circular progress ring with a seed dot riding the leading edge.
public struct SukoonProgressRing: View {
    @Environment(\.sukoonTheme) private var theme
    private let progress: Double
    private let lineWidth: CGFloat
    private let size: CGFloat

    public init(progress: Double, lineWidth: CGFloat = 8, size: CGFloat = 72) {
        self.progress = min(1, max(0, progress))
        self.lineWidth = lineWidth
        self.size = size
    }

    public var body: some View {
        let palette = theme.palette
        return ZStack {
            Circle()
                .stroke(palette.surfaceContainerHighest, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(palette.primary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            // Seed dot at the progress tip.
            Circle()
                .fill(palette.seed)
                .frame(width: lineWidth * 0.9, height: lineWidth * 0.9)
                .offset(y: -size / 2)
                .rotationEffect(.degrees(progress * 360))
                .opacity(progress > 0.01 ? 1 : 0)
            Text("\(Int((progress * 100).rounded()))%")
                .sukoonFont(.label)
                .foregroundStyle(palette.onSurface)
        }
        .frame(width: size, height: size)
        .animation(.sukoonTravel, value: progress)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int((progress * 100).rounded()))%")
    }
}

/// Linear progress bar with a seed dot at the fill tip.
public struct SukoonProgressBar: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let progress: Double
    private let height: CGFloat

    public init(progress: Double, height: CGFloat = 8) {
        self.progress = min(1, max(0, progress))
        self.height = height
    }

    public var body: some View {
        let palette = theme.palette
        return GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule().fill(palette.surfaceContainerHighest)
                Capsule()
                    .fill(palette.primary)
                    .frame(width: max(height, geometry.size.width * progress))
                Circle()
                    .fill(palette.seed)
                    .frame(width: height * 0.8, height: height * 0.8)
                    .offset(x: (layoutDirection == .rightToLeft ? -1 : 1)
                        * max(0, geometry.size.width * progress - height * 0.9))
                    .opacity(progress > 0.02 ? 1 : 0)
            }
        }
        .frame(height: height)
        .animation(.sukoonTravel, value: progress)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int((progress * 100).rounded()))%")
    }
}

/// Avatar with initials (or a custom image), petal-clipped, plus an optional
/// presence dot or count badge via ``SukoonBadge``.
public struct SukoonAvatar: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let name: String
    private let image: Image?
    private let size: CGFloat
    private let badgeCount: Int?
    private let isOnline: Bool

    public init(
        name: String,
        image: Image? = nil,
        size: CGFloat = 48,
        badgeCount: Int? = nil,
        isOnline: Bool = false
    ) {
        self.name = name
        self.image = image
        self.size = size
        self.badgeCount = badgeCount
        self.isOnline = isOnline
    }

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? "؟" : letters
    }

    public var body: some View {
        let palette = theme.palette
        let shape = PetalShape(
            largeRadius: size * 0.36, seedRadius: size * 0.14, layoutDirection: layoutDirection
        )
        return ZStack(alignment: .topTrailing) {
            Group {
                if let image {
                    image.resizable().scaledToFill()
                } else {
                    shape.fill(palette.primaryContainer)
                        .overlay {
                            Text(initials)
                                .font(.system(size: size * 0.36, weight: .semibold))
                                .foregroundStyle(palette.onPrimaryContainer)
                        }
                }
            }
            .frame(width: size, height: size)
            .clipShape(shape)
            .overlay { shape.stroke(palette.outlineVariant, lineWidth: 1) }

            if let badgeCount, badgeCount > 0 {
                SukoonBadge(count: badgeCount)
                    .offset(x: layoutDirection == .rightToLeft ? -6 : 6, y: -6)
            } else if isOnline {
                Circle()
                    .fill(palette.primary)
                    .frame(width: size * 0.24, height: size * 0.24)
                    .overlay {
                        Circle().stroke(palette.surface, lineWidth: 2)
                    }
                    .offset(x: 2, y: -2)
            }
        }
        .accessibilityLabel(name)
    }
}

/// Small count badge in the error role.
public struct SukoonBadge: View {
    @Environment(\.sukoonTheme) private var theme
    private let count: Int

    public init(count: Int) {
        self.count = count
    }

    public var body: some View {
        Text(count > 99 ? "99+" : "\(count)")
            .font(.caption2.weight(.bold))
            .foregroundStyle(theme.palette.onError)
            .padding(.horizontal, 6)
            .frame(minWidth: 20, minHeight: 20)
            .background { Capsule().fill(theme.palette.error) }
            .accessibilityLabel("\(count) notifications")
    }
}

/// One option in a ``SukoonSegmented`` control.
public struct SukoonSegmentOption<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String

    public init(id: ID, title: String) {
        self.id = id
        self.title = title
    }
}

/// Segmented control with a sliding petal indicator.
public struct SukoonSegmented<ID: Hashable>: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let options: [SukoonSegmentOption<ID>]
    @Binding private var selection: ID
    @Namespace private var indicatorNamespace

    public init(options: [SukoonSegmentOption<ID>], selection: Binding<ID>) {
        self.options = options
        self._selection = selection
    }

    public var body: some View {
        let palette = theme.palette
        return HStack(spacing: SukoonSpacing.xxs) {
            ForEach(options) { option in
                let isSelected = option.id == selection
                Button {
                    withAnimation(.sukoonBloom) { selection = option.id }
                } label: {
                    Text(option.title)
                        .sukoonFont(.label)
                        .foregroundStyle(isSelected ? palette.onPrimaryContainer : palette.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SukoonSpacing.xs)
                        .background {
                            if isSelected {
                                PetalShape.small(layoutDirection: layoutDirection)
                                    .fill(palette.primaryContainer)
                                    .matchedGeometryEffect(
                                        id: "sukoonSegmentIndicator", in: indicatorNamespace
                                    )
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(SukoonSpacing.xxs)
        .background {
            PetalShape.small(layoutDirection: layoutDirection)
                .fill(palette.surfaceContainer)
        }
    }
}
