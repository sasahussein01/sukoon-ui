import 'package:sukoon_ui/sukoon_ui.dart';

/// Wallet flagship tab: always in Onyx Olive dark for the money shot.
class WalletFlagshipTab extends StatelessWidget {
  const WalletFlagshipTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: SukoonTheme.dark(preset: SukoonPreset.onyxOlive),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: const SafeArea(
            bottom: false,
            child: SukoonWalletScreen(),
          ),
        ),
      ),
    );
  }
}

/// AI chat flagship tab (calm light).
class AIChatTab extends StatelessWidget {
  const AIChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonAIChatScreen(userName: 'مصطفى');
  }
}

/// Template gallery tab.
class TemplatesTab extends StatelessWidget {
  const TemplatesTab({super.key, this.onPick});

  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SukoonTemplateGallery(onPick: onPick),
    );
  }
}
