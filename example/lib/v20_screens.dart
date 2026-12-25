import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v20 flagship screens — island learns your week + calm
// proactive suggestions, photo theme full icon pack + synced lock
// wallpapers, recipe studio with editable code round-trip, traveling
// element island->card->page, kits v5 social/travel learned island.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color? c}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c ?? _ink, height: 1.4);

Widget _title(String eyebrow, String title, String sub) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        const SukoonGlassSeed(size: 7),
        const SizedBox(width: 8),
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: _sage,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Text(title, style: _t(27, w: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(sub, style: _t(14.5, w: FontWeight.w500, c: _muted)),
  ],
);

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
    children: children,
  ),
);

/// Frozen demo clock: Saturday 2026-12-26 18:30 (evening).
final DateTime _now = DateTime(2026, 12, 26, 18, 30);

/// A weekly pattern pre-taught with a calm routine (demo data):
/// Mon/Wed/Fri evening workouts, weekday morning music, Friday
/// afternoon delivery, Saturday evening recording.
SukoonIslandWeeklyPattern _taughtPattern() {
  final SukoonIslandWeeklyPattern p = SukoonIslandWeeklyPattern(
    now: () => _now,
  );
  void teach(
    SukoonLiveActivityKind kind,
    int weekday,
    int hour,
    int times,
  ) {
    for (int i = 0; i < times; i++) {
      // Walk back whole weeks to the most recent matching weekday.
      DateTime d = DateTime(_now.year, _now.month, _now.day, hour);
      while (d.weekday != weekday || !d.isBefore(_now)) {
        d = d.subtract(const Duration(days: 1));
      }
      d = d.subtract(Duration(days: 7 * i));
      p.record(kind, SukoonIslandInteraction.completed, at: d);
    }
  }

  teach(SukoonLiveActivityKind.workout, DateTime.monday, 19, 5);
  teach(SukoonLiveActivityKind.workout, DateTime.wednesday, 19, 4);
  teach(SukoonLiveActivityKind.workout, DateTime.friday, 19, 4);
  teach(SukoonLiveActivityKind.music, DateTime.sunday, 8, 4);
  teach(SukoonLiveActivityKind.music, DateTime.tuesday, 8, 3);
  teach(SukoonLiveActivityKind.delivery, DateTime.friday, 16, 3);
  teach(SukoonLiveActivityKind.recording, DateTime.saturday, 20, 4);
  return p;
}

class V20HubScreen extends StatelessWidget {
  const V20HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonIslandWeeklyPattern pattern = _taughtPattern();
    final List<SukoonIslandProactiveSuggestion> suggestions =
        SukoonIslandProactiveScheduler(
          pattern: pattern,
          now: () => _now,
        ).nextWeek(from: _now);
    return _page([
      _title(
        'SUKOON UI V20',
        'جزيرة تعرف أسبوعك',
        'تعلّم أسبوعي واقتراحات هادئة، حزمة أيقونات وخلفيات من صورة، '
            'استوديو وصفات بكود قابل للتعديل، وعنصر مسافر بين الشاشات.',
      ),
      const SizedBox(height: 22),
      SukoonIslandWeeklyInsightCard(pattern: pattern, at: _now),
      const SizedBox(height: 16),
      if (suggestions.isNotEmpty)
        SukoonIslandProactiveCard(suggestion: suggestions.first),
      const SizedBox(height: 16),
      SukoonIslandWeeklyHeatmap(
        pattern: pattern,
        kind: SukoonLiveActivityKind.workout,
        at: _now,
      ),
    ]);
  }
}

class V20WeeklyScreen extends StatelessWidget {
  const V20WeeklyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonIslandWeeklyPattern pattern = _taughtPattern();
    final List<SukoonIslandProactiveSuggestion> suggestions =
        SukoonIslandProactiveScheduler(
          pattern: pattern,
          now: () => _now,
        ).nextWeek(from: _now);
    return _page([
      _title(
        'WEEKLY PATTERN',
        'إيقاعك الأسبوعي',
        'الجزيرة تعلّمت متى تتمرّن وتستمع وتسجّل، وتقترح بهدوء '
            'من غير إزعاج ولا ساعات هدوء مكسورة.',
      ),
      const SizedBox(height: 22),
      SukoonIslandWeeklyHeatmap(
        pattern: pattern,
        kind: SukoonLiveActivityKind.workout,
        at: _now,
      ),
      const SizedBox(height: 16),
      SukoonIslandWeeklyHeatmap(
        pattern: pattern,
        kind: SukoonLiveActivityKind.music,
        at: _now,
      ),
      const SizedBox(height: 16),
      for (final SukoonIslandProactiveSuggestion s in suggestions.take(3)) ...[
        SukoonIslandProactiveCard(suggestion: s),
        const SizedBox(height: 12),
      ],
    ]);
  }
}

class V20PhotoPackScreen extends StatelessWidget {
  const V20PhotoPackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonPhotoThemePreset preset =
        SukoonPhotoThemeSamples.oliveCoast.preset;
    return _page([
      _title(
        'PHOTO PACK',
        'حزمة أيقونات من صورة',
        'أيقونات تطبيقات كاملة بتلة وبذرة، مشتقة من لوحة صورتك '
            'ومتناسقة مع خلفية القفل.',
      ),
      const SizedBox(height: 22),
      SukoonPhotoIconPackPreview(pack: preset.photoIconPack()),
    ]);
  }
}

class V20LockWallpaperScreen extends StatelessWidget {
  const V20LockWallpaperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonPhotoThemePreset preset =
        SukoonPhotoThemeSamples.oliveCoast.preset;
    return _page([
      _title(
        'LOCK WALLPAPER',
        'خلفية قفل متناسقة',
        'نفس لوحة الصورة على شاشة القفل والرئيسية، بجزيرة وساعة '
            'عربية وهدوء كامل.',
      ),
      const SizedBox(height: 22),
      Center(
        child: SukoonLockWallpaperPreview(
          spec: preset.photoWallpaper(dark: true),
          now: _now,
          width: 250,
          height: 500,
        ),
      ),
    ]);
  }
}

class V20RecipeStudioScreen extends StatelessWidget {
  const V20RecipeStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(
              'RECIPE STUDIO',
              'عدّل الكود، تتعدّل المعاينة',
              'معاينة حيّة وكود مولّد قابل للتعديل يرجع للموديل '
                  'في الاتجاهين.',
            ),
            const SizedBox(height: 16),
            const Expanded(child: SukoonRecipeStudioV20()),
          ],
        ),
      ),
    );
  }
}

class V20TravelingScreen extends StatelessWidget {
  const V20TravelingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 96),
        child: SukoonTravelingScaffold(),
      ),
    );
  }
}

const SukoonNowPlaying _demoTrack = SukoonNowPlaying(
  title: 'بيانو الغروب',
  artist: 'سارة الحلبي',
  album: 'ألبوم الهدوء',
  position: Duration(minutes: 1, seconds: 52),
  duration: Duration(minutes: 3, seconds: 42),
  isFavorite: true,
);

class V20LockMusicScreen extends StatelessWidget {
  const V20LockMusicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141A14),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
          children: const [
            Center(child: SukoonIslandMusicMirror(track: _demoTrack, expanded: true)),
            SizedBox(height: 26),
            SukoonLockScreenMusicCard(track: _demoTrack),
          ],
        ),
      ),
    );
  }
}

class V20MediaNotificationScreen extends StatelessWidget {
  const V20MediaNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141A14),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
          children: const [
            SukoonMediaNotificationCard(track: _demoTrack),
            SizedBox(height: 16),
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.messaging,
              title: 'سارة',
              body: 'سمعت الأغنية الجديدة؟ خرافية بهدوء.',
              appName: 'سكون شات',
              actions: ['رد', 'تمت القراءة'],
            ),
            SizedBox(height: 16),
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.progress,
              title: 'تنزيل ألبوم الهدوء',
              body: 'جارٍ تنزيل ١٢ أغنية للاستماع دون اتصال',
              progress: 0.68,
              actions: ['إيقاف'],
            ),
          ],
        ),
      ),
    );
  }
}

class V20RichNotificationsScreen extends StatelessWidget {
  const V20RichNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141A14),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
          children: const [
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.call,
              title: 'ماما',
              body: 'مكالمة واردة — سكون فون',
              appName: 'سكون فون',
            ),
            SizedBox(height: 16),
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.bigPicture,
              title: 'ذكريات ساحل الزيتون',
              body: 'صورة جديدة من رحلتك الأخيرة',
              appName: 'سكون صور',
              actions: ['عرض', 'مشاركة'],
            ),
            SizedBox(height: 16),
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.bigText,
              title: 'ملخص أسبوعك الهادئ',
              body: 'تمرّنت ثلاث مرات مساءً، واستمعت إلى ألبوم الهدوء '
                  'أربع مرات صباحًا. الجزيرة تعلّمت إيقاعك وتقترح '
                  'بهدوء من غير إزعاج.',
              appName: 'سكون',
              actions: ['افتح الملخص'],
            ),
          ],
        ),
      ),
    );
  }
}
