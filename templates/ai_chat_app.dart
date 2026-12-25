// Sukoon UI v6.2 — AI chat starter app (single file).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
//
// Copy this file to `lib/main.dart` of a Flutter app that depends on
// sukoon_ui (see AI_AGENT_GUIDE.md §2 for the pubspec snippet), then run
// `flutter run`. Everything visual comes from Sukoon; the only thing you
// must wire for production is [SukoonAIChatScreen.onSend] -> your backend.
// Without it, the screen answers with a built-in simulated reply.
//
// One import only. Never import package:flutter/material.dart next to it:
// sukoon_ui re-exports the full Material 3 widget set with Sukoon identity.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const AiChatStarterApp());

class AiChatStarterApp extends StatefulWidget {
  const AiChatStarterApp({super.key});

  @override
  State<AiChatStarterApp> createState() => _AiChatStarterAppState();
}

class _AiChatStarterAppState extends State<AiChatStarterApp> {
  SukoonPreset _preset = SukoonPreset.sukoon;
  ThemeMode _mode = ThemeMode.system;
  int _tab = 0;

  // Notification store shared by the whole app (v6.2 SukoonNotify system).
  final SukoonNotifyCenter _center = SukoonNotifyCenter();

  @override
  void dispose() {
    _center.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = <Widget>[
      // 1) Flagship AI chat: greeting, modes, model picker, streaming,
      //    code blocks, history drawer, settings — all built in.
      SukoonAIChatScreen(
        userName: 'مصطفى',
        style: SukoonAIStyle.calmLight, // or SukoonAIStyle.warmDark
        credits: 15000,
        initialMessages: const <SukoonAIMessage>[
          SukoonAIMessage(text: 'أهلًا! كيف أقدر أساعدك اليوم؟', isUser: false),
        ],
        // TODO(you): send [text] to your API here. The screen keeps its own
        // message list and shows a simulated streaming reply meanwhile.
        onSend: (String text) => debugPrint('send to backend: $text'),
      ),
      // 2) Notification center fed by the same store.
      Scaffold(
        appBar: AppBar(title: const Text('الإشعارات')),
        body: SukoonNotificationCenter(
          controller: _center,
          grouping: SukoonNotifyGrouping.day,
        ),
      ),
      // 3) Settings: preset picker + dark mode + sound toggle.
      _SettingsScreen(
        preset: _preset,
        dark: _mode == ThemeMode.dark,
        center: _center,
        onPresetChanged: (SukoonPreset p) => setState(() => _preset = p),
        onDarkChanged: (bool dark) =>
            setState(() => _mode = dark ? ThemeMode.dark : ThemeMode.light),
      ),
    ];

    return SukoonApp(
      title: 'سكون AI',
      preset: _preset,
      themeMode: _mode,
      locale: const Locale('ar'), // Arabic + RTL automatically
      island: true, // floating Sukoon Island for live activities
      home: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _tab, children: screens),
        bottomNavigationBar: SukoonGlassNavBar(
          selectedIndex: _tab,
          onTabSelected: (int i) => setState(() => _tab = i),
          tabs: const <GlassTab>[
            GlassTab(
              icon: Icon(Icons.auto_awesome_outlined),
              activeIcon: Icon(Icons.auto_awesome_rounded),
              label: 'المحادثة',
            ),
            GlassTab(
              icon: Icon(Icons.notifications_none_rounded),
              activeIcon: Icon(Icons.notifications_rounded),
              label: 'الإشعارات',
            ),
            GlassTab(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsScreen extends StatefulWidget {
  const _SettingsScreen({
    required this.preset,
    required this.dark,
    required this.center,
    required this.onPresetChanged,
    required this.onDarkChanged,
  });

  final SukoonPreset preset;
  final bool dark;
  final SukoonNotifyCenter center;
  final ValueChanged<SukoonPreset> onPresetChanged;
  final ValueChanged<bool> onDarkChanged;

  @override
  State<_SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<_SettingsScreen> {
  bool _sounds = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          const SukoonSectionHeader(title: 'الثيم'),
          // Live picker over all 10 presets.
          SukoonPresetPicker(
            selected: widget.preset,
            onChanged: widget.onPresetChanged,
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonGroupedList(
            header: 'عام',
            children: <Widget>[
              SukoonToggleTile(
                icon: Icons.dark_mode_rounded,
                title: 'الوضع الليلي',
                value: widget.dark,
                onChanged: widget.onDarkChanged,
              ),
              SukoonToggleTile(
                icon: Icons.volume_up_rounded,
                title: 'أصوات الواجهة',
                subtitle: 'تحتاج قناة sukoon_ui/sounds في الأندرويد',
                value: _sounds,
                onChanged: (bool v) {
                  setState(() => _sounds = v);
                  // Off by default; opt in only after asking the user.
                  SukoonSounds.instance.enabled = v;
                  if (v) SukoonSounds.instance.success();
                },
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          FilledButton.icon(
            onPressed: () {
              // One call: stores in the center, respects quiet hours,
              // routes to Island / banner / toast.
              SukoonNotify.show(
                context,
                SukoonNotification(
                  id: 'welcome-${DateTime.now().millisecondsSinceEpoch}',
                  title: 'أهلًا بك في سكون',
                  body: 'هذا تنبيه تجريبي عبر الجزيرة.',
                  icon: Icons.auto_awesome_rounded,
                  category: 'النظام',
                  priority: SukoonNotifyPriority.high,
                  actions: <SukoonNotificationAction>[
                    SukoonNotificationAction(label: 'تمام', onPressed: () {}),
                  ],
                ),
                center: widget.center,
                quietHours: SukoonQuietHours.night,
              );
            },
            icon: const Icon(Icons.notifications_active_rounded),
            label: const Text('جرّب إشعارًا عبر الجزيرة'),
          ),
        ],
      ),
    );
  }
}
