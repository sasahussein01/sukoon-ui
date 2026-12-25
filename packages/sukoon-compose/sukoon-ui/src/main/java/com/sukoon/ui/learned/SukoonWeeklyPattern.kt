package com.sukoon.ui.learned

import java.util.Calendar
import kotlin.math.pow

/**
 * Sukoon v20 — learned island: weekly pattern model (Compose parity).
 *
 * Mirrors the Flutter v20 island weekly-pattern learning: every island
 * interaction is recorded into a `kind × weekday × day-phase` cell with a
 * 14-day half-life decay, so the island learns *when in the week* each
 * activity matters to this person and can proactively suggest surfacing it
 * shortly before its usual slot — never inside quiet hours.
 *
 * Shared semantics (identical in Flutter, SwiftUI and Web):
 * - Phases: dawn 04–07, morning 07–12, midday 12–16, afternoon 16–19,
 *   evening 19–23, night 23–04.
 * - Signal weights: opened +1.0, completed +1.6, dismissed −0.7,
 *   ignored −0.35.
 * - Decay: half-life 14 days, applied lazily on read/record.
 * - Affinity 0..1 = `raw / (raw + 2)` for positive raw, else 0.
 * - Confidence 0..1 = `samples / (samples + 4)` (samples decay too).
 * - Quiet hours default 23:00 → 07:00 (wraps midnight); proactive
 *   suggestions are never scheduled inside them. Urgent/live activities
 *   are the caller's business and are never blocked by this model.
 *
 * Pure Kotlin + `java.util.Calendar` only (minSdk 24 has no `java.time`
 * without desugaring), no Android or Compose dependency, so the model is
 * unit-testable on the JVM. Learning is local and deterministic — no
 * cloud model, nothing leaves the device unless the app exports [toJson].
 */

/** Part of the day an island activity tends to belong to. */
enum class SukoonDayPhase(val startHour: Int, val arabicLabel: String) {
    Dawn(4, "الفجر"),
    Morning(7, "الصبح"),
    Midday(12, "الضهر"),
    Afternoon(16, "العصر"),
    Evening(19, "المسا"),
    Night(23, "الليل");

    companion object {
        fun ofHour(hour: Int): SukoonDayPhase = when (hour.mod(24)) {
            in 4..6 -> Dawn
            in 7..11 -> Morning
            in 12..15 -> Midday
            in 16..18 -> Afternoon
            in 19..22 -> Evening
            else -> Night
        }
    }
}

/** How the person reacted to an island activity. */
enum class SukoonIslandSignal(val weight: Double) {
    Opened(1.0),
    Completed(1.6),
    Dismissed(-0.7),
    Ignored(-0.35),
}

/** Arabic weekday names indexed by ISO weekday − 1 (Monday = 1 … Sunday = 7). */
val SUKOON_WEEKDAY_LABELS_AR: List<String> = listOf(
    "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت", "الأحد",
)

/**
 * A daily quiet window in minutes from midnight. Wraps midnight when
 * [startMinute] > [endMinute] (the default 23:00 → 07:00). An empty
 * window (`start == end`) means no quiet hours.
 */
data class SukoonQuietHours(
    val startMinute: Int = 23 * 60,
    val endMinute: Int = 7 * 60,
) {
    fun contains(hour: Int, minute: Int = 0): Boolean {
        if (startMinute == endMinute) return false
        val t = hour.mod(24) * 60 + minute.mod(60)
        return if (startMinute < endMinute) {
            t in startMinute until endMinute
        } else {
            t >= startMinute || t < endMinute
        }
    }

    companion object {
        val Default = SukoonQuietHours()
        val None = SukoonQuietHours(0, 0)
    }
}

/** One learned cell: a kind's affinity for one weekday × phase slot. */
data class SukoonPatternCell(
    val kind: String,
    /** ISO weekday: Monday = 1 … Sunday = 7. */
    val weekday: Int,
    val phase: SukoonDayPhase,
    /** Decayed signed signal sum (can be negative after dismissals). */
    val rawAffinity: Double,
    /** Decayed interaction count behind [rawAffinity]. */
    val samples: Double,
    val lastSeenEpochMs: Long,
) {
    /** 0..1 strength of the habit in this slot. */
    val affinity: Double
        get() = if (rawAffinity <= 0.0) 0.0 else rawAffinity / (rawAffinity + 2.0)

    /** 0..1 trust in the estimate (few samples → low confidence). */
    val confidence: Double
        get() = samples / (samples + 4.0)
}

/** A proactive suggestion: surface [kind] at a learned slot, calmly. */
data class SukoonProactiveSuggestion(
    val kind: String,
    /** ISO weekday of the suggested slot. */
    val weekday: Int,
    val phase: SukoonDayPhase,
    /** Epoch millis of the suggested moment (phase start, or now). */
    val atEpochMs: Long,
    /** 0..1 combined score (affinity + confidence − lead penalty). */
    val score: Double,
    val affinity: Double,
    val confidence: Double,
    /** Arabic-first explanation, e.g. «عادةً بتفتحها صباح الاثنين». */
    val reasonAr: String,
    /** True when the slot is the current phase (surface now). */
    val isNow: Boolean,
)

/**
 * The weekly pattern store. Record interactions with [record], read a
 * kind's week with [heatmap]/[peakCell], and ask [proactiveSuggestion]
 * what the island should calmly offer next.
 *
 * ```
 * val pattern = SukoonWeeklyPattern()
 * pattern.record("timer", SukoonIslandSignal.Completed)
 * val next = pattern.proactiveSuggestion(listOf("timer", "call"))
 * // next?.reasonAr — «عادةً بتكملها صباح الاثنين»
 * ```
 */
class SukoonWeeklyPattern(
    val quietHours: SukoonQuietHours = SukoonQuietHours.Default,
    /** Decay half-life in days (Flutter v19/v20 default: 14). */
    val halfLifeDays: Double = 14.0,
) {
    private data class Key(val kind: String, val weekday: Int, val phase: SukoonDayPhase)

    private val cells = mutableMapOf<Key, SukoonPatternCell>()

    val cellCount: Int get() = cells.size

    private fun decayFactor(fromEpochMs: Long, toEpochMs: Long): Double {
        val ageDays = (toEpochMs - fromEpochMs).coerceAtLeast(0L) / 86_400_000.0
        return 0.5.pow(ageDays / halfLifeDays)
    }

    private fun decayed(cell: SukoonPatternCell, nowEpochMs: Long): SukoonPatternCell {
        if (nowEpochMs <= cell.lastSeenEpochMs) return cell
        val f = decayFactor(cell.lastSeenEpochMs, nowEpochMs)
        return cell.copy(
            rawAffinity = cell.rawAffinity * f,
            samples = cell.samples * f,
            lastSeenEpochMs = nowEpochMs,
        )
    }

    /** Record one interaction at an explicit slot (testable, no clock). */
    fun record(
        kind: String,
        signal: SukoonIslandSignal,
        weekday: Int,
        hour: Int,
        nowEpochMs: Long,
    ) {
        require(weekday in 1..7) { "weekday must be ISO 1..7, was $weekday" }
        val phase = SukoonDayPhase.ofHour(hour)
        val key = Key(kind, weekday, phase)
        val base = cells[key]?.let { decayed(it, nowEpochMs) }
            ?: SukoonPatternCell(kind, weekday, phase, 0.0, 0.0, nowEpochMs)
        cells[key] = base.copy(
            rawAffinity = base.rawAffinity + signal.weight,
            samples = base.samples + 1.0,
            lastSeenEpochMs = nowEpochMs,
        )
    }

    /** Record one interaction now, from the device clock. */
    fun record(kind: String, signal: SukoonIslandSignal, nowEpochMs: Long = System.currentTimeMillis()) {
        val cal = Calendar.getInstance().apply { timeInMillis = nowEpochMs }
        // Calendar: Sunday = 1 … Saturday = 7 → ISO Monday = 1 … Sunday = 7.
        val isoWeekday = ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) + 1
        record(kind, signal, isoWeekday, cal.get(Calendar.HOUR_OF_DAY), nowEpochMs)
    }

    /** The decayed cell for a slot, or null if nothing was ever learned. */
    fun cell(kind: String, weekday: Int, phase: SukoonDayPhase, nowEpochMs: Long): SukoonPatternCell? =
        cells[Key(kind, weekday, phase)]?.let { decayed(it, nowEpochMs) }

    /** All decayed cells for [kind], strongest first. */
    fun cellsFor(kind: String, nowEpochMs: Long): List<SukoonPatternCell> =
        cells.values.filter { it.kind == kind }
            .map { decayed(it, nowEpochMs) }
            .sortedByDescending { it.affinity * it.confidence }

    /** The kind's strongest learned slot, or null with no positive habit. */
    fun peakCell(kind: String, nowEpochMs: Long): SukoonPatternCell? =
        cellsFor(kind, nowEpochMs).firstOrNull { it.affinity > 0.0 }

    /**
     * Affinity grid for the weekly heatmap: 7 rows (ISO weekday 1..7) ×
     * 6 columns ([SukoonDayPhase] order), values 0..1.
     */
    fun heatmap(kind: String, nowEpochMs: Long): List<List<Double>> =
        (1..7).map { weekday ->
            SukoonDayPhase.entries.map { phase ->
                cell(kind, weekday, phase, nowEpochMs)?.affinity ?: 0.0
            }
        }

    /** True when [kind] is habitually wanted in the current slot. */
    fun shouldSurfaceNow(
        kind: String,
        weekday: Int,
        hour: Int,
        minute: Int,
        nowEpochMs: Long,
        minAffinity: Double = 0.5,
        minConfidence: Double = 0.3,
    ): Boolean {
        if (quietHours.contains(hour, minute)) return false
        val c = cell(kind, weekday, SukoonDayPhase.ofHour(hour), nowEpochMs) ?: return false
        return c.affinity >= minAffinity && c.confidence >= minConfidence
    }

    /**
     * The best proactive suggestion across [kinds] within [horizonHours]:
     * scans the current and upcoming phase slots (today + tomorrow),
     * skipping quiet hours, and returns the highest-scoring learned slot
     * — or null when nothing is learned strongly enough yet. Calm by
     * construction: at most one suggestion, always explained in Arabic.
     */
    fun proactiveSuggestion(
        kinds: Collection<String>,
        nowEpochMs: Long = System.currentTimeMillis(),
        horizonHours: Double = 30.0,
        minAffinity: Double = 0.5,
        minConfidence: Double = 0.3,
    ): SukoonProactiveSuggestion? {
        val cal = Calendar.getInstance().apply { timeInMillis = nowEpochMs }
        val nowWeekday = ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) + 1
        val nowHour = cal.get(Calendar.HOUR_OF_DAY)
        val nowMinute = cal.get(Calendar.MINUTE)
        val currentPhase = SukoonDayPhase.ofHour(nowHour)

        var best: SukoonProactiveSuggestion? = null
        for (kind in kinds) {
            for (dayOffset in 0..1) {
                val weekday = ((nowWeekday - 1 + dayOffset) % 7) + 1
                for (phase in SukoonDayPhase.entries) {
                    val isCurrent = dayOffset == 0 && phase == currentPhase
                    // Lead time to the slot start; the current phase is "now".
                    val leadHours = if (isCurrent) {
                        0.0
                    } else {
                        dayOffset * 24.0 + (phase.startHour - nowHour) - nowMinute / 60.0
                    }
                    if (leadHours < 0.0 || leadHours > horizonHours) continue
                    if (quietHours.contains(phase.startHour)) continue
                    if (isCurrent && quietHours.contains(nowHour, nowMinute)) continue
                    val c = cell(kind, weekday, phase, nowEpochMs) ?: continue
                    if (c.affinity < minAffinity || c.confidence < minConfidence) continue
                    val score = c.affinity * 0.65 + c.confidence * 0.35 - leadHours * 0.004
                    if (best == null || score > best.score) {
                        best = SukoonProactiveSuggestion(
                            kind = kind,
                            weekday = weekday,
                            phase = phase,
                            atEpochMs = nowEpochMs + (leadHours * 3_600_000.0).toLong(),
                            score = score.coerceIn(0.0, 1.0),
                            affinity = c.affinity,
                            confidence = c.confidence,
                            reasonAr = "عادةً بتتعامل معاها ${phase.arabicLabel} ${SUKOON_WEEKDAY_LABELS_AR[weekday - 1]}",
                            isNow = isCurrent,
                        )
                    }
                }
            }
        }
        return best
    }

    /** Forget everything (e.g. a "reset learning" settings action). */
    fun clear() = cells.clear()

    // -- Persistence: dependency-free JSON, same shape on every platform. --

    fun toJson(nowEpochMs: Long = System.currentTimeMillis()): String {
        val body = cells.values
            .map { decayed(it, nowEpochMs) }
            .filter { it.samples >= 0.01 }
            .joinToString(",") { c ->
                "{\"kind\":\"${escapeJson(c.kind)}\",\"weekday\":${c.weekday}," +
                    "\"phase\":\"${c.phase.name}\",\"raw\":${c.rawAffinity}," +
                    "\"samples\":${c.samples},\"lastSeen\":${c.lastSeenEpochMs}}"
            }
        return "{\"version\":20,\"cells\":[$body]}"
    }

    companion object {
        private fun escapeJson(s: String): String =
            s.replace("\\", "\\\\").replace("\"", "\\\"")

        private val CELL_REGEX = Regex(
            "\\{\"kind\":\"((?:[^\"\\\\]|\\\\.)*)\",\"weekday\":(\\d+)," +
                "\"phase\":\"(\\w+)\",\"raw\":(-?[0-9.eE+-]+)," +
                "\"samples\":([0-9.eE+-]+),\"lastSeen\":(\\d+)\\}",
        )

        /** Restore a pattern written by [toJson]; unknown cells are skipped. */
        fun fromJson(
            json: String,
            quietHours: SukoonQuietHours = SukoonQuietHours.Default,
            halfLifeDays: Double = 14.0,
        ): SukoonWeeklyPattern {
            val pattern = SukoonWeeklyPattern(quietHours, halfLifeDays)
            for (m in CELL_REGEX.findAll(json)) {
                val (kind, weekday, phaseName, raw, samples, lastSeen) = m.destructured
                val phase = SukoonDayPhase.entries.firstOrNull { it.name == phaseName } ?: continue
                val wd = weekday.toIntOrNull()?.takeIf { it in 1..7 } ?: continue
                val cell = SukoonPatternCell(
                    kind = kind.replace("\\\"", "\"").replace("\\\\", "\\"),
                    weekday = wd,
                    phase = phase,
                    rawAffinity = raw.toDoubleOrNull() ?: continue,
                    samples = samples.toDoubleOrNull() ?: continue,
                    lastSeenEpochMs = lastSeen.toLongOrNull() ?: continue,
                )
                pattern.cells[Key(cell.kind, cell.weekday, cell.phase)] = cell
            }
            return pattern
        }
    }
}
