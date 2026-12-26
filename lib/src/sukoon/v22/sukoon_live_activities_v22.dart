// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v22 — multi live activities in one black island.
///
/// A call, a song, a delivery and a workout can all be "live" at the
/// same time; the island must choose an order calmly and explain it.
/// [SukoonLivePriorityEngine] ranks [SukoonLiveActivityState]s
/// deterministically: a call always leads, and a *learned* preference
/// (e.g. "this user always taps the music first") can lift media above
/// delivery/workout — but never above a call. [SukoonMultiLiveIsland]
/// renders the simultaneous compact rows plus an expanded card for
/// the selected activity, with the ranking explained in Arabic.
///
/// Honesty: this is the in-app mirror. Real iOS Live Activities /
/// Dynamic Island and Android ongoing notifications are owned by the
/// OS — wire these states to ActivityKit / a foreground service (see
/// `templates/music_player_app.dart` for setup snippets). Demo data
/// is simulated and marked as such; interactions are local state.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20/v21 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.dark = true,
    this.radius = 26,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final bool dark;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return ClipRRect(
      borderRadius: _petal(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF1C241C).withValues(alpha: 0.82)
                : const Color(0xFFFBF9F1).withValues(alpha: 0.85),
            borderRadius: _petal(radius),
            border: Border.all(color: ink.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SeedDot extends StatelessWidget {
  const _SeedDot({this.size = 8, this.color = _gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

// ---------------------------------------------------------------------------
// Models + priority engine
// ---------------------------------------------------------------------------

/// The live-activity families the island knows how to rank.
enum SukoonLiveKind {
  media('موسيقى', Icons.music_note_rounded),
  call('مكالمة', Icons.call_rounded),
  delivery('توصيل', Icons.delivery_dining_rounded),
  workout('تمرين', Icons.directions_run_rounded);

  const SukoonLiveKind(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;
}

/// One live activity as plain data. Feed from your player / call /
/// order / workout state; Sukoon ranks and renders.
@immutable
class SukoonLiveActivityState {
  SukoonLiveActivityState({
    required this.id,
    required this.kind,
    required this.title,
    this.subtitle = '',
    this.progress,
    this.etaMinutes,
    this.isPlaying = false,
    DateTime? startedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  final String id;
  final SukoonLiveKind kind;
  final String title;
  final String subtitle;

  /// 0–1 completion (song position, workout, delivery route), if any.
  final double? progress;

  /// Minutes remaining (delivery ETA, call/workout elapsed inverse).
  final int? etaMinutes;

  /// Media only: currently playing (drives the calm wave bars).
  final bool isPlaying;
  final DateTime startedAt;

  SukoonLiveActivityState copyWith({
    String? title,
    String? subtitle,
    double? progress,
    int? etaMinutes,
    bool? isPlaying,
  }) => SukoonLiveActivityState(
    id: id,
    kind: kind,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    progress: progress ?? this.progress,
    etaMinutes: etaMinutes ?? this.etaMinutes,
    isPlaying: isPlaying ?? this.isPlaying,
    startedAt: startedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonLiveActivityState &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.progress == progress &&
      other.etaMinutes == etaMinutes &&
      other.isPlaying == isPlaying &&
      other.startedAt == startedAt;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    subtitle,
    progress,
    etaMinutes,
    isPlaying,
    startedAt,
  );
}

/// Deterministic island ranking with a learned-preference lift.
///
/// Base scores: delivery 500, media 450, workout 400 — so by default a
/// delivery leads the non-call pack. A learned weight (0–1 per kind,
/// e.g. from how often the user taps that activity first) adds up to
/// +350, enough for loved media to outrank delivery and workout.
/// A call is not scored at all: it always ranks first, and no learned
/// weight can change that. Ties break by [SukoonLiveActivityState
/// .startedAt] (older first), then id — same input, same order.
abstract final class SukoonLivePriorityEngine {
  static const Map<SukoonLiveKind, double> _base = <SukoonLiveKind, double>{
    SukoonLiveKind.delivery: 500,
    SukoonLiveKind.media: 450,
    SukoonLiveKind.workout: 400,
    SukoonLiveKind.call: 1000,
  };

  /// Maximum lift a learned weight of 1.0 can add.
  static const double learnedLift = 350;

  /// The score behind [rank] (exposed for explanations/tests).
  /// Calls score a fixed 1000; learned weights never apply to them.
  static double scoreOf(
    SukoonLiveActivityState item, {
    Map<SukoonLiveKind, double> learnedWeights =
        const <SukoonLiveKind, double>{},
  }) {
    if (item.kind == SukoonLiveKind.call) return 1000;
    final double learned = (learnedWeights[item.kind] ?? 0).clamp(0.0, 1.0);
    return _base[item.kind]! + learned * learnedLift;
  }

  /// [items] in island order, highest priority first. Pure: the
  /// input list is not mutated.
  static List<SukoonLiveActivityState> rank(
    List<SukoonLiveActivityState> items, {
    Map<SukoonLiveKind, double> learnedWeights =
        const <SukoonLiveKind, double>{},
  }) {
    final List<SukoonLiveActivityState> out =
        List<SukoonLiveActivityState>.of(items)
          ..sort((SukoonLiveActivityState a, SukoonLiveActivityState b) {
            final bool aCall = a.kind == SukoonLiveKind.call;
            final bool bCall = b.kind == SukoonLiveKind.call;
            if (aCall != bCall) return aCall ? -1 : 1;
            final int byScore = scoreOf(
              b,
              learnedWeights: learnedWeights,
            ).compareTo(scoreOf(a, learnedWeights: learnedWeights));
            if (byScore != 0) return byScore;
            final int byStart = a.startedAt.compareTo(b.startedAt);
            if (byStart != 0) return byStart;
            return a.id.compareTo(b.id);
          });
    return out;
  }

  /// One calm Arabic sentence explaining the current order.
  static String explainAr(
    List<SukoonLiveActivityState> ranked, {
    Map<SukoonLiveKind, double> learnedWeights =
        const <SukoonLiveKind, double>{},
  }) {
    if (ranked.isEmpty) return 'لا أنشطة حية الآن — الجزيرة هادئة';
    final SukoonLiveActivityState first = ranked.first;
    if (first.kind == SukoonLiveKind.call) {
      return 'المكالمة أولًا دائمًا — لا شيء يتقدّم عليها، '
          'مهما تعلّمت الجزيرة من عاداتك';
    }
    final double learned = (learnedWeights[first.kind] ?? 0).clamp(0.0, 1.0);
    if (learned >= 0.5) {
      return 'تعلّمت الجزيرة أنك تفتح ${first.kind.labelAr} أولًا، '
          'فقدّمتها — لكن مكالمة واردة ستتقدّم عليها فورًا';
    }
    return '${first.kind.labelAr} في المقدمة بترتيبها الطبيعي، '
        'والمكالمة وحدها تتقدّم على الجميع';
  }
}

// ---------------------------------------------------------------------------
// Multi live island widget
// ---------------------------------------------------------------------------

/// Simultaneous live activities: compact black-island rows in ranked
/// order (tap one to expand it), an expanded glass card for the
/// selected activity, and a learned-preference toggle that re-ranks
/// live so the priority logic is visible, not magic.
///
/// Pass [activities] from your real state, or leave null for the
/// simulated demo set (call + song + delivery + workout).
class SukoonMultiLiveIsland extends StatefulWidget {
  const SukoonMultiLiveIsland({
    super.key,
    this.activities,
    this.learnedWeights = const <SukoonLiveKind, double>{
      SukoonLiveKind.media: 0.8,
    },
    this.onSelect,
    this.dark = true,
  });

  final List<SukoonLiveActivityState>? activities;

  /// Initial learned weights; the toggle below flips media learning
  /// on/off locally to demonstrate re-ranking.
  final Map<SukoonLiveKind, double> learnedWeights;
  final ValueChanged<SukoonLiveActivityState>? onSelect;
  final bool dark;

  @override
  State<SukoonMultiLiveIsland> createState() => _SukoonMultiLiveIslandState();
}

class _SukoonMultiLiveIslandState extends State<SukoonMultiLiveIsland> {
  late List<SukoonLiveActivityState> _activities;
  late Map<SukoonLiveKind, double> _weights;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _activities = widget.activities ?? _demoActivities(DateTime.now());
    _weights = Map<SukoonLiveKind, double>.of(widget.learnedWeights);
  }

  /// SIMULATED demo activities (marked as such; nothing is live).
  static List<SukoonLiveActivityState> _demoActivities(DateTime now) =>
      <SukoonLiveActivityState>[
        SukoonLiveActivityState(
          id: 'song',
          kind: SukoonLiveKind.media,
          title: 'ليل الزيتون',
          subtitle: 'فرقة الساحل',
          progress: 0.62,
          isPlaying: true,
          startedAt: now.subtract(const Duration(minutes: 2)),
        ),
        SukoonLiveActivityState(
          id: 'order',
          kind: SukoonLiveKind.delivery,
          title: 'طلب الزيتون والخبز',
          subtitle: 'السائق في الحي المجاور',
          progress: 0.78,
          etaMinutes: 9,
          startedAt: now.subtract(const Duration(minutes: 24)),
        ),
        SukoonLiveActivityState(
          id: 'run',
          kind: SukoonLiveKind.workout,
          title: 'جري المساء',
          subtitle: '٤٫٢ كم · نبض ١٣٨',
          progress: 0.45,
          etaMinutes: 18,
          startedAt: now.subtract(const Duration(minutes: 16)),
        ),
        SukoonLiveActivityState(
          id: 'call',
          kind: SukoonLiveKind.call,
          title: 'أمّي',
          subtitle: 'مكالمة جارية · ٠٣:١٢',
          startedAt: now.subtract(const Duration(minutes: 3)),
        ),
      ];

  bool get _mediaLearned => (_weights[SukoonLiveKind.media] ?? 0) >= 0.5;

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final List<SukoonLiveActivityState> ranked = SukoonLivePriorityEngine.rank(
      _activities,
      learnedWeights: _weights,
    );
    final SukoonLiveActivityState? selected = ranked.isEmpty
        ? null
        : ranked.firstWhere(
            (SukoonLiveActivityState a) => a.id == _selectedId,
            orElse: () => ranked.first,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // The black island itself: every live activity, ranked.
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: _island,
            borderRadius: _petal(34),
            border: Border.all(color: _ivory.withValues(alpha: 0.08)),
          ),
          child: ranked.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const _SeedDot(size: 8),
                      const SizedBox(width: 9),
                      Text(
                        'الجزيرة هادئة',
                        style: _style(15, FontWeight.w700, _ivory),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < ranked.length; i++) ...<Widget>[
                      if (i > 0)
                        Container(
                          height: 1,
                          color: _ivory.withValues(alpha: 0.08),
                        ),
                      _islandRow(ranked[i], i, selected?.id == ranked[i].id),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 14),
        if (selected != null) _expandedCard(selected, dark),
        const SizedBox(height: 12),
        _Glass(
          dark: dark,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.psychology_rounded, size: 20, color: ink),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'أولوية متعلَّمة',
                      style: _style(16, FontWeight.w800, ink),
                    ),
                  ),
                  _LearnToggle(
                    value: _mediaLearned,
                    dark: dark,
                    onChanged: (bool v) => setState(() {
                      _weights = Map<SukoonLiveKind, double>.of(_weights)
                        ..[SukoonLiveKind.media] = v ? 0.8 : 0.0;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'الموسيقى أولًا عندي — جرّب إطفاءها ولاحظ إعادة الترتيب',
                style: _style(13.5, FontWeight.w500, muted),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: _SeedDot(size: 7),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      SukoonLivePriorityEngine.explainAr(
                        ranked,
                        learnedWeights: _weights,
                      ),
                      style: _style(14, FontWeight.w600, ink),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _islandRow(SukoonLiveActivityState a, int rank, bool selected) {
    final Color accent = a.kind == SukoonLiveKind.call ? _clay : _gold;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => _selectedId = a.id);
        widget.onSelect?.call(a);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: selected ? 0.32 : 0.18),
                borderRadius: _petal(14),
              ),
              child: Icon(a.kind.icon, size: 20, color: _ivory),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    a.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(15.5, FontWeight.w800, _ivory),
                  ),
                  Text(
                    a.subtitle.isEmpty ? a.kind.labelAr : a.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(
                      12.5,
                      FontWeight.w500,
                      _ivory.withValues(alpha: 0.62),
                    ),
                  ),
                  if (a.progress != null) ...<Widget>[
                    const SizedBox(height: 6),
                    _ProgressHairline(value: a.progress!, color: accent),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (a.kind == SukoonLiveKind.media)
              _WaveBars(playing: a.isPlaying)
            else if (a.etaMinutes != null)
              Text(
                '${a.etaMinutes} د',
                style: _style(13.5, FontWeight.w800, accent),
              )
            else if (a.kind == SukoonLiveKind.call)
              const _SeedDot(size: 9, color: _clay),
            const SizedBox(width: 10),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _ivory.withValues(alpha: selected ? 0.22 : 0.10),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${rank + 1}',
                style: _style(12, FontWeight.w800, _ivory),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expandedCard(SukoonLiveActivityState a, bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    return _Glass(
      dark: dark,
      radius: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: (a.kind == SukoonLiveKind.call ? _clay : _deep)
                      .withValues(alpha: 0.28),
                  borderRadius: _petal(18),
                ),
                child: Icon(a.kind.icon, size: 27, color: ink),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      a.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(19, FontWeight.w800, ink),
                    ),
                    Text(
                      '${a.kind.labelAr}'
                      '${a.subtitle.isEmpty ? '' : ' · ${a.subtitle}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(13.5, FontWeight.w500, muted),
                    ),
                  ],
                ),
              ),
              if (a.etaMinutes != null)
                Column(
                  children: <Widget>[
                    Text(
                      '${a.etaMinutes}',
                      style: _style(22, FontWeight.w800, _gold),
                    ),
                    Text('دقيقة', style: _style(11.5, FontWeight.w600, muted)),
                  ],
                ),
            ],
          ),
          if (a.progress != null) ...<Widget>[
            const SizedBox(height: 16),
            _ProgressHairline(
              value: a.progress!,
              color: _gold,
              track: ink.withValues(alpha: 0.14),
              height: 6,
            ),
            const SizedBox(height: 7),
            Text(
              'اكتمل ${(a.progress!.clamp(0.0, 1.0) * 100).round()}٪',
              style: _style(13, FontWeight.w600, muted),
            ),
          ],
          if (a.kind == SukoonLiveKind.media) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                _WaveBars(playing: a.isPlaying, color: _gold),
                const SizedBox(width: 9),
                Text(
                  a.isPlaying ? 'تُشغَّل الآن' : 'متوقفة مؤقتًا',
                  style: _style(13.5, FontWeight.w600, ink),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressHairline extends StatelessWidget {
  const _ProgressHairline({
    required this.value,
    required this.color,
    this.track,
    this.height = 4,
  });

  final double value;
  final Color color;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: track ?? _ivory.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(99),
    ),
    alignment: AlignmentDirectional.centerStart,
    child: FractionallySizedBox(
      widthFactor: value.clamp(0.0, 1.0),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    ),
  );
}

/// Calm static waveform bars (taller while playing). No glow, no loop.
class _WaveBars extends StatelessWidget {
  const _WaveBars({required this.playing, this.color = _gold});

  final bool playing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const List<double> heights = <double>[7, 13, 18, 11, 15];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        for (final double h in heights)
          Container(
            width: 3.5,
            height: playing ? h : 5,
            margin: const EdgeInsets.symmetric(horizontal: 1.6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: playing ? 0.95 : 0.45),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

class _LearnToggle extends StatelessWidget {
  const _LearnToggle({
    required this.value,
    required this.onChanged,
    required this.dark,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return Semantics(
      toggled: value,
      button: true,
      label: 'الموسيقى أولًا',
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? _deep : ink.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: ink.withValues(alpha: 0.12)),
          ),
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? _gold : (dark ? _ivory : _inkDark),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
