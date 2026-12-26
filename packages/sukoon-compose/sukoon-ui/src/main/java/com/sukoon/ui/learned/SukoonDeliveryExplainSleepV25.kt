package com.sukoon.ui.learned

import kotlin.math.abs
import kotlin.math.min

/**
 * Sukoon v25 — delivery explanation + sleep continuity decision layer
 * (Compose parity).
 *
 * Simplified parity of Flutter v25 (`SukoonDeliveryExplanation`,
 * `SukoonNightContinuity`) and web `v25-interactive.html` — same
 * decision shape and Arabic, fewer factors than the Flutter engine:
 *  * **Delivery explain** — every deliver/digest/hold decision breaks
 *    into weighted Arabic factors (habit, quiet hours, urgency, channel
 *    trust) whose bar fractions sum to the shown score, so the user
 *    sees *why*, not just *what*. Urgent is never held, whatever the
 *    score says.
 *  * **Sleep continuity** — per-night minutes + awakenings become a
 *    0–100 continuity score, a ≥7h streak, a 7-night average and a
 *    trend versus the previous week, with a calm Arabic headline and
 *    a wind-down suggestion. Missing nights are reported as missing,
 *    never invented.
 *
 * Pure Kotlin, no Android/Compose dependency, unit-testable on JVM.
 * Honest level: review-only in this repo (no kotlinc/Gradle here —
 * see V25 notes); learning is local and deterministic, no cloud model,
 * and sleep numbers are whatever the app's health source supplies —
 * this layer scores them, it does not measure sleep.
 */

enum class SukoonDeliveryActionV25 { DELIVER_NOW, DIGEST, HOLD_QUIET }

data class SukoonExplainFactorV25(
    val id: String,
    val labelAr: String,
    /** Signed contribution to the score, -1..1. */
    val weight: Double,
    val detailAr: String,
) {
    /** Bar length for the UI: |weight| clamped to 0..1. */
    val barFraction: Double get() = min(1.0, abs(weight))
    val pushesToDeliver: Boolean get() = weight >= 0
}

data class SukoonDeliveryExplanationV25(
    val action: SukoonDeliveryActionV25,
    /** 0..1 deliver-now score before the urgent override. */
    val score: Double,
    val factors: List<SukoonExplainFactorV25>,
    val headlineAr: String,
)

/**
 * Explain one delivery decision.
 *
 * @param habitScore 0..1 learned open-likelihood for this hour/channel
 *   (v24 predictor confidence shape).
 * @param inQuietHours whether now is inside the quiet window.
 * @param urgent urgent notifications always deliver now.
 * @param channelTrust 0..1 user-kept trust for the channel (1 = VIP).
 */
fun sukoonExplainDeliveryV25(
    habitScore: Double,
    inQuietHours: Boolean,
    urgent: Boolean,
    channelTrust: Double,
): SukoonDeliveryExplanationV25 {
    val habit = habitScore.coerceIn(0.0, 1.0)
    val trust = channelTrust.coerceIn(0.0, 1.0)
    val factors = listOf(
        SukoonExplainFactorV25(
            id = "habit",
            labelAr = "عادتك",
            weight = (habit - 0.5) * 0.9,
            detailAr = if (habit >= 0.5) "بتفتح النوع ده في الوقت ده غالبًا"
            else "نادرًا ما بتفتح النوع ده دلوقتي",
        ),
        SukoonExplainFactorV25(
            id = "quiet",
            labelAr = "ساعات الهدوء",
            weight = if (inQuietHours) -0.55 else 0.10,
            detailAr = if (inQuietHours) "إحنا في وقت الهدوء اللي اخترته"
            else "برّه ساعات الهدوء",
        ),
        SukoonExplainFactorV25(
            id = "trust",
            labelAr = "ثقة القناة",
            weight = (trust - 0.5) * 0.6,
            detailAr = if (trust >= 0.8) "قناة مهمة عندك"
            else if (trust <= 0.3) "قناة بتتجاهلها غالبًا"
            else "قناة عادية عندك",
        ),
        SukoonExplainFactorV25(
            id = "urgency",
            labelAr = "الأهمية",
            weight = if (urgent) 1.0 else 0.0,
            detailAr = if (urgent) "عاجل — بيعدّي دايمًا مهما كان الوقت"
            else "مش عاجل، يقدر يستنى بهدوء",
        ),
    )
    val score = (0.5 + factors.filter { it.id != "urgency" }
        .sumOf { it.weight }).coerceIn(0.0, 1.0)
    val action = when {
        urgent -> SukoonDeliveryActionV25.DELIVER_NOW
        inQuietHours && score < 0.75 -> SukoonDeliveryActionV25.HOLD_QUIET
        score >= 0.55 -> SukoonDeliveryActionV25.DELIVER_NOW
        else -> SukoonDeliveryActionV25.DIGEST
    }
    val headline = when (action) {
        SukoonDeliveryActionV25.DELIVER_NOW ->
            if (urgent) "وصل دلوقتي لأنه عاجل" else "وصل دلوقتي — وقت مناسب ليك"
        SukoonDeliveryActionV25.HOLD_QUIET ->
            "مستني لبعد ساعات الهدوء عشان ما يزعجكش"
        SukoonDeliveryActionV25.DIGEST ->
            "هيوصلك في ملخص هادئ بدل ما يقطع يومك"
    }
    return SukoonDeliveryExplanationV25(action, score, factors, headline)
}

/** One night as supplied by the app's health source. */
data class SukoonSleepNightV25(
    val labelAr: String,
    val sleepMinutes: Int,
    val awakenings: Int = 0,
)

data class SukoonSleepContinuityV25(
    /** 0..100, or -1 when there is no data to score. */
    val score: Int,
    val nightsCounted: Int,
    val averageMinutes: Int,
    /** Consecutive most-recent nights with ≥ 7h. */
    val streakNights: Int,
    /** Average change vs the previous 7 nights, minutes (0 if unknown). */
    val trendMinutes: Int,
    val headlineAr: String,
    val windDownAr: String,
)

/**
 * Score sleep continuity from the most recent nights (oldest first).
 * Duration carries 70% (7.5h = full), few awakenings 30%. An empty
 * list returns score -1 with an honest "no data" headline instead of
 * a fabricated number.
 */
fun sukoonSleepContinuityV25(
    nights: List<SukoonSleepNightV25>,
): SukoonSleepContinuityV25 {
    val valid = nights.filter { it.sleepMinutes > 0 }
    if (valid.isEmpty()) {
        return SukoonSleepContinuityV25(
            score = -1,
            nightsCounted = 0,
            averageMinutes = 0,
            streakNights = 0,
            trendMinutes = 0,
            headlineAr = "لسه مفيش بيانات نوم — أول ليلة هتبدأ الصورة",
            windDownAr = "نام على مهل، وسيب الباقي علينا",
        )
    }
    val recent = valid.takeLast(7)
    val previous = valid.dropLast(7).takeLast(7)
    val avg = recent.sumOf { it.sleepMinutes } / recent.size
    val durationPart = min(1.0, avg / 450.0) * 70
    val avgAwakenings = recent.sumOf { it.awakenings }.toDouble() / recent.size
    val calmPart = (1.0 - min(1.0, avgAwakenings / 4.0)) * 30
    val score = (durationPart + calmPart).toInt().coerceIn(0, 100)
    var streak = 0
    for (night in valid.asReversed()) {
        if (night.sleepMinutes >= 420) streak++ else break
    }
    val trend = if (previous.isEmpty()) 0
    else avg - previous.sumOf { it.sleepMinutes } / previous.size
    val headline = when {
        score >= 85 -> "نومك متصل وهادئ — جسمك بياخد حقه"
        score >= 65 -> "نومك ماشي كويس، حبة ثبات ويبقى أهدى"
        score >= 45 -> "نومك متقطع شوية الأيام دي"
        else -> "نومك محتاج حضن — ليالي قصيرة ورا بعض"
    }
    val windDown = when {
        streak >= 3 -> "حافظ على نفس ميعاد النوم، الاستمرارية شغالة"
        avg < 390 -> "جرّب تقدّم ميعاد النوم نص ساعة الليلة"
        avgAwakenings >= 3 -> "قلّل الشاشات قبل النوم بساعة عشان تصحى أقل"
        else -> "روتين هادئ قبل النوم بيفرق أكتر مما تتخيل"
    }
    return SukoonSleepContinuityV25(
        score = score,
        nightsCounted = recent.size,
        averageMinutes = avg,
        streakNights = streak,
        trendMinutes = trend,
        headlineAr = headline,
        windDownAr = windDown,
    )
}
