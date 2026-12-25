// Sukoon UI v11 — Social starter app (single file, phone).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
// Copy to lib/main.dart of a Flutter app depending on sukoon_ui.
// One import only; never add package:flutter/material.dart beside it.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const SocialStarterApp());

class SocialStarterApp extends StatelessWidget {
  const SocialStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonLuxuryApp(
      title: 'سكون اجتماعي',
      home: Scaffold(
        appBar: AppBar(title: const Text('سكون')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final post in SukoonSocialSamples.posts) ...[
              SukoonSocialPostCard(post: post),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}
