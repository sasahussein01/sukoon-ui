// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import Foundation

/// Sukoon v24 — delivery-time prediction + morning/evening summary
/// decision layer (SwiftUI parity).
///
/// Mirrors Flutter v24 / web `v24.ts`: per-channel open-hour
/// histograms with 0.92/day decay predict the calmest 2-hour
/// delivery window outside quiet hours; urgent is never held.
/// Morning unlock-read is a state machine the app drives with its
/// own speech synthesizer; evening summary builds Arabic headline +
/// spoken text. Frosted glass, black island, petal, gold seed,
/// no glow, Arabic RTL first.
///
/// Honest level: review-only in this repo (no Swift toolchain here);
/// learning is local and deterministic, no cloud model.
public struct SukoonChannelOpenStatsV24 {
    public let channelId: String
    public private(set) var openByHour = [Double](repeating: 0, count: 24)
    public private(set) var dismissByHour = [Double](repeating: 0, count: 24)
    public private(set) var totalOpens = 0.0
    public private(set) var totalDismisses = 0.0

    public init(channelId: String) { self.channelId = channelId }

    public mutating func recordOpen(hour: Int, daysAgo: Double = 0) {
        let w = pow(0.92, max(0, daysAgo))
        openByHour[((hour % 24) + 24) % 24] += w
        totalOpens += w
    }

    public mutating func recordDismiss(hour: Int, daysAgo: Double = 0) {
        let w = pow(0.92, max(0, daysAgo))
        dismissByHour[((hour % 24) + 24) % 24] += w
        totalDismisses += w
    }
}

public struct SukoonDeliveryWindowV24 {
    public let startHour: Int
    public let endHour: Int
    public let confidence: Double
    public let reasonAr: String
}

public func sukoonPredictBestWindowV24(
    _ stats: SukoonChannelOpenStatsV24,
    quietStartHour: Int = 23,
    quietEndHour: Int = 7
) -> SukoonDeliveryWindowV24 {
    func inQuiet(_ h: Int) -> Bool {
        quietStartHour <= quietEndHour
            ? (h >= quietStartHour && h < quietEndHour)
            : (h >= quietStartHour || h < quietEndHour)
    }
    var bestHour = 9
    var bestScore = -Double.infinity
    for h in 0..<24 {
        if inQuiet(h) || inQuiet((h + 1) % 24) { continue }
        let score = stats.openByHour[h] + stats.openByHour[(h + 1) % 24]
            - 0.7 * (stats.dismissByHour[h] + stats.dismissByHour[(h + 1) % 24])
        if score > bestScore {
            bestScore = score
            bestHour = h
        }
    }
    let evidence = stats.totalOpens + stats.totalDismisses
    return SukoonDeliveryWindowV24(
        startHour: bestHour,
        endHour: (bestHour + 2) % 24,
        confidence: min(0.95, evidence / (evidence + 6)),
        reasonAr: evidence < 3
            ? "لسه بنتعلم عاداتك، فاخترنا وقت هادئ افتراضي"
            : "بتفتح النوع ده غالبًا حوالين الساعة \(bestHour)")
}

public enum SukoonUnlockReadStateV24 {
    case locked, unlocking, reading, paused, done
}

/// Morning summary unlock-read session; app supplies TTS + unlock.
public struct SukoonUnlockReadSessionV24 {
    public let items: [String]
    public private(set) var state: SukoonUnlockReadStateV24 = .locked
    public private(set) var index = 0

    public init(items: [String]) { self.items = items }

    public mutating func unlock() {
        if state == .locked { state = .unlocking }
    }

    public mutating func beginReading() {
        if state == .unlocking || state == .paused {
            state = items.isEmpty ? .done : .reading
        }
    }

    public var currentItem: String? {
        state == .reading && index < items.count ? items[index] : nil
    }

    public mutating func advance() {
        guard state == .reading else { return }
        index += 1
        if index >= items.count { state = .done }
    }

    public mutating func pause() {
        if state == .reading { state = .paused }
    }
}

public struct SukoonEveningSummaryV24 {
    public let headlineAr: String
    public let spokenAr: String
    public let unreadTotal: Int
    public let calmScore: Int
}

public func sukoonBuildEveningSummaryV24(
    doneToday: [String],
    tomorrow: [String],
    unreadByChannel: [String: Int],
    windDownAr: String = "اقفل اليوم على مهل، وتصبح على خير"
) -> SukoonEveningSummaryV24 {
    let unreadTotal = unreadByChannel.values.reduce(0, +)
    let calmScore = max(0, min(100, 70 + doneToday.count * 6 - unreadTotal * 2))
    let headline = doneToday.isEmpty
        ? "يومك خلص بهدوء"
        : "خلصت \(doneToday.count) حاجات النهاردة، يوم هادئ"
    var parts = [headline]
    if !tomorrow.isEmpty { parts.append("بكرة عندك: \(tomorrow.joined(separator: "، "))") }
    if unreadTotal > 0 { parts.append("وفيه \(unreadTotal) إشعار مستني ملخص الصباح") }
    parts.append(windDownAr)
    return SukoonEveningSummaryV24(
        headlineAr: headline,
        spokenAr: parts.joined(separator: ". "),
        unreadTotal: unreadTotal,
        calmScore: calmScore)
}
