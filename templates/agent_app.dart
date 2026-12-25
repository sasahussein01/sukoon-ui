// Sukoon UI v9 — AI-agent app starter (single file).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
//
// Copy this file to `lib/main.dart` of a Flutter app that depends on
// sukoon_ui (see AI_AGENT_GUIDE.md for the pubspec snippet), then run
// `flutter run`. You get a complete agent chat app instantly: charcoal
// luxury dark theme, Arabic RTL, history drawer, model picker,
// settings, reasoning blocks, tool calls with diff pills, streamed
// answers and a files-changed bar — all in the Sukoon identity.
//
// The only thing you wire for production is [SukoonAgentApp.onSend] ->
// your backend. Without it, the app answers with a simulated agent run
// so the experience is alive from the first tap.
//
// One import only. Never import package:flutter/material.dart next to
// it: sukoon_ui re-exports the full Material 3 widget set with Sukoon
// identity.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const AgentStarterApp());

class AgentStarterApp extends StatelessWidget {
  const AgentStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonAgentApp(
      title: 'سكون Agent',
      userName: 'مصطفى',
      locale: const Locale('ar'), // Arabic + RTL automatically
      initialThemeMode: ThemeMode.dark, // charcoal luxury; light in settings
      // Models shown in the composer pill + picker. Rename freely —
      // these are your product's models, not anyone else's.
      models: const <SukoonAgentModel>[
        SukoonAgentModel(
          name: 'Sukoon Pro',
          effort: 'عميق',
          description: 'تفكير طويل وأدوات كاملة للمهام المعقدة',
        ),
        SukoonAgentModel(
          name: 'Sukoon Fast',
          effort: 'سريع',
          description: 'إجابات خاطفة للمهام اليومية',
        ),
        SukoonAgentModel(
          name: 'Sukoon Code',
          effort: 'برمجة',
          description: 'متخصص في قراءة المشاريع وتعديل الكود',
        ),
      ],
      // TODO(you): send [text] to your agent backend here. The screen
      // keeps its own thread and shows a simulated run meanwhile;
      // replace the simulation by driving SukoonAgentScreen pieces
      // (SukoonAgentThread + SukoonComposerPro) with your own state
      // when your API streams real tool calls.
      onSend: (String text) => debugPrint('send to backend: $text'),
      onStop: () => debugPrint('user stopped the run'),
    );
  }
}
