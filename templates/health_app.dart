// Sukoon UI v11 — Health starter app (single file, phone).
// Copy to lib/main.dart of a Flutter app depending on sukoon_ui.
// One import only; never add package:flutter/material.dart beside it.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const HealthStarterApp());

class HealthStarterApp extends StatelessWidget {
  const HealthStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonLuxuryApp(
      title: 'سكون صحة',
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: SukoonHealthActivityDashboard(
              metrics: [
                SukoonHealthMetric(
                  label: 'الحركة',
                  value: 420,
                  goal: 600,
                  unit: 'سعرة',
                  icon: Icons.local_fire_department_outlined,
                ),
                SukoonHealthMetric(
                  label: 'الخطوات',
                  value: 8200,
                  goal: 10000,
                  unit: 'خطوة',
                  icon: Icons.directions_walk_rounded,
                ),
                SukoonHealthMetric(
                  label: 'الوقوف',
                  value: 9,
                  goal: 12,
                  unit: 'ساعة',
                  icon: Icons.accessibility_new_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
