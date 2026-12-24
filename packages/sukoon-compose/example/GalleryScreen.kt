package com.sukoon.example

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Wallet
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sukoon.ui.components.SukoonBottomNav
import com.sukoon.ui.components.SukoonButton
import com.sukoon.ui.components.SukoonButtonVariant
import com.sukoon.ui.components.SukoonCard
import com.sukoon.ui.components.SukoonChip
import com.sukoon.ui.components.SukoonDialog
import com.sukoon.ui.components.SukoonIslandHost
import com.sukoon.ui.components.SukoonNavItem
import com.sukoon.ui.components.SukoonOtp
import com.sukoon.ui.components.SukoonProgress
import com.sukoon.ui.components.SukoonRating
import com.sukoon.ui.components.SukoonSearchBar
import com.sukoon.ui.components.SukoonSectionHeader
import com.sukoon.ui.components.SukoonSegmented
import com.sukoon.ui.components.SukoonSettingsTile
import com.sukoon.ui.components.SukoonSlider
import com.sukoon.ui.components.SukoonTextField
import com.sukoon.ui.components.SukoonToast
import com.sukoon.ui.components.SukoonToggle
import com.sukoon.ui.components.rememberSukoonIslandState

/** Full gallery of Sukoon Compose components, Arabic RTL. */
@Composable
fun GalleryScreen() {
    val island = rememberSukoonIslandState()
    var toast by remember { mutableStateOf<String?>(null) }
    var showDialog by remember { mutableStateOf(false) }
    var nav by remember { mutableIntStateOf(0) }
    var toggle by remember { mutableStateOf(true) }
    var slider by remember { mutableFloatStateOf(0.6f) }
    var chip by remember { mutableIntStateOf(0) }
    var segment by remember { mutableIntStateOf(1) }
    var rating by remember { mutableIntStateOf(5) }
    var query by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var otp by remember { mutableStateOf("12") }

    Box(Modifier.fillMaxSize()) {
        Scaffold(
            containerColor = MaterialTheme.colorScheme.surface,
            bottomBar = {
                SukoonBottomNav(
                    items = listOf(
                        SukoonNavItem("الرئيسية", Icons.Filled.Home),
                        SukoonNavItem("المحفظة", Icons.Filled.Wallet, badgeCount = 2),
                        SukoonNavItem("حسابي", Icons.Filled.Person),
                    ),
                    selectedIndex = nav,
                    onSelect = { nav = it },
                )
            },
        ) { padding ->
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .background(MaterialTheme.colorScheme.surface)
                    .padding(padding)
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 20.dp, vertical = 16.dp),
                verticalArrangement = Arrangement.spacedBy(18.dp),
            ) {
                SukoonSectionHeader(
                    title = "سكون UI",
                    subtitle = "Jetpack Compose — عشر هويات، عربي أولًا",
                )
                SukoonSearchBar(query = query, onQueryChange = { query = it })

                SukoonCard {
                    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text(
                            "رصيد المحفظة",
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        Text(
                            "12,480 ج.م",
                            style = MaterialTheme.typography.displayMedium,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface,
                        )
                        SukoonProgress(progress = 0.72f, label = "هدف الادخار")
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            SukoonButton(
                                text = "شحن",
                                onClick = {
                                    island.show(
                                        title = "تم الشحن",
                                        message = "أُضيف 500 ج.م إلى محفظتك",
                                        icon = Icons.Filled.CheckCircle,
                                    )
                                },
                            )
                            SukoonButton(
                                text = "حوار",
                                onClick = { showDialog = true },
                                variant = SukoonButtonVariant.Tonal,
                            )
                            SukoonButton(
                                text = "تنبيه",
                                onClick = { toast = "تم الحفظ بنجاح" },
                                variant = SukoonButtonVariant.Outlined,
                            )
                        }
                    }
                }

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("الكل", "مفضلة", "جديد", "عروض").forEachIndexed { index, label ->
                        SukoonChip(
                            label = label,
                            selected = chip == index,
                            onClick = { chip = index },
                        )
                    }
                }
                SukoonSegmented(
                    options = listOf("يوم", "أسبوع", "شهر"),
                    selectedIndex = segment,
                    onSelect = { segment = it },
                )
                SukoonTextField(
                    value = email,
                    onValueChange = { email = it },
                    label = "البريد الإلكتروني",
                    placeholder = "name@example.com",
                )
                SukoonOtp(code = otp, onCodeChange = { otp = it })
                SukoonSettingsTile(
                    title = "إشعارات الجزيرة",
                    subtitle = "تنبيهات عائمة هادئة",
                    icon = Icons.Filled.Notifications,
                    trailing = {
                        SukoonToggle(checked = toggle, onCheckedChange = { toggle = it })
                    },
                )
                Column {
                    Text(
                        "شدة التأثيرات ${(slider * 100).toInt()}٪",
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                    SukoonSlider(value = slider, onValueChange = { slider = it })
                }
                SukoonRating(rating = rating, onRatingChange = { rating = it })
                Spacer(Modifier.height(24.dp))
            }
        }

        SukoonIslandHost(island)
        SukoonToast(message = toast, onDismiss = { toast = null })

        if (showDialog) {
            SukoonDialog(
                title = "تأكيد العملية",
                message = "هل تريد متابعة الشحن بمبلغ 500 ج.م؟",
                confirmLabel = "تأكيد",
                onConfirm = {
                    showDialog = false
                    toast = "تم تأكيد العملية"
                },
                onDismiss = { showDialog = false },
            )
        }
    }
}
