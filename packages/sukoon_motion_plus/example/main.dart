// مثال sukoon_motion_plus — يعرض كل المحولات في شاشة واحدة عربية.
// Example for sukoon_motion_plus: every adapter on one Arabic screen.

import 'package:sukoon_motion_plus/sukoon_motion_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MotionPlusExample());

class MotionPlusExample extends StatelessWidget {
  const MotionPlusExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonApp(home: _Home());
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _tab = 0;
  int _previous = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حركة سكون بلس')),
      body: SukoonTransitionSwitcher(
        kind: SukoonTransitionKind.sharedAxisHorizontal,
        reverse: _tab < _previous,
        child: KeyedSubtree(
          key: ValueKey<int>(_tab),
          child: switch (_tab) {
            0 => const _StaggerTab(),
            1 => const _MeshTab(),
            _ => const _TransformTab(),
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (int i) => setState(() {
          _previous = _tab;
          _tab = i;
        }),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.view_list_rounded),
            label: 'متدرجة',
          ),
          NavigationDestination(
            icon: Icon(Icons.gradient_rounded),
            label: 'شبكية',
          ),
          NavigationDestination(
            icon: Icon(Icons.open_in_full_rounded),
            label: 'تحوّل',
          ),
        ],
      ),
    );
  }
}

class _StaggerTab extends StatelessWidget {
  const _StaggerTab();

  @override
  Widget build(BuildContext context) {
    return SukoonStaggeredList(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      itemCount: 12,
      separatorBuilder: (_, _) => const SizedBox(height: SukoonSpacing.sm),
      itemBuilder: (BuildContext context, int index) => Card(
        child: ListTile(
          leading: const SukoonSeedDot(size: 12),
          title: Text('عنصر يتفتّح ${index + 1}'),
          subtitle: const Text('دخول متدرج بهوية تفتّح البذرة'),
        ),
      ),
    );
  }
}

class _MeshTab extends StatelessWidget {
  const _MeshTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      child: Column(
        children: <Widget>[
          Expanded(
            child: SukoonMeshGradient(
              animated: true,
              borderRadius: BorderRadius.circular(SukoonRadius.xl),
              child: const Center(
                child: SukoonSeedBloom(
                  child: Text('صباح هادئ', style: TextStyle(fontSize: 28)),
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonMirror<double>(
            tween: Tween<double>(begin: 0.85, end: 1.15),
            duration: const Duration(milliseconds: 1400),
            builder: (BuildContext context, double scale, Widget? child) =>
                Transform.scale(scale: scale, child: child),
            child: const SukoonSeedDot(size: 22),
          ),
        ],
      ),
    );
  }
}

class _TransformTab extends StatelessWidget {
  const _TransformTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SukoonContainerTransform<void>(
            closedBuilder: (BuildContext context, VoidCallback open) =>
                ListTile(
              leading: const Icon(Icons.account_balance_wallet_rounded),
              title: const Text('محفظتي'),
              subtitle: const Text('انقر لتتحوّل البطاقة لصفحة'),
              onTap: open,
            ),
            openBuilder: (BuildContext context, VoidCallback close) =>
                Scaffold(
              appBar: AppBar(
                title: const Text('المحفظة'),
                leading: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: close,
                ),
              ),
              body: const Center(child: Text('صفحة المحفظة الكاملة')),
            ),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          FilledButton(
            onPressed: () => context.pushSukoon(
              const Scaffold(body: Center(child: Text('صفحة جديدة'))),
              kind: SukoonTransitionKind.sharedAxisScaled,
            ),
            child: const Text('انتقال محور مشترك'),
          ),
          const SizedBox(height: SukoonSpacing.md),
          // Shader box with a missing asset on purpose: the calm
          // fallback shows instead of crashing. Declare a real shader
          // under `flutter: shaders:` to see the effect.
          const SizedBox(
            height: 120,
            child: SukoonShaderBox(
              assetKey: 'shaders/aurora.frag',
              fallback: Card(
                child: Center(child: Text('بديل هادئ عند غياب الشيدر')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
