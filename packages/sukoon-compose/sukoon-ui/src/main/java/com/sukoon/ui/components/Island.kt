package com.sukoon.ui.components

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sukoon.ui.theme.SukoonMotion
import kotlinx.coroutines.delay

/** One island notification. Higher [priority] jumps the queue. */
data class SukoonIslandItem(
    val id: Long,
    val title: String,
    val message: String? = null,
    val icon: ImageVector? = null,
    val priority: Int = 0,
    val durationMs: Long = 4_000,
    val onClick: (() -> Unit)? = null,
)

/**
 * Island queue holder. Create with [rememberSukoonIslandState], show items
 * from anywhere, render [SukoonIslandHost] once above your content.
 */
class SukoonIslandState {
    internal val queue = mutableStateListOf<SukoonIslandItem>()
    internal var current by mutableStateOf<SukoonIslandItem?>(null)
    private var nextId = 1L

    fun show(
        title: String,
        message: String? = null,
        icon: ImageVector? = null,
        priority: Int = 0,
        durationMs: Long = 4_000,
        onClick: (() -> Unit)? = null,
    ) {
        val item = SukoonIslandItem(nextId++, title, message, icon, priority, durationMs, onClick)
        if (current == null) {
            current = item
        } else if (priority > (current?.priority ?: 0)) {
            queue.add(0, current!!)
            current = item
        } else {
            queue.add(item)
            queue.sortByDescending { it.priority }
        }
    }

    fun dismiss() {
        current = queue.firstOrNull()
        if (queue.isNotEmpty()) queue.removeAt(0)
    }

    fun clear() {
        queue.clear()
        current = null
    }
}

@Composable
fun rememberSukoonIslandState(): SukoonIslandState = remember { SukoonIslandState() }

/**
 * Floating island overlay: black pill at the top, Seed Bloom entrance,
 * tap to expand message, swipe up to dismiss, auto-dismiss with queue.
 *
 * ```
 * val island = rememberSukoonIslandState()
 * Box(Modifier.fillMaxSize()) {
 *     AppContent(onSaved = { island.show("تم الحفظ", "كل شيء جاهز") })
 *     SukoonIslandHost(island)
 * }
 * ```
 */
@Composable
fun SukoonIslandHost(
    state: SukoonIslandState,
    modifier: Modifier = Modifier,
) {
    val item = state.current
    var expanded by remember(item?.id) { mutableStateOf(false) }

    LaunchedEffect(item?.id) {
        if (item != null && item.durationMs > 0) {
            delay(item.durationMs)
            if (state.current?.id == item.id) state.dismiss()
        }
    }

    Box(
        modifier = modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(top = 10.dp),
        contentAlignment = Alignment.TopCenter,
    ) {
        AnimatedVisibility(
            visible = item != null,
            enter = fadeIn(SukoonMotion.bloom()) + expandVertically(SukoonMotion.bloom()),
            exit = fadeOut(SukoonMotion.quick()) + shrinkVertically(SukoonMotion.quick()),
        ) {
            if (item != null) {
                val scale by animateFloatAsState(
                    targetValue = if (expanded) 1f else 0.98f,
                    animationSpec = SukoonMotion.settle(),
                    label = "islandScale",
                )
                Column(
                    modifier = Modifier
                        .widthIn(min = 220.dp, max = 360.dp)
                        .graphicsLayer { scaleX = scale; scaleY = scale }
                        .shadow(16.dp, RoundedCornerShape(999.dp))
                        .clip(
                            if (expanded) RoundedCornerShape(32.dp)
                            else RoundedCornerShape(999.dp),
                        )
                        .background(Color(0xFF101410))
                        .pointerInput(item.id) {
                            detectVerticalDragGestures { _, dragAmount ->
                                if (dragAmount < -24f) state.dismiss()
                            }
                        }
                        .clickable(role = Role.Button) {
                            if (item.message != null && !expanded) {
                                expanded = true
                            } else {
                                item.onClick?.invoke()
                                state.dismiss()
                            }
                        }
                        .padding(horizontal = 18.dp, vertical = 12.dp)
                        .semantics {
                            contentDescription =
                                listOfNotNull(item.title, item.message).joinToString("، ")
                        },
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        if (item.icon != null) {
                            Box(
                                modifier = Modifier
                                    .size(30.dp)
                                    .clip(CircleShape)
                                    .background(MaterialTheme.colorScheme.primary),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(
                                    item.icon,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onPrimary,
                                    modifier = Modifier.size(17.dp),
                                )
                            }
                            Spacer(Modifier.width(10.dp))
                        } else {
                            SukoonSeedDot(size = 9.dp)
                            Spacer(Modifier.width(10.dp))
                        }
                        Text(
                            item.title,
                            color = Color.White,
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.SemiBold,
                            modifier = Modifier.weight(1f, fill = false),
                        )
                    }
                    if (expanded && item.message != null) {
                        Spacer(Modifier.height(7.dp))
                        Text(
                            item.message,
                            color = Color(0xFFD8DED6),
                            style = MaterialTheme.typography.bodyMedium,
                        )
                    }
                }
            }
        }
    }
}
