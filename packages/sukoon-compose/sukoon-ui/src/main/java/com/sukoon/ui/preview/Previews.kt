package com.sukoon.ui.preview

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Wallet
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.sukoon.ui.components.SukoonAvatar
import com.sukoon.ui.components.SukoonBottomNav
import com.sukoon.ui.components.SukoonButton
import com.sukoon.ui.components.SukoonButtonVariant
import com.sukoon.ui.components.SukoonCard
import com.sukoon.ui.components.SukoonChip
import com.sukoon.ui.components.SukoonNavItem
import com.sukoon.ui.components.SukoonProgress
import com.sukoon.ui.components.SukoonRating
import com.sukoon.ui.components.SukoonSearchBar
import com.sukoon.ui.components.SukoonSectionHeader
import com.sukoon.ui.components.SukoonSeedLoader
import com.sukoon.ui.components.SukoonSegmented
import com.sukoon.ui.components.SukoonSettingsTile
import com.sukoon.ui.components.SukoonSlider
import com.sukoon.ui.components.SukoonStepper
import com.sukoon.ui.components.SukoonTextField
import com.sukoon.ui.components.SukoonToggle
import com.sukoon.ui.theme.SukoonPreset
import com.sukoon.ui.theme.SukoonTheme

@Preview(name = "Sukoon Light RTL", showBackground = true, widthDp = 390, heightDp = 844)
@Composable
private fun SukoonLightPreview() {
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        SukoonTheme(preset = SukoonPreset.Sukoon, darkTheme = false) {
            GalleryContent()
        }
    }
}

@Preview(name = "Onyx Olive Dark RTL", showBackground = true, widthDp = 390, heightDp = 844)
@Composable
private fun SukoonDarkPreview() {
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        SukoonTheme(preset = SukoonPreset.OnyxOlive, darkTheme = true) {
            GalleryContent()
        }
    }
}

@Composable
private fun GalleryContent() {
    var toggle by remember { mutableStateOf(true) }
    var slider by remember { mutableFloatStateOf(0.65f) }
    var chip by remember { mutableIntStateOf(0) }
    var segment by remember { mutableIntStateOf(0) }
    var rating by remember { mutableIntStateOf(4) }
    var stepper by remember { mutableIntStateOf(2) }
    var nav by remember { mutableIntStateOf(0) }
    var query by remember { mutableStateOf("") }
    var name by remember { mutableStateOf("") }

    Column(
        modifier = Modifier
            .background(MaterialTheme.colorScheme.surface)
            .padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        SukoonSectionHeader(title = "سكون UI", subtitle = "مكونات Jetpack Compose")
        SukoonSearchBar(query = query, onQueryChange = { query = it })
        SukoonCard {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    SukoonAvatar(name = "أحمد رضا", online = true, badgeCount = 3)
                    Column {
                        Text("أحمد رضا", style = MaterialTheme.typography.titleMedium)
                        Text(
                            "عضو ذهبي",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                }
                SukoonProgress(progress = 0.72f, label = "هدف الادخار")
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    SukoonButton(text = "تأكيد", onClick = {})
                    SukoonButton(
                        text = "إلغاء",
                        onClick = {},
                        variant = SukoonButtonVariant.Tonal,
                    )
                }
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf("الكل", "مفضلة", "جديد").forEachIndexed { index, label ->
                SukoonChip(label = label, selected = chip == index, onClick = { chip = index })
            }
        }
        SukoonSegmented(
            options = listOf("يوم", "أسبوع", "شهر"),
            selectedIndex = segment,
            onSelect = { segment = it },
        )
        SukoonTextField(
            value = name,
            onValueChange = { name = it },
            label = "الاسم",
            placeholder = "اكتب اسمك",
        )
        SukoonSettingsTile(
            title = "الإشعارات",
            subtitle = "تنبيهات الجزيرة",
            icon = Icons.Filled.Notifications,
            trailing = { SukoonToggle(checked = toggle, onCheckedChange = { toggle = it }) },
        )
        SukoonSlider(value = slider, onValueChange = { slider = it })
        Row(
            horizontalArrangement = Arrangement.SpaceBetween,
            modifier = Modifier.fillMaxWidth(),
        ) {
            SukoonRating(rating = rating, onRatingChange = { rating = it })
            SukoonStepper(value = stepper, onValueChange = { stepper = it })
        }
        Row(horizontalArrangement = Arrangement.Center, modifier = Modifier.fillMaxWidth()) {
            SukoonSeedLoader()
        }
        Spacer(Modifier.height(4.dp))
        SukoonBottomNav(
            items = listOf(
                SukoonNavItem("الرئيسية", Icons.Filled.Home),
                SukoonNavItem("المحفظة", Icons.Filled.Wallet, badgeCount = 2),
                SukoonNavItem("حسابي", Icons.Filled.Person),
                SukoonNavItem("الإعدادات", Icons.Filled.Settings),
            ),
            selectedIndex = nav,
            onSelect = { nav = it },
        )
    }
}
