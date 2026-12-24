// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Custom Sukoon slider: a tonal track, primary fill, and a petal thumb with
/// the golden seed at its center. Dragging blooms the thumb slightly.
/// RTL-aware: value grows from the leading edge in both directions.
///
/// ```swift
/// SukoonSlider(value: $volume, in: 0...100, step: 5)
/// ```
public struct SukoonSlider: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.isEnabled) private var isEnabled
    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let step: Double?
    @State private var isDragging = false

    public init(value: Binding<Double>, in range: ClosedRange<Double> = 0...1, step: Double? = nil) {
        self._value = value
        self.range = range
        self.step = step
    }

    private var fraction: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return min(1, max(0, (value - range.lowerBound) / span))
    }

    public var body: some View {
        let palette = theme.palette
        return GeometryReader { geometry in
            let width = geometry.size.width
            let thumbSize: CGFloat = 28
            let travel = max(0, width - thumbSize)
            let leadingOffset = travel * CGFloat(fraction)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(palette.surfaceContainerHighest)
                    .frame(height: 8)
                Capsule()
                    .fill(palette.primary)
                    .frame(width: thumbSize / 2 + leadingOffset, height: 8)
                ZStack {
                    PetalShape.small(layoutDirection: layoutDirection)
                        .fill(palette.surfaceContainerLowest)
                        .overlay {
                            PetalShape.small(layoutDirection: layoutDirection)
                                .stroke(palette.outlineVariant, lineWidth: 1)
                        }
                        .shadow(color: palette.shadowColor, radius: isDragging ? 10 : 5, y: 2)
                    SeedDot(size: 7)
                }
                .frame(width: thumbSize, height: thumbSize)
                .scaleEffect(isDragging ? 1.15 : 1)
                // `offset` is physical while `.leading` alignment is semantic,
                // so in RTL the thumb travels in the negative x direction.
                .offset(x: layoutDirection == .rightToLeft ? -leadingOffset : leadingOffset)
            }
            .frame(height: thumbSize)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        isDragging = true
                        update(locationX: gesture.location.x, width: width, thumbSize: thumbSize)
                    }
                    .onEnded { _ in
                        withAnimation(.sukoonPress) { isDragging = false }
                    }
            )
            .animation(.sukoonPress, value: isDragging)
        }
        .frame(height: 28)
        .opacity(isEnabled ? 1 : 0.45)
        .allowsHitTesting(isEnabled)
        .accessibilityElement()
        .accessibilityValue(Text("\(Int((fraction * 100).rounded()))%"))
        .accessibilityAdjustableAction { direction in
            let increment = step ?? (range.upperBound - range.lowerBound) / 20
            switch direction {
            case .increment: setValue(value + increment)
            case .decrement: setValue(value - increment)
            @unknown default: break
            }
        }
    }

    private func update(locationX: CGFloat, width: CGFloat, thumbSize: CGFloat) {
        // In RTL the ZStack is mirrored by SwiftUI, and gesture locations are
        // reported in the view's (unmirrored) coordinate space, so flip x.
        let x = layoutDirection == .rightToLeft ? width - locationX : locationX
        let travel = max(1, width - thumbSize)
        let newFraction = min(1, max(0, (x - thumbSize / 2) / travel))
        setValue(range.lowerBound + Double(newFraction) * (range.upperBound - range.lowerBound))
    }

    private func setValue(_ newValue: Double) {
        var clamped = min(range.upperBound, max(range.lowerBound, newValue))
        if let step, step > 0 {
            clamped = (clamped / step).rounded() * step
            clamped = min(range.upperBound, max(range.lowerBound, clamped))
        }
        value = clamped
    }
}
