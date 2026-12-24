package com.sukoon.ui.components

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.StarBorder
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sukoon.ui.theme.SukoonMotion
import com.sukoon.ui.theme.SukoonRadius
import com.sukoon.ui.theme.SukoonSpacing
import com.sukoon.ui.theme.sukoonPetalShape
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlinx.coroutines.delay

/** Toast / snackbar pill anchored to the bottom, auto-dismissing. */
@Composable
fun SukoonToast(
    message: String?,
    modifier: Modifier = Modifier,
    icon: ImageVector? = Icons.Filled.Check,
    durationMs: Long = 3_000,
    onDismiss: () -> Unit = {},
) {
    LaunchedEffect(message) {
        if (message != null) {
            delay(durationMs)
            onDismiss()
        }
    }
    Box(
        modifier = modifier
            .fillMaxSize()
            .navigationBarsPadding()
            .padding(bottom = 96.dp),
        contentAlignment = Alignment.BottomCenter,
    ) {
        AnimatedVisibility(
            visible = message != null,
            enter = fadeIn(SukoonMotion.bloom()) +
                slideInVertically(SukoonMotion.bloom()) { it / 2 },
            exit = fadeOut(SukoonMotion.quick()) +
                slideOutVertically(SukoonMotion.quick()) { it / 2 },
        ) {
            Row(
                modifier = Modifier
                    .shadow(12.dp, RoundedCornerShape(999.dp))
                    .clip(RoundedCornerShape(999.dp))
                    .background(MaterialTheme.colorScheme.inverseSurface)
                    .padding(horizontal = 18.dp, vertical = 13.dp)
                    .semantics { contentDescription = message ?: "" },
                verticalAlignment = Alignment.CenterVertically,
            ) {
                if (icon != null) {
                    Box(
                        modifier = Modifier
                            .size(24.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primary),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            icon,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onPrimary,
                            modifier = Modifier.size(15.dp),
                        )
                    }
                    Spacer(Modifier.width(10.dp))
                }
                Text(
                    message ?: "",
                    color = MaterialTheme.colorScheme.onInverseSurface,
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Medium,
                )
            }
        }
    }
}

/** Alias matching Material naming. */
@Composable
fun SukoonSnackbar(
    message: String?,
    modifier: Modifier = Modifier,
    onDismiss: () -> Unit = {},
) = SukoonToast(message = message, modifier = modifier, onDismiss = onDismiss)

/** Sukoon dialog — petal shape, seed dot title, calm actions. */
@Composable
fun SukoonDialog(
    title: String,
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
    dismissLabel: String? = "إلغاء",
    destructive: Boolean = false,
) {
    AlertDialog(
        onDismissRequest = onDismiss,
        shape = sukoonPetalShape(),
        containerColor = MaterialTheme.colorScheme.surfaceContainerLow,
        title = {
            Row(verticalAlignment = Alignment.CenterVertically) {
                SukoonSeedDot(size = 9.dp)
                Spacer(Modifier.width(9.dp))
                Text(title, style = MaterialTheme.typography.titleLarge)
            }
        },
        text = {
            Text(
                message,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        },
        confirmButton = {
            SukoonButton(
                text = confirmLabel,
                onClick = onConfirm,
                variant = if (destructive) SukoonButtonVariant.Outlined
                else SukoonButtonVariant.Filled,
            )
        },
        dismissButton = if (dismissLabel != null) {
            {
                SukoonButton(
                    text = dismissLabel,
                    onClick = onDismiss,
                    variant = SukoonButtonVariant.Text,
                )
            }
        } else {
            null
        },
    )
}

/** Bottom sheet wrapper with Sukoon corners and drag handle. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SukoonBottomSheet(
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    content: @Composable () -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = false)
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        modifier = modifier,
        sheetState = sheetState,
        shape = RoundedCornerShape(topStart = 32.dp, topEnd = 32.dp),
        containerColor = MaterialTheme.colorScheme.surfaceContainerLow,
        dragHandle = {
            Box(
                modifier = Modifier
                    .padding(top = 12.dp, bottom = 4.dp)
                    .size(width = 44.dp, height = 5.dp)
                    .clip(RoundedCornerShape(999.dp))
                    .background(MaterialTheme.colorScheme.outlineVariant),
            )
        },
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .padding(horizontal = SukoonSpacing.page, vertical = SukoonSpacing.md),
        ) {
            content()
            Spacer(Modifier.height(SukoonSpacing.lg))
        }
    }
}

/** Star rating, tappable, Arabic semantics. */
@Composable
fun SukoonRating(
    rating: Int,
    onRatingChange: ((Int) -> Unit)? = null,
    modifier: Modifier = Modifier,
    maxStars: Int = 5,
) {
    Row(
        modifier = modifier.semantics {
            contentDescription = "التقييم $rating من $maxStars"
        },
        horizontalArrangement = Arrangement.spacedBy(4.dp),
    ) {
        for (star in 1..maxStars) {
            val filled = star <= rating
            Icon(
                imageVector = if (filled) Icons.Filled.Star else Icons.Filled.StarBorder,
                contentDescription = "$star نجوم",
                tint = if (filled) MaterialTheme.colorScheme.tertiary
                else MaterialTheme.colorScheme.outline,
                modifier = Modifier
                    .size(34.dp)
                    .then(
                        if (onRatingChange != null) {
                            Modifier.clickable(role = Role.Button) { onRatingChange(star) }
                        } else {
                            Modifier
                        },
                    ),
            )
        }
    }
}

/** Linear or ring progress with Sukoon colors. */
@Composable
fun SukoonProgress(
    progress: Float,
    modifier: Modifier = Modifier,
    ring: Boolean = false,
    label: String? = null,
) {
    val clamped = progress.coerceIn(0f, 1f)
    if (ring) {
        val track = MaterialTheme.colorScheme.surfaceContainerHigh
        val arc = MaterialTheme.colorScheme.primary
        Box(
            modifier = modifier
                .size(72.dp)
                .semantics { contentDescription = label ?: "التقدم ${(clamped * 100).toInt()}٪" },
            contentAlignment = Alignment.Center,
        ) {
            Canvas(Modifier.fillMaxSize()) {
                val stroke = 8.dp.toPx()
                drawArc(
                    color = track,
                    startAngle = -90f,
                    sweepAngle = 360f,
                    useCenter = false,
                    style = Stroke(width = stroke, cap = StrokeCap.Round),
                )
                drawArc(
                    color = arc,
                    startAngle = -90f,
                    sweepAngle = 360f * clamped,
                    useCenter = false,
                    style = Stroke(width = stroke, cap = StrokeCap.Round),
                )
            }
            Text(
                "${(clamped * 100).toInt()}٪",
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
            )
        }
    } else {
        Column(modifier = modifier.fillMaxWidth()) {
            if (label != null) {
                Row(Modifier.fillMaxWidth()) {
                    Text(
                        label,
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.weight(1f),
                    )
                    Text(
                        "${(clamped * 100).toInt()}٪",
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                Spacer(Modifier.height(8.dp))
            }
            LinearProgressIndicator(
                progress = { clamped },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(10.dp)
                    .clip(RoundedCornerShape(SukoonRadius.pill)),
                color = MaterialTheme.colorScheme.primary,
                trackColor = MaterialTheme.colorScheme.surfaceContainerHigh,
                strokeCap = StrokeCap.Round,
            )
        }
    }
}

/**
 * Seed loader — a gold seed with a sprouting arc, Sukoon's loading signature
 * instead of a plain spinner.
 */
@Composable
fun SukoonSeedLoader(
    modifier: Modifier = Modifier,
    size: androidx.compose.ui.unit.Dp = 44.dp,
    contentDescription: String = "جارٍ التحميل",
) {
    var phase by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(Unit) {
        var last = withFrameNanos { it }
        while (true) {
            withFrameNanos { frame ->
                val dt = (frame - last) / 1_000_000_000f
                last = frame
                phase = (phase + dt * 0.9f) % 1f
            }
        }
    }
    val primary = MaterialTheme.colorScheme.primary
    val gold = Color(0xFFC98A2E)
    Canvas(
        modifier = modifier
            .size(size)
            .semantics { this.contentDescription = contentDescription },
    ) {
        val center = Offset(this.size.width / 2f, this.size.height / 2f)
        val radius = this.size.minDimension / 2f
        // Sprout arc sweeping around the seed.
        drawArc(
            color = primary,
            startAngle = -90f + phase * 360f,
            sweepAngle = 120f,
            useCenter = false,
            topLeft = Offset(center.x - radius + 4.dp.toPx(), center.y - radius + 4.dp.toPx()),
            size = androidx.compose.ui.geometry.Size(
                (radius - 4.dp.toPx()) * 2,
                (radius - 4.dp.toPx()) * 2,
            ),
            style = Stroke(width = 4.dp.toPx(), cap = StrokeCap.Round),
        )
        // Seed dot with breathing scale.
        val breathe = 1f + 0.18f * sin(phase * 2f * PI.toFloat())
        drawCircle(
            color = gold,
            radius = radius * 0.22f * breathe,
            center = Offset(center.x, center.y + radius * 0.12f),
        )
        // Two leaves.
        val leaf = radius * 0.34f
        val sway = cos(phase * 2f * PI.toFloat()) * radius * 0.05f
        drawCircle(
            color = primary,
            radius = leaf * 0.55f,
            center = Offset(center.x - leaf * 0.7f + sway, center.y - leaf * 0.8f),
        )
        drawCircle(
            color = primary.copy(alpha = 0.75f),
            radius = leaf * 0.55f,
            center = Offset(center.x + leaf * 0.7f + sway, center.y - leaf * 0.8f),
        )
    }
}
