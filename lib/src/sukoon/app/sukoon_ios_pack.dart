// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// iPhone-grade polish pack, Sukoon identity: large collapsing titles,
// long-press context menus, action/share sheets, iOS-style alerts and
// search-with-cancel — petal corners, seed dot and sage-gold throughout.
// Original implementations; no Apple assets or trademarks.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app_bar.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../flexible_space_bar.dart';
import '../../input_decorator.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../list_tile.dart';
import '../../text_button.dart';
import '../../text_field.dart';
import '../feedback/sukoon_feedback.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_app.dart';

/// Large-title collapsing app bar (sliver). Use inside a [CustomScrollView]:
///
/// ```dart
/// CustomScrollView(slivers: [
///   SukoonLargeTitleAppBar(title: 'الإعدادات'),
///   SliverList(...),
/// ])
/// ```
class SukoonLargeTitleAppBar extends StatelessWidget {
  const SukoonLargeTitleAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.expandedHeight = 118,
  });

  /// Large title text.
  final String title;

  /// Trailing actions.
  final List<Widget>? actions;

  /// Leading widget.
  final Widget? leading;

  /// Expanded height.
  final double expandedHeight;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: expandedHeight,
      leading: leading,
      actions: actions,
      backgroundColor: context.colors.surface.withValues(alpha: 0.92),
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: SukoonSpacing.page,
          bottom: 14,
        ),
        expandedTitleScale: 1.55,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SukoonSeedDot(size: 7),
            const SizedBox(width: 8),
            Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One action in a [SukoonContextMenu] / [SukoonActionSheet].
class SukoonMenuAction {
  const SukoonMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  /// Action icon.
  final IconData icon;

  /// Action label.
  final String label;

  /// Handler.
  final VoidCallback onTap;

  /// Render in error color.
  final bool destructive;
}

/// Long-press context menu with a blooming preview card (iOS feel).
///
/// ```dart
/// SukoonContextMenu(
///   preview: MyCard(),
///   actions: [SukoonMenuAction(icon: Icons.share, label: 'مشاركة', onTap: share)],
///   child: MyCard(),
/// )
/// ```
class SukoonContextMenu extends StatelessWidget {
  const SukoonContextMenu({
    super.key,
    required this.child,
    required this.actions,
    this.preview,
  });

  /// The pressable content.
  final Widget child;

  /// Menu actions.
  final List<SukoonMenuAction> actions;

  /// Optional enlarged preview shown above the menu.
  final Widget? preview;

  Future<void> _open(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final ColorScheme scheme = context.colors;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'menu',
      barrierColor: scheme.scrim.withValues(alpha: 0.42),
      transitionDuration: SukoonMotion.settle,
      pageBuilder: (BuildContext context, _, __) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (preview != null) ...<Widget>[
                  preview!,
                  const SizedBox(height: SukoonSpacing.md),
                ],
                Container(
                  decoration: ShapeDecoration(
                    color: scheme.surfaceBright,
                    shape: const SukoonPetalBorder(radius: 26, seedRadius: 12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < actions.length; i++) ...<Widget>[
                        if (i > 0)
                          Divider(height: 1, color: scheme.outlineVariant),
                        ListTile(
                          leading: Icon(
                            actions[i].icon,
                            color: actions[i].destructive
                                ? scheme.error
                                : scheme.onSurface,
                          ),
                          title: Text(
                            actions[i].label,
                            style: TextStyle(
                              color: actions[i].destructive
                                  ? scheme.error
                                  : scheme.onSurface,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            actions[i].onTap();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: SukoonMotion.bloomCurve,
              reverseCurve: SukoonMotion.travelCurve,
            );
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.86, end: 1).animate(curved),
                child: child,
              ),
            );
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onLongPress: () => _open(context), child: child);
  }
}

/// iOS-style action sheet (bottom, grouped actions + cancel).
abstract final class SukoonActionSheet {
  /// Show the sheet; returns the tapped action index or null.
  static Future<int?> show(
    BuildContext context, {
    String? title,
    String? message,
    required List<SukoonMenuAction> actions,
    String cancelLabel = 'إلغاء',
  }) {
    final ColorScheme scheme = context.colors;
    return SukoonSheets.show<int>(
      context,
      builder: (BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (title != null)
            Text(
              title,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          if (message != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              message,
              style: context.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          Container(
            decoration: ShapeDecoration(
              color: scheme.surfaceBright,
              shape: const SukoonPetalBorder(radius: 26, seedRadius: 12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < actions.length; i++) ...<Widget>[
                  if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                  ListTile(
                    leading: Icon(
                      actions[i].icon,
                      color: actions[i].destructive
                          ? scheme.error
                          : scheme.primary,
                    ),
                    title: Text(
                      actions[i].label,
                      style: TextStyle(
                        color: actions[i].destructive
                            ? scheme.error
                            : scheme.onSurface,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, i),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: () => Navigator.pop(context),
              child: Text(cancelLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Share sheet with a row of share targets.
abstract final class SukoonShareSheet {
  /// Show the share sheet; returns the tapped target index or null.
  static Future<int?> show(
    BuildContext context, {
    required String title,
    required List<({IconData icon, String label})> targets,
  }) {
    final ColorScheme scheme = context.colors;
    return SukoonSheets.show<int>(
      context,
      builder: (BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonSeedDot(),
              const SizedBox(width: SukoonSpacing.sm),
              Text(title, style: context.textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: targets.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: SukoonSpacing.md),
              itemBuilder: (BuildContext context, int i) {
                return SukoonPressable(
                  onTap: () => Navigator.pop(context, i),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 60,
                        height: 60,
                        decoration: ShapeDecoration(
                          color: scheme.primaryContainer.withValues(
                            alpha: 0.65,
                          ),
                          shape: const SukoonPetalBorder(
                            radius: 24,
                            seedRadius: 10,
                          ),
                        ),
                        child: Icon(
                          targets[i].icon,
                          size: 27,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        targets[i].label,
                        style: context.textTheme.labelMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// iOS-style centered alert with stacked/divided actions.
abstract final class SukoonAlert {
  /// Show the alert; returns the tapped action index or null.
  static Future<int?> show(
    BuildContext context, {
    required String title,
    String? message,
    required List<String> actions,
    int? destructiveIndex,
  }) {
    final ColorScheme scheme = context.colors;
    return showGeneralDialog<int>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: scheme.scrim.withValues(alpha: 0.42),
      transitionDuration: SukoonMotion.settle,
      pageBuilder: (BuildContext context, _, __) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44),
            child: Container(
              decoration: ShapeDecoration(
                color: scheme.surfaceBright,
                shape: const SukoonPetalBorder(radius: 30, seedRadius: 14),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
                    child: Column(
                      children: <Widget>[
                        const SukoonSeedDot(),
                        const SizedBox(height: SukoonSpacing.sm),
                        Text(
                          title,
                          style: context.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        if (message != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            message,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (int i = 0; i < actions.length; i++) ...<Widget>[
                    Divider(height: 1, color: scheme.outlineVariant),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, i),
                        style: TextButton.styleFrom(
                          foregroundColor: i == destructiveIndex
                              ? scheme.error
                              : scheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: const RoundedRectangleBorder(),
                        ),
                        child: Text(actions[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: SukoonMotion.bloomCurve,
              reverseCurve: SukoonMotion.travelCurve,
            );
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
                child: child,
              ),
            );
          },
    );
  }
}

/// Search field with an animated cancel button (iOS pattern).
class SukoonSearchWithCancel extends StatefulWidget {
  const SukoonSearchWithCancel({
    super.key,
    this.hint = 'ابحث…',
    this.cancelLabel = 'إلغاء',
    this.onChanged,
    this.onCancel,
  });

  /// Placeholder.
  final String hint;

  /// Cancel button label.
  final String cancelLabel;

  /// Called on every keystroke.
  final ValueChanged<String>? onChanged;

  /// Called when cancel is tapped.
  final VoidCallback? onCancel;

  @override
  State<SukoonSearchWithCancel> createState() => _SukoonSearchWithCancelState();
}

class _SukoonSearchWithCancelState extends State<SukoonSearchWithCancel> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: widget.onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
        ),
        AnimatedSize(
          duration: SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          child: _focused
              ? TextButton(
                  onPressed: () {
                    _controller.clear();
                    _focus.unfocus();
                    widget.onChanged?.call('');
                    widget.onCancel?.call();
                  },
                  child: Text(widget.cancelLabel),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Safe-area / notch helpers.
abstract final class SukoonSafeArea {
  /// Top inset (status bar / notch).
  static double top(BuildContext context) => MediaQuery.paddingOf(context).top;

  /// Bottom inset (gesture bar).
  static double bottom(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom;

  /// Whether the device likely has a notch / punch-hole (large top inset).
  static bool hasNotch(BuildContext context) => top(context) > 28;

  /// Page padding that respects safe areas and the island.
  static EdgeInsets pagePadding(
    BuildContext context, {
    bool islandSpace = false,
  }) {
    return EdgeInsets.fromLTRB(
      SukoonSpacing.page,
      top(context) + (islandSpace ? 64 : SukoonSpacing.md),
      SukoonSpacing.page,
      bottom(context) + SukoonSpacing.lg,
    );
  }
}
