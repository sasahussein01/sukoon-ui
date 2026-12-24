package com.sukoon.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.sukoon.ui.theme.SukoonMotion
import com.sukoon.ui.theme.SukoonRadius

enum class SukoonButtonVariant { Filled, Tonal, Outlined, Text }

/**
 * Sukoon button — pill, calm press scale (transform only, never layout shift),
 * optional leading icon and loading state.
 *
 * ```
 * SukoonButton(text = "تأكيد", onClick = { }, variant = SukoonButtonVariant.Filled)
 * ```
 */
@Composable
fun SukoonButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    variant: SukoonButtonVariant = SukoonButtonVariant.Filled,
    enabled: Boolean = true,
    loading: Boolean = false,
    icon: ImageVector? = null,
    contentDescription: String = text,
) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.96f else 1f,
        animationSpec = SukoonMotion.press(),
        label = "sukoonButtonScale",
    )
    val shape = RoundedCornerShape(SukoonRadius.pill)
    val contentPadding = PaddingValues(horizontal = 24.dp, vertical = 14.dp)
    val mod = modifier
        .heightIn(min = 52.dp)
        .graphicsLayer { scaleX = scale; scaleY = scale }
        .semantics { this.contentDescription = contentDescription }

    val content: @Composable () -> Unit = {
        if (loading) {
            CircularProgressIndicator(
                modifier = Modifier.size(20.dp),
                strokeWidth = 2.dp,
                color = MaterialTheme.colorScheme.onPrimary,
            )
            Spacer(Modifier.width(10.dp))
        } else if (icon != null) {
            Icon(icon, contentDescription = null, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(8.dp))
        }
        Text(text, style = MaterialTheme.typography.labelLarge)
    }

    when (variant) {
        SukoonButtonVariant.Filled -> Button(
            onClick = onClick,
            modifier = mod,
            enabled = enabled && !loading,
            shape = shape,
            contentPadding = contentPadding,
            interactionSource = interaction,
            colors = ButtonDefaults.buttonColors(
                containerColor = MaterialTheme.colorScheme.primary,
                contentColor = MaterialTheme.colorScheme.onPrimary,
            ),
        ) { content() }

        SukoonButtonVariant.Tonal -> Button(
            onClick = onClick,
            modifier = mod,
            enabled = enabled && !loading,
            shape = shape,
            contentPadding = contentPadding,
            interactionSource = interaction,
            colors = ButtonDefaults.buttonColors(
                containerColor = MaterialTheme.colorScheme.primaryContainer,
                contentColor = MaterialTheme.colorScheme.onPrimaryContainer,
            ),
        ) { content() }

        SukoonButtonVariant.Outlined -> OutlinedButton(
            onClick = onClick,
            modifier = mod,
            enabled = enabled && !loading,
            shape = shape,
            contentPadding = contentPadding,
            interactionSource = interaction,
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
        ) { content() }

        SukoonButtonVariant.Text -> TextButton(
            onClick = onClick,
            modifier = mod,
            enabled = enabled && !loading,
            shape = shape,
            contentPadding = contentPadding,
            interactionSource = interaction,
        ) { content() }
    }
}

/** Small gold seed dot — Sukoon's signature mark. */
@Composable
fun SukoonSeedDot(
    modifier: Modifier = Modifier,
    size: androidx.compose.ui.unit.Dp = 8.dp,
) {
    androidx.compose.foundation.Canvas(modifier = modifier.size(size)) {
        drawCircle(color = androidx.compose.ui.graphics.Color(0xFFC98A2E))
    }
}
