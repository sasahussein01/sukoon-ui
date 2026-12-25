// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — kits v5: social and travel, with a learned island.
///
/// Two full calm-glass screen sections. Both float the v18
/// multi-activity black island, but now the island *learns inside the
/// kit*: every open/dismiss/complete is recorded into a
/// [SukoonIslandUsageProfile], the [SukoonIslandScheduler] re-scores
/// the queue, and a calm Arabic explanation line («الجزيرة تعلّمت:
/// تفتح الموسيقى أكثر») tells the user why the order changed. Pass
/// your own [SukoonIslandUsageProfile] to persist learning across
/// sessions (it serialises with toJson/fromJson), or let the kit own
/// a fresh one.
///
/// House rules as v14–v19: frosted matte glass, petal corners, one
/// subtle gold seed, Arabic RTL first, **no glow anywhere**.
///
/// Honesty notes, by construction:
///  * Posts, stories, trips, prices and boarding data are *simulated*
///    sample data (marked `SIMULATED`). Nothing is fetched or sent;
///    actions are local state changes plus `onAction` callbacks.
///  * Learned ordering is real local logic over the interactions you
///    make in the kit — no server, no tracking, nothing leaves the
///    device unless your app persists the profile itself.
library;

import 'package:flutter/material.dart' show CircleAvatar, Colors, Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_refraction.dart';
import '../v18/sukoon_island_multi_v18.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import '../v19/sukoon_island_learning_v19.dart';
import '../v19/sukoon_photo_theme_ext_v19.dart';

// ---------------------------------------------------------------------------
// Shared learned-island kit chrome
// ---------------------------------------------------------------------------

/// Arabic display label per activity kind, for explanations.
String sukoonKindLabelAr(SukoonLiveActivityKind kind) => switch (kind) {
  SukoonLiveActivityKind.music => 'الموسيقى',
  SukoonLiveActivityKind.delivery => 'التوصيل',
  SukoonLiveActivityKind.timer => 'المؤقّت',
  SukoonLiveActivityKind.call => 'المكالمات',
  SukoonLiveActivityKind.workout => 'التمرين',
  SukoonLiveActivityKind.flight => 'الرحلات',
  SukoonLiveActivityKind.recording => 'التسجيل',
};

class _KitTheme {
  _KitTheme(this.preset, {required this.dark});

  final SukoonPhotoThemePreset preset;
  final bool dark;

  Color get ink => dark ? preset.inkDark : preset.inkLight;
  Color get muted => ink.withValues(alpha: 0.66);
  Color get primary => dark ? preset.primaryDark : preset.primary;
  Color get accent => dark ? preset.accentDark : preset.accent;

  TextStyle title([double size = 26]) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: ink,
    height: 1.3,
  );

  TextStyle sub([double size = 14]) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w500,
    color: muted,
    height: 1.45,
  );

  Widget glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    VoidCallback? onTap,
  }) {
    return SukoonGlassRefraction(
      petal: true,
      seedDot: true,
      depthLevel: 2,
      tokens: preset.glassTokens(dark: dark),
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

/// Base state: island queue + learning profile + scheduler.
abstract class _LearnedKitState<T extends StatefulWidget> extends State<T> {
  SukoonPhotoThemePreset get presetOrDefault;
  bool get dark;
  SukoonIslandUsageProfile? get externalProfile;
  List<SukoonLiveActivity> get islandActivities;
  DateTime? get nowOverride;

  late SukoonIslandQueueController islandController;
  late SukoonIslandUsageProfile profile;
  late SukoonIslandScheduler scheduler;
  late _KitTheme theme;
  bool _ownsProfile = false;

  @override
  void initState() {
    super.initState();
    profile = externalProfile ?? SukoonIslandUsageProfile();
    _ownsProfile = externalProfile == null;
    scheduler = SukoonIslandScheduler.withQuietHours(profile: profile);
    islandController = SukoonIslandQueueController(initial: islandActivities);
    theme = _KitTheme(presetOrDefault, dark: dark);
    profile.addListener(_onProfileChanged);
  }

  void _onProfileChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    theme = _KitTheme(presetOrDefault, dark: dark);
  }

  @override
  void dispose() {
    profile.removeListener(_onProfileChanged);
    if (_ownsProfile) profile.dispose();
    islandController.dispose();
    super.dispose();
  }

  /// Record an interaction and re-score the island queue.
  void learn(SukoonLiveActivityKind kind, SukoonIslandInteraction action) {
    profile.record(kind, action, at: nowOverride);
    scheduler.applyToQueue(
      islandController,
      SukoonIslandContext(
        now: nowOverride ?? DateTime.now(),
        locationTag: SukoonIslandLocationTag.home,
      ),
    );
  }

  /// Calm Arabic explanation of what the island has learned so far.
  String get learnedExplanation {
    if (profile.totalInteractions == 0) {
      return 'الجزيرة تتعلّم من تفاعلك: افتح أو تجاهل نشاطًا وستعيد ترتيب نفسها بهدوء.';
    }
    final SukoonLiveActivityKind top = profile.rankedKinds(
      at: nowOverride,
    ).first;
    return 'الجزيرة تعلّمت: ${sukoonKindLabelAr(top)} يهمّك أكثر، '
        'فقدّمته بهدوء (${profile.totalInteractions} تفاعلًا).';
  }

  Widget scaffold(List<Widget> children, {required bool animateBackdrop}) {
    return SukoonAnimatedCalmBackdrop(
      preset: theme.preset,
      dark: theme.dark,
      animate: animateBackdrop,
      now: nowOverride,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
          children: <Widget>[
            Center(
              child: SukoonIslandMulti(
                controller: islandController,
                onActivityTap: (SukoonLiveActivity a) =>
                    learn(a.kind, SukoonIslandInteraction.opened),
                onDismissActivity: (SukoonLiveActivity a) =>
                    learn(a.kind, SukoonIslandInteraction.dismissed),
              ),
            ),
            const SizedBox(height: 14),
            _LearnedLine(theme: theme, text: learnedExplanation),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _LearnedLine extends StatelessWidget {
  const _LearnedLine({required this.theme, required this.text});

  final _KitTheme theme;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: theme.accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.sub(12.5))),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.theme, this.text, {this.trailing});

  final _KitTheme theme;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(text, style: theme.title(19))),
          if (trailing != null) Text(trailing!, style: theme.sub(12.5)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Social kit v5
// ---------------------------------------------------------------------------

/// Social kit v5: stories rail, calm feed cards with like/save,
/// close-friends presence, and a learned island (music + recording +
/// call). Tapping island activities teaches the ordering; liking a
/// music post records a music completion, so the island visibly
/// learns what this person cares about.
///
/// SIMULATED data throughout — see the file header.
class SukoonSocialKitV20 extends StatefulWidget {
  const SukoonSocialKitV20({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.profile,
    this.onAction,
  });

  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;

  /// Shared learning profile; the kit creates one when omitted.
  final SukoonIslandUsageProfile? profile;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonSocialKitV20> createState() => _SukoonSocialKitV20State();
}

class _SukoonSocialKitV20State extends _LearnedKitState<SukoonSocialKitV20> {
  final Set<int> _liked = <int>{};
  final Set<int> _saved = <int>{};
  int _storySeen = -1;

  // SIMULATED stories: (name, initial).
  static const List<(String, String)> _stories = <(String, String)>[
    ('قصتك', 'أ'),
    ('سارة', 'س'),
    ('عمر', 'ع'),
    ('ليلى', 'ل'),
    ('يوسف', 'ي'),
    ('نور', 'ن'),
  ];

  // SIMULATED posts: (author, time, body, likes, kind).
  static const List<(String, String, String, String, SukoonLiveActivityKind)>
  _posts = <(String, String, String, String, SukoonLiveActivityKind)>[
    (
      'سارة الحلبي',
      'قبل ساعة',
      'ألبوم الهدوء الجديد وصل أخيرًا — ثلاث مقطوعات بيانو على ضوء الغروب.',
      '١٢٤',
      SukoonLiveActivityKind.music,
    ),
    (
      'عمر فاروق',
      'قبل ٣ ساعات',
      'سجّلت أول حلقة من بودكاست «سكون» الصوتي. رأيكم يهمني قبل النشر.',
      '٨٩',
      SukoonLiveActivityKind.recording,
    ),
    (
      'ليلى منصور',
      'أمس',
      'مكالمة العائلة الأسبوعية صارت طقسًا لا يُفوّت. الجزيرة تذكّرني دائمًا.',
      '٢١٠',
      SukoonLiveActivityKind.call,
    ),
  ];

  @override
  SukoonPhotoThemePreset get presetOrDefault =>
      widget.preset ?? SukoonPhotoThemeSamples.sageGarden.preset;

  @override
  bool get dark => widget.dark;

  @override
  SukoonIslandUsageProfile? get externalProfile => widget.profile;

  @override
  DateTime? get nowOverride => widget.now;

  @override
  List<SukoonLiveActivity> get islandActivities => const <SukoonLiveActivity>[
    SukoonLiveActivity(
      id: 'social-music',
      kind: SukoonLiveActivityKind.music,
      title: 'بيانو الغروب — سارة',
      subtitle: 'يُشغَّل الآن',
      progress: 0.45,
      valueText: '١:٥٢',
      icon: Icons.music_note_rounded,
    ),
    SukoonLiveActivity(
      id: 'social-recording',
      kind: SukoonLiveActivityKind.recording,
      title: 'تسجيل حلقة البودكاست',
      subtitle: 'جارٍ التسجيل',
      valueText: '٠٤:١٠',
      icon: Icons.mic_rounded,
    ),
    SukoonLiveActivity(
      id: 'social-call',
      kind: SukoonLiveActivityKind.call,
      title: 'مكالمة العائلة',
      subtitle: 'الليلة ٨:٠٠',
      icon: Icons.call_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return scaffold(
      <Widget>[
        Text('الأصدقاء', style: theme.title()),
        const SizedBox(height: 4),
        Text('جزيرة تتعلّم ما يهمّك من أصدقائك', style: theme.sub()),
        const SizedBox(height: 20),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              final (String name, String initial) = _stories[i];
              final bool seen = i <= _storySeen;
              return GestureDetector(
                onTap: () {
                  setState(() => _storySeen = i);
                  widget.onAction?.call('story:$name');
                },
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: seen
                              ? theme.muted.withValues(alpha: 0.35)
                              : theme.accent,
                          width: 2,
                        ),
                        color: theme.primary.withValues(alpha: 0.14),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: theme.title(22).copyWith(color: theme.primary),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(name, style: theme.sub(12)),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle(theme, 'آخر المنشورات', trailing: 'هادئ بلا ضجيج'),
        for (int i = 0; i < _posts.length; i++) ...<Widget>[
          _postCard(i),
          const SizedBox(height: 14),
        ],
      ],
      animateBackdrop: widget.animateBackdrop,
    );
  }

  Widget _postCard(int i) {
    final (String author, String time, String body, String likes,
        SukoonLiveActivityKind kind) = _posts[i];
    final bool liked = _liked.contains(i);
    final bool saved = _saved.contains(i);
    return theme.glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 19,
                backgroundColor: theme.primary.withValues(alpha: 0.16),
                child: Text(
                  author.characters.first,
                  style: theme.title(16).copyWith(color: theme.primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(author, style: theme.title(15)),
                    Text(time, style: theme.sub(12)),
                  ],
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: theme.muted, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(body, style: theme.sub(14.5).copyWith(color: theme.ink)),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  setState(() => liked ? _liked.remove(i) : _liked.add(i));
                  if (!liked) {
                    learn(kind, SukoonIslandInteraction.completed);
                  }
                  widget.onAction?.call('like:$author');
                },
                child: Row(
                  children: <Widget>[
                    Icon(
                      liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: liked ? theme.accent : theme.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(likes, style: theme.sub(13)),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              Icon(Icons.chat_bubble_outline_rounded,
                  size: 19, color: theme.muted),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() => saved ? _saved.remove(i) : _saved.add(i));
                  widget.onAction?.call('save:$author');
                },
                child: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 20,
                  color: saved ? theme.primary : theme.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Travel kit v5
// ---------------------------------------------------------------------------

/// Travel kit v5: next-trip boarding glass card, itinerary timeline,
/// destination picks, and a learned island (flight + timer +
/// delivery). Checking in / opening the flight teaches the island
/// that flights matter, so on travel days the flight rises calmly
/// above the timer — with the explanation line saying why.
///
/// SIMULATED data throughout — see the file header.
class SukoonTravelKitV20 extends StatefulWidget {
  const SukoonTravelKitV20({
    super.key,
    this.preset,
    this.dark = true,
    this.animateBackdrop = true,
    this.now,
    this.profile,
    this.onAction,
  });

  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;
  final SukoonIslandUsageProfile? profile;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonTravelKitV20> createState() => _SukoonTravelKitV20State();
}

class _SukoonTravelKitV20State extends _LearnedKitState<SukoonTravelKitV20> {
  bool _checkedIn = false;
  int _destination = 0;

  // SIMULATED itinerary: (time, title, subtitle, done).
  static const List<(String, String, String, bool)> _itinerary =
      <(String, String, String, bool)>[
        ('٠٦:٣٠', 'الوصول إلى المطار', 'مبنى ٣ — بوابة المغادرة', true),
        ('٠٨:١٥', 'الإقلاع إلى عمّان', 'رحلة SK ٢٤٠ — مقعد ١٤أ', false),
        ('١٠:٤٠', 'الوصول والاستلام', 'حقيبة واحدة — سير ٥', false),
        ('١٢:٠٠', 'تسجيل دخول الفندق', 'فندق الزيتون — غرفة ٧٠٢', false),
      ];

  // SIMULATED destinations: (name, note, price).
  static const List<(String, String, String)> _destinations =
      <(String, String, String)>[
        ('عمّان', '٣ ليالٍ — طقس معتدل', 'من ٤٬٩٠٠ ج.م'),
        ('مسقط', '٤ ليالٍ — بحر هادئ', 'من ٧٬٢٠٠ ج.م'),
        ('مراكش', '٥ ليالٍ — أسواق قديمة', 'من ٩٬٦٠٠ ج.م'),
      ];

  @override
  SukoonPhotoThemePreset get presetOrDefault =>
      widget.preset ?? SukoonPhotoThemeSamples.desertDusk.preset;

  @override
  bool get dark => widget.dark;

  @override
  SukoonIslandUsageProfile? get externalProfile => widget.profile;

  @override
  DateTime? get nowOverride => widget.now;

  @override
  List<SukoonLiveActivity> get islandActivities => const <SukoonLiveActivity>[
    SukoonLiveActivity(
      id: 'travel-flight',
      kind: SukoonLiveActivityKind.flight,
      title: 'القاهرة ← عمّان',
      subtitle: 'الإقلاع ٠٨:١٥ — بوابة ٢٢',
      progress: 0.3,
      valueText: 'SK240',
      priority: SukoonActivityPriority.high,
      icon: Icons.flight_rounded,
    ),
    SukoonLiveActivity(
      id: 'travel-timer',
      kind: SukoonLiveActivityKind.timer,
      title: 'منبّه الاستيقاظ',
      subtitle: 'قبل المغادرة بساعتين',
      valueText: '٠٥:٣٠',
      icon: Icons.alarm_rounded,
    ),
    SukoonLiveActivity(
      id: 'travel-delivery',
      kind: SukoonLiveActivityKind.delivery,
      title: 'حقيبة السفر في الطريق',
      subtitle: 'تصل قبل الرحلة بيوم',
      progress: 0.7,
      icon: Icons.luggage_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return scaffold(
      <Widget>[
        Text('رحلتك القادمة', style: theme.title()),
        const SizedBox(height: 4),
        Text('جزيرة تتعلّم أولويات سفرك', style: theme.sub()),
        const SizedBox(height: 20),
        theme.glass(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.flight_takeoff_rounded,
                      color: theme.accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('القاهرة ← عمّان', style: theme.title(19)),
                  ),
                  Text('SK240', style: theme.sub(13)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _fact('الإقلاع', '٠٨:١٥'),
                  _fact('البوابة', '٢٢'),
                  _fact('المقعد', '١٤أ'),
                  _fact('المجموعة', '٢'),
                ],
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () {
                  setState(() => _checkedIn = !_checkedIn);
                  if (_checkedIn) {
                    learn(
                      SukoonLiveActivityKind.flight,
                      SukoonIslandInteraction.completed,
                    );
                  }
                  widget.onAction?.call('checkin');
                },
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _checkedIn
                        ? theme.primary.withValues(alpha: 0.18)
                        : theme.primary,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(26),
                      topLeft: Radius.circular(26),
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(9),
                    ),
                  ),
                  child: Text(
                    _checkedIn ? 'تم تسجيل الوصول ✓' : 'سجّل وصولك الآن',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _checkedIn ? theme.primary : theme.preset.surfaceLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        _SectionTitle(theme, 'خط سير اليوم', trailing: 'السبت'),
        for (final (String time, String title, String sub, bool done)
            in _itinerary)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? theme.accent : Colors.transparent,
                        border: Border.all(color: theme.accent, width: 2),
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 34,
                      color: theme.muted.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('$time — $title', style: theme.title(15)),
                      Text(sub, style: theme.sub(12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        _SectionTitle(theme, 'وجهات هادئة لك'),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _destinations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              final (String name, String note, String price) =
                  _destinations[i];
              final bool selected = i == _destination;
              return GestureDetector(
                onTap: () {
                  setState(() => _destination = i);
                  widget.onAction?.call('destination:$name');
                },
                child: SizedBox(
                  width: 168,
                  child: theme.glass(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(child: Text(name, style: theme.title(17))),
                            if (selected)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: theme.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(note, style: theme.sub(12.5)),
                        const Spacer(),
                        Text(
                          price,
                          style: theme.title(14).copyWith(color: theme.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
      animateBackdrop: widget.animateBackdrop,
    );
  }

  Widget _fact(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: theme.sub(11.5)),
        const SizedBox(height: 3),
        Text(value, style: theme.title(16)),
      ],
    );
  }
}
