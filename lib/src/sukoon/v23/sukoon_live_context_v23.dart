// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v23 (part B) — live activities that know where you are.
///
/// Sports, flight and navigation can all be "live" at once; which one
/// deserves the black island depends on context. Driving? Navigation
/// leads and the match rests. At the airport? The flight leads.
/// Eighty-ninth minute, one goal in it? The match earns its place —
/// unless Focus is on. Battery nearly gone? The island shrinks to its
/// minimal form and only the essential survives.
///
/// [SukoonContextualPriority] scores every live activity against a
/// [SukoonLiveContext] (driving, at airport, match minute, battery,
/// focus), ranks them deterministically, and explains the winner in
/// plain Arabic. [SukoonSportsLiveIslandCard],
/// [SukoonFlightLiveIslandCard] and [SukoonNavigationLiveIslandCard]
/// render each family in the black-island style;
/// [SukoonContextualLiveIsland] renders the winner with its reason.
///
/// Honesty: this is the in-app mirror. Real iOS Live Activities /
/// Dynamic Island and Android ongoing notifications are owned by the
/// OS — wire these models to ActivityKit / a foreground service and
/// feed them from your sports / flight / maps provider. Demo data is
/// simulated and marked as such.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:math' show max;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

// ---------------------------------------------------------------------------
// Shared chrome (file-local, mirrors the v20–v22 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);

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

/// Petal corner: three generous corners, one quiet small corner.
BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

String _fmtClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// «٣٠٠ م» distances stay in western digits next to timers: «300 م»,
/// «1.2 كم» beyond a kilometre.
String _fmtDistance(int meters) {
  if (meters < 1000) return '$meters م';
  final double km = meters / 1000;
  final String text = km >= 10 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
  return '$text كم';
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

/// Black island shell shared by every card in this file.
class _IslandShell extends StatelessWidget {
  const _IslandShell({required this.child, this.compact = false});

  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 20,
        vertical: compact ? 12 : 17,
      ),
      decoration: BoxDecoration(
        color: _island,
        borderRadius: _petal(compact ? 26 : 32),
        border: Border.all(color: _ivory.withValues(alpha: 0.08)),
      ),
      child: child,
    ),
  );
}

/// Thin progress track on the island, gold seed at the leading edge.
class _IslandProgress extends StatelessWidget {
  const _IslandProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final double p = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => SizedBox(
        height: 8,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              top: 3,
              bottom: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: _ivory.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Positioned(
              top: 3,
              bottom: 3,
              right: 0,
              width: c.maxWidth * p,
              child: Container(
                decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: max(0, c.maxWidth * p - 4),
              child: const _SeedDot(size: 8),
            ),
          ],
        ),
      ),
    );
  }
}

class _IslandHeader extends StatelessWidget {
  const _IslandHeader({
    required this.icon,
    required this.labelAr,
    this.trailing,
  });

  final IconData icon;
  final String labelAr;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      const _SeedDot(size: 7),
      const SizedBox(width: 8),
      Icon(icon, size: 16, color: _gold),
      const SizedBox(width: 6),
      Text(
        labelAr,
        style: _style(12.5, FontWeight.w700, _ivory.withValues(alpha: 0.72)),
      ),
      const Spacer(),
      if (trailing != null)
        Text(trailing!, style: _style(12.5, FontWeight.w700, _gold)),
    ],
  );
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// The contextual live-activity families.
enum SukoonLiveContextKind {
  sports('مباراة', Icons.sports_soccer_rounded),
  flight('رحلة طيران', Icons.flight_rounded),
  navigation('ملاحة', Icons.navigation_rounded);

  const SukoonLiveContextKind(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;
}

/// Common supertype so the priority engine can rank mixed families.
sealed class SukoonContextualLive {
  const SukoonContextualLive({required this.id});

  final String id;
  SukoonLiveContextKind get kind;

  /// One-line Arabic headline for lists / accessibility.
  String get headlineAr;
}

/// Match phases, with the Arabic label the island shows.
enum SukoonMatchPhase {
  preMatch('لم تبدأ بعد'),
  firstHalf('الشوط الأول'),
  halfTime('استراحة'),
  secondHalf('الشوط الثاني'),
  extraTime('وقت إضافي'),
  penalties('ركلات ترجيح'),
  finished('انتهت');

  const SukoonMatchPhase(this.labelAr);

  final String labelAr;

  bool get isLive =>
      this == SukoonMatchPhase.firstHalf ||
      this == SukoonMatchPhase.secondHalf ||
      this == SukoonMatchPhase.extraTime ||
      this == SukoonMatchPhase.penalties;
}

/// A live match. Feed score/minute from your sports provider.
@immutable
class SukoonSportsLive extends SukoonContextualLive {
  const SukoonSportsLive({
    required super.id,
    required this.homeTeamAr,
    required this.awayTeamAr,
    this.homeScore = 0,
    this.awayScore = 0,
    this.minute = 0,
    this.phase = SukoonMatchPhase.firstHalf,
    this.leagueAr,
    this.isFavoriteTeam = false,
    this.lastEventAr,
  });

  final String homeTeamAr;
  final String awayTeamAr;
  final int homeScore;
  final int awayScore;

  /// Match minute (0 before kick-off; may pass 90 in stoppage time).
  final int minute;
  final SukoonMatchPhase phase;
  final String? leagueAr;

  /// One of these teams is the user's — earns a small lift.
  final bool isFavoriteTeam;

  /// Latest event in Arabic, e.g. «هدف في الدقيقة ٨٧» (western digits
  /// fine). A fresh event lifts the match briefly in scoring.
  final String? lastEventAr;

  @override
  SukoonLiveContextKind get kind => SukoonLiveContextKind.sports;

  @override
  String get headlineAr => '$homeTeamAr $homeScore - $awayScore $awayTeamAr';

  bool get isLive => phase.isLive;
  bool get isFinished => phase == SukoonMatchPhase.finished;

  /// Final stretch: minute 75+.
  bool get isLate => isLive && minute >= 75;

  /// One goal (or none) in it — the result is still alive.
  bool get isClose => (homeScore - awayScore).abs() <= 1;

  /// Late *and* close: the minutes people actually watch.
  bool get isDecisive => isLate && isClose;

  /// 0–1 through a nominal 90 minutes.
  double get progress => (minute / 90).clamp(0.0, 1.0);

  String get minuteLabelAr => switch (phase) {
    SukoonMatchPhase.preMatch => 'لم تبدأ',
    SukoonMatchPhase.halfTime => 'استراحة',
    SukoonMatchPhase.finished => 'انتهت',
    SukoonMatchPhase.penalties => 'ركلات ترجيح',
    _ => "الدقيقة $minute'",
  };

  SukoonSportsLive copyWith({
    int? homeScore,
    int? awayScore,
    int? minute,
    SukoonMatchPhase? phase,
    String? lastEventAr,
  }) => SukoonSportsLive(
    id: id,
    homeTeamAr: homeTeamAr,
    awayTeamAr: awayTeamAr,
    homeScore: homeScore ?? this.homeScore,
    awayScore: awayScore ?? this.awayScore,
    minute: minute ?? this.minute,
    phase: phase ?? this.phase,
    leagueAr: leagueAr,
    isFavoriteTeam: isFavoriteTeam,
    lastEventAr: lastEventAr ?? this.lastEventAr,
  );

  /// SIMULATED demo match.
  static const SukoonSportsLive sample = SukoonSportsLive(
    id: 'match-1',
    homeTeamAr: 'الأهلي',
    awayTeamAr: 'الزمالك',
    homeScore: 2,
    awayScore: 1,
    minute: 87,
    phase: SukoonMatchPhase.secondHalf,
    leagueAr: 'الدوري المصري',
    isFavoriteTeam: true,
    lastEventAr: "هدف في الدقيقة 84'",
  );
}

/// Flight states, with the Arabic label the island shows.
enum SukoonFlightStatus {
  scheduled('مجدولة'),
  boarding('الصعود الآن'),
  departed('أقلعت'),
  inAir('في الجو'),
  landing('تهبط الآن'),
  landed('وصلت'),
  delayed('متأخرة'),
  cancelled('أُلغيت');

  const SukoonFlightStatus(this.labelAr);

  final String labelAr;

  bool get isUrgent =>
      this == SukoonFlightStatus.boarding ||
      this == SukoonFlightStatus.cancelled;

  bool get isDone =>
      this == SukoonFlightStatus.landed || this == SukoonFlightStatus.cancelled;
}

/// A live flight. Feed status/gate from your airline / tracker API.
@immutable
class SukoonFlightLive extends SukoonContextualLive {
  const SukoonFlightLive({
    required super.id,
    required this.flightNumber,
    required this.fromCode,
    required this.toCode,
    this.fromCityAr = '',
    this.toCityAr = '',
    this.status = SukoonFlightStatus.scheduled,
    required this.departureAt,
    required this.arrivalAt,
    this.gate,
    this.terminal,
    this.seat,
    this.progressOverride,
  });

  final String flightNumber;

  /// IATA codes, shown as-is («CAI», «DXB»).
  final String fromCode;
  final String toCode;
  final String fromCityAr;
  final String toCityAr;
  final SukoonFlightStatus status;
  final DateTime departureAt;
  final DateTime arrivalAt;
  final String? gate;
  final String? terminal;
  final String? seat;

  /// Provider-reported 0–1 progress; wins over the time-based one.
  final double? progressOverride;

  @override
  SukoonLiveContextKind get kind => SukoonLiveContextKind.flight;

  @override
  String get headlineAr => '$flightNumber • $fromCode ← $toCode';

  /// Minutes until departure (negative once departed).
  int minutesToDeparture(DateTime now) => departureAt.difference(now).inMinutes;

  int minutesToArrival(DateTime now) => arrivalAt.difference(now).inMinutes;

  bool isBoardingSoon(DateTime now) =>
      status == SukoonFlightStatus.scheduled &&
      minutesToDeparture(now) >= 0 &&
      minutesToDeparture(now) <= 45;

  /// 0–1 journey progress at [now].
  double progressAt(DateTime now) {
    if (progressOverride != null) return progressOverride!.clamp(0.0, 1.0);
    if (status == SukoonFlightStatus.landed) return 1;
    final int span = arrivalAt.difference(departureAt).inMilliseconds;
    if (span <= 0) return 0;
    final double p = now.difference(departureAt).inMilliseconds / span;
    return p.clamp(0.0, 1.0);
  }

  SukoonFlightLive copyWith({
    SukoonFlightStatus? status,
    String? gate,
    double? progressOverride,
  }) => SukoonFlightLive(
    id: id,
    flightNumber: flightNumber,
    fromCode: fromCode,
    toCode: toCode,
    fromCityAr: fromCityAr,
    toCityAr: toCityAr,
    status: status ?? this.status,
    departureAt: departureAt,
    arrivalAt: arrivalAt,
    gate: gate ?? this.gate,
    terminal: terminal,
    seat: seat,
    progressOverride: progressOverride ?? this.progressOverride,
  );

  /// SIMULATED demo flight (times relative to [now] so it always
  /// reads as "boarding soon" in a showcase).
  factory SukoonFlightLive.sample(DateTime now) => SukoonFlightLive(
    id: 'flight-1',
    flightNumber: 'MS 912',
    fromCode: 'CAI',
    toCode: 'DXB',
    fromCityAr: 'القاهرة',
    toCityAr: 'دبي',
    status: SukoonFlightStatus.boarding,
    departureAt: now.add(const Duration(minutes: 35)),
    arrivalAt: now.add(const Duration(hours: 4, minutes: 20)),
    gate: 'B7',
    terminal: '3',
    seat: '14A',
  );
}

/// The next driving maneuver, with icon + Arabic label.
enum SukoonManeuver {
  straight('تابع مستقيمًا', Icons.straight_rounded),
  slightLeft('انحرف يسارًا قليلًا', Icons.turn_slight_left_rounded),
  left('انعطف يسارًا', Icons.turn_left_rounded),
  slightRight('انحرف يمينًا قليلًا', Icons.turn_slight_right_rounded),
  right('انعطف يمينًا', Icons.turn_right_rounded),
  uTurn('استدر للخلف', Icons.u_turn_left_rounded),
  arrive('وصلت إلى وجهتك', Icons.flag_rounded);

  const SukoonManeuver(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;
}

enum SukoonTrafficLevel {
  clear('الطريق سالك'),
  moderate('ازدحام متوسط'),
  heavy('ازدحام شديد');

  const SukoonTrafficLevel(this.labelAr);

  final String labelAr;
}

/// Live turn-by-turn navigation. Feed from your maps / routing SDK.
@immutable
class SukoonNavigationLive extends SukoonContextualLive {
  const SukoonNavigationLive({
    required super.id,
    required this.destinationAr,
    required this.nextInstructionAr,
    this.maneuver = SukoonManeuver.straight,
    required this.distanceToTurnMeters,
    required this.remainingMeters,
    required this.etaMinutes,
    this.traffic = SukoonTrafficLevel.clear,
    this.routeProgress,
  });

  final String destinationAr;

  /// e.g. «انعطف يمينًا إلى شارع التحرير».
  final String nextInstructionAr;
  final SukoonManeuver maneuver;
  final int distanceToTurnMeters;
  final int remainingMeters;
  final int etaMinutes;
  final SukoonTrafficLevel traffic;

  /// Optional 0–1 route completion from the routing SDK.
  final double? routeProgress;

  @override
  SukoonLiveContextKind get kind => SukoonLiveContextKind.navigation;

  @override
  String get headlineAr => 'إلى $destinationAr • $etaMinutes دقيقة';

  /// Turn within 200 m — eyes up, island first.
  bool get isTurnImminent => distanceToTurnMeters <= 200;

  bool get isTurnNear => distanceToTurnMeters <= 500;
  bool get isArriving => etaMinutes <= 5 || maneuver == SukoonManeuver.arrive;

  String get distanceToTurnLabelAr => _fmtDistance(distanceToTurnMeters);
  String get remainingLabelAr => _fmtDistance(remainingMeters);

  SukoonNavigationLive copyWith({
    String? nextInstructionAr,
    SukoonManeuver? maneuver,
    int? distanceToTurnMeters,
    int? remainingMeters,
    int? etaMinutes,
    SukoonTrafficLevel? traffic,
    double? routeProgress,
  }) => SukoonNavigationLive(
    id: id,
    destinationAr: destinationAr,
    nextInstructionAr: nextInstructionAr ?? this.nextInstructionAr,
    maneuver: maneuver ?? this.maneuver,
    distanceToTurnMeters: distanceToTurnMeters ?? this.distanceToTurnMeters,
    remainingMeters: remainingMeters ?? this.remainingMeters,
    etaMinutes: etaMinutes ?? this.etaMinutes,
    traffic: traffic ?? this.traffic,
    routeProgress: routeProgress ?? this.routeProgress,
  );

  /// SIMULATED demo navigation.
  static const SukoonNavigationLive sample = SukoonNavigationLive(
    id: 'nav-1',
    destinationAr: 'البيت',
    nextInstructionAr: 'انعطف يمينًا إلى شارع التحرير',
    maneuver: SukoonManeuver.right,
    distanceToTurnMeters: 180,
    remainingMeters: 4200,
    etaMinutes: 14,
    traffic: SukoonTrafficLevel.moderate,
    routeProgress: 0.68,
  );
}

// ---------------------------------------------------------------------------
// Context + priority engine
// ---------------------------------------------------------------------------

/// Focus states that quiet the island. [off] = no focus mode.
enum SukoonFocusMode {
  off('بدون تركيز'),
  work('تركيز العمل'),
  sleep('تركيز النوم'),
  personal('وقت شخصي');

  const SukoonFocusMode(this.labelAr);

  final String labelAr;

  bool get isOn => this != SukoonFocusMode.off;
}

/// Where the user is and what the phone is doing — the inputs that
/// decide which live activity leads. All plain data: fill from
/// activity recognition, geofencing, battery and focus APIs.
@immutable
class SukoonLiveContext {
  SukoonLiveContext({
    this.isDriving = false,
    this.atAirport = false,
    this.batteryPercent = 100,
    this.focusMode = SukoonFocusMode.off,
    DateTime? now,
  }) : now = now ?? DateTime.now(),
       assert(batteryPercent >= 0 && batteryPercent <= 100);

  final bool isDriving;
  final bool atAirport;

  /// 0–100.
  final int batteryPercent;
  final SukoonFocusMode focusMode;

  /// The moment scoring happens (injectable for tests).
  final DateTime now;

  bool get batteryLow => batteryPercent <= 20;
  bool get batteryCritical => batteryPercent <= 10;
  bool get focusOn => focusMode.isOn;

  SukoonLiveContext copyWith({
    bool? isDriving,
    bool? atAirport,
    int? batteryPercent,
    SukoonFocusMode? focusMode,
    DateTime? now,
  }) => SukoonLiveContext(
    isDriving: isDriving ?? this.isDriving,
    atAirport: atAirport ?? this.atAirport,
    batteryPercent: batteryPercent ?? this.batteryPercent,
    focusMode: focusMode ?? this.focusMode,
    now: now ?? this.now,
  );
}

/// How much island the winner gets. Low battery and focus shrink it;
/// an urgent winner (imminent turn, boarding, cancelled flight)
/// always keeps at least [compact].
enum SukoonIslandMode {
  expanded('موسّعة'),
  compact('مدمجة'),
  minimal('أصغر شكل');

  const SukoonIslandMode(this.labelAr);

  final String labelAr;
}

/// One activity's score with its Arabic reasons, strongest first.
@immutable
class SukoonContextualScore {
  const SukoonContextualScore({
    required this.item,
    required this.score,
    required this.reasonsAr,
    required this.suppressed,
  });

  final SukoonContextualLive item;
  final double score;

  /// Why it scored this way, e.g. «أنت تقود الآن». May be empty for
  /// a plain base score.
  final List<String> reasonsAr;

  /// True when context says "not now" (focus, driving distraction,
  /// finished/landed, critical battery for non-essentials). A
  /// suppressed item can still win if everything is suppressed —
  /// the island never goes blank while something is live.
  final bool suppressed;

  String get topReasonAr =>
      reasonsAr.isEmpty ? 'نشاط جارٍ الآن' : reasonsAr.first;
}

/// The engine's verdict: ranked scores, the winner, why, and how big
/// the island should be.
@immutable
class SukoonContextualDecision {
  const SukoonContextualDecision({
    required this.ranked,
    required this.islandMode,
    required this.context,
  });

  /// Best first; deterministic for identical inputs.
  final List<SukoonContextualScore> ranked;
  final SukoonIslandMode islandMode;
  final SukoonLiveContext context;

  SukoonContextualScore? get winner => ranked.isEmpty ? null : ranked.first;

  /// Arabic explanation of the winner, ready to show under the island.
  String get reasonAr => winner?.topReasonAr ?? 'لا نشاطات جارية';
}

/// Contextual priority engine.
///
/// Base scores: navigation 500, flight 450, sports 400. Context then
/// moves things — the rules that matter:
///
/// * **Driving**: navigation +400 (an imminent turn +250 more);
///   sports −150 and flight −100 as distractions.
/// * **At the airport**: flight +400; boarding +300 more.
/// * **Match minute**: decisive (75'+, one goal in it) +300, late
///   +150, a fresh event +100, your team +80; finished −400.
/// * **Flight clock**: boarding soon (≤45 min) +200, delayed +150,
///   cancelled +350 (you must know), landed −400.
/// * **Focus on**: sports −250 and suppressed (unless decisive —
///   then merely quieted), flight −100 unless boarding/cancelled;
///   navigation while driving is exempt, safety first.
/// * **Battery ≤20%**: non-essentials −120 and the island shrinks;
///   ≤10% suppresses everything except driving navigation and a
///   boarding/cancelled flight.
///
/// Ties break by family (navigation, flight, sports), then id — same
/// input, same order, every time.
abstract final class SukoonContextualPriority {
  static const Map<SukoonLiveContextKind, double> _base =
      <SukoonLiveContextKind, double>{
        SukoonLiveContextKind.navigation: 500,
        SukoonLiveContextKind.flight: 450,
        SukoonLiveContextKind.sports: 400,
      };

  /// Score one activity against [context].
  static SukoonContextualScore score(
    SukoonContextualLive item,
    SukoonLiveContext context,
  ) {
    double s = _base[item.kind]!;
    final List<(double, String)> weighted = <(double, String)>[];
    bool suppressed = false;

    void add(double delta, String reasonAr) {
      s += delta;
      weighted.add((delta.abs(), reasonAr));
    }

    switch (item) {
      case SukoonSportsLive match:
        if (match.isFinished) {
          add(-400, 'المباراة انتهت');
          suppressed = true;
        } else if (match.phase == SukoonMatchPhase.preMatch) {
          add(-100, 'المباراة لم تبدأ بعد');
        } else if (match.isDecisive) {
          add(300, 'الدقائق الأخيرة والنتيجة متقاربة');
        } else if (match.isLate) {
          add(150, 'المباراة في دقائقها الأخيرة');
        }
        if (match.lastEventAr != null && match.isLive) {
          add(100, match.lastEventAr!);
        }
        if (match.isFavoriteTeam && !match.isFinished) {
          add(80, 'فريقك يلعب الآن');
        }
        if (context.isDriving) {
          add(-150, 'أنت تقود — المباراة تنتظر');
          suppressed = true;
        }
        if (context.focusOn && !match.isFinished) {
          if (match.isDecisive) {
            add(-80, 'التركيز مفعّل، لكنها لحظة حاسمة');
          } else {
            add(-250, 'وضع ${context.focusMode.labelAr} مفعّل');
            suppressed = true;
          }
        }
      case SukoonFlightLive flight:
        switch (flight.status) {
          case SukoonFlightStatus.boarding:
            add(300, 'الصعود إلى الطائرة الآن');
          case SukoonFlightStatus.cancelled:
            add(350, 'رحلتك أُلغيت — تحتاج بديلًا');
          case SukoonFlightStatus.delayed:
            add(150, 'رحلتك متأخرة');
          case SukoonFlightStatus.landed:
            add(-400, 'وصلت الرحلة');
            suppressed = true;
          case SukoonFlightStatus.scheduled:
            final int mins = flight.minutesToDeparture(context.now);
            if (mins >= 0 && mins <= 45) {
              add(200, 'الإقلاع بعد $mins دقيقة');
            } else if (mins > 45 && mins <= 120) {
              add(100, 'الإقلاع بعد $mins دقيقة');
            }
          case SukoonFlightStatus.departed ||
              SukoonFlightStatus.inAir ||
              SukoonFlightStatus.landing:
            add(60, 'رحلتك ${flight.status.labelAr}');
        }
        if (context.atAirport && !flight.status.isDone) {
          add(400, 'أنت في المطار الآن');
        }
        if (context.isDriving && !flight.status.isUrgent) {
          add(-100, 'أنت تقود — تفاصيل الرحلة تنتظر');
        }
        if (context.focusOn && !flight.status.isUrgent) {
          add(-100, 'وضع ${context.focusMode.labelAr} مفعّل');
        }
      case SukoonNavigationLive nav:
        if (context.isDriving) {
          add(400, 'أنت تقود الآن');
        }
        if (nav.isTurnImminent) {
          add(250, 'المنعطف بعد ${nav.distanceToTurnLabelAr}');
        } else if (nav.isTurnNear) {
          add(120, 'المنعطف قريب: ${nav.distanceToTurnLabelAr}');
        }
        if (nav.isArriving) {
          add(80, 'أوشكت على الوصول');
        }
        if (nav.traffic == SukoonTrafficLevel.heavy) {
          add(60, 'ازدحام شديد على الطريق');
        }
        if (context.atAirport && !context.isDriving) {
          add(-100, 'أنت في المطار — الملاحة تنتظر');
        }
        if (context.focusOn && !context.isDriving) {
          add(-80, 'وضع ${context.focusMode.labelAr} مفعّل');
        }
    }

    // Battery: essentials (driving navigation, urgent flight) are
    // exempt; everything else pays, and critical battery suppresses.
    final bool essential = switch (item) {
      SukoonNavigationLive _ => context.isDriving,
      SukoonFlightLive flight => flight.status.isUrgent,
      SukoonSportsLive _ => false,
    };
    if (!essential && context.batteryLow) {
      add(
        context.batteryCritical ? -220 : -120,
        'البطارية ${context.batteryPercent}% — نوفر الطاقة',
      );
      if (context.batteryCritical) suppressed = true;
    }

    weighted.sort(
      ((double, String) a, (double, String) b) => b.$1.compareTo(a.$1),
    );
    return SukoonContextualScore(
      item: item,
      score: s,
      reasonsAr: List<String>.unmodifiable(
        weighted.map(((double, String) w) => w.$2),
      ),
      suppressed: suppressed,
    );
  }

  /// Rank [items] against [context] and decide the island's size.
  static SukoonContextualDecision evaluate(
    List<SukoonContextualLive> items,
    SukoonLiveContext context,
  ) {
    final List<SukoonContextualScore> ranked =
        items.map((SukoonContextualLive i) => score(i, context)).toList()
          ..sort((SukoonContextualScore a, SukoonContextualScore b) {
            // Non-suppressed always outrank suppressed.
            if (a.suppressed != b.suppressed) return a.suppressed ? 1 : -1;
            final int byScore = b.score.compareTo(a.score);
            if (byScore != 0) return byScore;
            final int byKind = a.item.kind.index.compareTo(b.item.kind.index);
            // Enum order is sports/flight/navigation; prefer the
            // reverse (navigation, flight, sports) on ties.
            if (byKind != 0) return -byKind;
            return a.item.id.compareTo(b.item.id);
          });

    SukoonIslandMode mode = SukoonIslandMode.expanded;
    if (context.batteryCritical) {
      mode = SukoonIslandMode.minimal;
    } else if (context.batteryLow || context.focusOn) {
      mode = SukoonIslandMode.compact;
    }
    // An urgent winner never shrinks below compact.
    final SukoonContextualLive? winner = ranked.isEmpty
        ? null
        : ranked.first.item;
    final bool urgentWinner = switch (winner) {
      SukoonNavigationLive nav => context.isDriving && nav.isTurnImminent,
      SukoonFlightLive flight => flight.status.isUrgent,
      SukoonSportsLive match => match.isDecisive,
      null => false,
    };
    if (urgentWinner && mode == SukoonIslandMode.minimal) {
      mode = SukoonIslandMode.compact;
    }

    return SukoonContextualDecision(
      ranked: List<SukoonContextualScore>.unmodifiable(ranked),
      islandMode: mode,
      context: context,
    );
  }
}

// ---------------------------------------------------------------------------
// Island card widgets (black island style)
// ---------------------------------------------------------------------------

/// Black-island card for a live match: score, minute, league, latest
/// event and a quiet match-progress hairline.
class SukoonSportsLiveIslandCard extends StatelessWidget {
  const SukoonSportsLiveIslandCard({
    super.key,
    required this.match,
    this.compact = false,
    this.onTap,
  });

  final SukoonSportsLive match;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget body = _IslandShell(
      compact: compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _IslandHeader(
            icon: Icons.sports_soccer_rounded,
            labelAr: match.leagueAr ?? 'مباراة مباشرة',
            trailing: match.minuteLabelAr,
          ),
          SizedBox(height: compact ? 8 : 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  match.homeTeamAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style(compact ? 15 : 17, FontWeight.w700, _ivory),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _ivory.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${match.homeScore} - ${match.awayScore}',
                  style: _style(compact ? 16 : 19, FontWeight.w800, _gold),
                ),
              ),
              Expanded(
                child: Text(
                  match.awayTeamAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: _style(compact ? 15 : 17, FontWeight.w700, _ivory),
                ),
              ),
            ],
          ),
          if (!compact && match.lastEventAr != null) ...<Widget>[
            const SizedBox(height: 9),
            Row(
              children: <Widget>[
                const _SeedDot(size: 6, color: _clay),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    match.lastEventAr!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(
                      13,
                      FontWeight.w600,
                      _ivory.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!compact) ...<Widget>[
            const SizedBox(height: 11),
            _IslandProgress(progress: match.progress),
          ],
        ],
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

/// Black-island card for a live flight: route, status, gate/seat,
/// times and journey progress. Pass [now] to pin the clock (tests,
/// previews); defaults to the real time.
class SukoonFlightLiveIslandCard extends StatelessWidget {
  const SukoonFlightLiveIslandCard({
    super.key,
    required this.flight,
    this.compact = false,
    this.now,
    this.onTap,
  });

  final SukoonFlightLive flight;
  final bool compact;
  final DateTime? now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    final int mins = flight.minutesToDeparture(at);
    final String statusLine = switch (flight.status) {
      SukoonFlightStatus.scheduled when mins >= 0 => 'الإقلاع بعد $mins دقيقة',
      SukoonFlightStatus.boarding when flight.gate != null =>
        'الصعود من بوابة ${flight.gate}',
      _ => flight.status.labelAr,
    };
    final Widget body = _IslandShell(
      compact: compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _IslandHeader(
            icon: Icons.flight_rounded,
            labelAr: 'رحلة ${flight.flightNumber}',
            trailing: flight.status.labelAr,
          ),
          SizedBox(height: compact ? 8 : 12),
          Row(
            children: <Widget>[
              _AirportCode(
                code: flight.fromCode,
                cityAr: flight.fromCityAr,
                time: _fmtClock(flight.departureAt),
                compact: compact,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: <Widget>[
                      const Icon(
                        Icons.flight_takeoff_rounded,
                        size: 18,
                        color: _gold,
                      ),
                      const SizedBox(height: 5),
                      _IslandProgress(progress: flight.progressAt(at)),
                    ],
                  ),
                ),
              ),
              _AirportCode(
                code: flight.toCode,
                cityAr: flight.toCityAr,
                time: _fmtClock(flight.arrivalAt),
                compact: compact,
                alignEnd: true,
              ),
            ],
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: 11),
            Row(
              children: <Widget>[
                Icon(
                  flight.status.isUrgent
                      ? Icons.campaign_rounded
                      : Icons.schedule_rounded,
                  size: 15,
                  color: flight.status.isUrgent
                      ? _gold
                      : _ivory.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    statusLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(
                      13,
                      FontWeight.w600,
                      flight.status.isUrgent
                          ? _gold
                          : _ivory.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                if (flight.terminal != null)
                  _IslandChip(labelAr: 'صالة ${flight.terminal}'),
                if (flight.gate != null) ...<Widget>[
                  const SizedBox(width: 6),
                  _IslandChip(labelAr: 'بوابة ${flight.gate}'),
                ],
                if (flight.seat != null) ...<Widget>[
                  const SizedBox(width: 6),
                  _IslandChip(labelAr: 'مقعد ${flight.seat}'),
                ],
              ],
            ),
          ],
        ],
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

class _AirportCode extends StatelessWidget {
  const _AirportCode({
    required this.code,
    required this.cityAr,
    required this.time,
    required this.compact,
    this.alignEnd = false,
  });

  final String code;
  final String cityAr;
  final String time;
  final bool compact;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: <Widget>[
      Text(code, style: _style(compact ? 17 : 21, FontWeight.w800, _ivory)),
      if (cityAr.isNotEmpty)
        Text(
          cityAr,
          style: _style(12, FontWeight.w500, _ivory.withValues(alpha: 0.62)),
        ),
      Text(time, style: _style(12.5, FontWeight.w700, _gold)),
    ],
  );
}

class _IslandChip extends StatelessWidget {
  const _IslandChip({required this.labelAr});

  final String labelAr;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: _ivory.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      labelAr,
      style: _style(11.5, FontWeight.w700, _ivory.withValues(alpha: 0.85)),
    ),
  );
}

/// Black-island card for live navigation: big maneuver, distance to
/// the turn, instruction, ETA / remaining / traffic.
class SukoonNavigationLiveIslandCard extends StatelessWidget {
  const SukoonNavigationLiveIslandCard({
    super.key,
    required this.navigation,
    this.compact = false,
    this.onTap,
  });

  final SukoonNavigationLive navigation;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonNavigationLive nav = navigation;
    final Widget body = _IslandShell(
      compact: compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _IslandHeader(
            icon: Icons.navigation_rounded,
            labelAr: 'إلى ${nav.destinationAr}',
            trailing: '${nav.etaMinutes} دقيقة',
          ),
          SizedBox(height: compact ? 8 : 12),
          Row(
            children: <Widget>[
              Container(
                width: compact ? 46 : 56,
                height: compact ? 46 : 56,
                decoration: BoxDecoration(
                  color: nav.isTurnImminent ? _gold : _deep,
                  borderRadius: _petal(compact ? 16 : 19),
                ),
                child: Icon(
                  nav.maneuver.icon,
                  size: compact ? 26 : 31,
                  color: nav.isTurnImminent ? _island : _ivory,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      nav.distanceToTurnLabelAr,
                      style: _style(
                        compact ? 19 : 23,
                        FontWeight.w800,
                        nav.isTurnImminent ? _gold : _ivory,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      nav.nextInstructionAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _style(
                        13.5,
                        FontWeight.w600,
                        _ivory.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: 11),
            if (nav.routeProgress != null) ...<Widget>[
              _IslandProgress(progress: nav.routeProgress!),
              const SizedBox(height: 9),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _IslandChip(labelAr: 'المتبقي ${nav.remainingLabelAr}'),
                _IslandChip(labelAr: 'الوصول بعد ${nav.etaMinutes} دقيقة'),
                Icon(
                  Icons.traffic_rounded,
                  size: 15,
                  color: nav.traffic == SukoonTrafficLevel.heavy
                      ? _clay
                      : _ivory.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 5),
                Text(
                  nav.traffic.labelAr,
                  style: _style(
                    12,
                    FontWeight.w600,
                    _ivory.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

/// The contextual island: evaluates [items] against [context], shows
/// the winning card at the size the context allows, explains why in
/// Arabic underneath, and lists the runners-up as quiet chips.
/// Tapping a runner-up chip calls [onSelect] with that activity.
class SukoonContextualLiveIsland extends StatelessWidget {
  const SukoonContextualLiveIsland({
    super.key,
    required this.items,
    required this.context,
    this.showReason = true,
    this.onSelect,
  });

  final List<SukoonContextualLive> items;
  final SukoonLiveContext context;
  final bool showReason;
  final ValueChanged<SukoonContextualLive>? onSelect;

  @override
  Widget build(BuildContext context) {
    final SukoonContextualDecision decision = SukoonContextualPriority.evaluate(
      items,
      this.context,
    );
    final SukoonContextualScore? winner = decision.winner;
    if (winner == null) {
      return const _IslandShell(
        compact: true,
        child: Row(
          children: <Widget>[
            _SeedDot(size: 7),
            SizedBox(width: 9),
            Text(
              'لا نشاطات جارية الآن',
              style: TextStyle(
                fontFamilyFallback: _fontFallback,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _ivory,
              ),
            ),
          ],
        ),
      );
    }
    final bool compact = decision.islandMode != SukoonIslandMode.expanded;
    final Widget card = switch (winner.item) {
      SukoonSportsLive match => SukoonSportsLiveIslandCard(
        match: match,
        compact: compact,
      ),
      SukoonFlightLive flight => SukoonFlightLiveIslandCard(
        flight: flight,
        compact: compact,
        now: this.context.now,
      ),
      SukoonNavigationLive nav => SukoonNavigationLiveIslandCard(
        navigation: nav,
        compact: compact,
      ),
    };
    final List<SukoonContextualScore> runners = decision.ranked
        .skip(1)
        .toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          card,
          if (showReason)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 0),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: _gold,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${winner.item.kind.labelAr} أولًا: '
                      '${decision.reasonAr}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _style(
                        12.5,
                        FontWeight.w600,
                        _ivory.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (runners.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 0),
              child: Wrap(
                spacing: 7,
                runSpacing: 7,
                children: <Widget>[
                  for (final SukoonContextualScore r in runners)
                    GestureDetector(
                      onTap: onSelect == null ? null : () => onSelect!(r.item),
                      child: Opacity(
                        opacity: r.suppressed ? 0.45 : 0.85,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _island,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: _ivory.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(r.item.kind.icon, size: 14, color: _gold),
                              const SizedBox(width: 6),
                              Text(
                                r.item.headlineAr,
                                style: _style(
                                  12,
                                  FontWeight.w600,
                                  _ivory.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
