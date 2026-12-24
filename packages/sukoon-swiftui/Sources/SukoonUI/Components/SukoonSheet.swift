// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Sheet presentation with Sukoon surface, large petal top corners and a
/// seed-dot drag indicator. Helpers:
///
/// ```swift
/// .sukoonSheet(isPresented: $showFilters) { FiltersView() }
/// .sukoonSheet(item: $selectedPlace) { place in PlaceDetail(place) }
/// ```
public extension View {
    func sukoonSheet<SheetContent: View>(
        isPresented: Binding<Bool>,
        detents: Set<PresentationDetent> = [.medium, .large],
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> SheetContent
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            SukoonSheetContainer { content() }
                .presentationDetents(detents)
        }
    }

    func sukoonSheet<Item: Identifiable, SheetContent: View>(
        item: Binding<Item?>,
        detents: Set<PresentationDetent> = [.medium, .large],
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Item) -> SheetContent
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss) { item in
            SukoonSheetContainer { content(item) }
                .presentationDetents(detents)
        }
    }
}

private struct SukoonSheetContainer<Content: View>: View {
    @Environment(\.sukoonTheme) private var theme
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: SukoonSpacing.xs) {
                Capsule()
                    .fill(theme.palette.outline)
                    .frame(width: 40, height: 5)
                SeedDot(size: 6)
            }
            .padding(.top, SukoonSpacing.sm)
            .padding(.bottom, SukoonSpacing.xs)
            .accessibilityHidden(true)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(theme.palette.surface)
        .presentationCornerRadius(SukoonRadius.xl)
        .presentationDragIndicator(.hidden)
    }
}

/// One action in a ``SukoonAlert``.
public struct SukoonAlertAction: Identifiable {
    public enum Role: Sendable { case normal, cancel, destructive }
    public let id = UUID()
    public let title: String
    public let role: Role
    public let action: () -> Void

    public init(_ title: String, role: Role = .normal, action: @escaping () -> Void = {}) {
        self.title = title
        self.role = role
        self.action = action
    }
}

/// Centered petal alert over a dimmed scrim, blooming from its seed corner.
/// Prefer this for branded confirmations; use the system `alert` for
/// destructive system-level prompts.
///
/// ```swift
/// .sukoonAlert(isPresented: $showDelete, title: "حذف العنصر؟",
///              message: "لا يمكن التراجع عن هذا الإجراء.",
///              actions: [SukoonAlertAction("إلغاء", role: .cancel),
///                        SukoonAlertAction("حذف", role: .destructive) { delete() }])
/// ```
public struct SukoonAlertModifier: ViewModifier {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Binding var isPresented: Bool
    let systemImage: String
    let title: String
    let message: String?
    let actions: [SukoonAlertAction]

    public func body(content: Content) -> some View {
        content.overlay {
            if isPresented {
                ZStack {
                    theme.palette.scrim.opacity(0.38)
                        .ignoresSafeArea()
                        .onTapGesture { dismiss() }
                    alertCard
                        .padding(SukoonSpacing.xl)
                        .transition(.sukoonBloom)
                }
            }
        }
        .animation(.sukoonBloom, value: isPresented)
    }

    private var alertCard: some View {
        let palette = theme.palette
        let shape = PetalShape.large(layoutDirection: layoutDirection)
        return VStack(spacing: SukoonSpacing.md) {
            ZStack {
                PetalShape.small(layoutDirection: layoutDirection)
                    .fill(palette.primaryContainer)
                    .frame(width: 56, height: 56)
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(palette.onPrimaryContainer)
            }
            VStack(spacing: SukoonSpacing.xs) {
                Text(title)
                    .sukoonFont(.title)
                    .foregroundStyle(palette.onSurface)
                    .multilineTextAlignment(.center)
                if let message {
                    Text(message)
                        .sukoonFont(.bodySmall)
                        .foregroundStyle(palette.muted)
                        .multilineTextAlignment(.center)
                }
            }
            VStack(spacing: SukoonSpacing.xs) {
                ForEach(actions) { action in
                    Button(action.title) {
                        dismiss()
                        action.action()
                    }
                    .buttonStyle(SukoonButtonStyle(
                        buttonVariant(for: action.role),
                        fullWidth: true,
                        foregroundOverride: action.role == .destructive ? palette.error : nil
                    ))
                }
            }
        }
        .padding(SukoonSpacing.xl)
        .frame(maxWidth: 380)
        .background { shape.fill(palette.surfaceContainerLowest) }
        .overlay { shape.stroke(palette.outlineVariant, lineWidth: 1) }
        .shadow(color: palette.shadowColor, radius: SukoonElevation.overlay, y: 16)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private func buttonVariant(for role: SukoonAlertAction.Role) -> SukoonButtonVariant {
        switch role {
        case .normal: return .primary
        case .cancel: return .ghost
        case .destructive: return .secondary
        }
    }

    private func dismiss() {
        withAnimation(.sukoonQuick) { isPresented = false }
    }
}

public extension View {
    func sukoonAlert(
        isPresented: Binding<Bool>,
        systemImage: String = "leaf.fill",
        title: String,
        message: String? = nil,
        actions: [SukoonAlertAction]
    ) -> some View {
        modifier(SukoonAlertModifier(
            isPresented: isPresented, systemImage: systemImage,
            title: title, message: message, actions: actions
        ))
    }
}
