package com.sukoon.ui.learned

import kotlin.math.min
import kotlin.math.pow

/**
 * Sukoon v24 — delivery-time prediction + morning/evening summary
 * decision layer (Compose parity).
 *
 * Mirrors Flutter v24 / web `v24.ts`: per-channel open-hour
 * histograms with 0.92/day decay predict the calmest 2-hour delivery
 * window outside quiet hours; urgent notifications are never held.
 * Morning unlock-read is a small state machine the app drives with
 * its own TTS; the evening summary builds an Arabic headline and
 * spoken text from done/tomorrow/unread counts.
 *
 * Pure Kotlin, no Android/Compose dependency, unit-testable on JVM.
 * Honest level: syntax-checked only in this repo (no Gradle build
 * here); learning is local and deterministic, no cloud model.
 */
class SukoonChannelOpenStatsV24(val channelId: String) {
    val openByHour = DoubleArray(24)
    val dismissByHour = DoubleArray(24)
    var totalOpens = 0.0
        private set
    var totalDismisses = 0.0
        private set

    fun recordOpen(hour: Int, daysAgo: Double = 0.0) {
        val w = 0.92.pow(maxOf(0.0, daysAgo))
        openByHour[((hour % 24) + 24) % 24] += w
        totalOpens += w
    }

    fun recordDismiss(hour: Int, daysAgo: Double = 0.0) {
        val w = 0.92.pow(maxOf(0.0, daysAgo))
        dismissByHour[((hour % 24) + 24) % 24] += w
        totalDismisses += w
    }
}

data class SukoonDeliveryWindowV24(
    val startHour: Int,
    val endHour: Int,
    val confidence: Double,
    val reasonAr: String,
)

fun sukoonPredictBestWindowV24(
    stats: SukoonChannelOpenStatsV24,
    quietStartHour: Int = 23,
    quietEndHour: Int = 7,
): SukoonDeliveryWindowV24 {
    fun inQuiet(h: Int): Boolean =
        if (quietStartHour <= quietEndHour) h >= quietStartHour && h < quietEndHour
        else h >= quietStartHour || h < quietEndHour
    var bestHour = 9
    var bestScore = Double.NEGATIVE_INFINITY
    for (h in 0 until 24) {
        if (inQuiet(h) || inQuiet((h + 1) % 24)) continue
        val score = stats.openByHour[h] + stats.openByHour[(h + 1) % 24] -
            0.7 * (stats.dismissByHour[h] + stats.dismissByHour[(h + 1) % 24])
        if (score > bestScore) {
            bestScore = score
            bestHour = h
        }
    }
    val evidence = stats.totalOpens + stats.totalDismisses
    return SukoonDeliveryWindowV24(
        startHour = bestHour,
        endHour = (bestHour + 2) % 24,
        confidence = min(0.95, evidence / (evidence + 6)),
        reasonAr = if (evidence < 3) "لسه بنتعلم عاداتك، فاخترنا وقت هادئ افتراضي"
        else "بتفتح النوع ده غالبًا حوالين الساعة $bestHour",
    )
}

enum class SukoonUnlockReadStateV24 { LOCKED, UNLOCKING, READING, PAUSED, DONE }

/** Morning summary unlock-read session; app supplies TTS + unlock. */
class SukoonUnlockReadSessionV24(private val items: List<String>) {
    var state = SukoonUnlockReadStateV24.LOCKED
        private set
    var index = 0
        private set

    fun unlock() {
        if (state == SukoonUnlockReadStateV24.LOCKED) {
            state = SukoonUnlockReadStateV24.UNLOCKING
        }
    }

    fun beginReading() {
        if (state == SukoonUnlockReadStateV24.UNLOCKING ||
            state == SukoonUnlockReadStateV24.PAUSED
        ) {
            state = if (items.isEmpty()) SukoonUnlockReadStateV24.DONE
            else SukoonUnlockReadStateV24.READING
        }
    }

    fun currentItem(): String? =
        if (state == SukoonUnlockReadStateV24.READING && index < items.size) items[index]
        else null

    fun advance() {
        if (state != SukoonUnlockReadStateV24.READING) return
        index++
        if (index >= items.size) state = SukoonUnlockReadStateV24.DONE
    }

    fun pause() {
        if (state == SukoonUnlockReadStateV24.READING) {
            state = SukoonUnlockReadStateV24.PAUSED
        }
    }
}

data class SukoonEveningSummaryV24(
    val headlineAr: String,
    val spokenAr: String,
    val unreadTotal: Int,
    val calmScore: Int,
)

fun sukoonBuildEveningSummaryV24(
    doneToday: List<String>,
    tomorrow: List<String>,
    unreadByChannel: Map<String, Int>,
    windDownAr: String = "اقفل اليوم على مهل، وتصبح على خير",
): SukoonEveningSummaryV24 {
    val unreadTotal = unreadByChannel.values.sum()
    val calmScore = (70 + doneToday.size * 6 - unreadTotal * 2).coerceIn(0, 100)
    val headline = if (doneToday.isNotEmpty())
        "خلصت ${doneToday.size} حاجات النهاردة، يوم هادئ" else "يومك خلص بهدوء"
    val parts = mutableListOf(headline)
    if (tomorrow.isNotEmpty()) parts += "بكرة عندك: ${tomorrow.joinToString("، ")}"
    if (unreadTotal > 0) parts += "وفيه $unreadTotal إشعار مستني ملخص الصباح"
    parts += windDownAr
    return SukoonEveningSummaryV24(headline, parts.joinToString(". "), unreadTotal, calmScore)
}
