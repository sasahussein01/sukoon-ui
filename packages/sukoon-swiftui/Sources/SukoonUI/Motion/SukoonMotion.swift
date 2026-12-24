// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Seed Bloom motion: anticipation, bloom, settle. Elements contract toward
/// their seed point, unfold like a petal, then settle elastically in shape
/// only — never bouncing position. Durations mirror `SukoonMotion` in the
/// Flutter package (140 / 320 / 460 / 380 / 180 ms).
public enum SukoonMotion {
    public static let anticipation: Double = 0.14
    public static let bloom: Double = 0.32
    public static let settle: Double = 0.46
    public static let travel: Double = 0.38
    public static let quick: Double = 0.18
}

public extension Animation {
    /// Signature bloom: a spring with a gentle shape overshoot, matching the
    /// Flutter cubic (0.22, 1.36, 0.36, 1) settle.
    static var sukoonBloom: Animation {
        .spring(response: SukoonMotion.settle, dampingFraction: 0.72, blendDuration: 0.08)
    }

    /// Calm travel for elements moving across the screen,
    /// cubic (0.65, 0, 0.2, 1).
    static var sukoonTravel: Animation {
        .timingCurve(0.65, 0, 0.2, 1, duration: SukoonMotion.travel)
    }

    /// Soft clay press, cubic (0.34, 1.4, 0.64, 1) approximated by a spring.
    static var sukoonPress: Animation {
        .spring(response: 0.28, dampingFraction: 0.62, blendDuration: 0.04)
    }

    /// Quick fade/slide for small state changes.
    static var sukoonQuick: Animation {
        .easeInOut(duration: SukoonMotion.quick)
    }
}

/// Entrance modifier: the view blooms from its seed corner (bottom-leading,
/// mirrored in RTL) — scaling up from 0.92, rising 10pt and fading in with
/// the bloom spring. Honors Reduce Motion by fading only.
public struct SukoonBloomInModifier: ViewModifier {
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let delay: Double
    @State private var appeared = false

    public init(delay: Double = 0) {
        self.delay = delay
    }

    public func body(content: Content) -> some View {
        let anchor: UnitPoint = layoutDirection == .rightToLeft ? .bottomTrailing : .bottomLeading
        return content
            .opacity(appeared ? 1 : 0)
            .scaleEffect(reduceMotion || appeared ? 1 : 0.92, anchor: anchor)
            .offset(y: reduceMotion || appeared ? 0 : 10)
            .onAppear {
                withAnimation(.sukoonBloom.delay(delay)) { appeared = true }
            }
    }
}

public extension View {
    /// Blooms this view in from its seed corner when it appears.
    /// Stagger siblings with increasing `delay` values (0, 0.05, 0.10, ...).
    func sukoonBloomIn(delay: Double = 0) -> some View {
        modifier(SukoonBloomInModifier(delay: delay))
    }
}

public extension AnyTransition {
    /// Insertion blooms from the seed corner; removal fades quickly.
    static var sukoonBloom: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.92, anchor: .bottomLeading)
                .combined(with: .opacity)
                .combined(with: .offset(y: 10)),
            removal: .opacity
        )
    }
}
