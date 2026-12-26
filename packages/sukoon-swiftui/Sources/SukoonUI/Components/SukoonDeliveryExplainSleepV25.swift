// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import Foundation

/// Sukoon v25 — delivery explanation + sleep continuity decision layer
/// (SwiftUI parity).
///
/// Simplified parity of Flutter v25 (`SukoonDeliveryExplanation`,
/// `SukoonNightContinuity`) and web `v25-interactive.html` — same
/// decision shape and Arabic, fewer factors than the Flutter engine:
///  * **Delivery explain** — every deliver/digest/hold decision breaks
///    into weighted Arabic factors (habit, quiet hours, urgency,
///    channel trust) whose bar fractions explain the shown score, so
///    the user sees *why*, not just *what*. Urgent is never held,
///    whatever the score says.
///  * **Sleep continuity** — per-night minutes + awakenings become a
///    0–100 continuity score, a ≥7h streak, a 7-night average and a
///    trend versus the previous week, with a calm Arabic headline and
///    a wind-down suggestion. Missing nights are reported as missing,
///    never invented.
///
/// Frosted glass, black island, petal, gold seed, no glow, Arabic RTL
/// first. Honest level: review-only in this repo (no Swift toolchain
/// here — see V25 notes); learning is local and deterministic, no
/// cloud model, and sleep numbers are whatever the app's health
/// source (e.g. HealthKit) supplies — this layer scores them, it does
/// not measure sleep.

public enum SukoonDeliveryActionV25 {
    case deliverNow, digest, holdQuiet
}

public struct SukoonExplainFactorV25 {
    public let id: String
    public let labelAr: String
    /// Signed contribution to the score, -1...1.
    public let weight: Double
    public let detailAr: String

    /// Bar length for the UI: |weight| clamped to 0...1.
    public var barFraction: Double { min(1, abs(weight)) }
    public var pushesToDeliver: Bool { weight >= 0 }
}

public struct SukoonDeliveryExplanationV25 {
    public let action: SukoonDeliveryActionV25
    /// 0...1 deliver-now score before the urgent override.
    public let score: Double
    public let factors: [SukoonExplainFactorV25]
    public let headlineAr: String
}

/// Explain one delivery decision.
///
/// - Parameters:
///   - habitScore: 0...1 learned open-likelihood for this hour/channel
///     (v24 predictor confidence shape).
///   - inQuietHours: whether now is inside the quiet window.
///   - urgent: urgent notifications always deliver now.
///   - channelTrust: 0...1 user-kept trust for the channel (1 = VIP).
public func sukoonExplainDeliveryV25(
    habitScore: Double,
    inQuietHours: Bool,
    urgent: Bool,
    channelTrust: Double
) -> SukoonDeliveryExplanationV25 {
    let habit = max(0, min(1, habitScore))
    let trust = max(0, min(1, channelTrust))
    let factors: [SukoonExplainFactorV25] = [
        SukoonExplainFactorV25(
            id: "habit",
            labelAr: "عادتك",
            weight: (habit - 0.5) * 0.9,
            detailAr: habit >= 0.5
                ? "بتفتح النوع ده في الوقت ده غالبًا"
                : "نادرًا ما بتفتح النوع ده دلوقتي"),
        SukoonExplainFactorV25(
            id: "quiet",
            labelAr: "ساعات الهدوء",
            weight: inQuietHours ? -0.55 : 0.10,
            detailAr: inQuietHours
                ? "إحنا في وقت الهدوء اللي اخترته"
                : "برّه ساعات الهدوء"),
        SukoonExplainFactorV25(
            id: "trust",
            labelAr: "ثقة القناة",
            weight: (trust - 0.5) * 0.6,
            detailAr: trust >= 0.8
                ? "قناة مهمة عندك"
                : (trust <= 0.3
                    ? "قناة بتتجاهلها غالبًا"
                    : "قناة عادية عندك")),
        SukoonExplainFactorV25(
            id: "urgency",
            labelAr: "الأهمية",
            weight: urgent ? 1.0 : 0.0,
            detailAr: urgent
                ? "عاجل — بيعدّي دايمًا مهما كان الوقت"
                : "مش عاجل، يقدر يستنى بهدوء"),
    ]
    let score = max(0, min(1, 0.5 + factors
        .filter { $0.id != "urgency" }
        .reduce(0) { $0 + $1.weight }))
    let action: SukoonDeliveryActionV25
    if urgent {
        action = .deliverNow
    } else if inQuietHours && score < 0.75 {
        action = .holdQuiet
    } else if score >= 0.55 {
        action = .deliverNow
    } else {
        action = .digest
    }
    let headline: String
    switch action {
    case .deliverNow:
        headline = urgent
            ? "وصل دلوقتي لأنه عاجل"
            : "وصل دلوقتي — وقت مناسب ليك"
    case .holdQuiet:
        headline = "مستني لبعد ساعات الهدوء عشان ما يزعجكش"
    case .digest:
        headline = "هيوصلك في ملخص هادئ بدل ما يقطع يومك"
    }
    return SukoonDeliveryExplanationV25(
        action: action, score: score, factors: factors,
        headlineAr: headline)
}

/// One night as supplied by the app's health source.
public struct SukoonSleepNightV25 {
    public let labelAr: String
    public let sleepMinutes: Int
    public let awakenings: Int

    public init(labelAr: String, sleepMinutes: Int, awakenings: Int = 0) {
        self.labelAr = labelAr
        self.sleepMinutes = sleepMinutes
        self.awakenings = awakenings
    }
}

public struct SukoonSleepContinuityV25 {
    /// 0...100, or -1 when there is no data to score.
    public let score: Int
    public let nightsCounted: Int
    public let averageMinutes: Int
    /// Consecutive most-recent nights with ≥ 7h.
    public let streakNights: Int
    /// Average change vs the previous 7 nights, minutes (0 if unknown).
    public let trendMinutes: Int
    public let headlineAr: String
    public let windDownAr: String
}

/// Score sleep continuity from the most recent nights (oldest first).
/// Duration carries 70% (7.5h = full), few awakenings 30%. An empty
/// list returns score -1 with an honest "no data" headline instead of
/// a fabricated number.
public func sukoonSleepContinuityV25(
    _ nights: [SukoonSleepNightV25]
) -> SukoonSleepContinuityV25 {
    let valid = nights.filter { $0.sleepMinutes > 0 }
    if valid.isEmpty {
        return SukoonSleepContinuityV25(
            score: -1,
            nightsCounted: 0,
            averageMinutes: 0,
            streakNights: 0,
            trendMinutes: 0,
            headlineAr: "لسه مفيش بيانات نوم — أول ليلة هتبدأ الصورة",
            windDownAr: "نام على مهل، وسيب الباقي علينا")
    }
    let recent = Array(valid.suffix(7))
    let previous = Array(valid.dropLast(7).suffix(7))
    let avg = recent.reduce(0) { $0 + $1.sleepMinutes } / recent.count
    let durationPart = min(1, Double(avg) / 450) * 70
    let avgAwakenings = Double(recent.reduce(0) { $0 + $1.awakenings })
        / Double(recent.count)
    let calmPart = (1 - min(1, avgAwakenings / 4)) * 30
    let score = max(0, min(100, Int(durationPart + calmPart)))
    var streak = 0
    for night in valid.reversed() {
        if night.sleepMinutes >= 420 { streak += 1 } else { break }
    }
    let trend = previous.isEmpty
        ? 0
        : avg - previous.reduce(0) { $0 + $1.sleepMinutes } / previous.count
    let headline: String
    if score >= 85 {
        headline = "نومك متصل وهادئ — جسمك بياخد حقه"
    } else if score >= 65 {
        headline = "نومك ماشي كويس، حبة ثبات ويبقى أهدى"
    } else if score >= 45 {
        headline = "نومك متقطع شوية الأيام دي"
    } else {
        headline = "نومك محتاج حضن — ليالي قصيرة ورا بعض"
    }
    let windDown: String
    if streak >= 3 {
        windDown = "حافظ على نفس ميعاد النوم، الاستمرارية شغالة"
    } else if avg < 390 {
        windDown = "جرّب تقدّم ميعاد النوم نص ساعة الليلة"
    } else if avgAwakenings >= 3 {
        windDown = "قلّل الشاشات قبل النوم بساعة عشان تصحى أقل"
    } else {
        windDown = "روتين هادئ قبل النوم بيفرق أكتر مما تتخيل"
    }
    return SukoonSleepContinuityV25(
        score: score,
        nightsCounted: recent.count,
        averageMinutes: avg,
        streakNights: streak,
        trendMinutes: trend,
        headlineAr: headline,
        windDownAr: windDown)
}
