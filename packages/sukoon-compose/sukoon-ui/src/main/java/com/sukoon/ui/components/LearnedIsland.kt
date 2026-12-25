package com.sukoon.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sukoon.ui.learned.SUKOON_WEEKDAY_LABELS_AR
import com.sukoon.ui.learned.SukoonDayPhase
import com.sukoon.ui.learned.SukoonProactiveSuggestion
import com.sukoon.ui.learned.SukoonWeeklyPattern
import com.sukoon.ui.theme.sukoonPetalShape
import kotlin.math.roundToInt

/**
 * Sukoon v20 — learned island surfaces (Compose parity): the weekly
 * heatmap that shows what the island learned, and the calm proactive
 * card/pill that offers an activity at its usual slot. Frosted glass,
 * black island, petal corners, gold seed, no glow, Arabic RTL first.
 */

private val LearnedOlive = Color(0xFF54705F)
private val LearnedGold = Color(0xFFC9A45C)
private val LearnedIslandBlack = Color(0xFF101410)
private val LearnedIslandInk = Color(0xFFF4F1E6)

/**
 * Weekly affinity heatmap for one island [kind]: 7 weekday rows × 6
 * day-phase columns, olive intensity = learned affinity, gold seed on
 * the peak slot. Reads [SukoonWeeklyPattern.heatmap] once per
 * [nowEpochMs]; pass a fresh timestamp to refresh after recording.
 */
@Composable
fun SukoonWeeklyHeatmap(
    pattern: SukoonWeeklyPattern,
    kind: String,
    modifier: Modifier = Modifier,
    title: String = "نمط الأسبوع",
    nowEpochMs: Long = System.currentTimeMillis(),
) {
    val grid = remember(pattern, kind, nowEpochMs) { pattern.heatmap(kind, nowEpochMs) }
    val peak = remember(pattern, kind, nowEpochMs) { pattern.peakCell(kind, nowEpochMs) }
    val ink = MaterialTheme.colorScheme.onSurface
    val muted = MaterialTheme.colorScheme.onSurfaceVariant

    Column(
        modifier = modifier
            .clip(sukoonPetalShape())
            .background(MaterialTheme.colorScheme.surfaceContainerLow.copy(alpha = 0.72f))
            .border(1.dp, Color.White.copy(alpha = 0.45f), sukoonPetalShape())
            .padding(18.dp)
            .semantics {
                contentDescription = if (peak == null) {
                    "$title: لسه مفيش نمط متعلّم"
                } else {
                    "$title: أقوى وقت ${peak.phase.arabicLabel} " +
                        "${SUKOON_WEEKDAY_LABELS_AR[peak.weekday - 1]} " +
                        "بنسبة ${(peak.affinity * 100).roundToInt()}٪"
                }
            },
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            SukoonSeedDot(size = 8.dp)
            Spacer(Modifier.width(8.dp))
            Text(
                title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
                color = ink,
            )
            Spacer(Modifier.weight(1f))
            Text(
                if (peak == null) "بيتعلّم بهدوء" else "الأقوى: ${peak.phase.arabicLabel} ${SUKOON_WEEKDAY_LABELS_AR[peak.weekday - 1]}",
                style = MaterialTheme.typography.labelSmall,
                color = muted,
            )
        }
        Spacer(Modifier.height(12.dp))
        // Phase header
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            Spacer(Modifier.width(52.dp))
            SukoonDayPhase.entries.forEach { phase ->
                Text(
                    phase.arabicLabel,
                    style = MaterialTheme.typography.labelSmall,
                    color = muted,
                    modifier = Modifier.weight(1f),
                )
            }
        }
        Spacer(Modifier.height(6.dp))
        grid.forEachIndexed { rowIndex, row ->
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(4.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    SUKOON_WEEKDAY_LABELS_AR[rowIndex],
                    style = MaterialTheme.typography.labelSmall,
                    color = muted,
                    modifier = Modifier.width(52.dp),
                )
                row.forEachIndexed { colIndex, affinity ->
                    val isPeak = peak != null &&
                        peak.weekday == rowIndex + 1 &&
                        peak.phase == SukoonDayPhase.entries[colIndex]
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .height(22.dp)
                            .clip(RoundedCornerShape(7.dp))
                            .background(
                                if (affinity <= 0.0) {
                                    muted.copy(alpha = 0.10f)
                                } else {
                                    LearnedOlive.copy(alpha = 0.14f + 0.72f * affinity.toFloat())
                                },
                            ),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (isPeak) {
                            Box(
                                modifier = Modifier
                                    .size(7.dp)
                                    .clip(CircleShape)
                                    .background(LearnedGold),
                            )
                        }
                    }
                }
            }
            if (rowIndex < grid.lastIndex) Spacer(Modifier.height(4.dp))
        }
        Spacer(Modifier.height(10.dp))
        Text(
            "كل خلية = قد إيه الجزيرة اتعلمت إن النشاط ده يهمك في الوقت ده. التعلّم محلي وبيضعف بعد أسبوعين من غير استخدام.",
            style = MaterialTheme.typography.bodySmall,
            color = muted,
        )
    }
}

/**
 * Calm proactive offer: the black island surfaces [suggestion] with its
 * Arabic reason and two quiet choices. Nothing here glows or nags — one
 * suggestion, explained, dismissible.
 */
@Composable
fun SukoonProactiveIslandCard(
    suggestion: SukoonProactiveSuggestion,
    title: String,
    modifier: Modifier = Modifier,
    acceptLabel: String = "افتحها دلوقتي",
    dismissLabel: String = "مش دلوقتي",
    onAccept: () -> Unit = {},
    onDismiss: () -> Unit = {},
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(sukoonPetalShape())
            .background(LearnedIslandBlack)
            .padding(horizontal = 18.dp, vertical = 16.dp)
            .semantics {
                contentDescription = "$title. ${suggestion.reasonAr}"
            },
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            SukoonSeedDot(size = 9.dp)
            Spacer(Modifier.width(10.dp))
            Text(
                title,
                color = LearnedIslandInk,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier.weight(1f, fill = false),
            )
            Spacer(Modifier.weight(1f))
            Text(
                "${(suggestion.score * 100).roundToInt()}٪",
                color = LearnedGold,
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.Bold,
            )
        }
        Spacer(Modifier.height(7.dp))
        Text(
            suggestion.reasonAr +
                if (suggestion.isNow) " — وده وقتها دلوقتي." else " — هنفكّرك بهدوء وقتها.",
            color = LearnedIslandInk.copy(alpha = 0.78f),
            style = MaterialTheme.typography.bodyMedium,
        )
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Box(
                modifier = Modifier
                    .clip(CircleShape)
                    .background(LearnedOlive)
                    .clickable(role = Role.Button, onClick = onAccept)
                    .padding(horizontal = 16.dp, vertical = 9.dp),
            ) {
                Text(
                    acceptLabel,
                    color = Color.White,
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.Bold,
                )
            }
            Box(
                modifier = Modifier
                    .clip(CircleShape)
                    .border(1.dp, LearnedIslandInk.copy(alpha = 0.28f), CircleShape)
                    .clickable(role = Role.Button, onClick = onDismiss)
                    .padding(horizontal = 16.dp, vertical = 9.dp),
            ) {
                Text(
                    dismissLabel,
                    color = LearnedIslandInk.copy(alpha = 0.85f),
                    style = MaterialTheme.typography.labelLarge,
                )
            }
        }
    }
}

/**
 * Compact learned island pill: black capsule with the gold seed and the
 * suggestion's reason — the proactive twin of [SukoonIslandHost]'s pill.
 */
@Composable
fun SukoonLearnedIslandPill(
    suggestion: SukoonProactiveSuggestion,
    title: String,
    modifier: Modifier = Modifier,
    onClick: () -> Unit = {},
) {
    Row(
        modifier = modifier
            .clip(CircleShape)
            .background(LearnedIslandBlack)
            .clickable(role = Role.Button, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 10.dp)
            .semantics { contentDescription = "$title. ${suggestion.reasonAr}" },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        SukoonSeedDot(size = 8.dp)
        Spacer(Modifier.width(9.dp))
        Column {
            Text(
                title,
                color = LearnedIslandInk,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.SemiBold,
            )
            Text(
                suggestion.reasonAr,
                color = LearnedIslandInk.copy(alpha = 0.72f),
                style = MaterialTheme.typography.labelSmall,
            )
        }
    }
}
