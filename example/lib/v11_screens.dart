import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v11 demo screens — showcase/catalog only. Every widget here
// is reusable library API (see AI_AGENT_GUIDE.md §18): build a luxury
// phone app or website by composing these, not by copying this file.

class _HubItem {
  const _HubItem(this.icon, this.title, this.subtitle, this.screen);
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget screen;
}

const List<_HubItem> _items = <_HubItem>[
  _HubItem(
    Icons.design_services_rounded,
    'الاستوديو الاحترافي',
    'ملعب مكونات وثيمات وأيقونات وحركة وصوت وتخطيط',
    StudioProScreenV11(),
  ),
  _HubItem(
    Icons.emoji_emotions_rounded,
    'إيموجي فاخر',
    'Fluent 3D ومتحرك وملصقات بروح تيليجرام',
    EmojiScreenV11(),
  ),
  _HubItem(
    Icons.terminal_rounded,
    'لوحة الأوامر',
    'بحث ⌘K عربي وإنجليزي بأوامر وأخيرة',
    PaletteScreenV11(),
  ),
  _HubItem(
    Icons.group_rounded,
    'التعاون الحي',
    'حضور ومؤشرات حية وتعليقات ومشاركة',
    CollabScreenV11(),
  ),
  _HubItem(
    Icons.devices_rounded,
    'تكيّف كل الشاشات',
    'هاتف وتابلت وويب وتلفاز وساعة',
    AdaptiveScreenV11(),
  ),
  _HubItem(
    Icons.insights_rounded,
    'النمو والتحليلات',
    'قمع واحتفاظ وأفواج وأعلام ميزات',
    AnalyticsScreenV11(),
  ),
  _HubItem(
    Icons.auto_awesome_rounded,
    'المكانية والدهشة',
    'إمالة ثلاثية وجسيمات وشفق ودوك مغناطيسي',
    SpatialScreenV11(),
  ),
  _HubItem(
    Icons.mic_rounded,
    'الصوت والوصول',
    'كرة استماع وأوامر صوتية عربية وقراءة مريحة',
    VoiceScreenV11(),
  ),
  _HubItem(
    Icons.web_rounded,
    'صفحة هبوط فاخرة',
    'SukoonLandingPage بسطر واحد للهاتف والويب',
    LandingScreenV11(),
  ),
  _HubItem(
    Icons.sync_rounded,
    'المزامنة وعدم الاتصال',
    'طابور وتعارضات وتخزين ونسخ احتياطي',
    SyncScreenV11(),
  ),
  _HubItem(
    Icons.bug_report_rounded,
    'أدوات المطوّر',
    'أداء وتدقيق تصميم وسجل شبكة وحالة',
    DevToolsScreenV11(),
  ),
];

/// «فخامة v11» — hub of the v11 library systems.
class V11HubScreen extends StatelessWidget {
  const V11HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'فخامة v11',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        const Text('مكتبة أقوى لهاتف وموقع بتصميم فاخر تلقائيًا'),
        const SizedBox(height: 16),
        for (final item in _items) ...[
          Card(
            child: ListTile(
              leading: Icon(item.icon),
              title: Text(item.title),
              subtitle: Text(item.subtitle),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    extendBody: true,
                    appBar: AppBar(title: Text(item.title)),
                    body: item.screen,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class StudioProScreenV11 extends StatelessWidget {
  const StudioProScreenV11({super.key});
  @override
  Widget build(BuildContext context) => const SukoonStudioPro();
}

class EmojiScreenV11 extends StatefulWidget {
  const EmojiScreenV11({super.key});
  @override
  State<EmojiScreenV11> createState() => _EmojiScreenV11State();
}

class _EmojiScreenV11State extends State<EmojiScreenV11> {
  SukoonEmoji? _picked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF14100A),
          child: Row(
            children: [
              if (_picked != null)
                SukoonBigEmojiBubble(emoji: _picked!, timeLabel: 'الآن')
              else
                Text(
                  'اختر إيموجي فاخرًا',
                  style: const TextStyle(color: Color(0xFFE8C87A), fontSize: 17),
                ),
            ],
          ),
        ),
        Expanded(
          child: SukoonEmojiPicker(
            onPick: (e) => setState(() => _picked = e),
          ),
        ),
      ],
    );
  }
}

class PaletteScreenV11 extends StatelessWidget {
  const PaletteScreenV11({super.key});

  static final List<SukoonCommand> _commands = <SukoonCommand>[
    SukoonCommand(
      id: 'wallet',
      titleAr: 'افتح المحفظة',
      titleEn: 'Open wallet',
      icon: Icons.account_balance_wallet_rounded,
      categoryAr: 'تنقّل',
      keywords: const ['فلوس', 'رصيد', 'money'],
      shortcut: '⌘W',
      action: () {},
    ),
    SukoonCommand(
      id: 'theme',
      titleAr: 'بدّل الثيم',
      titleEn: 'Switch theme',
      icon: Icons.palette_rounded,
      categoryAr: 'مظهر',
      keywords: const ['ألوان', 'داكن', 'theme'],
      shortcut: '⌘T',
      action: () {},
    ),
    SukoonCommand(
      id: 'studio',
      titleAr: 'الاستوديو الاحترافي',
      titleEn: 'Studio Pro',
      icon: Icons.design_services_rounded,
      categoryAr: 'تصميم',
      keywords: const ['مكونات', 'design'],
      action: () {},
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SukoonCommandPaletteTrigger(commands: _commands),
          const SizedBox(height: 16),
          Expanded(child: SukoonCommandPalette(commands: _commands)),
        ],
      ),
    );
  }
}

class CollabScreenV11 extends StatelessWidget {
  const CollabScreenV11({super.key});

  static const List<SukoonCollaborator> _team = <SukoonCollaborator>[
    SukoonCollaborator(id: '1', name: 'أحمد رضا', role: SukoonShareRole.owner),
    SukoonCollaborator(
      id: '2',
      name: 'سارة علي',
      status: SukoonPresenceState.typing,
      role: SukoonShareRole.editor,
    ),
    SukoonCollaborator(id: '3', name: 'عمر خالد', role: SukoonShareRole.editor),
    SukoonCollaborator(
      id: '4',
      name: 'ليلى حسن',
      status: SukoonPresenceState.idle,
      role: SukoonShareRole.viewer,
    ),
    SukoonCollaborator(
      id: '5',
      name: 'يوسف ناصر',
      status: SukoonPresenceState.offline,
      role: SukoonShareRole.viewer,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        const SukoonPresenceStack(collaborators: _team),
        const SizedBox(height: 16),
        SizedBox(
          height: 260,
          child: SukoonLiveCursors.simulated(
            collaborators: _team,
            child: Card(
              child: Center(
                child: Text(
                  'لوحة تصميم حية',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () =>
              showSukoonCollabShareSheet(context, people: [for (final c in _team) SukoonSharePerson(collaborator: c, role: c.role ?? SukoonShareRole.viewer)]),
          child: const Text('مشاركة ودعوة'),
        ),
      ],
    );
  }
}

class AdaptiveScreenV11 extends StatelessWidget {
  const AdaptiveScreenV11({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        for (final factor in const [
          SukoonFormFactor.phone,
          SukoonFormFactor.tablet,
          SukoonFormFactor.desktop,
          SukoonFormFactor.watch,
        ]) ...[
          SukoonDeviceFrame(
            formFactor: factor,
            child: SukoonDashboardShell(
              title: 'لوحة سكون',
              destinations: const [
                SukoonShellDestination(
                  icon: Icons.dashboard_rounded,
                  label: 'نظرة عامة',
                ),
                SukoonShellDestination(
                  icon: Icons.bar_chart_rounded,
                  label: 'التحليلات',
                ),
                SukoonShellDestination(
                  icon: Icons.settings_rounded,
                  label: 'الإعدادات',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              content: const Center(child: Text('محتوى فاخر متكيّف')),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class AnalyticsScreenV11 extends StatelessWidget {
  const AnalyticsScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 120),
      child: SukoonAnalyticsDashboard(
        kpis: SukoonGrowthSamples.kpis,
        funnel: SukoonGrowthSamples.funnel,
        retention: SukoonGrowthSamples.retention,
        cohorts: SukoonGrowthSamples.cohorts,
      ),
    );
  }
}

class SpatialScreenV11 extends StatelessWidget {
  const SpatialScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        SizedBox(
          height: 240,
          child: Stack(
            children: [
              const Positioned.fill(child: SukoonAuroraV2()),
              const Positioned.fill(
                child: SukoonParticleField(mode: SukoonParticleMode.fireflies),
              ),
              Center(
                child: SukoonTiltCardV2(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'بطاقة مكانية ✨',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SukoonMagneticDock(
          items: [
            SukoonDockItem(icon: Icons.home_rounded, label: 'الرئيسية'),
            SukoonDockItem(icon: Icons.palette_rounded, label: 'الاستوديو'),
            SukoonDockItem(icon: Icons.smart_toy_rounded, label: 'الوكيل'),
            SukoonDockItem(
              icon: Icons.account_balance_wallet_rounded,
              label: 'المحفظة',
            ),
            SukoonDockItem(icon: Icons.settings_rounded, label: 'الإعدادات'),
          ],
        ),
      ],
    );
  }
}

class VoiceScreenV11 extends StatelessWidget {
  const VoiceScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        const Center(
          child: SukoonVoiceOrb(state: SukoonVoiceState.listening, level: 0.7),
        ),
        const SizedBox(height: 16),
        SukoonVoiceCommandSheet(
          transcript: 'افتح المحفظة وحوّل مية جنيه',
          onCommandChosen: (_) {},
        ),
      ],
    );
  }
}

class LandingScreenV11 extends StatelessWidget {
  const LandingScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return const SukoonLandingPage(
      brand: 'سكون',
      headline: 'تصميم فاخر لهاتفك وموقعك، تلقائيًا',
    );
  }
}

class SyncScreenV11 extends StatelessWidget {
  const SyncScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        SukoonSyncQueueManager(
          items: [
            SukoonSyncItem(
              id: '1',
              title: 'صور الرحلة',
              kind: SukoonSyncKind.image,
              status: SukoonSyncItemStatus.syncing,
              progress: 0.64,
              updatedAt: DateTime.now(),
            ),
            SukoonSyncItem(
              id: '2',
              title: 'ملاحظات الاجتماع',
              kind: SukoonSyncKind.document,
              status: SukoonSyncItemStatus.queued,
              updatedAt: DateTime.now(),
            ),
            SukoonSyncItem(
              id: '3',
              title: 'نسخة المحفظة',
              kind: SukoonSyncKind.backup,
              status: SukoonSyncItemStatus.done,
              progress: 1,
              updatedAt: DateTime.now(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const SukoonStorageManager(
          categories: [
            SukoonStorageCategory(
              id: 'images',
              label: 'صور',
              bytes: 420 * 1024 * 1024,
              clearable: true,
            ),
            SukoonStorageCategory(
              id: 'docs',
              label: 'مستندات',
              bytes: 96 * 1024 * 1024,
              clearable: true,
            ),
            SukoonStorageCategory(id: 'system', label: 'النظام', bytes: 180 * 1024 * 1024),
          ],
        ),
      ],
    );
  }
}

class DevToolsScreenV11 extends StatelessWidget {
  const DevToolsScreenV11({super.key});
  @override
  Widget build(BuildContext context) {
    return SukoonDevToolsOverlay(
      enabled: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'اضغط مطوّلًا على نقطة البذرة في الركن لفتح أدوات المطوّر',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
