// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// The Sukoon signature shape: three generous corners and one small "seed"
/// corner at the bottom-leading edge — 28/28/28/10 by default.
///
/// `Shape` cannot read the environment, so RTL mirroring is explicit: pass
/// the current `layoutDirection` (components in this package already do), or
/// use ``SukoonPetalBackground`` which reads it for you. In RTL the small
/// corner moves to the bottom-right, exactly like the Flutter
/// `BorderRadiusDirectional` petal.
public struct PetalShape: Shape, Equatable, Sendable {
    /// Radius of the three generous corners.
    public var largeRadius: CGFloat
    /// Radius of the small seed corner (bottom-leading).
    public var seedRadius: CGFloat
    /// When `true` (RTL), the seed corner mirrors to the bottom-right
    /// on screen (still bottom-leading logically).
    public var mirrored: Bool

    public init(
        largeRadius: CGFloat = SukoonRadius.lg,
        seedRadius: CGFloat = SukoonRadius.xs,
        layoutDirection: LayoutDirection = .leftToRight
    ) {
        self.largeRadius = largeRadius
        self.seedRadius = seedRadius
        self.mirrored = layoutDirection == .rightToLeft
    }

    /// Small petal (20/20/20/8) for fields, chips and icon tiles.
    public static func small(layoutDirection: LayoutDirection = .leftToRight) -> PetalShape {
        PetalShape(largeRadius: SukoonRadius.md, seedRadius: 8, layoutDirection: layoutDirection)
    }

    /// Large petal (36/36/36/14) for sheets and hero cards.
    public static func large(layoutDirection: LayoutDirection = .leftToRight) -> PetalShape {
        PetalShape(largeRadius: SukoonRadius.xl, seedRadius: SukoonRadius.sm, layoutDirection: layoutDirection)
    }

    public func path(in rect: CGRect) -> Path {
        let maxRadius = min(rect.width, rect.height) / 2
        let big = min(largeRadius, maxRadius)
        let small = min(seedRadius, maxRadius)
        // Physical corners: seed corner is bottom-left in LTR, bottom-right in RTL.
        let topLeft = big
        let topRight = big
        let bottomRight = mirrored ? small : big
        let bottomLeft = mirrored ? big : small

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + topLeft, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - topRight, y: rect.minY))
        path.addArc(
            center: CGPoint(x: rect.maxX - topRight, y: rect.minY + topRight),
            radius: topRight, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - bottomRight))
        path.addArc(
            center: CGPoint(x: rect.maxX - bottomRight, y: rect.maxY - bottomRight),
            radius: bottomRight, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX + bottomLeft, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.minX + bottomLeft, y: rect.maxY - bottomLeft),
            radius: bottomLeft, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + topLeft))
        path.addArc(
            center: CGPoint(x: rect.minX + topLeft, y: rect.minY + topLeft),
            radius: topLeft, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

/// Petal-shaped fill that mirrors automatically with the layout direction.
/// Use as a `.background { SukoonPetalBackground() }` or standalone.
public struct SukoonPetalBackground: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let fill: Color?
    private let largeRadius: CGFloat
    private let seedRadius: CGFloat

    public init(
        fill: Color? = nil,
        largeRadius: CGFloat = SukoonRadius.lg,
        seedRadius: CGFloat = SukoonRadius.xs
    ) {
        self.fill = fill
        self.largeRadius = largeRadius
        self.seedRadius = seedRadius
    }

    public var body: some View {
        PetalShape(largeRadius: largeRadius, seedRadius: seedRadius, layoutDirection: layoutDirection)
            .fill(fill ?? theme.palette.card)
    }
}

/// The golden seed dot: Sukoon's smallest signature. A warm tertiary disc
/// with a soft halo, used on buttons, section headers and the loader.
public struct SeedDot: View {
    @Environment(\.sukoonTheme) private var theme
    private let size: CGFloat
    private let color: Color?

    public init(size: CGFloat = 8, color: Color? = nil) {
        self.size = size
        self.color = color
    }

    public var body: some View {
        let dot = color ?? theme.palette.seed
        return ZStack {
            Circle().fill(dot.opacity(0.22)).frame(width: size * 2.1, height: size * 2.1)
            Circle().fill(dot).frame(width: size, height: size)
        }
        .frame(width: size * 2.1, height: size * 2.1)
        .accessibilityHidden(true)
    }
}

public extension View {
    /// Clips this view to the petal shape, mirroring for RTL. Reads the layout
    /// direction from the environment at the call site via a wrapper view.
    func sukoonPetalClip(
        largeRadius: CGFloat = SukoonRadius.lg,
        seedRadius: CGFloat = SukoonRadius.xs
    ) -> some View {
        modifier(SukoonPetalClipModifier(largeRadius: largeRadius, seedRadius: seedRadius))
    }
}

private struct SukoonPetalClipModifier: ViewModifier {
    @Environment(\.layoutDirection) private var layoutDirection
    let largeRadius: CGFloat
    let seedRadius: CGFloat

    func body(content: Content) -> some View {
        content.clipShape(
            PetalShape(largeRadius: largeRadius, seedRadius: seedRadius, layoutDirection: layoutDirection)
        )
    }
}
