// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI — a calm, distinctive design system for Android apps.
///
/// Built by upgrading the Material 3 source (material_ui 1.14.0) with
/// Seed Bloom motion, petal shapes, and integrated Liquid Glass elements
/// (liquid_glass_widgets 1.33.0). See UPSTREAM.md for attribution.
///
/// Quick start: `runApp(SukoonApp(island: true, home: HomePage()))` —
/// or set `theme: SukoonTheme.light()`, `darkTheme: SukoonTheme.dark()`.
///
/// Learn more about Material Design widgets on the [Flutter YouTube channel](https://www.youtube.com/watch?v=DL0Ix1lnC4w).
///
/// See also:
///
///  * [docs.flutter.dev/ui/widgets/material](https://docs.flutter.dev/ui/widgets/material)
///    for a catalog of commonly-used Material component widgets.
///  * [m3.material.io](https://m3.material.io/) for the Material 3 specification
///  * [m2.material.io](https://m2.material.io/) for the Material 2 specification
/// @docImport 'package:intl/intl.dart';
library sukoon_ui;

export 'package:flutter/widgets.dart';

export 'src/about.dart';
export 'src/action_buttons.dart';
export 'src/action_chip.dart';
export 'src/action_icons_theme.dart';
export 'src/adaptive_text_selection_toolbar.dart';
export 'src/animated_icons.dart';
export 'src/app.dart';
export 'src/app_bar.dart';
export 'src/app_bar_theme.dart';
export 'src/arc.dart';
export 'src/autocomplete.dart';
export 'src/badge.dart';
export 'src/badge_theme.dart';
export 'src/banner.dart';
export 'src/banner_theme.dart';
export 'src/bottom_app_bar.dart';
export 'src/bottom_app_bar_theme.dart';
export 'src/bottom_navigation_bar.dart';
export 'src/bottom_navigation_bar_theme.dart';
export 'src/bottom_sheet.dart';
export 'src/bottom_sheet_theme.dart';
export 'src/button.dart';
export 'src/button_bar.dart';
export 'src/button_bar_theme.dart';
export 'src/button_style.dart';
export 'src/button_style_button.dart';
export 'src/button_theme.dart';
export 'src/calendar_date_picker.dart';
export 'src/card.dart';
export 'src/card_theme.dart';
export 'src/carousel.dart';
export 'src/carousel_theme.dart';
export 'src/checkbox.dart';
export 'src/checkbox_list_tile.dart';
export 'src/checkbox_theme.dart';
export 'src/chip.dart';
export 'src/chip_theme.dart';
export 'src/choice_chip.dart';
export 'src/circle_avatar.dart';
export 'src/color_scheme.dart';
export 'src/colors.dart';
export 'src/constants.dart';
export 'src/curves.dart';
export 'src/data_table.dart';
export 'src/data_table_source.dart';
export 'src/data_table_theme.dart';
export 'src/date.dart';
export 'src/date_picker.dart';
export 'src/date_picker_theme.dart';
export 'src/debug.dart';
export 'src/desktop_text_selection.dart';
export 'src/desktop_text_selection_toolbar.dart';
export 'src/desktop_text_selection_toolbar_button.dart';
export 'src/dialog.dart';
export 'src/dialog_theme.dart';
export 'src/divider.dart';
export 'src/divider_theme.dart';
export 'src/drawer.dart';
export 'src/drawer_header.dart';
export 'src/drawer_theme.dart';
export 'src/dropdown.dart';
export 'src/dropdown_menu.dart';
export 'src/dropdown_menu_form_field.dart';
export 'src/dropdown_menu_theme.dart';
export 'src/elevated_button.dart';
export 'src/elevated_button_theme.dart';
export 'src/elevation_overlay.dart';
export 'src/expand_icon.dart';
export 'src/expansion_panel.dart';
export 'src/expansion_tile.dart';
export 'src/expansion_tile_theme.dart';
export 'src/filled_button.dart';
export 'src/filled_button_theme.dart';
export 'src/filter_chip.dart';
export 'src/flexible_space_bar.dart';
export 'src/floating_action_button.dart';
export 'src/floating_action_button_location.dart';
export 'src/floating_action_button_theme.dart';
export 'src/global_material_localizations.dart';
export 'src/grid_tile.dart';
export 'src/grid_tile_bar.dart';
export 'src/icon_button.dart';
export 'src/icon_button_theme.dart';
export 'src/icons.dart';
export 'src/ink_decoration.dart';
export 'src/ink_highlight.dart';
export 'src/ink_ripple.dart';
export 'src/ink_sparkle.dart';
export 'src/ink_splash.dart';
export 'src/ink_well.dart';
export 'src/input_border.dart';
export 'src/input_chip.dart';
export 'src/input_date_picker_form_field.dart';
export 'src/input_decorator.dart';
export 'src/l10n/generated_material_localizations.dart';
export 'src/list_tile.dart';
export 'src/list_tile_theme.dart';
export 'src/loading_indicator.dart';
export 'src/loading_indicator_theme.dart';
export 'src/magnifier.dart';
export 'src/material.dart';
export 'src/material_button.dart';
export 'src/material_localizations.dart';
export 'src/material_shape_border.dart' show MaterialShapeBorder;
export 'src/material_shapes.dart';
export 'src/material_state.dart';
export 'src/material_state_mixin.dart';
export 'src/menu_anchor.dart';
export 'src/menu_bar_theme.dart';
export 'src/menu_button_theme.dart';
export 'src/menu_style.dart';
export 'src/menu_theme.dart';
export 'src/mergeable_material.dart';
export 'src/migration_utility.dart';
export 'src/motion.dart';
export 'src/navigation_bar.dart';
export 'src/navigation_bar_theme.dart';
export 'src/navigation_drawer.dart';
export 'src/navigation_drawer_theme.dart';
export 'src/navigation_rail.dart';
export 'src/navigation_rail_theme.dart';
export 'src/no_splash.dart';
export 'src/outlined_button.dart';
export 'src/outlined_button_theme.dart';
export 'src/page.dart';
export 'src/page_transitions_theme.dart';
export 'src/paginated_data_table.dart';
export 'src/popup_menu.dart';
export 'src/popup_menu_theme.dart';
export 'src/predictive_back_page_transitions_builder.dart';
export 'src/progress_indicator.dart';
export 'src/progress_indicator_theme.dart';
export 'src/radio.dart';
export 'src/radio_list_tile.dart';
export 'src/radio_theme.dart';
export 'src/range_slider.dart';
export 'src/range_slider_parts.dart';
export 'src/refresh_indicator.dart';
export 'src/reorderable_list.dart';
export 'src/scaffold.dart'
    hide scaffoldDrawerExpandedOf, scaffoldEndDrawerExpandedOf;
export 'src/scrollbar.dart';
export 'src/scrollbar_theme.dart';
export 'src/search.dart';
export 'src/search_anchor.dart';
export 'src/search_bar_theme.dart';
export 'src/search_view_theme.dart';
export 'src/segmented_button.dart';
export 'src/segmented_button_theme.dart';
export 'src/selectable_text.dart';
export 'src/selection_area.dart';
export 'src/shadows.dart';
export 'src/shapes/shapes.dart';
export 'src/slider.dart';
export 'src/slider_parts.dart';
export 'src/slider_theme.dart';
export 'src/slider_value_indicator_shape.dart';
export 'src/snack_bar.dart';
export 'src/snack_bar_theme.dart';
export 'src/spell_check_suggestions_toolbar.dart';
export 'src/spell_check_suggestions_toolbar_layout_delegate.dart';
export 'src/stepper.dart';
export 'src/switch.dart';
export 'src/switch_list_tile.dart';
export 'src/switch_theme.dart';
export 'src/tab_bar_theme.dart';
export 'src/tab_controller.dart';
export 'src/tab_indicator.dart';
export 'src/tabs.dart';
export 'src/text_button.dart';
export 'src/text_button_theme.dart';
export 'src/text_field.dart';
export 'src/text_form_field.dart';
export 'src/text_selection.dart';
export 'src/text_selection_theme.dart';
export 'src/text_selection_toolbar.dart';
export 'src/text_selection_toolbar_text_button.dart';
export 'src/text_theme.dart';
export 'src/theme.dart';
export 'src/theme_data.dart';
export 'src/time.dart';
export 'src/time_picker.dart';
export 'src/time_picker_theme.dart';
export 'src/toggle_buttons.dart';
export 'src/toggle_buttons_theme.dart';
export 'src/tooltip.dart';
export 'src/tooltip_theme.dart';
export 'src/tooltip_visibility.dart';
export 'src/typography.dart';
export 'src/user_accounts_drawer_header.dart';

// Sukoon identity layer (new in this fork).
export 'src/sukoon/app/sukoon_app.dart';
export 'src/sukoon/app/sukoon_ios_pack.dart';
export 'src/sukoon/feedback/sukoon_effects.dart';
export 'src/sukoon/feedback/sukoon_feedback.dart' hide SukoonAnimatedCounter;
export 'src/sukoon/foundation/sukoon_presets.dart';
export 'src/sukoon/inputs/sukoon_inputs.dart';
export 'src/sukoon/island/sukoon_island.dart' hide SukoonLiveActivity;
export 'src/sukoon/layout/sukoon_layout.dart' hide SukoonSparkline;
export 'src/sukoon/media/sukoon_media.dart' hide SukoonLottie;
export 'src/sukoon/sukoon_glass.dart'
    hide SukoonGlassButton, SukoonGlassCard, SukoonGlassSurface;
export 'src/sukoon/sukoon_shapes.dart';
export 'src/sukoon/sukoon_theme.dart';
export 'src/sukoon/sukoon_tokens.dart';

// v4 flagship additions.
export 'src/sukoon/charts/sukoon_charts.dart';
export 'src/sukoon/inputs/sukoon_inputs_v4.dart';
export 'src/sukoon/island/sukoon_island_v2.dart';
export 'src/sukoon/kits/sukoon_kits_flow.dart';
export 'src/sukoon/kits/sukoon_kits_life.dart';
export 'src/sukoon/kits/sukoon_kits_social.dart';
export 'src/sukoon/motion/sukoon_motion_pack.dart';
export 'src/sukoon/studio/sukoon_studio.dart';

// Sukoon UI v5: adaptive intelligence, studio exports, schema forms,
// shader backgrounds, kits v5, haptics + sound composer.
export 'src/sukoon/adaptive/sukoon_adaptive.dart';
export 'src/sukoon/forms/sukoon_forms.dart';
export 'src/sukoon/media/sukoon_shaders.dart';
export 'src/sukoon/studio/sukoon_exports.dart';
export 'src/sukoon/feedback/sukoon_haptics.dart';
export 'src/sukoon/kits/sukoon_kits_v5.dart';

// Sukoon UI v6: visual flagship (materials, gradients, icon set, 3 new
// presets) + elevation pack (home widgets, standby, control center, lock
// screen, pay, camera, lyrics, radar, shortcuts, dashboards, life kits,
// island v3).
export 'src/sukoon/foundation/sukoon_icons.dart';
export 'src/sukoon/foundation/sukoon_materials.dart';
export 'src/sukoon/island/sukoon_island_v3.dart';
export 'src/sukoon/kits/sukoon_kits_v6a.dart'
    hide SukoonHourForecast, SukoonHomeWidget;
export 'src/sukoon/kits/sukoon_kits_v6b.dart';

// Sukoon UI v6.1: Wallet Flagship kit.
export 'src/sukoon/kits/sukoon_wallet.dart';
export 'src/sukoon/kits/sukoon_ai_chat.dart';
export 'src/sukoon/foundation/sukoon_guard.dart';

// Sukoon UI v6.2: slide-to-confirm fix, notification system v2, feature pack.
export 'src/sukoon/inputs/sukoon_slide_confirm.dart';
export 'src/sukoon/feedback/sukoon_notify.dart';
export 'src/sukoon/kits/sukoon_v62_pack.dart';

// Sukoon UI v9: Agent Kit Pro, brand/language icons, discovery masonry,
// island pro + logo islands, foolproof luxury + Guard v2.
export 'src/sukoon/agent/sukoon_agent.dart';
export 'src/sukoon/foundation/sukoon_brand_icons.dart';
export 'src/sukoon/foundation/sukoon_luxury.dart';
export 'src/sukoon/island/sukoon_island_pro.dart';
export 'src/sukoon/island/sukoon_island_logos.dart';
export 'src/sukoon/kits/sukoon_discovery.dart';

// Sukoon UI v7: mega modules (commerce, social, food, travel, health,
// education, finance, productivity, media pro, auth & security, dataviz
// pro, motion library, accessibility/i18n, smart components).
export 'src/sukoon/modules/modules.dart';

// Sukoon UI v11: library-first luxury for phone + web — Studio Pro,
// DevTools, command palette, collaboration, adaptive shells, growth,
// content/documents, spatial, voice/a11y, offline sync, premium emoji
// (Microsoft Fluent Emoji, MIT), one-liner luxury shells.
export 'src/sukoon/v11/sukoon_adaptive_shell.dart';
export 'src/sukoon/v11/sukoon_collaboration.dart';
export 'src/sukoon/v11/sukoon_command_palette.dart';
export 'src/sukoon/v11/sukoon_content.dart';
export 'src/sukoon/v11/sukoon_devtools.dart';
export 'src/sukoon/v11/sukoon_emoji.dart';
export 'src/sukoon/v11/sukoon_growth.dart';
export 'src/sukoon/v11/sukoon_luxury_shells.dart';
export 'src/sukoon/v11/sukoon_spatial.dart';
export 'src/sukoon/v11/sukoon_studio_pro.dart';
export 'src/sukoon/v11/sukoon_sync.dart';
export 'src/sukoon/v11/sukoon_voice_a11y.dart';

// Sukoon Fonts: bundled open-licensed (OFL) Arabic/Latin/display/mono
// families, curated pairings, iPhone system-font pairing (SF never
// bundled), font picker and theme applier. See docs/FONTS.md.
export 'src/sukoon/fonts/sukoon_font_picker.dart';
export 'src/sukoon/fonts/sukoon_fonts.dart';

// Sukoon UI v13: full Lottie system (12 original bundled animations,
// gallery registry, editor controls), Sukoon Smooth performance
// system (repaint isolation, scroll physics, page transitions, jank
// overlay), and Studio Pro v2 (harmony/gradient/shadow/shape studios,
// spacing rhythm, optical alignment). See docs/LOTTIE.md and
// docs/PERFORMANCE.md.
export 'src/sukoon/lottie/sukoon_lottie.dart';
export 'src/sukoon/lottie/sukoon_lottie_controls.dart';
export 'src/sukoon/smooth/sukoon_smooth.dart';
export 'src/sukoon/studio/studio_v2.dart';

// Integrated Liquid Glass elements (liquid_glass_widgets 1.33.0, MIT).
export 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show
        AdaptiveGlass,
        GlassAppBar,
        GlassButton,
        GlassCard,
        GlassChip,
        GlassContainer,
        GlassDialog,
        GlassListTile,
        GlassModalSheet,
        GlassQuality,
        GlassScaffold,
        GlassSearchBar,
        GlassSegmentedControl,
        GlassSlider,
        GlassSwitch,
        GlassTab,
        GlassTabBar,
        GlassTextField,
        GlassTheme,
        GlassThemeData,
        GlassToast,
        LiquidGlassSettings,
        LiquidRoundedSuperellipse;

// Sukoon Identity V2: petal asymmetry system, Living Stone material,
// functional seed, signature controls/surfaces/icons/motion. The
// anti-generic layer — see docs/IDENTITY_V2.md.
export 'src/sukoon/identity/sukoon_identity.dart';
export 'src/sukoon/identity/sukoon_sig_controls.dart';
export 'src/sukoon/identity/sukoon_sig_surfaces.dart';

// Sukoon UI v14: Glass Island identity — calm frosted matte glass, black
// island v4, droplet/leaf controls, glass studio. No glow/aurora defaults.
// The v14 SukoonGlassSurface/Card/Button supersede the pre-v14 liquid-glass
// widgets of the same name (hidden above; constructor-compatible).
export 'src/sukoon/glass/sukoon_glass_controls.dart';
export 'src/sukoon/glass/sukoon_glass_studio.dart';
export 'src/sukoon/glass/sukoon_glass_surface.dart';
export 'src/sukoon/glass/sukoon_glass_tokens.dart';
export 'src/sukoon/glass/sukoon_island_v4.dart';
// Sukoon UI v15: glass refraction/contrast, Island v5, completed glass
// component set, motion polish, a11y/perf hardening, flagship glass kits.
export 'src/sukoon/glass/sukoon_glass_refraction.dart';
export 'src/sukoon/glass/sukoon_island_v5.dart';
export 'src/sukoon/glass/sukoon_glass_components_v15.dart' hide GlassListTile;
export 'src/sukoon/glass/sukoon_glass_motion_v15.dart';
export 'src/sukoon/glass/sukoon_glass_a11y_perf_v15.dart';
export 'src/sukoon/kits/sukoon_glass_kits_v15.dart';
// Sukoon UI v16: deeper calm identity (procedural sage-wash backdrops,
// seed-tinted glass, island scroll reactor, light-glass auto perf),
// flagship travel/food/camera/maps kits, Island Studio v5 + refraction
// live preview. Calm glass, black island, no glow.
export 'src/sukoon/glass/sukoon_glass_identity_v16.dart';
export 'src/sukoon/kits/sukoon_glass_kits_v16.dart'
    hide SukoonTravelDestinationCard;
export 'src/sukoon/studio/sukoon_island_studio_v16.dart';

// Sukoon UI v17: photo-wash backdrop, audio-reactive island, glass
// shared transitions, flagship kits v2 (banking/wallet/health/sleep/
// learning/social), full theme studio export to all platforms,
// shareable island/glass recipe gallery, optional refraction shader
// with fallback. Calm glass, black island, no glow.
export 'src/sukoon/v17/sukoon_flagship_kits_v17.dart';
export 'src/sukoon/v17/sukoon_glass_transitions_v17.dart';
export 'src/sukoon/v17/sukoon_island_audio_v17.dart';
export 'src/sukoon/v17/sukoon_photo_backdrop_v17.dart';
export 'src/sukoon/v17/sukoon_recipe_gallery_v17.dart';
export 'src/sukoon/v17/sukoon_refraction_shader_v17.dart';
export 'src/sukoon/v17/sukoon_theme_studio_v17.dart';

// Sukoon UI v18: island multi live activities with priority queue,
// smart photo backdrop (calm crop + time-of-day wash), theme engine
// from one photo (full preset, all-platform export), kits v3
// travel/food/camera/maps, visual recipe studio with community recipe
// files, deeper home/lock/standby widgets. Calm glass, no glow.
export 'src/sukoon/v18/sukoon_island_multi_v18.dart';
export 'src/sukoon/v18/sukoon_widgets_live_v18.dart';
export 'src/sukoon/v18/sukoon_smart_backdrop_v18.dart';
export 'src/sukoon/v18/sukoon_photo_theme_v18.dart';
export 'src/sukoon/v18/sukoon_kits_v18.dart';
export 'src/sukoon/v18/sukoon_recipe_studio_v18.dart';

// Sukoon UI v19: island learns priorities (usage + context +
// schedule, explainable Arabic scores), glass motion engine v2 (one
// traveling element island->widget->lock), photo theme extended to
// icons/widgets/animated calm backdrops, kits v4 bank/health/
// learning, recipe studio generating real Flutter/web code with
// platform previews. Calm glass, black island, no glow.
export 'src/sukoon/v19/sukoon_island_learning_v19.dart';
export 'src/sukoon/v19/sukoon_glass_motion_v19.dart';
export 'src/sukoon/v19/sukoon_photo_theme_ext_v19.dart';
export 'src/sukoon/v19/sukoon_kits_v19.dart';
export 'src/sukoon/v19/sukoon_recipe_codegen_v19.dart';

// Sukoon UI v20: island learns your week (kind x weekday x phase
// pattern + calm proactive scheduling), photo theme full app icon
// pack + synced lock/home wallpapers with JSON manifest, recipe
// studio live preview with editable generated code round-trip,
// traveling element island->card->page across screens, kits v5
// social/travel with learned island. Calm glass, no glow.
export 'src/sukoon/v20/sukoon_island_weekly_v20.dart';
export 'src/sukoon/v20/sukoon_photo_pack_v20.dart';
export 'src/sukoon/v20/sukoon_recipe_studio_v20.dart';
export 'src/sukoon/v20/sukoon_traveling_v20.dart';
export 'src/sukoon/v20/sukoon_kits_v20.dart';
export 'src/sukoon/v20/sukoon_media_playback_v20.dart';

// Sukoon UI v21: media + system notifications completion —
// notification designer studio, notification center, channels/badges,
// queue/lyrics/output/sleep timer, podcast/radio/audiobook kits.
// Calm glass, black island, no glow.
export 'src/sukoon/v21/sukoon_media_notif_v21.dart' hide SukoonLyricLine;
export 'src/sukoon/v21/sukoon_kits_v21.dart';

// Sukoon UI v22: smart notifications + full music app — auto
// grouping, morning summary, channel rules, simultaneous live
// activities with learned priority, native-code notification studio.
// Calm glass, black island, no glow.
export 'src/sukoon/v22/sukoon_smart_notifications_v22.dart'
    hide SukoonMorningSummary, SukoonMorningSummaryCard;
export 'src/sukoon/v22/sukoon_live_activities_v22.dart';
export 'src/sukoon/v22/sukoon_notification_studio_v22.dart';
export 'src/sukoon/v22/sukoon_music_app_v22.dart';

// Sukoon UI v23: notifications that learn, morning summary voice/
// island scheduling, synced lyrics + smart playlists + share card,
// contextual live activities, full system bundle studio. Calm glass.
export 'src/sukoon/v23/sukoon_smart_learning_v23.dart'
    hide SukoonNotificationAction, SukoonDeliveryDecision;
export 'src/sukoon/v23/sukoon_music_v23.dart';
export 'src/sukoon/v23/sukoon_live_context_v23.dart' hide SukoonFocusMode;
export 'src/sukoon/v23/sukoon_system_bundle_v23.dart';

// Sukoon UI v24: delivery-time prediction + evening summary +
// unlock-read + island quick replies, lyrics translation/duet +
// skip learning, delivery/workout/cooking live activities + share
// links, bundle studio PNG icons + manifest merge check. Calm glass.
export 'src/sukoon/v24/sukoon_delivery_evening_v24.dart';
export 'src/sukoon/v24/sukoon_music_v24.dart';
export 'src/sukoon/v24/sukoon_live_bundle_v24.dart';

// Sukoon UI v25: explainable delivery decisions + correction
// learning, evening->morning sleep continuity, private conversation
// replies, lyrics alignment editor + remote duet + weekly taste,
// map ETA / heart-rate / cooking-voice live activities, bundle
// studio project package + manifest patcher. Calm glass, no glow.
export 'src/sukoon/v25/sukoon_delivery_explain_v25.dart';
export 'src/sukoon/v25/sukoon_music_live_v25.dart';
export 'src/sukoon/v25/sukoon_bundle_studio_v25.dart';

// Sukoon UI v26: anti-slop design-director audit (15-item scoring,
// functional-glass adaptation), rejection learning + what-if
// timeline, sleep debt, reply template packs, duet rooms + weekly
// share playlist, multimodal ETA + parallel cooking timers, full
// Flutter project generation from recipe + pre-publish check.
export 'src/sukoon/v26/sukoon_anti_slop_v26.dart';
export 'src/sukoon/v26/sukoon_smart_v26.dart';
export 'src/sukoon/v26/sukoon_project_gen_v26.dart';

// Sukoon UI v27: anti-slop applied to every legacy hub (rebuilt
// archive hubs v11-v26), notification rejection prediction + voice
// explanation adapter, sleep debt linked to morning summary +
// island, duet scheduling + live adapters, weekly playlist deep
// link share/open payload, project generator with actual ZIP +
// PNG icons + structural build check. No glow.
export 'src/sukoon/v27/sukoon_archive_hub_v27.dart';
export 'src/sukoon/v27/sukoon_project_zip_v27.dart';
export 'src/sukoon/v27/sukoon_smart_v27.dart';

// Sukoon UI v28: legacy sub-screens recomposed to the ledger
// standard, dark archive hubs with calibrated contrast, rejection
// voice-feedback learning, duet socket clock-sync, playlist QR +
// App Links, deflate project ZIP. Anti-slop, no glow.
export 'src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';
export 'src/sukoon/v28/sukoon_archive_dark_v28.dart';
export 'src/sukoon/v28/sukoon_smart_v28.dart';
export 'src/sukoon/v28/sukoon_project_deflate_v28.dart';

// Sukoon UI v29: remaining legacy sub-screens recomposed (zero
// legacy composition), voice learning linked to scheduling +
// morning summary, duet rehearsal visual sync, QR EC-H with seed
// logo, App Links hosting check, music/wallet project templates +
// automated pre-publish. Anti-slop, no glow.
export 'src/sukoon/v29/sukoon_remaining_subscreens_v29.dart';
export 'src/sukoon/v29/sukoon_smart_v29.dart';
export 'src/sukoon/v29/sukoon_project_templates_v29.dart';

// Sukoon UI v30: deeper health/travel/food kits as interactive
// ledgers with exact money, slop visual diff for PR screenshots,
// voice scheduling that learns from morning open/ignore, duet
// recording alignment + silent audience room, store/education/
// AI-agent project templates + pre-publish APK smoke model.
// Anti-slop, no glow.
export 'src/sukoon/v30/sukoon_kits_v30.dart';
export 'src/sukoon/v30/sukoon_smart_v30.dart';
export 'src/sukoon/v30/sukoon_templates_v30.dart';

// Sukoon UI v31: education/finance/productivity interactive ledger
// kits, health/travel/food project templates, personal summary time
// + rule week simulation, duet segment alignment + WAV adapter,
// audience QR-H tickets + live clap island. Anti-slop, no glow.
export 'src/sukoon/v31/sukoon_kits_v31.dart';
export 'src/sukoon/v31/sukoon_smart_v31.dart';
export 'src/sukoon/v31/sukoon_templates_v31.dart';

// Sukoon UI v32: social/commerce/media interactive ledger kits,
// social/commerce/media project templates, sleep-debt-linked
// morning summary + voice + month rule simulation, duet auto
// section alignment from lyrics + multitrack export, audience
// seat tickets + offline check-in ledger. Anti-slop, no glow.
export 'src/sukoon/v32/sukoon_kits_v32.dart';
export 'src/sukoon/v32/sukoon_smart_v32.dart';
export 'src/sukoon/v32/sukoon_templates_v32.dart';

// Sukoon UI v33: news/sports/real-estate kits + complete kit map,
// morning delay learning + island voice schedule, duet karaoke +
// DAW export, audience seat map + camera scan, slop history.
export 'src/sukoon/v33/sukoon_kits_v33.dart';
export 'src/sukoon/v33/sukoon_smart_v33.dart';
export 'src/sukoon/v33/sukoon_templates_v33.dart';
export 'src/sukoon/v33/sukoon_slop_history_v33.dart';

// Sukoon UI v34: finance/productivity templates (kit map 12/12),
// morning cap linked to actual time + week simulation, measured
// karaoke + linked DAW, seat zones/waitlist/batch entry, slop
// history measurement runs.
export 'src/sukoon/v34/sukoon_templates_v34.dart';
export 'src/sukoon/v34/sukoon_smart_v34.dart';
export 'src/sukoon/v34/sukoon_slop_history_v34.dart';

// Sukoon UI v35: local-AI/privacy/offline kits+templates (kit map
// 15/15), morning voice+island plan, karaoke auto-alignment + DAW
// word markers, dynamic seat pricing + adjacent waitlist, per-kit
// slop scores.
export 'src/sukoon/v35/sukoon_kits_v35.dart';
export 'src/sukoon/v35/sukoon_templates_v35.dart';
export 'src/sukoon/v35/sukoon_smart_v35.dart';
export 'src/sukoon/v35/sukoon_slop_v35.dart';

// Sukoon UI v36: mental-health/habits/journal kits+templates
// (kit map 18/18), morning voice-delay learning, multi-singer
// karaoke alignment, consented dynamic pricing, legacy recompose.
export 'src/sukoon/v36/sukoon_kits_v36.dart';
export 'src/sukoon/v36/sukoon_templates_v36.dart';
export 'src/sukoon/v36/sukoon_smart_v36.dart';
export 'src/sukoon/v36/sukoon_legacy_v36.dart';

// Sukoon UI v37: social-travel/language/kitchen kits+templates
// (kit map 21/21), morning voice island plan, group karaoke
// roles, collective-consent pricing fairness, emoji recompose.
export 'src/sukoon/v37/sukoon_kits_v37.dart';
export 'src/sukoon/v37/sukoon_templates_v37.dart';
export 'src/sukoon/v37/sukoon_smart_v37.dart';
export 'src/sukoon/v37/sukoon_legacy_v37.dart';

// Sukoon UI v38: games/podcast/social-maps kits+templates
// (kit map 24/24), morning channel learning, live karaoke
// role switching, adaptive collective pricing, sunset recompose.
export 'src/sukoon/v38/sukoon_kits_v38.dart';
export 'src/sukoon/v38/sukoon_templates_v38.dart';
export 'src/sukoon/v38/sukoon_smart_v38.dart';
export 'src/sukoon/v38/sukoon_legacy_v38.dart';

// Sukoon UI v39: cinema/books/museums kits+templates 27/27,
// morning channel timing, audience-vote karaoke, fairness-
// learned pricing, signature-home-dark legacy recompose.
export 'src/sukoon/v39/sukoon_kits_v39.dart';
export 'src/sukoon/v39/sukoon_templates_v39.dart';
export 'src/sukoon/v39/sukoon_smart_v39.dart';
export 'src/sukoon/v39/sukoon_legacy_v39.dart';

// Sukoon UI v40: flagship tactile controls (button/toggle/slider/
// segmented/stepper/dial/press card), island no-clip fix.
export 'src/sukoon/v40/sukoon_controls_v40.dart';
// Sukoon UI v41: controls generation 2 (dual range, triple switch,
// temperature dial, long-press progress, unified seed motion island).
export 'src/sukoon/v41/sukoon_controls_v41.dart';
// Sukoon UI v42: controls generation 3 (unified-bubble range, dual
// temp/humidity dial, quad switch, two-stage long press, seed flight
// confirm to the island).
export 'src/sukoon/v42/sukoon_controls_v42.dart';
// Sukoon UI v43: controls generation 4 (triple climate dial, range
// sheet exact edit, quad scene live preview, seed undo reverse flight).
export 'src/sukoon/v43/sukoon_controls_v43.dart';
// Sukoon UI v44: controls generation 5 (scheduled triple dial,
// range distribution curve sheet, quad scene room-map preview,
// multi-undo seed stack island).
export 'src/sukoon/v44/sukoon_controls_v44.dart';
// Sukoon UI v45: controls generation 6 (day-curve triple dial,
// two-period range compare with in-range counts, multi-room floor-plan
// map, selective undo history sheet).
export 'src/sukoon/v45/sukoon_controls_v45.dart';
// Sukoon UI v46: controls generation 7 (draggable day-curve schedule
// editor, three-period range compare, room map with direct light and
// warmth control, undo island synced with redo).
export 'src/sukoon/v46/sukoon_controls_v46.dart';
// Sukoon UI v47: controls generation 8 (day scene curve with movable
// scene points, four-period range compare, room climate map with
// sound and temperature, undo island with mini history and swipe).
export 'src/sukoon/v47/sukoon_controls_v47.dart';
// Sukoon UI v48: controls generation 9 (scene transition curve with
// duration bands and interpolated readout, four-period range compare
// with exact-share sheet, room climate map with per-room schedules,
// undo island with swipe preview).
export 'src/sukoon/v48/sukoon_controls_v48.dart';
// Sukoon UI v49: controls generation 10 (transition curve with
// next-scene island preview, four-period compare sheet with table
// export, room schedule copy to another room, undo swipe previewing
// two steps).
export 'src/sukoon/v49/sukoon_controls_v49.dart';
// Sukoon UI v50: controls generation 11 (live scene transition island
// with progress bar, four-period compare exporting a named file via a
// host adapter, room schedule copy with diff preview sheet, undo
// swipe previewing three steps).
export 'src/sukoon/v50/sukoon_controls_v50.dart';
// Sukoon UI v51: controls generation 12 (dual-room live scene island
// with two simultaneous transitions, four-period compare exporting a
// CSV + Markdown bundle via one host adapter call, room schedule
// merge — union of slots — with diff preview sheet, undo swipe
// previewing four steps).
export 'src/sukoon/v51/sukoon_controls_v51.dart';
// Sukoon UI v52: controls generation 13 (triple-room live scene
// island with three simultaneous transitions, four-period compare
// exporting a CSV + Markdown + JSON-manifest bundle via one host
// adapter call, room schedule merge with per-conflict resolution
// sheet, undo swipe previewing five steps).
export 'src/sukoon/v52/sukoon_controls_v52.dart';
// Sukoon UI v53: controls generation 14 (quad-room live scene
// island, export bundle manifest with byte sizes + checksums +
// verify, schedule merge with explained automatic conflict rules,
// undo swipe previewing six steps). Anti-slop skill embedded at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v53/sukoon_controls_v53.dart';

// Sukoon UI v54: controls generation 15 (five-room live scene
// island, export bundle with README.md + manifest checksums,
// schedule merge that learns manual choices, seven-stage compact
// undo swipe preview). Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v54/sukoon_controls_v54.dart';

// Sukoon UI v55: controls generation 16 (six-room live scene
// island with abbreviated room labels, export bundle with Arabic
// README.md + CHANGELOG.md + manifest checksums, schedule merge
// learning per room, eight-stage compact undo swipe preview with
// abbreviated action labels). Anti-slop skill embedded complete
// at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v55/sukoon_controls_v55.dart';

// Sukoon UI v56: controls generation 17 (seven-room live scene
// island in two rows ٤+٣, export bundle with Arabic README.md +
// CHANGELOG.md + CONTRIBUTING.md + manifest checksums, schedule
// merge learning per room and slot, nine-stage compact undo
// swipe preview with counter). Anti-slop skill embedded complete
// at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v56/sukoon_controls_v56.dart';

// Sukoon UI v57: controls generation 18 (eight-room live scene
// island balanced ٤+٤, seven-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// data.csv + report.md + manifest fingerprints covering SECURITY,
// schedule merge learning per room + slot + weekday, ten-stage
// compact undo swipe preview with always-visible counter naming
// the current stage). Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v57/sukoon_controls_v57.dart';

// Sukoon UI v58: controls generation 19 (nine-room live scene
// island rows ٥+٤, eight-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + data.csv + report.md + manifest
// fingerprints covering CODE_OF_CONDUCT, schedule merge
// learning per room + slot + weekday + season, eleven-stage
// compact undo swipe preview with always-visible counter
// naming the current stage above eleven mini seed-dots).
// Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v58/sukoon_controls_v58.dart';

// Sukoon UI v59: controls generation 20 (ten-room live scene
// island rows ٥+٥, nine-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + data.csv + report.md +
// manifest fingerprints covering SUPPORT, schedule merge
// learning per room + slot + weekday + season + weather,
// twelve-stage compact undo swipe preview with always-visible
// counter naming the current stage above twelve mini
// seed-dots). Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v59/sukoon_controls_v59.dart';

// Sukoon UI v60: controls generation 21 (eleven-room live
// scene island rows ٦+٥, ten-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + data.csv +
// report.md + manifest fingerprints covering GOVERNANCE,
// schedule merge learning per room + slot + weekday + season +
// weather + time bucket, thirteen-stage compact undo swipe
// preview with always-visible counter naming the current stage
// above thirteen mini seed-dots). Anti-slop skill embedded
// complete at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v60/sukoon_controls_v60.dart';

// Sukoon UI v61: controls generation 22 (twelve-room live
// scene island rows ٦+٦, eleven-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + data.csv + report.md + manifest
// fingerprints covering FUNDING.yml, schedule merge learning
// per room + slot + weekday + season + weather + time bucket +
// presence, fourteen-stage compact undo swipe preview with
// always-visible counter naming the current stage above
// fourteen mini seed-dots). Anti-slop skill embedded complete
// at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v61/sukoon_controls_v61.dart';

// Sukoon UI v62: controls generation 23 (thirteen-room live
// scene island rows ٧+٦, twelve-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + data.csv +
// report.md + manifest fingerprints covering CITATION.cff,
// schedule merge learning per room + slot + weekday + season +
// weather + time bucket + presence + lighting, fifteen-stage
// compact undo swipe preview with always-visible counter naming
// the current stage above fifteen mini seed-dots). Anti-slop
// skill embedded complete at skills/design-director-pro/ — read
// it before any UI.
export 'src/sukoon/v62/sukoon_controls_v62.dart';

// Sukoon UI v63: controls generation 24 (fourteen-room live
// scene island rows ٧+٧, thirteen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + data.csv + report.md + manifest
// fingerprints covering AUTHORS.md, schedule merge learning per
// room + slot + weekday + season + weather + time bucket +
// presence + lighting + activity, sixteen-stage compact undo
// swipe preview with always-visible counter naming the current
// stage above sixteen mini seed-dots). Anti-slop skill embedded
// complete at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v63/sukoon_controls_v63.dart';

// Sukoon UI v64: controls generation 25 (fifteen-room live
// scene island rows ٨+٧, fourteen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + NOTICE.md Arabic attribution / third-party
// notices template (commented placeholders, no invented names
// or licenses) + data.csv + report.md + manifest fingerprints
// covering NOTICE.md, schedule merge learning per room + slot +
// weekday + season + weather + time bucket + presence +
// lighting + activity + mood, seventeen-stage compact undo
// swipe preview with always-visible counter naming the current
// stage above seventeen mini seed-dots). Anti-slop skill
// embedded complete at skills/design-director-pro/ — read it
// before any UI.
export 'src/sukoon/v64/sukoon_controls_v64.dart';

// Sukoon UI v65: controls generation 26 (sixteen-room live
// scene island rows ٨+٨, fifteen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + NOTICE.md Arabic attribution template +
// THIRD_PARTY.md Arabic third-party components template
// (commented placeholders, no invented components or licenses)
// + data.csv + report.md + manifest fingerprints covering
// THIRD_PARTY.md, schedule merge learning per room + slot +
// weekday + season + weather + time bucket + presence +
// lighting + activity + mood + energy, eighteen-stage compact
// undo swipe preview with always-visible counter naming the
// current stage above eighteen mini seed-dots). Anti-slop skill
// embedded complete at skills/design-director-pro/ — read it
// before any UI.
export 'src/sukoon/v65/sukoon_controls_v65.dart';

// Sukoon UI v66: controls generation 27 (seventeen-room live
// scene island rows ٩+٨, sixteen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + NOTICE.md Arabic attribution template +
// THIRD_PARTY.md Arabic third-party components template
// (commented placeholders, no invented components or licenses) +
// ROADMAP.md Arabic roadmap template (commented placeholders, no
// invented dates/milestones/promises) + data.csv + report.md +
// manifest fingerprints covering ROADMAP.md, schedule merge
// learning per room + slot + weekday + season + weather + time
// bucket + presence + lighting + activity + mood + energy +
// focus, nineteen-stage compact undo swipe preview with
// always-visible counter naming the current stage above nineteen
// mini seed-dots). Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v66/sukoon_controls_v66.dart';

// Sukoon UI v67: controls generation 28 (eighteen-room live
// scene island rows ٩+٩, seventeen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + NOTICE.md Arabic attribution template +
// THIRD_PARTY.md Arabic third-party components template
// (commented placeholders, no invented components or licenses) +
// ROADMAP.md Arabic roadmap template (commented placeholders, no
// invented dates/milestones/promises) + ARCHITECTURE.md Arabic
// architecture template (commented placeholders, no invented
// components/layers/decisions) + data.csv + report.md +
// manifest fingerprints covering ARCHITECTURE.md, schedule merge
// learning per room + slot + weekday + season + weather + time
// bucket + presence + lighting + activity + mood + energy +
// focus + noise, twenty-stage compact undo swipe preview with
// always-visible counter naming the current stage above twenty
// mini seed-dots). Anti-slop skill embedded complete at
// skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v67/sukoon_controls_v67.dart';

// Sukoon UI v68: controls generation 29 (nineteen-room live
// scene island rows ١٠+٩, eighteen-file export bundle with Arabic
// README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
// CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + FUNDING.yml
// commented funding template + CITATION.cff commented citation
// template (no invented authors/DOI/ORCID) + AUTHORS.md Arabic
// authors template (commented placeholders, no invented
// authors/emails) + NOTICE.md Arabic attribution template +
// THIRD_PARTY.md Arabic third-party components template
// (commented placeholders, no invented components or licenses) +
// ROADMAP.md Arabic roadmap template (commented placeholders, no
// invented dates/milestones/promises) + ARCHITECTURE.md Arabic
// architecture template (commented placeholders, no invented
// components/layers/decisions) + MIGRATION.md Arabic migration
// template (commented placeholders, no invented
// versions/dates/steps/commands) + data.csv + report.md +
// manifest fingerprints covering MIGRATION.md, schedule merge
// learning per room + slot + weekday + season + weather + time
// bucket + presence + lighting + activity + mood + energy +
// focus + noise + humidity, twenty-one-stage compact undo swipe
// preview with always-visible counter naming the current stage
// above twenty-one mini seed-dots). Anti-slop skill embedded
// complete at skills/design-director-pro/ — read it before any UI.
export 'src/sukoon/v68/sukoon_controls_v68.dart';
// Sukoon UI v70: composition system (Hero Composer) — one hue
// world, tinted hero scene with painted route arc, one human
// question, one input, ONE primary action, quiet trust row.
// Peek-grade coordination in Sukoon identity; read
// skills/sukoon-composition/SKILL.md before home/landing screens.
export 'src/sukoon/v70/sukoon_composition_v70.dart';
// Sukoon UI v71: living composition — animated hero scene
// (SukoonHeroSceneV2), complete hero flows (SukoonHeroFlow +
// parcel/finance/health/travel presets with real states), logo
// sheet dialog v2 (search/detents/multi-select), measured
// composition audit v2. Read skills/sukoon-composition/SKILL.md.
export 'src/sukoon/v71/sukoon_composition_v71.dart';
// Sukoon UI v71 finance: dark calm-matte finance world —
// safe-to-spend hero, balance card, upcoming tiles, owed ledger,
// arc gauge, subscriptions, activity ledger, insights chart,
// keypad-first composer, one-liner SukoonFinanceApp. Deep olive/ink
// solid surfaces, one lime-sage accent, gold micro-seed; read the
// dark finance recipe in skills/sukoon-composition/SKILL.md.
export 'src/sukoon/v71/sukoon_finance_v71.dart';
// Sukoon UI v71 wallet: foolproof locked-composition wallet shell
// (data-only params), pay sheet over blur with real QR, and
// SukoonGuard debug composition audit. See templates/wallet_app.dart
// and the dumb-agent-proof section of the composition skill.
export 'src/sukoon/v71/sukoon_wallet_v71.dart';
// Sukoon UI v71 design intelligence: locked rhythm/type/surfaces,
// accent guard (radius/spacing/saturation/contrast clamps), music
// shelves + artwork tiles + floating dock, agent transparency
// (thought summary, tool tree, diff bars), debug guard overlay.
// Read skills/sukoon-patterns/SKILL.md before designing any screen.
export 'src/sukoon/v71/sukoon_intelligence_v71.dart';

// Sukoon UI v72: edge-to-edge system bars (transparent status/nav,
// luminance icon brightness, island merges with status area, dock
// floats above nav inset) + calm motion system v2 (seed bloom /
// shared axis / fade-through, sheet/dialog, stagger, predictive
// back). Defaults in SukoonApp; read skills/sukoon-patterns/
// references/system-bars-motion.md.
export 'src/sukoon/v72/sukoon_edge_v72.dart';
export 'src/sukoon/v72/sukoon_motion_v72.dart';
export 'src/sukoon/v73/sukoon_v73.dart';
