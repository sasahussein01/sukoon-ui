// Sukoon UI v11 — Social starter app (single file, phone).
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
