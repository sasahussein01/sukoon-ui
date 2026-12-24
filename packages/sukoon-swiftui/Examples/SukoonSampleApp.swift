// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// Sample gallery — copy this file into your app target (it is not part of
// the SukoonUI library product). It exercises every component, all ten
// presets, dark mode and Arabic RTL.

import SwiftUI
import SukoonUI

@main
struct SukoonSampleApp: App {
    var body: some Scene {
        WindowGroup {
            SukoonGalleryView()
        }
    }
}

struct SukoonGalleryView: View {
    @State private var preset: SukoonPreset = .sukoon
    @State private var isDark = false
    @State private var isRTL = true
    @State private var tab = "home"
    @State private var notifications = true
    @State private var volume = 0.65
    @State private var rating = 4
    @State private var name = ""
    @State private var search = ""
    @State private var code = ""
    @State private var segment = "all"
    @State private var showSheet = false
    @State private var showAlert = false
    @StateObject private var island = SukoonIslandState()

    // Computed directly: a view's own .sukoonTheme modifier feeds its
    // children, not its own @Environment. Child views would read
    // @Environment(\.sukoonTheme) instead.
    private var palette: SukoonPalette {
        preset.palette(for: isDark ? .dark : .light)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: SukoonSpacing.xl) {
                    header
                    presetPicker
                    buttonsSection
                    controlsSection
                    fieldsSection
                    indicatorsSection
                    rowsSection
                    Spacer(minLength: 110)
                }
                .padding(SukoonSpacing.page)
            }
            SukoonTabBar(
                items: [
                    SukoonTabItem(id: "home", title: "الرئيسية", systemImage: "house.fill"),
                    SukoonTabItem(id: "search", title: "بحث", systemImage: "magnifyingglass"),
                    SukoonTabItem(id: "alerts", title: "تنبيهات", systemImage: "bell.fill", badge: "3"),
                    SukoonTabItem(id: "profile", title: "حسابي", systemImage: "person.fill"),
                ],
                selection: $tab
            )
            .padding(.horizontal, SukoonSpacing.page)
            .padding(.bottom, SukoonSpacing.sm)
        }
        .sukoonBackground()
        .sukoonTheme(preset)
        .sukoonIsland(island)
        .preferredColorScheme(isDark ? .dark : .light)
        .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
        .sukoonSheet(isPresented: $showSheet) {
            VStack(spacing: SukoonSpacing.md) {
                SukoonSectionHeader("ورقة سكون", subtitle: "زوايا بتلة كبيرة ومقبض بذرة ذهبية")
                SukoonButton("إغلاق", fullWidth: true) { showSheet = false }
                Spacer()
            }
            .padding(SukoonSpacing.page)
        }
        .sukoonAlert(
            isPresented: $showAlert,
            title: "حذف العنصر؟",
            message: "لا يمكن التراجع عن هذا الإجراء.",
            actions: [
                SukoonAlertAction("إلغاء", role: .cancel),
                SukoonAlertAction("حذف", role: .destructive) {
                    island.show(systemImage: "trash.fill", title: "تم الحذف")
                },
            ]
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: SukoonSpacing.xs) {
            HStack(spacing: SukoonSpacing.xs) {
                SeedDot(size: 10)
                Text("سكون")
                    .sukoonFont(.display)
                    .foregroundStyle(palette.onSurface)
            }
            Text("لغة تصميم هادئة واحترافية — زوايا بتلة وبذرة ذهبية.")
                .sukoonFont(.body)
                .foregroundStyle(palette.muted)
            HStack(spacing: SukoonSpacing.sm) {
                SukoonChip("الوضع الليلي", systemImage: "moon.fill", isSelected: isDark) {
                    isDark.toggle()
                }
                SukoonChip("العربية RTL", systemImage: "textformat", isSelected: isRTL) {
                    isRTL.toggle()
                }
            }
        }
        .sukoonBloomIn()
    }

    private var presetPicker: some View {
        VStack(alignment: .leading, spacing: SukoonSpacing.sm) {
            SukoonSectionHeader("اللوحات", subtitle: "عشر هويات كاملة، فاتح وداكن")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SukoonSpacing.xs) {
                    ForEach(SukoonPreset.allCases) { candidate in
                        Button {
                            withAnimation(.sukoonBloom) { preset = candidate }
                        } label: {
                            VStack(spacing: SukoonSpacing.xxs) {
                                ZStack {
                                    Circle().fill(candidate.seed).frame(width: 38, height: 38)
                                    Circle().fill(candidate.accent)
                                        .frame(width: 13, height: 13)
                                        .offset(x: 12, y: 12)
                                }
                                Text(candidate.arabicLabel)
                                    .font(.caption2)
                                    .foregroundStyle(palette.onSurface)
                            }
                            .padding(SukoonSpacing.xs)
                            .background {
                                PetalShape.small()
                                    .fill(preset == candidate
                                          ? palette.primaryContainer
                                          : palette.surfaceContainer)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .sukoonBloomIn(delay: 0.05)
    }

    private var buttonsSection: some View {
        VStack(alignment: .leading, spacing: SukoonSpacing.sm) {
            SukoonSectionHeader("الأزرار")
            HStack(spacing: SukoonSpacing.sm) {
                SukoonButton("ابدأ الآن", seedDot: true) {
                    island.show(title: "أهلًا بك في سكون", message: "تم إظهار الجزيرة بنجاح")
                }
                SukoonButton("لاحقًا", variant: .secondary) { showSheet = true }
                SukoonButton("تخطي", variant: .ghost) { showAlert = true }
            }
        }
        .sukoonBloomIn(delay: 0.10)
    }

    private var controlsSection: some View {
        SukoonCard {
            VStack(spacing: SukoonSpacing.md) {
                SukoonToggle("الإشعارات", isOn: $notifications)
                Divider().overlay(palette.divider)
                VStack(alignment: .leading, spacing: SukoonSpacing.xs) {
                    Text("مستوى الصوت").sukoonFont(.label)
                        .foregroundStyle(palette.onSurface)
                    SukoonSlider(value: $volume)
                }
                SukoonSegmented(
                    options: [
                        SukoonSegmentOption(id: "all", title: "الكل"),
                        SukoonSegmentOption(id: "new", title: "جديد"),
                        SukoonSegmentOption(id: "fav", title: "المفضلة"),
                    ],
                    selection: $segment
                )
                HStack {
                    Text("تقييمك").sukoonFont(.label)
                        .foregroundStyle(palette.onSurface)
                    Spacer()
                    SukoonRating(rating: $rating)
                }
            }
        }
        .sukoonBloomIn(delay: 0.15)
    }

    private var fieldsSection: some View {
        VStack(alignment: .leading, spacing: SukoonSpacing.md) {
            SukoonSectionHeader("الحقول")
            SukoonSearchBar(text: $search)
            SukoonTextField("الاسم", placeholder: "اكتب اسمك", systemImage: "person", text: $name)
            SukoonOTPField(code: $code) { completed in
                island.show(systemImage: "checkmark.seal.fill",
                            title: "رمز صحيح", message: completed)
            }
        }
        .sukoonBloomIn(delay: 0.20)
    }

    private var indicatorsSection: some View {
        HStack(spacing: SukoonSpacing.xl) {
            SukoonProgressRing(progress: volume)
            VStack(alignment: .leading, spacing: SukoonSpacing.sm) {
                SukoonProgressBar(progress: volume)
                SukoonRating(value: 4.5)
                SukoonSeedLoader(label: "جارٍ التحميل")
            }
            Spacer()
            SukoonAvatar(name: "سارة حسين", badgeCount: 3)
        }
        .sukoonBloomIn(delay: 0.25)
    }

    private var rowsSection: some View {
        SukoonCard(padding: SukoonSpacing.md) {
            VStack(spacing: SukoonSpacing.xs) {
                SukoonSettingsRow(systemImage: "person.crop.circle",
                                  title: "الملف الشخصي", subtitle: "الاسم والصورة") {}
                Divider().overlay(palette.divider)
                SukoonSettingsRow(systemImage: "lock.fill", title: "الخصوصية") {
                    SukoonToggle(isOn: $notifications)
                }
            }
        }
        .sukoonBloomIn(delay: 0.30)
    }
}
