package com.sukoon.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sukoon.ui.theme.sukoonPetalShape
import com.sukoon.ui.tokens.SukoonTokens

/**
 * Glass v5 + Island v5 (v16 parity) — calm frosted glass, black island,
 * petal/gold-seed, no glow. Values mirror `SukoonTokens.Glass` /
 * `SukoonTokens.Island`, generated from sukoon-tokens `tokens.json`.
 *
 * Honest Compose note: Compose has no portable backdrop-blur modifier
 * (Modifier.blur blurs the content itself). These surfaces render the
 * translucent tint + hairline edge from the tokens; on API 31+ you may layer
 * a RenderEffect backdrop behind them using the token blur tiers
 * (light 10 / standard 18 / strong 26 dp).
 */

enum class SukoonGlassTone { Default, Strong, Soft, Light, Seed, SeedStrong }

enum class SukoonGlassWash { Ivory, Sage, OnyxOlive, Midnight }

enum class SukoonIslandState { Compact, Expanded, Split }

enum class SukoonIslandKind {
    Call, Timer, Charging, FaceUnlock, Share,
    Recording, Navigation, Score, Crypto, Agent,
}

private data class GlassPalette(
    val tint: Color,
    val tintSoft: Color,
    val tintStrong: Color,
    val ink: Color,
    val inkSoft: Color,
    val edge: Color,
    val olive: Color,
    val seed: Color,
    val solid: Color,
    val solidSoft: Color,
)

@Composable
private fun glassPalette(dark: Boolean?): GlassPalette {
    val isDark = dark ?: isSystemInDarkTheme()
    return if (isDark) {
        val g = SukoonTokens.Glass.Dark
        GlassPalette(
            tint = g.tint, tintSoft = g.tintSoft, tintStrong = g.tintStrong,
            ink = g.ink, inkSoft = g.inkSoft, edge = g.edge, olive = g.olive,
            seed = g.seed,
            solid = SukoonTokens.Glass.ReducedTransparency.darkSolid,
            solidSoft = SukoonTokens.Glass.ReducedTransparency.darkSolidSoft,
        )
    } else {
        val g = SukoonTokens.Glass.Light
        GlassPalette(
            tint = g.tint, tintSoft = g.tintSoft, tintStrong = g.tintStrong,
            ink = g.ink, inkSoft = g.inkSoft, edge = g.edge, olive = g.olive,
            seed = g.seed,
            solid = SukoonTokens.Glass.ReducedTransparency.lightSolid,
            solidSoft = SukoonTokens.Glass.ReducedTransparency.lightSolidSoft,
        )
    }
}

/**
 * Frosted glass surface: petal radius (30/12), hairline edge, soft shadow.
 * [SukoonGlassTone.Light] is the light-glass tier; Seed/SeedStrong wash the
 * gold seed tint (alpha .14/.22) into the glass. Set [reducedTransparency]
 * for the solid-token fallback.
 */
@Composable
fun SukoonGlass(
    modifier: Modifier = Modifier,
    tone: SukoonGlassTone = SukoonGlassTone.Default,
    dark: Boolean? = null,
    pill: Boolean = false,
    reducedTransparency: Boolean = false,
    contentPadding: androidx.compose.ui.unit.Dp = 22.dp,
    content: @Composable () -> Unit,
) {
    val g = glassPalette(dark)
    val isDark = dark ?: isSystemInDarkTheme()
    val shape = if (pill) {
        RoundedCornerShape(999.dp)
    } else {
        sukoonPetalShape(SukoonTokens.Glass.petalTopStart, SukoonTokens.Glass.petalBottomStart)
    }
    val background = when {
        reducedTransparency ->
            if (tone == SukoonGlassTone.Soft || tone == SukoonGlassTone.Light) {
                g.solidSoft
            } else {
                g.solid
            }
        tone == SukoonGlassTone.Strong || tone == SukoonGlassTone.SeedStrong -> g.tintStrong
        tone == SukoonGlassTone.Soft || tone == SukoonGlassTone.Light -> g.tintSoft
        else -> g.tint
    }
    Box(
        modifier = modifier
            .shadow(
                if (tone == SukoonGlassTone.Soft || tone == SukoonGlassTone.Light) 4.dp else 12.dp,
                shape,
            )
            .clip(shape)
            .background(background)
            .border(1.dp, g.edge, shape),
    ) {
        if (tone == SukoonGlassTone.Seed || tone == SukoonGlassTone.SeedStrong) {
            val seedTint = when {
                tone == SukoonGlassTone.SeedStrong && isDark ->
                    SukoonTokens.Glass.seedTintDarkStrong
                tone == SukoonGlassTone.SeedStrong -> SukoonTokens.Glass.seedTintLightStrong
                isDark -> SukoonTokens.Glass.seedTintDark
                else -> SukoonTokens.Glass.seedTintLight
            }
            Box(
                Modifier
                    .matchParentSize()
                    .background(seedTint),
            )
        }
        Box(Modifier.padding(contentPadding)) { content() }
    }
}

/** Quiet sage/ivory backdrop wash the glass floats over (token washes). */
@Composable
fun SukoonGlassBackdrop(
    modifier: Modifier = Modifier,
    wash: SukoonGlassWash = SukoonGlassWash.Ivory,
    content: @Composable () -> Unit,
) {
    val w = when (wash) {
        SukoonGlassWash.Ivory -> Triple(
            SukoonTokens.Glass.BackdropWash.Ivory.top,
            SukoonTokens.Glass.BackdropWash.Ivory.mid,
            SukoonTokens.Glass.BackdropWash.Ivory.bottom,
        )
        SukoonGlassWash.Sage -> Triple(
            SukoonTokens.Glass.BackdropWash.Sage.top,
            SukoonTokens.Glass.BackdropWash.Sage.mid,
            SukoonTokens.Glass.BackdropWash.Sage.bottom,
        )
        SukoonGlassWash.OnyxOlive -> Triple(
            SukoonTokens.Glass.BackdropWash.OnyxOlive.top,
            SukoonTokens.Glass.BackdropWash.OnyxOlive.mid,
            SukoonTokens.Glass.BackdropWash.OnyxOlive.bottom,
        )
        SukoonGlassWash.Midnight -> Triple(
            SukoonTokens.Glass.BackdropWash.Midnight.top,
            SukoonTokens.Glass.BackdropWash.Midnight.mid,
            SukoonTokens.Glass.BackdropWash.Midnight.bottom,
        )
    }
    val sageWash = when (wash) {
        SukoonGlassWash.Ivory -> SukoonTokens.Glass.BackdropWash.Ivory.sageWash
        SukoonGlassWash.Sage -> SukoonTokens.Glass.BackdropWash.Sage.sageWash
        SukoonGlassWash.OnyxOlive -> SukoonTokens.Glass.BackdropWash.OnyxOlive.sageWash
        SukoonGlassWash.Midnight -> SukoonTokens.Glass.BackdropWash.Midnight.sageWash
    }
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(w.first, w.second, w.third))),
    ) {
        Box(
            Modifier
                .size(360.dp)
                .offset(x = 160.dp, y = (-140).dp)
                .clip(CircleShape)
                .background(sageWash),
        )
        content()
    }
}

data class SukoonGlassDockItem(val label: String, val icon: String? = null)

/** Floating glass dock: active item is the olive pill + gold seed dot. */
@Composable
fun SukoonGlassDock(
    items: List<SukoonGlassDockItem>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier,
    dark: Boolean? = null,
    seedTint: Boolean = true,
    reducedTransparency: Boolean = false,
) {
    val g = glassPalette(dark)
    Row(
        modifier = modifier
            .shadow(18.dp, RoundedCornerShape(999.dp))
            .clip(RoundedCornerShape(999.dp))
            .background(if (reducedTransparency) g.solid else g.tint)
            .border(1.dp, g.edge, RoundedCornerShape(999.dp))
            .padding(6.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        items.forEachIndexed { index, item ->
            val active = index == selectedIndex
            Column(
                modifier = Modifier
                    .clip(RoundedCornerShape(999.dp))
                    .background(if (active) g.olive else Color.Transparent)
                    .clickable(role = Role.Tab) { onSelect(index) }
                    .semantics {
                        selected = active
                        contentDescription = item.label
                    }
                    .heightIn(min = 52.dp)
                    .padding(horizontal = 18.dp, vertical = 8.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                if (item.icon != null) {
                    Text(
                        item.icon,
                        color = if (active) Color(0xFFF7F5EC) else g.inkSoft,
                        style = MaterialTheme.typography.titleMedium,
                    )
                }
                Text(
                    item.label,
                    color = if (active) Color(0xFFF7F5EC) else g.inkSoft,
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.SemiBold,
                )
                if (seedTint && active) {
                    Spacer(Modifier.height(2.dp))
                    Box(
                        Modifier
                            .size(6.dp)
                            .clip(CircleShape)
                            .background(g.seed),
                    )
                }
            }
        }
    }
}

/**
 * Island v5: one black pill, ten live kinds, compact/expanded/split.
 * The queue/host version remains [SukoonIslandHost]; this is the declarative
 * pill (web `.sk-island5` / RN `SukoonIslandV5` twin).
 */
@Composable
fun SukoonIsland(
    kind: SukoonIslandKind,
    modifier: Modifier = Modifier,
    state: SukoonIslandState = SukoonIslandState.Compact,
    title: String? = null,
    subtitle: String? = null,
    value: String? = null,
    meter: Float? = null,
    delta: String? = null,
    deltaUp: Boolean = true,
    onAccept: (() -> Unit)? = null,
    onDecline: (() -> Unit)? = null,
    splitTitle: String? = null,
    onClick: (() -> Unit)? = null,
    expandedContent: (@Composable () -> Unit)? = null,
) {
    val isl = SukoonTokens.Island
    if (state == SukoonIslandState.Split) {
        Row(
            modifier = modifier,
            horizontalArrangement = Arrangement.spacedBy(isl.splitGap),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IslandPill(
                kind, SukoonIslandState.Compact, title, subtitle, value, meter,
                delta, deltaUp, onAccept, onDecline, onClick, null,
            )
            Row(
                modifier = Modifier
                    .heightIn(min = isl.splitMinHeight)
                    .shadow(18.dp, RoundedCornerShape(999.dp))
                    .clip(RoundedCornerShape(999.dp))
                    .background(isl.background)
                    .padding(horizontal = 16.dp, vertical = 7.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                SukoonSeedDot(size = 9.dp)
                if (splitTitle != null) {
                    Text(
                        splitTitle,
                        color = isl.ink,
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold,
                    )
                }
            }
        }
        return
    }
    IslandPill(
        kind, state, title, subtitle, value, meter, delta, deltaUp,
        onAccept, onDecline, onClick, expandedContent, modifier,
    )
}

@Composable
private fun IslandPill(
    kind: SukoonIslandKind,
    state: SukoonIslandState,
    title: String?,
    subtitle: String?,
    value: String?,
    meter: Float?,
    delta: String?,
    deltaUp: Boolean,
    onAccept: (() -> Unit)?,
    onDecline: (() -> Unit)?,
    onClick: (() -> Unit)?,
    expandedContent: (@Composable () -> Unit)?,
    modifier: Modifier = Modifier,
) {
    val isl = SukoonTokens.Island
    val expanded = state == SukoonIslandState.Expanded
    val shape = if (expanded) {
        sukoonPetalShape(isl.petalLarge, isl.petalSeed)
    } else {
        RoundedCornerShape(999.dp)
    }
    Column(
        modifier = modifier
            .widthIn(max = if (expanded) isl.expandedWidth else isl.maxWidth)
            .heightIn(min = if (expanded) 0.dp else isl.compactMinHeight)
            .shadow(18.dp, shape)
            .clip(shape)
            .background(isl.background)
            .border(1.dp, isl.ink.copy(alpha = 0.1f), shape)
            .then(
                if (onClick != null) {
                    Modifier.clickable(role = Role.Button) { onClick() }
                } else {
                    Modifier
                },
            )
            .padding(
                horizontal = if (expanded) isl.expandedPaddingInline else isl.compactPaddingInline,
                vertical = if (expanded) isl.expandedPaddingBlock else isl.compactPaddingBlock,
            )
            .semantics {
                contentDescription =
                    listOfNotNull(title, subtitle, value).joinToString("، ")
            },
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(isl.gap),
        ) {
            when (kind) {
                SukoonIslandKind.Recording -> Box(
                    Modifier
                        .size(isl.recDot)
                        .clip(CircleShape)
                        .background(isl.danger),
                )
                SukoonIslandKind.FaceUnlock -> Box(
                    Modifier
                        .size(isl.check)
                        .clip(CircleShape)
                        .background(isl.accept),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("✓", color = isl.ink, fontWeight = FontWeight.Bold)
                }
                SukoonIslandKind.Navigation ->
                    Text("➤", color = isl.ok, style = MaterialTheme.typography.titleLarge)
                else -> SukoonSeedDot(size = 9.dp)
            }
            Column(Modifier.weight(1f, fill = false)) {
                if (title != null) {
                    Text(
                        title,
                        color = isl.ink,
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold,
                        maxLines = 1,
                    )
                }
                if (subtitle != null) {
                    Text(
                        subtitle,
                        color = isl.ink.copy(alpha = 0.66f),
                        style = MaterialTheme.typography.bodySmall,
                        maxLines = 1,
                    )
                }
            }
            Spacer(Modifier.weight(1f))
            when {
                kind == SukoonIslandKind.Call && (onAccept != null || onDecline != null) -> {
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (onDecline != null) {
                            IslandAction("✕", isl.decline, "رفض", onDecline)
                        }
                        if (onAccept != null) {
                            IslandAction("✓", isl.accept, "قبول", onAccept)
                        }
                    }
                }
                delta != null -> Text(
                    delta,
                    color = if (deltaUp) isl.ok else isl.danger,
                    fontWeight = FontWeight.Bold,
                )
                value != null -> Text(value, color = isl.ink, fontWeight = FontWeight.Bold)
            }
        }
        if (meter != null) {
            val fraction = (meter / 100f).coerceIn(0f, 1f)
            Box(
                Modifier
                    .fillMaxWidth()
                    .height(isl.meterHeight)
                    .clip(RoundedCornerShape(3.dp))
                    .background(isl.ink.copy(alpha = 0.18f))
                    .semantics {
                        progressBarRangeInfo =
                            ProgressBarRangeInfo(fraction, 0f..1f)
                    },
            ) {
                Box(
                    Modifier
                        .fillMaxWidth(fraction)
                        .fillMaxHeight()
                        .clip(RoundedCornerShape(3.dp))
                        .background(
                            when (kind) {
                                SukoonIslandKind.Charging -> isl.ok
                                SukoonIslandKind.Share -> isl.shareMeter
                                else -> SukoonTokens.Glass.Light.seed
                            },
                        ),
                )
            }
        }
        if (expanded) {
            expandedContent?.invoke()
        }
    }
}

@Composable
private fun IslandAction(
    glyph: String,
    background: Color,
    description: String,
    onClick: () -> Unit,
) {
    Box(
        modifier = Modifier
            .size(SukoonTokens.Island.action)
            .clip(CircleShape)
            .background(background)
            .clickable(role = Role.Button) { onClick() }
            .semantics { contentDescription = description },
        contentAlignment = Alignment.Center,
    ) {
        Text(glyph, color = SukoonTokens.Island.ink)
    }
}
