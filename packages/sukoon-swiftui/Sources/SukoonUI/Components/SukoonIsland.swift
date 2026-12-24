// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Content shown inside the Sukoon Island — the in-app echo of the Dynamic
/// Island: a dark pill that blooms down from the top edge with an icon,
/// title, optional message, and the golden seed dot.
public struct SukoonIslandContent: Identifiable, Equatable {
    public let id = UUID()
    public var systemImage: String
    public var title: String
    public var message: String?
    /// Seconds before auto-dismiss; `nil` keeps it until dismissed.
    public var duration: Double?

    public init(
        systemImage: String = "leaf.fill",
        title: String,
        message: String? = nil,
        duration: Double? = 3.5
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.duration = duration
    }
}

/// Observable island state. Create one at the app root, attach it with
/// `sukoonIsland(_:)`, and call `show(...)` from anywhere:
///
/// ```swift
/// @StateObject private var island = SukoonIslandState()
/// // ...
/// ContentView().sukoonIsland(island)
/// island.show(title: "تم الحفظ", message: "كل شيء في مكانه")
/// ```
@MainActor
public final class SukoonIslandState: ObservableObject {
    @Published public private(set) var content: SukoonIslandContent?
    private var dismissTask: Task<Void, Never>?

    public init() {}

    public func show(_ content: SukoonIslandContent) {
        dismissTask?.cancel()
        withAnimation(.sukoonBloom) { self.content = content }
        if let duration = content.duration {
            dismissTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                guard !Task.isCancelled else { return }
                self?.dismiss()
            }
        }
    }

    public func show(
        systemImage: String = "leaf.fill",
        title: String,
        message: String? = nil,
        duration: Double? = 3.5
    ) {
        show(SukoonIslandContent(
            systemImage: systemImage, title: title, message: message, duration: duration
        ))
    }

    public func dismiss() {
        dismissTask?.cancel()
        dismissTask = nil
        withAnimation(.sukoonTravel) { content = nil }
    }
}

private struct SukoonIslandModifier: ViewModifier {
    @ObservedObject var state: SukoonIslandState
    @Environment(\.sukoonTheme) private var theme

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let island = state.content {
                islandPill(island)
                    .padding(.horizontal, SukoonSpacing.lg)
                    .padding(.top, SukoonSpacing.xs)
                    .transition(
                        .move(edge: .top)
                            .combined(with: .scale(scale: 0.8, anchor: .top))
                            .combined(with: .opacity)
                    )
                    .onTapGesture { state.dismiss() }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(island.message.map { "\(island.title). \($0)" } ?? island.title)
            }
        }
        .animation(.sukoonBloom, value: state.content?.id)
    }

    private func islandPill(_ island: SukoonIslandContent) -> some View {
        let palette = theme.palette
        return HStack(spacing: SukoonSpacing.sm) {
            Image(systemName: island.systemImage)
                .foregroundStyle(palette.inversePrimary)
                .frame(width: 34, height: 34)
                .background { Circle().fill(palette.onInverseSurface.opacity(0.14)) }
            VStack(alignment: .leading, spacing: 1) {
                Text(island.title)
                    .sukoonFont(.label)
                    .foregroundStyle(palette.onInverseSurface)
                    .lineLimit(1)
                if let message = island.message {
                    Text(message)
                        .sukoonFont(.caption)
                        .foregroundStyle(palette.onInverseSurface.opacity(0.75))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: SukoonSpacing.sm)
            SeedDot(size: 7)
        }
        .padding(.horizontal, SukoonSpacing.md)
        .padding(.vertical, SukoonSpacing.sm)
        .frame(maxWidth: 420)
        .background {
            Capsule()
                .fill(palette.inverseSurface)
                .shadow(color: palette.shadowColor, radius: SukoonElevation.overlay, y: 10)
        }
    }
}

public extension View {
    /// Attaches the Sukoon Island overlay, driven by `state`.
    func sukoonIsland(_ state: SukoonIslandState) -> some View {
        modifier(SukoonIslandModifier(state: state))
    }
}
