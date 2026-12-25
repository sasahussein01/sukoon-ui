// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Glass v5 + Island v5 (v16 parity) — calm frosted glass material, backdrop
/// wash, seed dock and the black island pill. Values mirror sukoon-tokens
/// `glass` / `island` (tokens.json), shared with web, React Native and
/// Compose. Petal + gold seed, no glow.
///
/// Blur tiers map to system materials (the native frost): light-glass
/// (10) → `.ultraThinMaterial`, standard (18) → `.thinMaterial`,
/// strong (26) → `.regularMaterial`, each washed with the token tint.
/// Reduce Transparency is honored automatically: glass degrades to the
/// solid token tint.
///
/// Verification: review-only in the Sukoon build environment (no Swift
/// toolchain there); compile in Xcode / `swift build` on a Mac.
public enum SukoonGlass {
    public static let blurLight: CGFloat = 10
    public static let blurStandard: CGFloat = 18
    public static let blurStrong: CGFloat = 26
    public static let saturate: Double = 1.3
    public static let petalLarge: CGFloat = 30
    public static let petalSeed: CGFloat = 12
    public static let petalSmallLarge: CGFloat = 20
    public static let petalSmallSeed: CGFloat = 9

    public enum Light {
        public static let tint = Color(hex: 0xFFFFFB, opacity: 0.62)
        public static let tintSoft = Color(hex: 0xFFFFFB, opacity: 0.44)
        public static let tintStrong = Color(hex: 0xFFFFFB, opacity: 0.86)
        public static let ink = Color(hex: 0x15231A)
        public static let inkSoft = Color(hex: 0x41543F)
        public static let edge = Color(hex: 0xFFFFFF, opacity: 0.95)
        public static let edgeDim = Color(hex: 0x344A38, opacity: 0.3)
        public static let olive = Color(hex: 0x39513F)
        public static let oliveDeep = Color(hex: 0x2C4032)
        public static let seed = Color(hex: 0xC49A52)
        public static let seedTint = Color(hex: 0xC49A52, opacity: 0.14)
        public static let seedTintStrong = Color(hex: 0xC49A52, opacity: 0.22)
        public static let solid = Color(hex: 0xFBF9F0)
        public static let solidSoft = Color(hex: 0xF4F1E4)
    }

    public enum Dark {
        public static let tint = Color(hex: 0x263026, opacity: 0.52)
        public static let tintSoft = Color(hex: 0x263026, opacity: 0.36)
        public static let tintStrong = Color(hex: 0x2A362A, opacity: 0.78)
        public static let ink = Color(hex: 0xECEADE)
        public static let inkSoft = Color(hex: 0xA9B3A2)
        public static let edge = Color(hex: 0xECEADE, opacity: 0.32)
        public static let edgeDim = Color.black.opacity(0.45)
        public static let olive = Color(hex: 0x46573F)
        public static let oliveDeep = Color(hex: 0x39482F)
        public static let seed = Color(hex: 0xCFA75F)
        public static let seedTint = Color(hex: 0xCFA75F, opacity: 0.14)
        public static let seedTintStrong = Color(hex: 0xCFA75F, opacity: 0.22)
        public static let solid = Color(hex: 0x232D21)
        public static let solidSoft = Color(hex: 0x1C251B)
    }

    public enum Midnight {
        public static let tint = Color(hex: 0x1E262E, opacity: 0.52)
        public static let tintStrong = Color(hex: 0x222B34, opacity: 0.78)
        public static let ink = Color(hex: 0xE8E9E2)
        public static let inkSoft = Color(hex: 0x9AA39C)
        public static let olive = Color(hex: 0x3E5142)
        public static let seed = Color(hex: 0xCFA75F)
        public static let solid = Color(hex: 0x1B222B)
        public static let solidSoft = Color(hex: 0x151C24)
    }
}

public enum SukoonGlassTone: Sendable {
    case `default`, strong, soft, light, seed, seedStrong
}

public enum SukoonGlassWash: Sendable {
    case ivory, sage, onyxOlive, midnight

    var colors: (top: Color, mid: Color, bottom: Color, sage: Color, sand: Color) {
        switch self {
        case .ivory:
            return (Color(hex: 0xEEF0E2), Color(hex: 0xF4F1E4), Color(hex: 0xE9ECDC),
                    Color(hex: 0xA8BEA4, opacity: 0.5), Color(hex: 0xE2D6B6, opacity: 0.55))
        case .sage:
            return (Color(hex: 0xE8EDDA), Color(hex: 0xEEF0E0), Color(hex: 0xDDE5CF),
                    Color(hex: 0x92AF91, opacity: 0.55), Color(hex: 0xDCD3B0, opacity: 0.5))
        case .onyxOlive:
            return (Color(hex: 0x1A2118), Color(hex: 0x141A13), Color(hex: 0x10150F),
                    Color(hex: 0x4A6042, opacity: 0.5), Color(hex: 0x605434, opacity: 0.34))
        case .midnight:
            return (Color(hex: 0x141A20), Color(hex: 0x0F1319), Color(hex: 0x0B0F13),
                    Color(hex: 0x3A4C58, opacity: 0.48), Color(hex: 0x465442, opacity: 0.36))
        }
    }
}

/// Quiet sage/ivory wash the glass floats over. Use as a background layer:
/// `ZStack { SukoonGlassBackdrop(wash: .ivory); content }`.
public struct SukoonGlassBackdrop: View {
    private let wash: SukoonGlassWash

    public init(wash: SukoonGlassWash = .ivory) {
        self.wash = wash
    }

    public var body: some View {
        let c = wash.colors
        return ZStack {
            LinearGradient(
                colors: [c.top, c.mid, c.bottom],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [c.sage, .clear], center: .topTrailing,
                startRadius: 0, endRadius: 420
            )
            RadialGradient(
                colors: [c.sand, .clear], center: .bottomLeading,
                startRadius: 0, endRadius: 420
            )
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private struct SukoonGlassModifier: ViewModifier {
    let tone: SukoonGlassTone
    let pill: Bool
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        let dark = colorScheme == .dark
        let shape = PetalShape(
            largeRadius: pill ? 999 : SukoonGlass.petalLarge,
            seedRadius: pill ? 999 : SukoonGlass.petalSeed,
            layoutDirection: layoutDirection
        )
        let tint: Color = {
            if reduceTransparency {
                switch tone {
                case .soft, .light:
                    return dark ? SukoonGlass.Dark.solidSoft : SukoonGlass.Light.solidSoft
                default:
                    return dark ? SukoonGlass.Dark.solid : SukoonGlass.Light.solid
                }
            }
            switch tone {
            case .strong, .seedStrong:
                return dark ? SukoonGlass.Dark.tintStrong : SukoonGlass.Light.tintStrong
            case .soft, .light:
                return dark ? SukoonGlass.Dark.tintSoft : SukoonGlass.Light.tintSoft
            case .default, .seed:
                return dark ? SukoonGlass.Dark.tint : SukoonGlass.Light.tint
            }
        }()
        let material: Material = {
            switch tone {
            case .light: return .ultraThinMaterial
            case .strong, .seedStrong: return .regularMaterial
            default: return .thinMaterial
            }
        }()
        return content
            .background {
                ZStack {
                    if !reduceTransparency {
                        shape.fill(material)
                    }
                    shape.fill(tint)
                    if tone == .seed || tone == .seedStrong {
                        shape.fill(
                            tone == .seedStrong
                                ? (dark ? SukoonGlass.Dark.seedTintStrong
                                        : SukoonGlass.Light.seedTintStrong)
                                : (dark ? SukoonGlass.Dark.seedTint
                                        : SukoonGlass.Light.seedTint)
                        )
                    }
                }
            }
            .overlay {
                shape.stroke(
                    dark ? SukoonGlass.Dark.edge : SukoonGlass.Light.edge,
                    lineWidth: 1
                )
            }
            .shadow(
                color: Color.black.opacity(dark ? 0.45 : 0.16),
                radius: tone == .soft || tone == .light ? 10 : 22, y: 10
            )
    }
}

public extension View {
    /// Calm frosted glass surface (v5): material + token tint + hairline
    /// edge, petal radius 30/12. `.light` is the light-glass tier;
    /// `.seed` / `.seedStrong` wash the gold seed tint into the glass.
    /// Honors Reduce Transparency with the solid token fallback.
    func sukoonGlass(tone: SukoonGlassTone = .default, pill: Bool = false) -> some View {
        modifier(SukoonGlassModifier(tone: tone, pill: pill))
    }
}

/// Glass card convenience: padded content on a `.sukoonGlass()` surface.
public struct SukoonGlassSurface<Content: View>: View {
    private let tone: SukoonGlassTone
    private let content: Content

    public init(tone: SukoonGlassTone = .default, @ViewBuilder content: () -> Content) {
        self.tone = tone
        self.content = content()
    }

    public var body: some View {
        content
            .padding(22)
            .sukoonGlass(tone: tone)
    }
}

/// One item in a ``SukoonGlassDock``.
public struct SukoonGlassDockItem<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String
    public let systemImage: String

    public init(id: ID, title: String, systemImage: String) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
    }
}

/// Floating glass dock: active item is the olive pill + gold seed dot.
/// Overlay it at the bottom of your content over a glass backdrop.
public struct SukoonGlassDock<ID: Hashable>: View {
    private let items: [SukoonGlassDockItem<ID>]
    @Binding private var selection: ID
    private let seedTint: Bool
    @Environment(\.colorScheme) private var colorScheme

    public init(
        items: [SukoonGlassDockItem<ID>],
        selection: Binding<ID>,
        seedTint: Bool = true
    ) {
        self.items = items
        self._selection = selection
        self.seedTint = seedTint
    }

    public var body: some View {
        let dark = colorScheme == .dark
        return HStack(spacing: 4) {
            ForEach(items) { item in
                let active = item.id == selection
                Button {
                    withAnimation(.sukoonTravel) { selection = item.id }
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 19, weight: active ? .semibold : .regular))
                        Text(item.title).font(.caption2.weight(.semibold))
                        if seedTint && active {
                            Circle()
                                .fill(dark ? SukoonGlass.Dark.seed : SukoonGlass.Light.seed)
                                .frame(width: 6, height: 6)
                        }
                    }
                    .foregroundStyle(
                        active
                            ? Color(hex: 0xF7F5EC)
                            : (dark ? SukoonGlass.Dark.inkSoft : SukoonGlass.Light.inkSoft)
                    )
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .frame(minHeight: 52)
                    .background {
                        if active {
                            Capsule().fill(
                                dark ? SukoonGlass.Dark.olive : SukoonGlass.Light.olive
                            )
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(active ? [.isSelected] : [])
            }
        }
        .padding(6)
        .sukoonGlass(tone: .default, pill: true)
    }
}

// MARK: - Island v5

public enum SukoonIslandStateKind: Sendable {
    case compact, expanded, split
}

public enum SukoonIslandKind: Sendable {
    case call, timer, charging, faceUnlock, share
    case recording, navigation, score, crypto, agent
}

/// Island v5 tokens (v16): one black pill, compact/expanded/split.
public enum SukoonIslandTokens {
    public static let background = Color(hex: 0x0A0D0A)
    public static let ink = Color(hex: 0xF4F2E9)
    public static let accept = Color(hex: 0x39513F)
    public static let decline = Color(hex: 0x7C352E)
    public static let danger = Color(hex: 0xE0655A)
    public static let ok = Color(hex: 0x8FBF8A)
    public static let warn = Color(hex: 0xD9B26A)
    public static let shareMeter = Color(hex: 0xA9C4A4)
    public static let compactMinHeight: CGFloat = 48
    public static let expandedWidth: CGFloat = 420
    public static let splitGap: CGFloat = 10
    public static let splitMinHeight: CGFloat = 40
    public static let avatar: CGFloat = 40
    public static let action: CGFloat = 42
    public static let meterHeight: CGFloat = 6
    public static let motion: Double = 0.38
}

/// Island v5 pill: ten live kinds on the one black pill. The queue/host
/// overlay remains ``SukoonIslandState`` + `.sukoonIsland(_:)`; this is the
/// declarative pill (web `.sk-island5` twin).
public struct SukoonIslandV5<ExpandedContent: View>: View {
    private let kind: SukoonIslandKind
    private let state: SukoonIslandStateKind
    private let title: String?
    private let subtitle: String?
    private let value: String?
    private let meter: Double?
    private let delta: String?
    private let deltaUp: Bool
    private let splitTitle: String?
    private let onAccept: (() -> Void)?
    private let onDecline: (() -> Void)?
    private let expandedContent: ExpandedContent
    @Environment(\.layoutDirection) private var layoutDirection

    public init(
        kind: SukoonIslandKind,
        state: SukoonIslandStateKind = .compact,
        title: String? = nil,
        subtitle: String? = nil,
        value: String? = nil,
        meter: Double? = nil,
        delta: String? = nil,
        deltaUp: Bool = true,
        splitTitle: String? = nil,
        onAccept: (() -> Void)? = nil,
        onDecline: (() -> Void)? = nil,
        @ViewBuilder expandedContent: () -> ExpandedContent = { EmptyView() }
    ) {
        self.kind = kind
        self.state = state
        self.title = title
        self.subtitle = subtitle
        self.value = value
        self.meter = meter
        self.delta = delta
        self.deltaUp = deltaUp
        self.splitTitle = splitTitle
        self.onAccept = onAccept
        self.onDecline = onDecline
        self.expandedContent = expandedContent()
    }

    public var body: some View {
        if state == .split {
            HStack(spacing: SukoonIslandTokens.splitGap) {
                pill(expanded: false)
                HStack(spacing: 10) {
                    SeedDot(size: 7)
                    if let splitTitle {
                        Text(splitTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SukoonIslandTokens.ink)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 7)
                .frame(minHeight: SukoonIslandTokens.splitMinHeight)
                .background { Capsule().fill(SukoonIslandTokens.background) }
            }
        } else {
            pill(expanded: state == .expanded)
        }
    }

    private func pill(expanded: Bool) -> some View {
        let shape = PetalShape(
            largeRadius: expanded ? SukoonGlass.petalLarge : 999,
            seedRadius: expanded ? SukoonGlass.petalSeed : 999,
            layoutDirection: layoutDirection
        )
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                leading
                VStack(alignment: .leading, spacing: 1) {
                    if let title {
                        Text(title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SukoonIslandTokens.ink)
                            .lineLimit(1)
                    }
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(SukoonIslandTokens.ink.opacity(0.66))
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 12)
                trailing
            }
            if let meter {
                meterBar(meter)
            }
            if expanded {
                expandedContent
            }
        }
        .padding(.horizontal, expanded ? 22 : 18)
        .padding(.vertical, expanded ? 20 : 9)
        .frame(
            minHeight: expanded ? nil : SukoonIslandTokens.compactMinHeight,
            alignment: .leading
        )
        .frame(maxWidth: expanded ? SukoonIslandTokens.expandedWidth : 560)
        .background {
            shape.fill(SukoonIslandTokens.background)
                .overlay { shape.stroke(Color.white.opacity(0.1), lineWidth: 1) }
                .shadow(color: Color.black.opacity(0.35), radius: 24, y: 12)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            [title, subtitle, value].compactMap { $0 }.joined(separator: "، ")
        )
    }

    @ViewBuilder
    private var leading: some View {
        switch kind {
        case .recording:
            Circle().fill(SukoonIslandTokens.danger).frame(width: 10, height: 10)
        case .faceUnlock:
            Image(systemName: "checkmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(SukoonIslandTokens.ink)
                .frame(width: 34, height: 34)
                .background { Circle().fill(SukoonIslandTokens.accept) }
        case .navigation:
            Image(systemName: "location.north.fill")
                .foregroundStyle(SukoonIslandTokens.ok)
                .scaleEffect(
                    x: layoutDirection == .rightToLeft ? -1 : 1, y: 1
                )
        default:
            SeedDot(size: 7)
        }
    }

    @ViewBuilder
    private var trailing: some View {
        if kind == .call && (onAccept != nil || onDecline != nil) {
            HStack(spacing: 8) {
                if let onDecline {
                    islandAction(
                        systemImage: "xmark",
                        background: SukoonIslandTokens.decline,
                        label: "رفض", action: onDecline
                    )
                }
                if let onAccept {
                    islandAction(
                        systemImage: "checkmark",
                        background: SukoonIslandTokens.accept,
                        label: "قبول", action: onAccept
                    )
                }
            }
        } else if let delta {
            Text(delta)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(
                    deltaUp ? SukoonIslandTokens.ok : SukoonIslandTokens.danger
                )
        } else if let value {
            Text(value)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(SukoonIslandTokens.ink)
        }
    }

    private func islandAction(
        systemImage: String, background: Color, label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .foregroundStyle(SukoonIslandTokens.ink)
                .frame(
                    width: SukoonIslandTokens.action,
                    height: SukoonIslandTokens.action
                )
                .background { Circle().fill(background) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func meterBar(_ meter: Double) -> some View {
        let fraction = min(100, max(0, meter)) / 100
        let fill: Color = {
            switch kind {
            case .charging: return SukoonIslandTokens.ok
            case .share: return SukoonIslandTokens.shareMeter
            default: return SukoonGlass.Light.seed
            }
        }()
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(SukoonIslandTokens.ink.opacity(0.18))
                Capsule().fill(fill).frame(width: geo.size.width * fraction)
            }
        }
        .frame(height: SukoonIslandTokens.meterHeight)
        .accessibilityValue("\(Int((fraction * 100).rounded()))٪")
    }
}
