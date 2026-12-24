// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Petal text field with label, leading icon, focus ring in primary, and an
/// error state with message. Supports secure entry with a visibility toggle.
public struct SukoonTextField: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let label: String?
    private let placeholder: String
    private let systemImage: String?
    private let isSecure: Bool
    private let errorMessage: String?
    @Binding private var text: String
    @FocusState private var isFocused: Bool
    @State private var isRevealed = false

    public init(
        _ label: String? = nil,
        placeholder: String = "",
        systemImage: String? = nil,
        isSecure: Bool = false,
        errorMessage: String? = nil,
        text: Binding<String>
    ) {
        self.label = label
        self.placeholder = placeholder
        self.systemImage = systemImage
        self.isSecure = isSecure
        self.errorMessage = errorMessage
        self._text = text
    }

    public var body: some View {
        let palette = theme.palette
        let shape = PetalShape.small(layoutDirection: layoutDirection)
        let borderColor = errorMessage != nil
            ? palette.error
            : (isFocused ? palette.primary : palette.outlineVariant)
        return VStack(alignment: .leading, spacing: SukoonSpacing.xs) {
            if let label {
                Text(label)
                    .sukoonFont(.label)
                    .foregroundStyle(palette.onSurface)
            }
            HStack(spacing: SukoonSpacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(isFocused ? palette.primary : palette.muted)
                }
                field
                    .sukoonFont(.body)
                    .foregroundStyle(palette.onSurface)
                    .focused($isFocused)
                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(palette.muted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
                }
            }
            .padding(.horizontal, SukoonSpacing.md)
            .frame(minHeight: 54)
            .background { shape.fill(palette.surfaceContainerLow) }
            .overlay { shape.stroke(borderColor, lineWidth: isFocused || errorMessage != nil ? 1.5 : 1) }
            .animation(.sukoonQuick, value: isFocused)
            if let errorMessage {
                HStack(spacing: SukoonSpacing.xxs) {
                    Image(systemName: "exclamationmark.circle.fill")
                    Text(errorMessage)
                }
                .sukoonFont(.caption)
                .foregroundStyle(palette.error)
            }
        }
    }

    @ViewBuilder
    private var field: some View {
        if isSecure && !isRevealed {
            SecureField(placeholder, text: $text)
        } else {
            TextField(placeholder, text: $text)
                #if os(iOS)
                .textInputAutocapitalization(isSecure ? .never : .sentences)
                .autocorrectionDisabled(isSecure)
                #endif
        }
    }
}

/// Pill search bar with clear button and optional cancel action.
public struct SukoonSearchBar: View {
    @Environment(\.sukoonTheme) private var theme
    private let placeholder: String
    private let onCancel: (() -> Void)?
    @Binding private var text: String
    @FocusState private var isFocused: Bool

    public init(
        placeholder: String = "بحث",
        text: Binding<String>,
        onCancel: (() -> Void)? = nil
    ) {
        self.placeholder = placeholder
        self._text = text
        self.onCancel = onCancel
    }

    public var body: some View {
        let palette = theme.palette
        return HStack(spacing: SukoonSpacing.sm) {
            HStack(spacing: SukoonSpacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(palette.muted)
                TextField(placeholder, text: $text)
                    .sukoonFont(.body)
                    .foregroundStyle(palette.onSurface)
                    .focused($isFocused)
                    #if os(iOS)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    #endif
                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(palette.muted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, SukoonSpacing.md)
            .frame(minHeight: 46)
            .background { Capsule().fill(palette.surfaceContainer) }
            .overlay {
                Capsule().stroke(isFocused ? palette.primary : .clear, lineWidth: 1.5)
            }
            if let onCancel, isFocused || !text.isEmpty {
                Button("إلغاء") {
                    text = ""
                    isFocused = false
                    onCancel()
                }
                .sukoonFont(.label)
                .foregroundStyle(palette.primary)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.sukoonQuick, value: isFocused)
        .animation(.sukoonQuick, value: text.isEmpty)
    }
}

/// One-time-code field: petal digit boxes over a hidden text field. Filters
/// to digits, blooms the active box, and calls `onComplete` when full.
/// Digits always lay out left-to-right, even in RTL, as codes require.
public struct SukoonOTPField: View {
    @Environment(\.sukoonTheme) private var theme
    private let length: Int
    private let onComplete: ((String) -> Void)?
    @Binding private var code: String
    @FocusState private var isFocused: Bool

    public init(
        length: Int = 6,
        code: Binding<String>,
        onComplete: ((String) -> Void)? = nil
    ) {
        self.length = max(1, length)
        self._code = code
        self.onComplete = onComplete
    }

    public var body: some View {
        let palette = theme.palette
        return ZStack {
            TextField("", text: $code)
                .focused($isFocused)
                .opacity(0.01)
                .frame(width: 1, height: 1)
                #if os(iOS)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                #endif
                .onChange(of: code) { _, newValue in
                    let digits = String(newValue.filter(\.isNumber).prefix(length))
                    if digits != newValue { code = digits }
                    if digits.count == length { onComplete?(digits) }
                }
            HStack(spacing: SukoonSpacing.xs) {
                ForEach(0..<length, id: \.self) { index in
                    digitBox(index: index, palette: palette)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            .contentShape(Rectangle())
            .onTapGesture { isFocused = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Verification code")
        .accessibilityValue(code.isEmpty ? "Empty" : "\(code.count) of \(length) digits entered")
    }

    private func digitBox(index: Int, palette: SukoonPalette) -> some View {
        let digits = Array(code)
        let isActive = isFocused && index == min(digits.count, length - 1)
        let shape = PetalShape.small()
        return ZStack {
            shape.fill(palette.surfaceContainerLow)
            shape.stroke(
                isActive ? palette.primary : palette.outlineVariant,
                lineWidth: isActive ? 1.5 : 1
            )
            if index < digits.count {
                Text(String(digits[index]))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(palette.onSurface)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            } else if isActive {
                SeedDot(size: 6)
            }
        }
        .frame(width: 48, height: 58)
        .scaleEffect(isActive ? 1.05 : 1)
        .animation(.sukoonPress, value: isActive)
        .animation(.sukoonBloom, value: code)
    }
}
