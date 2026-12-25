// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI

/// Sukoon v20 — learned island surfaces (SwiftUI parity): the weekly
/// heatmap that shows what the island learned, and the calm proactive
/// card/pill that offers an activity at its usual slot. Frosted glass,
/// black island, petal corners, gold seed, no glow, Arabic RTL first.
///
/// ```swift
/// SukoonWeeklyHeatmap(pattern: pattern, kind: "timer")
/// if let next = pattern.proactiveSuggestion(kinds: ["timer"]) {
///     SukoonProactiveIslandCard(suggestion: next, title: "المؤقّت")
/// }
/// ```
private enum LearnedIslandColors {
    static let olive = Color(hex: 0x54705F)
    static let gold = Color(hex: 0xC9A45C)
    static let islandBlack = Color(hex: 0x101410)
    static let islandInk = Color(hex: 0xF4F1E6)
}

/// Weekly affinity heatmap for one island `kind`: 7 weekday rows × 6
/// day-phase columns, olive intensity = learned affinity, gold seed on
/// the peak slot.
public struct SukoonWeeklyHeatmap: View {
    @Environment(\.sukoonTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    private let pattern: SukoonWeeklyPattern
    private let kind: String
    private let title: String
    private let now: Date

    public init(
        pattern: SukoonWeeklyPattern,
        kind: String,
        title: String = "نمط الأسبوع",
        now: Date = Date()
    ) {
        self.pattern = pattern
        self.kind = kind
        self.title = title
        self.now = now
    }

    public var body: some View {
        let palette = theme.palette
        let grid = pattern.heatmap(kind: kind, now: now)
        let peak = pattern.peakCell(kind: kind, now: now)
        VStack(alignment: .leading, spacing: SukoonSpacing.sm) {
            HStack(spacing: SukoonSpacing.xs) {
                SeedDot(size: 8)
                Text(title)
                    .sukoonFont(.label)
                    .foregroundStyle(palette.onSurface)
                Spacer()
                Text(
                    peak.map {
                        "الأقوى: \($0.phase.arabicLabel) \(sukoonWeekdayLabelsAr[$0.weekday - 1])"
                    } ?? "بيتعلّم بهدوء"
                )
                .sukoonFont(.caption)
                .foregroundStyle(palette.muted)
            }
            HStack(spacing: 4) {
                Color.clear.frame(width: 52, height: 1)
                ForEach(SukoonDayPhase.allCases, id: \.self) { phase in
                    Text(phase.arabicLabel)
                        .sukoonFont(.caption)
                        .foregroundStyle(palette.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            ForEach(Array(grid.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: 4) {
                    Text(sukoonWeekdayLabelsAr[rowIndex])
                        .sukoonFont(.caption)
                        .foregroundStyle(palette.muted)
                        .frame(width: 52, alignment: .leading)
                    ForEach(Array(row.enumerated()), id: \.offset) { colIndex, affinity in
                        let isPeak = peak?.weekday == rowIndex + 1
                            && peak?.phase == SukoonDayPhase.allCases[colIndex]
                        ZStack {
                            RoundedRectangle(cornerRadius: 7)
                                .fill(
                                    affinity <= 0
                                        ? palette.muted.opacity(0.10)
                                        : LearnedIslandColors.olive
                                            .opacity(0.14 + 0.72 * affinity)
                                )
                            if isPeak {
                                Circle()
                                    .fill(LearnedIslandColors.gold)
                                    .frame(width: 7, height: 7)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 22)
                    }
                }
            }
            Text("كل خلية = قد إيه الجزيرة اتعلمت إن النشاط ده يهمك في الوقت ده. التعلّم محلي وبيضعف بعد أسبوعين من غير استخدام.")
                .sukoonFont(.caption)
                .foregroundStyle(palette.muted)
        }
        .padding(18)
        .background {
            PetalShape(layoutDirection: layoutDirection)
                .fill(palette.surfaceContainerLow.opacity(0.72))
                .overlay {
                    PetalShape(layoutDirection: layoutDirection)
                        .stroke(Color.white.opacity(0.45), lineWidth: 1)
                }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            peak.map {
                "\(title): أقوى وقت \($0.phase.arabicLabel) \(sukoonWeekdayLabelsAr[$0.weekday - 1]) بنسبة \(Int(($0.affinity * 100).rounded()))٪"
            } ?? "\(title): لسه مفيش نمط متعلّم"
        )
    }
}

/// Calm proactive offer: the black island surfaces `suggestion` with its
/// Arabic reason and two quiet choices. Nothing here glows or nags —
/// one suggestion, explained, dismissible.
public struct SukoonProactiveIslandCard: View {
    @Environment(\.layoutDirection) private var layoutDirection
    private let suggestion: SukoonProactiveSuggestion
    private let title: String
    private let acceptLabel: String
    private let dismissLabel: String
    private let onAccept: () -> Void
    private let onDismiss: () -> Void

    public init(
        suggestion: SukoonProactiveSuggestion,
        title: String,
        acceptLabel: String = "افتحها دلوقتي",
        dismissLabel: String = "مش دلوقتي",
        onAccept: @escaping () -> Void = {},
        onDismiss: @escaping () -> Void = {}
    ) {
        self.suggestion = suggestion
        self.title = title
        self.acceptLabel = acceptLabel
        self.dismissLabel = dismissLabel
        self.onAccept = onAccept
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: SukoonSpacing.sm) {
            HStack(spacing: SukoonSpacing.sm) {
                SeedDot(size: 9)
                Text(title)
                    .sukoonFont(.label)
                    .foregroundStyle(LearnedIslandColors.islandInk)
                Spacer()
                Text("\(Int((suggestion.score * 100).rounded()))٪")
                    .sukoonFont(.label)
                    .foregroundStyle(LearnedIslandColors.gold)
            }
            Text(
                suggestion.reasonAr
                    + (suggestion.isNow ? " — وده وقتها دلوقتي." : " — هنفكّرك بهدوء وقتها.")
            )
            .sukoonFont(.bodySmall)
            .foregroundStyle(LearnedIslandColors.islandInk.opacity(0.78))
            HStack(spacing: SukoonSpacing.xs) {
                Button(action: onAccept) {
                    Text(acceptLabel)
                        .sukoonFont(.label)
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background { Capsule().fill(LearnedIslandColors.olive) }
                }
                Button(action: onDismiss) {
                    Text(dismissLabel)
                        .sukoonFont(.label)
                        .foregroundStyle(LearnedIslandColors.islandInk.opacity(0.85))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background {
                            Capsule().stroke(
                                LearnedIslandColors.islandInk.opacity(0.28),
                                lineWidth: 1
                            )
                        }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { PetalShape(layoutDirection: layoutDirection).fill(LearnedIslandColors.islandBlack) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title). \(suggestion.reasonAr)")
    }
}

/// Compact learned island pill: black capsule with the gold seed and the
/// suggestion's reason — the proactive twin of the `sukoonIsland` pill.
public struct SukoonLearnedIslandPill: View {
    private let suggestion: SukoonProactiveSuggestion
    private let title: String
    private let onTap: () -> Void

    public init(
        suggestion: SukoonProactiveSuggestion,
        title: String,
        onTap: @escaping () -> Void = {}
    ) {
        self.suggestion = suggestion
        self.title = title
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: 9) {
                SeedDot(size: 8)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .sukoonFont(.label)
                        .foregroundStyle(LearnedIslandColors.islandInk)
                    Text(suggestion.reasonAr)
                        .sukoonFont(.caption)
                        .foregroundStyle(LearnedIslandColors.islandInk.opacity(0.72))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background { Capsule().fill(LearnedIslandColors.islandBlack) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title). \(suggestion.reasonAr)")
    }
}
