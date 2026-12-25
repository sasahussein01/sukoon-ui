// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import Foundation

/// Sukoon v20 — learned island: weekly pattern model (SwiftUI parity).
///
/// Mirrors the Flutter v20 island weekly-pattern learning: every island
/// interaction is recorded into a `kind × weekday × day-phase` cell with a
/// 14-day half-life decay, so the island learns *when in the week* each
/// activity matters to this person and can proactively suggest surfacing
/// it shortly before its usual slot — never inside quiet hours.
///
/// Shared semantics (identical in Flutter, Compose and Web):
/// - Phases: dawn 04–07, morning 07–12, midday 12–16, afternoon 16–19,
///   evening 19–23, night 23–04.
/// - Signal weights: opened +1.0, completed +1.6, dismissed −0.7,
///   ignored −0.35.
/// - Decay: half-life 14 days, applied lazily on read/record.
/// - Affinity 0...1 = `raw / (raw + 2)` for positive raw, else 0.
/// - Confidence 0...1 = `samples / (samples + 4)` (samples decay too).
/// - Quiet hours default 23:00 → 07:00 (wraps midnight); proactive
///   suggestions are never scheduled inside them. Urgent/live activities
///   are the caller's business and are never blocked by this model.
///
/// Learning is local and deterministic — no cloud model. Persist with
/// `encodedJSON()` / `init(json:)` (same `{"version":20,"cells":[…]}`
/// shape as the other platforms) into `UserDefaults` or a file.

/// Part of the day an island activity tends to belong to.
public enum SukoonDayPhase: String, CaseIterable, Codable, Sendable {
    case dawn, morning, midday, afternoon, evening, night

    public var startHour: Int {
        switch self {
        case .dawn: return 4
        case .morning: return 7
        case .midday: return 12
        case .afternoon: return 16
        case .evening: return 19
        case .night: return 23
        }
    }

    public var arabicLabel: String {
        switch self {
        case .dawn: return "الفجر"
        case .morning: return "الصبح"
        case .midday: return "الضهر"
        case .afternoon: return "العصر"
        case .evening: return "المسا"
        case .night: return "الليل"
        }
    }

    public static func of(hour: Int) -> SukoonDayPhase {
        switch ((hour % 24) + 24) % 24 {
        case 4...6: return .dawn
        case 7...11: return .morning
        case 12...15: return .midday
        case 16...18: return .afternoon
        case 19...22: return .evening
        default: return .night
        }
    }
}

/// How the person reacted to an island activity.
public enum SukoonIslandSignal: Sendable {
    case opened, completed, dismissed, ignored

    public var weight: Double {
        switch self {
        case .opened: return 1.0
        case .completed: return 1.6
        case .dismissed: return -0.7
        case .ignored: return -0.35
        }
    }
}

/// Arabic weekday names indexed by ISO weekday − 1 (Monday = 1 … Sunday = 7).
public let sukoonWeekdayLabelsAr: [String] = [
    "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت", "الأحد",
]

/// A daily quiet window in minutes from midnight. Wraps midnight when
/// `startMinute > endMinute` (the default 23:00 → 07:00). An empty
/// window (`start == end`) means no quiet hours.
public struct SukoonQuietHours: Equatable, Sendable {
    public var startMinute: Int
    public var endMinute: Int

    public init(startMinute: Int = 23 * 60, endMinute: Int = 7 * 60) {
        self.startMinute = startMinute
        self.endMinute = endMinute
    }

    public static let `default` = SukoonQuietHours()
    public static let none = SukoonQuietHours(startMinute: 0, endMinute: 0)

    public func contains(hour: Int, minute: Int = 0) -> Bool {
        if startMinute == endMinute { return false }
        let t = (((hour % 24) + 24) % 24) * 60 + (((minute % 60) + 60) % 60)
        if startMinute < endMinute {
            return t >= startMinute && t < endMinute
        }
        return t >= startMinute || t < endMinute
    }
}

/// One learned cell: a kind's affinity for one weekday × phase slot.
public struct SukoonPatternCell: Equatable, Sendable {
    public var kind: String
    /// ISO weekday: Monday = 1 … Sunday = 7.
    public var weekday: Int
    public var phase: SukoonDayPhase
    /// Decayed signed signal sum (can be negative after dismissals).
    public var rawAffinity: Double
    /// Decayed interaction count behind `rawAffinity`.
    public var samples: Double
    public var lastSeen: Date

    public init(
        kind: String, weekday: Int, phase: SukoonDayPhase,
        rawAffinity: Double, samples: Double, lastSeen: Date
    ) {
        self.kind = kind
        self.weekday = weekday
        self.phase = phase
        self.rawAffinity = rawAffinity
        self.samples = samples
        self.lastSeen = lastSeen
    }

    /// 0...1 strength of the habit in this slot.
    public var affinity: Double {
        rawAffinity <= 0 ? 0 : rawAffinity / (rawAffinity + 2)
    }

    /// 0...1 trust in the estimate (few samples → low confidence).
    public var confidence: Double { samples / (samples + 4) }
}

/// A proactive suggestion: surface `kind` at a learned slot, calmly.
public struct SukoonProactiveSuggestion: Equatable, Sendable {
    public var kind: String
    /// ISO weekday of the suggested slot.
    public var weekday: Int
    public var phase: SukoonDayPhase
    /// The suggested moment (phase start, or now).
    public var date: Date
    /// 0...1 combined score (affinity + confidence − lead penalty).
    public var score: Double
    public var affinity: Double
    public var confidence: Double
    /// Arabic-first explanation, e.g. «عادةً بتتعامل معاها الصبح الاثنين».
    public var reasonAr: String
    /// True when the slot is the current phase (surface now).
    public var isNow: Bool
}

/// The weekly pattern store. Record interactions with `record`, read a
/// kind's week with `heatmap`/`peakCell`, and ask `proactiveSuggestion`
/// what the island should calmly offer next.
///
/// ```swift
/// var pattern = SukoonWeeklyPattern()
/// pattern.record(kind: "timer", signal: .completed)
/// let next = pattern.proactiveSuggestion(kinds: ["timer", "call"])
/// // next?.reasonAr — «عادةً بتتعامل معاها الصبح الاثنين»
/// ```
public struct SukoonWeeklyPattern: Sendable {
    public var quietHours: SukoonQuietHours
    /// Decay half-life in days (Flutter v19/v20 default: 14).
    public var halfLifeDays: Double

    private struct Key: Hashable {
        var kind: String
        var weekday: Int
        var phase: SukoonDayPhase
    }

    private var cells: [Key: SukoonPatternCell] = [:]

    public init(
        quietHours: SukoonQuietHours = .default,
        halfLifeDays: Double = 14
    ) {
        self.quietHours = quietHours
        self.halfLifeDays = halfLifeDays
    }

    public var cellCount: Int { cells.count }

    private func decayed(_ cell: SukoonPatternCell, now: Date) -> SukoonPatternCell {
        guard now > cell.lastSeen else { return cell }
        let ageDays = now.timeIntervalSince(cell.lastSeen) / 86_400
        let factor = pow(0.5, ageDays / halfLifeDays)
        var copy = cell
        copy.rawAffinity *= factor
        copy.samples *= factor
        copy.lastSeen = now
        return copy
    }

    /// Record one interaction at an explicit slot (testable, no clock).
    public mutating func record(
        kind: String, signal: SukoonIslandSignal,
        weekday: Int, hour: Int, now: Date
    ) {
        precondition((1...7).contains(weekday), "weekday must be ISO 1...7")
        let phase = SukoonDayPhase.of(hour: hour)
        let key = Key(kind: kind, weekday: weekday, phase: phase)
        var cell = cells[key].map { decayed($0, now: now) }
            ?? SukoonPatternCell(
                kind: kind, weekday: weekday, phase: phase,
                rawAffinity: 0, samples: 0, lastSeen: now
            )
        cell.rawAffinity += signal.weight
        cell.samples += 1
        cell.lastSeen = now
        cells[key] = cell
    }

    /// Record one interaction now, from the device clock.
    public mutating func record(
        kind: String, signal: SukoonIslandSignal, now: Date = Date(),
        calendar: Calendar = .current
    ) {
        // Calendar: Sunday = 1 … Saturday = 7 → ISO Monday = 1 … Sunday = 7.
        let isoWeekday = ((calendar.component(.weekday, from: now) + 5) % 7) + 1
        record(
            kind: kind, signal: signal, weekday: isoWeekday,
            hour: calendar.component(.hour, from: now), now: now
        )
    }

    /// The decayed cell for a slot, or nil if nothing was ever learned.
    public func cell(
        kind: String, weekday: Int, phase: SukoonDayPhase, now: Date
    ) -> SukoonPatternCell? {
        cells[Key(kind: kind, weekday: weekday, phase: phase)]
            .map { decayed($0, now: now) }
    }

    /// All decayed cells for `kind`, strongest first.
    public func cells(for kind: String, now: Date) -> [SukoonPatternCell] {
        cells.values
            .filter { $0.kind == kind }
            .map { decayed($0, now: now) }
            .sorted { $0.affinity * $0.confidence > $1.affinity * $1.confidence }
    }

    /// The kind's strongest learned slot, or nil with no positive habit.
    public func peakCell(kind: String, now: Date) -> SukoonPatternCell? {
        cells(for: kind, now: now).first { $0.affinity > 0 }
    }

    /// Affinity grid for the weekly heatmap: 7 rows (ISO weekday 1...7)
    /// × 6 columns (`SukoonDayPhase.allCases` order), values 0...1.
    public func heatmap(kind: String, now: Date) -> [[Double]] {
        (1...7).map { weekday in
            SukoonDayPhase.allCases.map { phase in
                cell(kind: kind, weekday: weekday, phase: phase, now: now)?.affinity ?? 0
            }
        }
    }

    /// True when `kind` is habitually wanted in the current slot.
    public func shouldSurfaceNow(
        kind: String, weekday: Int, hour: Int, minute: Int, now: Date,
        minAffinity: Double = 0.5, minConfidence: Double = 0.3
    ) -> Bool {
        if quietHours.contains(hour: hour, minute: minute) { return false }
        guard let cell = cell(
            kind: kind, weekday: weekday,
            phase: SukoonDayPhase.of(hour: hour), now: now
        ) else { return false }
        return cell.affinity >= minAffinity && cell.confidence >= minConfidence
    }

    /// The best proactive suggestion across `kinds` within
    /// `horizonHours`: scans the current and upcoming phase slots
    /// (today + tomorrow), skipping quiet hours, and returns the
    /// highest-scoring learned slot — or nil when nothing is learned
    /// strongly enough yet. Calm by construction: at most one
    /// suggestion, always explained in Arabic.
    public func proactiveSuggestion(
        kinds: [String], now: Date = Date(),
        horizonHours: Double = 30,
        minAffinity: Double = 0.5, minConfidence: Double = 0.3,
        calendar: Calendar = .current
    ) -> SukoonProactiveSuggestion? {
        let nowWeekday = ((calendar.component(.weekday, from: now) + 5) % 7) + 1
        let nowHour = calendar.component(.hour, from: now)
        let nowMinute = calendar.component(.minute, from: now)
        let currentPhase = SukoonDayPhase.of(hour: nowHour)

        var best: SukoonProactiveSuggestion?
        for kind in kinds {
            for dayOffset in 0...1 {
                let weekday = ((nowWeekday - 1 + dayOffset) % 7) + 1
                for phase in SukoonDayPhase.allCases {
                    let isCurrent = dayOffset == 0 && phase == currentPhase
                    let leadHours = isCurrent
                        ? 0.0
                        : Double(dayOffset * 24 + phase.startHour - nowHour)
                            - Double(nowMinute) / 60
                    if leadHours < 0 || leadHours > horizonHours { continue }
                    if quietHours.contains(hour: phase.startHour) { continue }
                    if isCurrent && quietHours.contains(hour: nowHour, minute: nowMinute) {
                        continue
                    }
                    guard let cell = cell(
                        kind: kind, weekday: weekday, phase: phase, now: now
                    ), cell.affinity >= minAffinity,
                        cell.confidence >= minConfidence
                    else { continue }
                    let score = cell.affinity * 0.65 + cell.confidence * 0.35
                        - leadHours * 0.004
                    if best == nil || score > best!.score {
                        best = SukoonProactiveSuggestion(
                            kind: kind,
                            weekday: weekday,
                            phase: phase,
                            date: now.addingTimeInterval(leadHours * 3600),
                            score: min(1, max(0, score)),
                            affinity: cell.affinity,
                            confidence: cell.confidence,
                            reasonAr: "عادةً بتتعامل معاها \(phase.arabicLabel) \(sukoonWeekdayLabelsAr[weekday - 1])",
                            isNow: isCurrent
                        )
                    }
                }
            }
        }
        return best
    }

    /// Forget everything (e.g. a "reset learning" settings action).
    public mutating func clear() { cells.removeAll() }

    // MARK: - Persistence (same JSON shape on every platform)

    private struct StoredCell: Codable {
        var kind: String
        var weekday: Int
        var phase: String
        var raw: Double
        var samples: Double
        /// Epoch milliseconds, matching Compose/Web `lastSeen`.
        var lastSeen: Double
    }

    private struct StoredPattern: Codable {
        var version: Int
        var cells: [StoredCell]
    }

    /// JSON snapshot: `{"version":20,"cells":[…]}`.
    public func encodedJSON(now: Date = Date()) -> Data? {
        let stored = StoredPattern(
            version: 20,
            cells: cells.values
                .map { decayed($0, now: now) }
                .filter { $0.samples >= 0.01 }
                .map {
                    StoredCell(
                        kind: $0.kind, weekday: $0.weekday,
                        phase: $0.phase.rawValue.capitalized,
                        raw: $0.rawAffinity, samples: $0.samples,
                        lastSeen: $0.lastSeen.timeIntervalSince1970 * 1000
                    )
                }
        )
        return try? JSONEncoder().encode(stored)
    }

    /// Restore a pattern written by `encodedJSON()` (any platform).
    public init?(
        json: Data,
        quietHours: SukoonQuietHours = .default,
        halfLifeDays: Double = 14
    ) {
        guard let stored = try? JSONDecoder().decode(StoredPattern.self, from: json)
        else { return nil }
        self.init(quietHours: quietHours, halfLifeDays: halfLifeDays)
        for entry in stored.cells {
            guard (1...7).contains(entry.weekday),
                let phase = SukoonDayPhase(rawValue: entry.phase.lowercased())
            else { continue }
            let cell = SukoonPatternCell(
                kind: entry.kind, weekday: entry.weekday, phase: phase,
                rawAffinity: entry.raw, samples: entry.samples,
                lastSeen: Date(timeIntervalSince1970: entry.lastSeen / 1000)
            )
            cells[Key(kind: cell.kind, weekday: cell.weekday, phase: cell.phase)] = cell
        }
    }
}
