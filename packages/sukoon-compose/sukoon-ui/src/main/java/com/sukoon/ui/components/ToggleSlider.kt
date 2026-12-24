package com.sukoon.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.setProgress
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.sukoon.ui.theme.SukoonMotion
import kotlin.math.roundToInt

/**
 * Sukoon toggle — droplet thumb that stretches while it travels, then settles.
 * RTL-aware: the thumb starts at the start edge and moves toward the end edge.
 */
@Composable
fun SukoonToggle(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    contentDescription: String = if (checked) "مفعّل" else "معطّل",
) {
    val trackColor by animateColorAsState(
        targetValue = when {
            !enabled -> MaterialTheme.colorScheme.surfaceContainerHigh
            checked -> MaterialTheme.colorScheme.primary
            else -> MaterialTheme.colorScheme.surfaceContainerHigh
        },
        animationSpec = SukoonMotion.quick(),
        label = "toggleTrack",
    )
    val thumbColor by animateColorAsState(
        targetValue = if (checked) MaterialTheme.colorScheme.onPrimary
        else MaterialTheme.colorScheme.onSurfaceVariant,
        animationSpec = SukoonMotion.quick(),
        label = "toggleThumb",
    )
    val travel by animateDpAsState(
        targetValue = if (checked) 24.dp else 0.dp,
        animationSpec = SukoonMotion.settle(),
        label = "toggleTravel",
    )
    val stretch by animateFloatAsState(
        targetValue = if (checked) 1f else 1f,
        animationSpec = SukoonMotion.quick(),
        label = "toggleStretch",
    )

    Box(
        modifier = modifier
            .size(width = 56.dp, height = 32.dp)
            .clip(RoundedCornerShape(999.dp))
            .background(trackColor)
            .toggleable(
                value = checked,
                enabled = enabled,
                role = Role.Switch,
                onValueChange = onCheckedChange,
            )
            .semantics { this.contentDescription = contentDescription },
        contentAlignment = Alignment.CenterStart,
    ) {
        Box(
            modifier = Modifier
                .offset(x = 4.dp + travel)
                .size(24.dp)
                .graphicsLayer { scaleX = stretch }
                .clip(CircleShape)
                .background(thumbColor),
        )
    }
}

/**
 * Sukoon slider — sculpted seed thumb that grows while dragging, gold value
 * track, full RTL support, tap-to-jump and accessibility progress semantics.
 */
@Composable
fun SukoonSlider(
    value: Float,
    onValueChange: (Float) -> Unit,
    modifier: Modifier = Modifier,
    valueRange: ClosedFloatingPointRange<Float> = 0f..1f,
    enabled: Boolean = true,
    contentDescription: String = "المنزلق",
    onValueChangeFinished: (() -> Unit)? = null,
) {
    val rtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    val density = LocalDensity.current
    var dragging by remember { mutableFloatStateOf(0f) }
    val fraction = ((value - valueRange.start) /
        (valueRange.endInclusive - valueRange.start)).coerceIn(0f, 1f)
    val thumbScale by animateFloatAsState(
        targetValue = if (dragging > 0f) 1.25f else 1f,
        animationSpec = SukoonMotion.press(),
        label = "sliderThumbScale",
    )

    fun fractionFromX(xPx: Float, widthPx: Float): Float {
        val raw = (xPx / widthPx).coerceIn(0f, 1f)
        return if (rtl) 1f - raw else raw
    }

    fun emit(f: Float) {
        val v = valueRange.start + f * (valueRange.endInclusive - valueRange.start)
        onValueChange(v.coerceIn(valueRange.start, valueRange.endInclusive))
    }

    BoxWithConstraints(
        modifier = modifier
            .fillMaxWidth()
            .height(48.dp)
            .semantics {
                this.contentDescription = contentDescription
                progressBarRangeInfo = ProgressBarRangeInfo(
                    current = value,
                    range = valueRange,
                )
                setProgress { target ->
                    onValueChange(target.coerceIn(valueRange.start, valueRange.endInclusive))
                    true
                }
            }
            .pointerInput(enabled, rtl) {
                if (!enabled) return@pointerInput
                detectTapGestures { offset ->
                    emit(fractionFromX(offset.x, size.width.toFloat()))
                    onValueChangeFinished?.invoke()
                }
            }
            .pointerInput(enabled, rtl) {
                if (!enabled) return@pointerInput
                detectDragGestures(
                    onDragStart = { offset ->
                        dragging = 1f
                        emit(fractionFromX(offset.x, size.width.toFloat()))
                    },
                    onDragEnd = {
                        dragging = 0f
                        onValueChangeFinished?.invoke()
                    },
                    onDragCancel = { dragging = 0f },
                ) { change, _ ->
                    change.consume()
                    emit(fractionFromX(change.position.x, size.width.toFloat()))
                }
            },
        contentAlignment = Alignment.CenterStart,
    ) {
        val widthPx = with(density) { maxWidth.toPx() }
        val thumbPx = with(density) { 28.dp.toPx() }
        val visualFraction = if (rtl) 1f - fraction else fraction
        val thumbX = (visualFraction * (widthPx - thumbPx)).roundToInt()

        // Track
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(10.dp)
                .clip(RoundedCornerShape(999.dp))
                .background(MaterialTheme.colorScheme.surfaceContainerHigh),
        )
        // Filled portion (from start edge)
        Box(
            modifier = Modifier
                .width(maxWidth * fraction)
                .height(10.dp)
                .clip(RoundedCornerShape(999.dp))
                .background(
                    if (enabled) MaterialTheme.colorScheme.primary
                    else MaterialTheme.colorScheme.outline,
                ),
        )
        // Sculpted seed thumb
        Box(
            modifier = Modifier
                .offset { IntOffset(thumbX, 0) }
                .size(28.dp)
                .graphicsLayer { scaleX = thumbScale; scaleY = thumbScale }
                .clip(
                    RoundedCornerShape(
                        topStart = 14.dp, topEnd = 14.dp,
                        bottomEnd = 14.dp, bottomStart = 6.dp,
                    ),
                )
                .background(MaterialTheme.colorScheme.tertiary),
            contentAlignment = Alignment.Center,
        ) {
            Box(
                modifier = Modifier
                    .size(8.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.onTertiary),
            )
        }
    }
}
