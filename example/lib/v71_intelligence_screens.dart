// v71 design-intelligence demo: music shelves (dark + light),
// agent transparency, guard overlay. Built ONLY from intelligence
// primitives — data in, calm composition out.
import 'package:sukoon_ui/sukoon_ui.dart';

const _mixes = <SukoonArtworkData>[
  SukoonArtworkData(title: 'هدوء الصباح', artist: 'مزيج سكون', seed: 0),
  SukoonArtworkData(title: 'رمال دافئة', artist: 'ليالي هادية', seed: 1),
  SukoonArtworkData(title: 'طين وخشب', artist: 'أصوات الأرض', seed: 2),
  SukoonArtworkData(title: 'غابة بعد المطر', artist: 'مزيج سكون', seed: 3),
];

const _recent = <SukoonArtworkData>[
  SukoonArtworkData(title: 'أغاني للطريق', artist: 'قائمتك', seed: 4),
  SukoonArtworkData(title: 'جلسة عود', artist: 'تراث حي', seed: 5),
  SukoonArtworkData(title: 'بيانو خفيف', artist: 'صباحيات', seed: 6),
  SukoonArtworkData(title: 'أصوات البحر', artist: 'طبيعة', seed: 7),
];

Widget _music(SukoonHueWorld world) {
  return SukoonRhythmScaffold(
    world: world,
    header: SukoonGreetingHeader(
      world: world,
      greeting: 'مساء الهدوء',
      name: 'أهلًا، أحمد',
      searchHint: 'ابحث عن أغنية أو فنان…',
    ),
    sections: [
      SukoonMixShelf(
        world: world,
        title: 'مزيج ليك',
        items: _mixes,
        playingIndex: 0,
      ),
      SukoonMixShelf(
        world: world,
        title: 'سمعتها قريبًا',
        items: _recent,
        tileSize: 128,
      ),
    ],
    dock: SukoonFloatingDock(
      world: world,
      selectedIndex: 0,
      items: const [
        SukoonFloatingDockItem(icon: Icons.home_outlined, label: 'الرئيسية'),
        SukoonFloatingDockItem(icon: Icons.search, label: 'بحث'),
        SukoonFloatingDockItem(icon: Icons.library_music_outlined, label: 'مكتبتي'),
        SukoonFloatingDockItem(icon: Icons.person_outline, label: 'حسابي'),
      ],
    ),
  );
}

/// 552 — music shelves, dark world, Arabic.
class V71MusicDarkScreen extends StatelessWidget {
  const V71MusicDarkScreen({super.key});
  @override
  Widget build(BuildContext context) => _music(SukoonHueWorld.nightSage);
}

/// 554 — music shelves, light world + guard overlay chip.
class V71MusicLightGuardScreen extends StatelessWidget {
  const V71MusicLightGuardScreen({super.key});
  @override
  Widget build(BuildContext context) => SukoonGuardOverlay(
        score: 3,
        forceShow: true,
        child: _music(SukoonHueWorld.sage),
      );
}

/// 553 — agent transparency: thought summary + tool tree + composer.
class V71AgentTransparencyScreen extends StatelessWidget {
  const V71AgentTransparencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const world = SukoonHueWorld.sage;
    return SukoonRhythmScaffold(
      world: world,
      header: SukoonGreetingHeader(
        world: world,
        greeting: 'وكيلك يعمل الآن',
        name: 'شفافية الوكيل',
        actionIcon: Icons.tune_outlined,
      ),
      sections: [
        Padding(
          padding: SukoonRhythmGrid.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SukoonThoughtSummary(
                world: world,
                durationLabel: '٤٢ ثانية',
                summary:
                    'قرأت مكتبة الأنماط، اخترت نمط الرفوف وعالمًا '
                    'لونيًا واحدًا، وزرًا أساسيًا واحدًا فقط.',
              ),
              const SizedBox(height: 16),
              Text('الأدوات اللي اشتغلت',
                  style: SukoonTypeTokens.sectionTitle(world.ink)),
              const SizedBox(height: 12),
              const SukoonToolTree(
                world: world,
                steps: [
                  SukoonToolStep(
                    icon: Icons.menu_book_outlined,
                    name: 'قراءة مكتبة الأنماط',
                    detail: 'نمط الموسيقى + قواعد الإيقاع',
                    files: ['skills/sukoon-patterns/SKILL.md'],
                  ),
                  SukoonToolStep(
                    icon: Icons.edit_outlined,
                    name: 'بناء شاشة الرفوف',
                    detail: 'مكونات ذكاء التصميم فقط',
                    added: 184,
                    removed: 37,
                    files: ['music_screen.dart', 'shelves.dart'],
                  ),
                  SukoonToolStep(
                    icon: Icons.fact_check_outlined,
                    name: 'فحص السلوب واللقطات',
                    detail: 'درجة ٣/٣٠ — تحت البوابة',
                    status: SukoonToolRunStatus.running,
                    added: 12,
                    removed: 4,
                    files: ['slop_code_checker.py'],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SukoonAgentComposer(world: world),
            ],
          ),
        ),
      ],
    );
  }
}
