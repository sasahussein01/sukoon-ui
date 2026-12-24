package com.sukoon.example

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import com.sukoon.ui.theme.SukoonPreset
import com.sukoon.ui.theme.SukoonTheme

/**
 * Sukoon Compose example entry point.
 * Copy this file + GalleryScreen.kt into an Android app module that depends
 * on :sukoon-ui (see ../README.md for wiring).
 */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            // Arabic-first: force RTL for the demo regardless of device locale.
            CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                SukoonTheme(preset = SukoonPreset.Sukoon, darkTheme = false) {
                    GalleryScreen()
                }
            }
        }
    }
}
