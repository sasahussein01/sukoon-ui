// Sukoon UI v11 — Dashboard starter (single file, phone + tablet + web).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
// Copy to lib/main.dart of a Flutter app depending on sukoon_ui.
// The adaptive shell becomes bottom pill (phone), rail (tablet),
// sidebar (web/desktop) automatically. One import only.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const DashboardStarterApp());

class DashboardStarterApp extends StatefulWidget {
  const DashboardStarterApp({super.key});

  @override
  State<DashboardStarterApp> createState() => _DashboardStarterAppState();
}

class _DashboardStarterAppState extends State<DashboardStarterApp> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return SukoonLuxuryApp(
      title: 'لوحة سكون',
      home: SukoonDashboardShell(
        title: 'لوحة التحكم',
        subtitle: 'نظرة فاخرة على منتجك',
        destinations: const [
          SukoonShellDestination(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard_rounded,
            label: 'نظرة عامة',
          ),
          SukoonShellDestination(
            icon: Icons.bar_chart_outlined,
            selectedIcon: Icons.bar_chart_rounded,
            label: 'التحليلات',
          ),
          SukoonShellDestination(
            icon: Icons.flag_outlined,
            selectedIcon: Icons.flag_rounded,
            label: 'الأعلام',
          ),
        ],
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        content: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: switch (_index) {
            1 => const SukoonAnalyticsDashboard(
              kpis: SukoonGrowthSamples.kpis,
              funnel: SukoonGrowthSamples.funnel,
              retention: SukoonGrowthSamples.retention,
              cohorts: SukoonGrowthSamples.cohorts,
            ),
            2 => const SukoonFeatureFlagsPanel(
              flags: SukoonGrowthSamples.flags,
            ),
            _ => const SukoonAnalyticsDashboard(
              kpis: SukoonGrowthSamples.kpis,
              funnel: SukoonGrowthSamples.funnel,
              retention: SukoonGrowthSamples.retention,
              cohorts: SukoonGrowthSamples.cohorts,
            ),
          },
        ),
      ),
    );
  }
}
